#!/usr/bin/env python3
"""PGN -> fichier Lean de validation formelle d'une partie (Chesslib GameCheck).

python-chess (1.11.2, GPL-3.0-or-later, non redistribué) sert uniquement
d'analyseur : il traduit la notation SAN en coups `Move` de Chesslib. Il n'est pas
une autorité : le fichier produit fait revérifier par le noyau Lean
  1. l'aller-retour des noms de coups (`moveName`) contre la notation UCI lue ;
  2. la légalité de toute la partie (`game_legal`), ou légalité + mat (`game_mate`),
     ou légalité + pat (`game_stalemate`).
Une erreur de traduction ou un coup illégal fait donc échouer la preuve.

Portée : une partie orthodoxe depuis la position initiale, ou depuis une position FEN
(en-tête PGN `[FEN "…"]`, mode (a) : théorèmes `FenCheck.fen_*`, la chaîne FEN figure dans
l'énoncé ; la FEN n'est pas prouvée atteignable). Pas de variante (Chess960 : à venir).

Chess960 : en-têtes `[Variant "Chess960"]` et `[FEN "<position de départ 960>"]` ; la rangée
est donnée à Lean par son code `[l, k, r, fou, fou, dame, cavalier, cavalier]`
(`Game960Check`, `Game960Segments`) ; énoncés sur `LegalStep960`, `GameHistory960`, etc.

Option --reach [FEN] (avec --history, mode (b)) : la partie justificative atteint une
position équivalente (répétition, FIDE 9.2.3) à la FEN donnée, ou à la FEN finale
calculée par python-chess si aucune n'est donnée ; Lean le vérifie. Coordonnées Chesslib : rangée 0 = 8e rangée, colonne 0 = colonne a.

Usage (racine du projet) :
  python3 -I -B validation/games/pgn2lean.py --name opera partie.pgn > Opera.lean
  lake env lean Opera.lean
Mode : --mode auto (défaut : mat ou pat si python-chess en voit un, sinon légalité),
legal, mate, stalemate. Le mode ne fait que choisir le théorème ; Lean le prouve ou échoue.

Option --history (article 9, `Chesslib.Validation.GameHistoryCheck`) : la partie est
prouvée être un historique `GameHistory` (jamais poursuivie après mat, pat, position
morte, quintuple répétition ou 75 coups), et la position finale est qualifiée (mat,
pat, position morte par matériel insuffisant, nulle automatique, triple répétition,
50 coups). Il faut alors une ligne témoin de mat coopératif depuis l'avant-dernière
position (preuve qu'aucune position jouée n'était morte) : le dernier coup s'il
mate, sinon une ligne cherchée par Stockfish (camp qui mate : meilleur coup ; autre
camp : coup le plus mauvais pour lui) puis, à défaut, par recherche coopérative
exhaustive bornée. La ligne n'est qu'un certificat : le noyau la revérifie.
"""
import argparse, hashlib, heapq, re, sys
import chess, chess.engine, chess.pgn

PROMO = {chess.QUEEN: '.queen', chess.ROOK: '.rook', chess.BISHOP: '.bishop', chess.KNIGHT: '.knight'}


def square(s):
    return f'({7 - chess.square_rank(s)},{chess.square_file(s)})'


def lean_move(board, mv):
    """Traduction d'un coup python-chess (dans la position `board`) vers Chesslib."""
    if board.is_castling(mv):
        short = board.is_kingside_castling(mv)
        return ('.castle .short' if short else '.castle .long'), ('O-O' if short else 'O-O-O')
    if board.is_en_passant(mv):
        return f'.enPassant {square(mv.from_square)} {square(mv.to_square)}', mv.uci()
    q = f'(some {PROMO[mv.promotion]})' if mv.promotion else 'none'
    return f'.ordinary {square(mv.from_square)} {square(mv.to_square)} {q}', mv.uci()


def lean_line(board, line):
    b = board.copy(stack=False)
    out = []
    for mv in line:
        out.append(lean_move(b, mv)[0])
        b.push(mv)
    return out


VALUE = {chess.PAWN: 1, chess.KNIGHT: 3, chess.BISHOP: 3, chess.ROOK: 5, chess.QUEEN: 9, chess.KING: 0}


def material(board, color):
    return sum(VALUE[p.piece_type] for p in board.piece_map().values() if p.color == color)


def stockfish_helpmate(board, engine, color, max_plies=200, depth=8, reply_depth=4):
    """Ligne où `color` mate : meilleur coup pour `color`, pire coup pour l'adversaire."""
    b = board.copy(stack=False)
    line = []
    for _ in range(max_plies):
        if b.is_checkmate():
            return line if b.turn != color else None
        moves = list(b.legal_moves)
        if not moves or b.is_insufficient_material():
            return None
        if b.turn == color:
            mv = engine.play(b, chess.engine.Limit(depth=depth)).move
        else:
            best, mv = None, None
            for m in moves:
                b.push(m)
                if b.is_checkmate():
                    sc = -10**9  # l'adversaire se ferait mater lui-même : pas ce camp
                else:
                    info = engine.analyse(b, chess.engine.Limit(depth=reply_depth))
                    sc = info['score'].pov(color).score(mate_score=100000)
                b.pop()
                if best is None or sc > best:
                    best, mv = sc, m
        b.push(mv)
        line.append(mv)
    return None


def bestfirst_helpmate(board, color, max_nodes=300000):
    """Recherche coopérative « meilleur d'abord » d'un mat donné par `color` : les deux
    camps coopèrent ; l'heuristique compte les cases de fuite du roi visé et la
    distance des pièces de `color` à ce roi. Déterministe (ordre UCI en cas d'égalité)."""
    def h(b):
        k = b.king(not color)
        if k is None:
            return 10**6
        esc = 0
        for sq in chess.SquareSet(chess.BB_KING_ATTACKS[k]):
            p = b.piece_at(sq)
            if (p is None or p.color == color) and not b.is_attacked_by(color, sq):
                esc += 1
        dist = sum(chess.square_distance(sq, k) for sq, p in b.piece_map().items()
                   if p.color == color and p.piece_type != chess.KING)
        edge = min(chess.square_file(k), 7 - chess.square_file(k)) + min(chess.square_rank(k), 7 - chess.square_rank(k))
        return 4 * esc + dist + 2 * edge + (0 if b.is_check() else 1)
    start = board.copy(stack=False)
    seen = {start.fen()}
    heap = [(h(start), 0, '', start.fen(), [])]
    nodes = 0
    while heap and nodes < max_nodes:
        _, depth, _, fen, line = heapq.heappop(heap)
        b = chess.Board(fen)
        for m in sorted(b.legal_moves, key=lambda m: m.uci()):
            b.push(m)
            nodes += 1
            if b.is_checkmate():
                if b.turn != color:
                    return line + [m]
            elif not b.is_insufficient_material():
                f = b.fen()
                if f not in seen:
                    seen.add(f)
                    heapq.heappush(heap, (h(b) + depth // 8, depth + 1, f, f, line + [m]))
            b.pop()
    return None


def coop_helpmate(board, max_depth=6):
    """Recherche coopérative exhaustive (approfondissement itératif) d'un mat quelconque."""
    def dfs(b, d):
        if b.is_checkmate():
            return []
        if d == 0:
            return None
        for m in sorted(b.legal_moves, key=lambda m: (not b.gives_check(m), m.uci())):
            b.push(m)
            r = dfs(b, d - 1)
            b.pop()
            if r is not None:
                return [m] + r
        return None
    for d in range(1, max_depth + 1):
        r = dfs(board.copy(stack=False), d)
        if r is not None:
            return r
    return None


def find_witness(pen, last, stockfish):
    """Ligne de mat depuis l'avant-dernière position `pen`."""
    after = pen.copy(stack=False); after.push(last)
    if after.is_checkmate():
        return [last], 'dernier coup (mat)'
    with chess.engine.SimpleEngine.popen_uci(stockfish) as engine:
        engine.configure({'Threads': 1, 'Hash': 16})
        for color in sorted([chess.WHITE, chess.BLACK], key=lambda c: -material(pen, c)):
            line = stockfish_helpmate(pen, engine, color)
            if line is not None:
                return line, f'Stockfish ({"blancs" if color else "noirs"} matent)'
    for color in sorted([chess.WHITE, chess.BLACK], key=lambda c: -material(pen, c)):
        line = bestfirst_helpmate(pen, color)
        if line is not None:
            return line, f'recherche coopérative meilleur d\'abord ({"blancs" if color else "noirs"} matent)'
    line = coop_helpmate(pen)
    if line is not None:
        return line, 'recherche coopérative exhaustive'
    raise SystemExit("Aucune ligne témoin de mat trouvée depuis l'avant-dernière position "
                     "(position morte ou recherche insuffisante) : GameHistory non certifiable.")


def classify_history(board):
    if board.is_checkmate():
        return 'mate'
    if board.is_stalemate():
        return 'stalemate'
    if board.is_insufficient_material():
        return 'dead'
    if board.is_fivefold_repetition() or board.is_seventyfive_moves():
        return 'autoDraw'
    if board.is_repetition(3):
        return 'threefold'
    if board.halfmove_clock >= 100:
        return 'fifty'
    return 'none'


HISTORY_END = {
    'mate': ('mate', 'Checkmate f.cur.state', 'terminée par un mat'),
    'stalemate': ('stalemate', 'Stalemate f.cur.state', 'terminée par un pat'),
    'dead': ('dead', 'DeadPosition f.cur.state', 'terminée par une position morte'),
    'autoDraw': ('autoDraw', 'AutomaticDrawGround (f.past.map Input.state) f.cur.state f.quiet',
                 'terminée par une nulle automatique (9.6)'),
    'threefold': ('threefold', 'Threefold (f.past.map Input.state) f.cur.state',
                  'position finale en triple répétition (9.2)'),
    'fifty': ('fifty', 'FiftyMoveGround f.quiet', 'au seuil des 50 coups (9.3)'),
}


SEG_FINAL = {
    'mate': 'mateBool (Final {segs}).cur = true',
    'stalemate': 'stalemateBool (Final {segs}).cur = true',
    'dead': 'deadBool (Final {segs}).cur = true',
    'autoDraw': 'autoDrawBool (Final {segs}) = true',
    'threefold': '(3 ≤ occ (Final {segs}) : Bool) = true',
    'fifty': '(100 ≤ (Final {segs}).quiet : Bool) = true',
}


def chesslib_square(s):
    return 7 - chess.square_rank(s), chess.square_file(s)


KING_HOME = {chess.WHITE: chess.E1, chess.BLACK: chess.E8}
ROOK_HOME = {(chess.WHITE, 'short'): chess.H1, (chess.WHITE, 'long'): chess.A1,
             (chess.BLACK, 'short'): chess.H8, (chess.BLACK, 'long'): chess.A8}


def snap_text(board, rights, prev):
    """Instantané Chesslib (`GameSegments.Snap`) : même codage que `encodeBoard`."""
    code = 0
    for s, p in board.piece_map().items():
        r, c = chesslib_square(s)
        code += (p.piece_type + (0 if p.color else 6)) * 13 ** (r * 8 + c)
    b = lambda x: 'true' if x else 'false'
    turn = '.white' if board.turn else '.black'
    if prev is None:
        pv = 'none'
    else:
        col, f, t = prev
        pv = f'some ⟨{".white" if col else ".black"}, {square(f)}, {square(t)}⟩'
    return (f'⟨{code}, {turn}, {b(rights[(chess.WHITE, "short")])}, {b(rights[(chess.WHITE, "long")])}, '
            f'{b(rights[(chess.BLACK, "short")])}, {b(rights[(chess.BLACK, "long")])}, {pv}⟩')


def is960(game):
    return game.headers.get('Variant', '').lower().replace(' ', '').replace('-', '') in (
        'chess960', 'fischerandom', 'fischerrandom', '960')


def code960(board):
    """Code `[l, k, r, fou, fou, dame, cavalier, cavalier]` de la rangée blanche de départ."""
    files = {t: [] for t in (chess.ROOK, chess.KING, chess.BISHOP, chess.QUEEN, chess.KNIGHT)}
    for f in range(8):
        files[board.piece_at(chess.square(f, 0)).piece_type].append(f)
    (l, r), (k,), bs, (q,), ns = (files[chess.ROOK], files[chess.KING], files[chess.BISHOP],
                                  files[chess.QUEEN], files[chess.KNIGHT])
    return [l, k, r, bs[0], bs[1], q, ns[0], ns[1]]


def segments(game, size):
    """Découpe la partie ; pour chaque segment : coups, instantanés (plus récent en tête),
    compteur de demi-coups final. Droits et double pas suivent `LeavesHome`/`NextDouble`."""
    board = game.board()
    rights = {k: True for k in ROOK_HOME}
    v960 = is960(game)
    if v960:
        # Origines fixes (`RightsAfterOrdinary`) : cases d'origine du roi et des tours.
        l, k, r = code960(board)[:3]
        kh = {chess.WHITE: chess.square(k, 0), chess.BLACK: chess.square(k, 7)}
        rh = {(chess.WHITE, 'short'): chess.square(r, 0), (chess.WHITE, 'long'): chess.square(l, 0),
              (chess.BLACK, 'short'): chess.square(r, 7), (chess.BLACK, 'long'): chess.square(l, 7)}
    segs, cur_moves, cur_snaps = [], [], []
    for mv in game.mainline_moves():
        mover = board.turn
        piece = board.piece_at(mv.from_square)
        lm, _ = lean_move(board, mv)
        for (c, w), home in ROOK_HOME.items():
            if board.is_castling(mv):
                lost = c == mover
            elif v960:
                lost = (not board.is_en_passant(mv) and
                        (mv.from_square in (kh[c], rh[(c, w)]) or mv.to_square == rh[(c, w)]))
            else:
                lost = (c == mover and mv.from_square in (KING_HOME[c], home)) or mv.to_square == home
            if lost:
                rights[(c, w)] = False
        prev = None
        if (not board.is_castling(mv) and piece.piece_type == chess.PAWN
                and abs(chess.square_rank(mv.to_square) - chess.square_rank(mv.from_square)) == 2):
            prev = (mover, mv.from_square, mv.to_square)
        board.push(mv)
        cur_moves.append(lm)
        cur_snaps.insert(0, snap_text(board, rights, prev))
        if len(cur_moves) == size:
            segs.append((cur_moves, cur_snaps, board.halfmove_clock)); cur_moves, cur_snaps = [], []
    if cur_moves:
        segs.append((cur_moves, cur_snaps, board.halfmove_clock))
    return segs


def convert(game):
    if is960(game):
        pass
    elif game.headers.get('Variant', 'Standard').lower() not in ('standard', 'chess'):
        raise SystemExit(f"Variante non prise en charge : {game.headers['Variant']}")
    if game.errors:
        raise SystemExit(f'PGN invalide selon python-chess : {game.errors}')
    board = game.board()
    moves, names = [], []
    for mv in game.mainline_moves():
        lm, nm = lean_move(board, mv)
        moves.append(lm)
        names.append(nm)
        board.push(mv)
    end = 'mate' if board.is_checkmate() else 'stalemate' if board.is_stalemate() else 'legal'
    return moves, names, end, board


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('pgn')
    ap.add_argument('--name', required=True)
    ap.add_argument('--mode', choices=['auto', 'legal', 'mate', 'stalemate', 'dead'], default='auto')
    ap.add_argument('--history', action='store_true', help='GameHistory (article 9)')
    ap.add_argument('--stockfish', default='stockfish')
    ap.add_argument('--segment', type=int, default=40, help='demi-coups par segment (--history)')
    ap.add_argument('--reach', nargs='?', const='auto', default=None,
                    help='FEN atteinte par la partie (mode (b), avec --history)')
    a = ap.parse_args()
    if not re.fullmatch(r'[a-z][A-Za-z0-9_]*', a.name):
        raise SystemExit('--name : identifiant Lean attendu (minuscule initiale).')
    raw = open(a.pgn, 'rb').read()
    with open(a.pgn, encoding='utf-8') as f:
        game = chess.pgn.read_game(f)
    if game is None:
        raise SystemExit('Aucune partie lue.')
    if is960(game):
        return main960(a, game, raw)
    fen = game.headers.get('FEN')
    if fen is not None and a.history:
        raise SystemExit('--history part de la position initiale ; pour une FEN, utiliser le mode (a) '
                         'sans --history, ou fournir une partie justificative avec --reach.')
    if a.reach is not None and not a.history:
        raise SystemExit('--reach exige --history.')
    moves, names, end, final = convert(game)
    mode = end if a.mode == 'auto' else a.mode
    n = a.name
    out = [
        'import Chesslib.MechanicsQualified',
        f'/-! Généré par `validation/games/pgn2lean.py` depuis `{a.pgn.split("/")[-1]}`',
        f'    (sha256 {hashlib.sha256(raw).hexdigest()}), python-chess {chess.__version__} :',
        f'    {len(moves)} demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/',
        ('open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments'
         + (' FenCheck' if a.reach is not None else '')) if a.history else
        'open Chesslib Article3 Article5 OracleMoves GameCheck' + (' FenCheck' if fen is not None else ''),
        '',
        f'def {n} : List Move := [',
        '  ' + ',\n  '.join(moves) + ']' if moves else '  ]',
        '',
        '/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/',
        f'theorem {n}_names : {n}.map moveName =',
        '    [' + ', '.join(f'"{x}"' for x in names) + '] := by decide +kernel',
        '',
    ]
    if a.history:
        if moves:
            pen = final.copy(); last = pen.pop()
            wit, how = find_witness(pen, last, a.stockfish)
            witl = lean_line(pen, wit)
        else:
            raise SystemExit('--history : partie vide.')
        kind = classify_history(final)
        segs = segments(game, a.segment)
        out += [f'/-- Ligne témoin de mat depuis l\'avant-dernière position ({how}, {len(witl)} demi-coups) :',
                '    certificat qu\'aucune position jouée n\'était morte. -/',
                f'def {n}_witness : List Move := [',
                '  ' + ',\n  '.join(witl) + ']', '',
                f'/-! Preuve découpée en {len(segs)} segment(s) de {a.segment} demi-coups au plus ;',
                '    chaque segment est vérifié séparément par le noyau (mémoire bornée).',
                '    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/']
        names = []
        for k, (ms, snaps, q) in enumerate(segs, 1):
            out += [f'def {n}_ms{k} : List Move := [', '  ' + ',\n  '.join(ms) + ']',
                    f'def {n}_new{k} : List Snap := [', '  ' + ',\n  '.join(snaps) + ']']
            names.append((k, q))
        out.append(f'def {n}_segs : List Seg := [' +
                   ', '.join(f'({n}_ms{k}, {n}_new{k}, {q})' for k, q in names) + ']')
        out.append('')
        past, prevq = 'initPast', 0
        for k, q in names:
            out += [f'theorem {n}_seg{k} : segBool {past} {prevq} {n}_ms{k} {n}_new{k} {q} = true := by',
                    '  decide +kernel']
            past, prevq = f'({n}_new{k} ++ {past})' if k > 1 else f'({n}_new{k} ++ initPast)', q
        chain = 'SegsOK_nil _ _'
        for k, _ in reversed(names):
            chain = f'SegsOK_cons {n}_seg{k} ({chain})'
        out += ['', f'theorem {n}_segs_ok : SegsOK initPast 0 {n}_segs :=', f'  {chain}', '',
                f'theorem {n}_split : {n} = chainMoves {n}_segs := by decide +kernel', '',
                f'theorem {n}_witness_ok : WitnessOK {n}_segs {n}_witness := by decide +kernel', '']
        if kind in HISTORY_END:
            suffix, concl, doc = HISTORY_END[kind]
            out += [f'theorem {n}_final : {SEG_FINAL[suffix].format(segs=n + "_segs")} := by decide +kernel', '',
                    f'/-- Historique `GameHistory` depuis la position initiale, {doc}. -/',
                    f'theorem {n}_history : ∃ f, GameHistoryCheck.run h0 {n} = some f ∧',
                    '    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧',
                    f'    {concl} := by',
                    f'  rw [{n}_split]; exact segments_{suffix} {n}_segs {n}_witness {n}_segs_ok {n}_witness_ok {n}_final', '']
        else:
            out += ['/-- Historique `GameHistory` depuis la position initiale. -/',
                    f'theorem {n}_history : ∃ f, GameHistoryCheck.run h0 {n} = some f ∧',
                    '    GameHistory f.cur.state (f.past.map Input.state) f.quiet := by',
                    f'  rw [{n}_split]; exact segments_history {n}_segs {n}_witness {n}_segs_ok {n}_witness_ok', '']
        out.append(f'#print axioms {n}_history')
        if a.reach is not None:
            target = final.fen() if a.reach == 'auto' else a.reach
            out += ['', f'/-- Partie justificative : la position atteinte est équivalente (9.2.3) à la FEN',
                    '    donnée, avec le même compteur de demi-coups. -/',
                    f'theorem {n}_reach : ∃ f, GameHistoryCheck.run h0 {n} = some f ∧',
                    '    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧',
                    f'    ∃ i, fenInput "{target}" = some i ∧ RepetitionEquivalent f.cur.state i.state ∧',
                    f'      fenHalf "{target}" = some f.quiet := by',
                    f'  rw [{n}_split]',
                    f'  exact segments_reach _ {n}_segs {n}_witness {n}_segs_ok {n}_witness_ok (by decide +kernel)', '',
                    f'#print axioms {n}_reach']
    elif fen is not None:
        kind = ('mate' if final.is_checkmate() else 'stalemate' if final.is_stalemate()
                else 'dead' if final.is_insufficient_material() else 'legal')
        if a.mode != 'auto':
            kind = a.mode
        concl = {'mate': ' ∧ Checkmate j.state', 'stalemate': ' ∧ Stalemate j.state',
                 'dead': ' ∧ DeadPosition j.state', 'legal': ''}[kind]
        doc = {'mate': ', terminée par un mat', 'stalemate': ', terminée par un pat',
               'dead': ', terminée par une position morte', 'legal': ''}[kind]
        out += [f'/-- Depuis la position FEN (non prouvée atteignable), coups légaux{doc}. -/',
                f'theorem {n}_{kind} : ∃ i j, fenInput "{fen}" = some i ∧ GameCheck.play i {n} = some j ∧',
                f'    Reachable i.state j.state{concl} :=',
                f'  fen_{kind} _ {n} (by decide +kernel)', '',
                f'#print axioms {n}_{kind}']
    elif mode == 'mate':
        out += ['/-- Partie légale depuis la position initiale, terminée par un mat. -/',
                f'theorem {n}_mate : ∃ j, GameCheck.play startInput {n} = some j ∧',
                '    Reachable initialState j.state ∧ Checkmate j.state :=',
                f'  game_mate {n} (by decide +kernel)', '',
                f'#print axioms {n}_mate']
    elif mode == 'stalemate':
        out += ['/-- Partie légale depuis la position initiale, terminée par un pat. -/',
                f'theorem {n}_stalemate : ∃ j, GameCheck.play startInput {n} = some j ∧',
                '    Reachable initialState j.state ∧ Stalemate j.state :=',
                f'  game_stalemate {n} (by decide +kernel)', '',
                f'#print axioms {n}_stalemate']
    else:
        out += ['/-- Partie légale depuis la position initiale. -/',
                f'theorem {n}_legal : ∃ j, GameCheck.play startInput {n} = some j ∧',
                '    Reachable initialState j.state :=',
                f'  game_legal {n} (by decide +kernel)', '',
                f'#print axioms {n}_legal']
    out.append(f'#print axioms {n}_names')
    print('\n'.join(out))


C960_END = {
    'mate': ('mate', 'Checkmate960 (position960 f.cur)', 'mateBool (Final960 {c} {s}).cur = true',
             'terminée par un mat'),
    'stalemate': ('stalemate', 'Stalemate960 (position960 f.cur)', 'stalemateBool (Final960 {c} {s}).cur = true',
                  'terminée par un pat'),
    'dead': ('dead', 'DeadPosition960 (position960 f.cur)', 'deadBool (Final960 {c} {s}).cur = true',
             'terminée par une position morte'),
    'autoDraw': ('autoDraw', 'AutomaticDrawGround960 (f.past.map position960) (position960 f.cur) f.quiet',
                 'autoDraw960Bool (Final960 {c} {s}) = true', 'terminée par une nulle automatique (9.6)'),
    'threefold': ('threefold', 'Threefold960 (f.past.map position960) (position960 f.cur)',
                  '(3 ≤ occ960 (Final960 {c} {s}) : Bool) = true', 'position finale en triple répétition (9.2)'),
    'fifty': ('fifty', 'FiftyMoveGround f.quiet', '(100 ≤ (Final960 {c} {s}).quiet : Bool) = true',
              'au seuil des 50 coups (9.3)'),
}
KIND_LEAN = {chess.ROOK: '.rook', chess.KING: '.king', chess.BISHOP: '.bishop', chess.QUEEN: '.queen',
             chess.KNIGHT: '.knight'}


def main960(a, game, raw):
    """Sortie Chess960 (`Game960Check`, `Game960Segments`)."""
    moves, names, end, final = convert(game)
    start = game.board()
    if start.chess960_pos() is None:
        return main960_fen(a, game, raw, moves, names, final)
    code = code960(start)
    C = '[' + ', '.join(map(str, code)) + ']'
    n = a.name
    rank = ''.join(start.piece_at(chess.square(f, 0)).symbol() for f in range(8))
    out = ['import Chesslib.MechanicsQualified',
           f'/-! Généré par `validation/games/pgn2lean.py` depuis `{a.pgn.split("/")[-1]}`',
           f'    (sha256 {hashlib.sha256(raw).hexdigest()}), python-chess {chess.__version__} :',
           f'    Chess960, rangée {rank} (n° {start.chess960_pos()}), {len(moves)} demi-coups.',
           '    Les théorèmes sont vérifiés par le noyau Lean. -/',
           'open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck',
           'open GameSegments Chess960 Game960Check Game960Segments' + (' Fen960Check' if a.reach else ''), '',
           f'/-- Rangée de départ {rank} : code {C}. -/',
           f'theorem {n}_rank : (List.finRange 8).map (rankOfCode {C}) =',
           '    [' + ', '.join(KIND_LEAN[start.piece_at(chess.square(f, 0)).piece_type] for f in range(8)) +
           '] := by decide +kernel', '',
           f'def {n} : List Move := [', '  ' + ',\n  '.join(moves) + ']' if moves else '  ]', '',
           '/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/',
           f'theorem {n}_names : {n}.map moveName =',
           '    [' + ', '.join(f'"{x}"' for x in names) + '] := by decide +kernel', '']
    if a.history:
        if not moves:
            raise SystemExit('--history : partie vide.')
        pen = final.copy(); last = pen.pop()
        wit, how = find_witness(pen, last, a.stockfish)
        witl = lean_line(pen, wit)
        kind = classify_history(final)
        segs = segments(game, a.segment)
        o = f'(originOf {C})'
        out += [f'/-- Ligne témoin de mat depuis l\'avant-dernière position ({how}, {len(witl)} demi-coups). -/',
                f'def {n}_witness : List Move := [', '  ' + ',\n  '.join(witl) + ']', '',
                f'/-! Preuve découpée en {len(segs)} segment(s) de {a.segment} demi-coups au plus. -/']
        qs = []
        for k, (ms, snaps, q) in enumerate(segs, 1):
            out += [f'def {n}_ms{k} : List Move := [', '  ' + ',\n  '.join(ms) + ']',
                    f'def {n}_new{k} : List Snap := [', '  ' + ',\n  '.join(snaps) + ']']
            qs.append((k, q))
        out += [f'def {n}_segs : List Seg := [' + ', '.join(f'({n}_ms{k}, {n}_new{k}, {q})' for k, q in qs) + ']', '']
        past, prevq = f'(initPast960 {C})', 0
        for k, q in qs:
            out += [f'theorem {n}_seg{k} : segBool960 {o} {past} {prevq} {n}_ms{k} {n}_new{k} {q} = true := by',
                    '  decide +kernel']
            past, prevq = f'({n}_new{k} ++ {past})', q
        chain = 'SegsOK960_nil _ _ _'
        for k, _ in reversed(qs):
            chain = f'SegsOK960_cons {n}_seg{k} ({chain})'
        out += ['', f'theorem {n}_segs_ok : SegsOK960 {o} (initPast960 {C}) 0 {n}_segs :=', f'  {chain}', '',
                f'theorem {n}_split : {n} = chainMoves {n}_segs := by decide +kernel', '',
                f'theorem {n}_witness_ok : WitnessOK960 {C} {n}_segs {n}_witness := by decide +kernel', '']
        head = [f'theorem {n}_history : ∃ f, run960 (h0_960 {C}) {n} = some f ∧',
                f'    GameHistory960 (rankOfCode {C}) (position960 f.cur) (f.past.map position960) f.quiet']
        if kind in C960_END:
            suffix, concl, fin, doc = C960_END[kind]
            out += [f'theorem {n}_final : {fin.format(c=C, s=n + "_segs")} := by decide +kernel', '',
                    f'/-- Historique `GameHistory960` depuis la rangée {rank}, {doc}. -/'] + head[:1] + \
                   [head[1] + ' ∧', f'    {concl} := by',
                    f'  rw [{n}_split]; exact segments960_{suffix} {C} {n}_segs {n}_witness (by decide +kernel) '
                    f'{n}_segs_ok {n}_witness_ok {n}_final', '']
        else:
            out += [f'/-- Historique `GameHistory960` depuis la rangée {rank}. -/'] + head[:1] + \
                   [head[1] + ' := by',
                    f'  rw [{n}_split]; exact segments960_history {C} {n}_segs {n}_witness (by decide +kernel) '
                    f'{n}_segs_ok {n}_witness_ok', '']
        out.append(f'#print axioms {n}_history')
        if a.reach is not None:
            target = final.fen() if a.reach == 'auto' else a.reach
            out += ['', '/-- Partie justificative : la position atteinte est équivalente (9.2.3) à la FEN',
                    '    Chess960 donnée, avec le même compteur de demi-coups. -/',
                    f'theorem {n}_reach : ∃ f, run960 (h0_960 {C}) {n} = some f ∧',
                    f'    GameHistory960 (rankOfCode {C}) (position960 f.cur) (f.past.map position960) f.quiet ∧',
                    f'    ∃ i, fen960Input "{target}" = some i ∧',
                    '      RepetitionEquivalent960 (position960 f.cur) (position960 i) ∧',
                    f'      fen960Half "{target}" = some f.quiet := by',
                    f'  rw [{n}_split]',
                    f'  exact segments960_reach _ {C} {n}_segs {n}_witness (by decide +kernel) {n}_segs_ok '
                    f'{n}_witness_ok (by decide +kernel)', '', f'#print axioms {n}_reach']
    else:
        kind = end if a.mode == 'auto' else a.mode
        concl = {'mate': ' ∧ Checkmate960 (position960 j)', 'stalemate': ' ∧ Stalemate960 (position960 j)',
                 'legal': ''}[kind]
        out += [f'/-- Partie Chess960 légale depuis la rangée {rank}. -/',
                f'theorem {n}_{kind} : InitialPosition (rankOfCode {C}) (position960 (start960 {C})) ∧',
                f'    ∃ j, GameCheck.play (start960 {C}) {n} = some j ∧',
                f'      Reachable960 (position960 (start960 {C})) (position960 j){concl} :=',
                f'  game960_{kind} {C} {n} (by decide +kernel) (by decide +kernel)', '',
                f'#print axioms {n}_{kind}']
    out += [f'#print axioms {n}_names', f'#print axioms {n}_rank']
    print('\n'.join(out))


def main960_fen(a, game, raw, moves, names, final):
    """Chess960 depuis une FEN quelconque (mode (a), `Fen960Check.fen960_*`)."""
    if a.history:
        raise SystemExit('--history part d\'une position initiale Chess960.')
    fen = game.headers['FEN']
    n = a.name
    kind = ('mate' if final.is_checkmate() else 'stalemate' if final.is_stalemate()
            else 'dead' if final.is_insufficient_material() else 'legal')
    if a.mode != 'auto':
        kind = a.mode
    concl = {'mate': ' ∧ Checkmate960 (position960 j)', 'stalemate': ' ∧ Stalemate960 (position960 j)',
             'dead': ' ∧ DeadPosition960 (position960 j)', 'legal': ''}[kind]
    out = ['import Chesslib.MechanicsQualified',
           f'/-! Généré par `validation/games/pgn2lean.py` depuis `{a.pgn.split("/")[-1]}`',
           f'    (sha256 {hashlib.sha256(raw).hexdigest()}), python-chess {chess.__version__} :',
           f'    Chess960 depuis une FEN, {len(moves)} demi-coups. Vérifié par le noyau Lean. -/',
           'open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck Chess960 Fen960Check', '',
           f'def {n} : List Move := [', '  ' + ',\n  '.join(moves) + ']' if moves else '  ]', '',
           f'theorem {n}_names : {n}.map moveName =',
           '    [' + ', '.join(f'"{x}"' for x in names) + '] := by decide +kernel', '',
           '/-- Depuis la position FEN Chess960 (non prouvée atteignable). -/',
           f'theorem {n}_{kind} : ∃ i j, fen960Input "{fen}" = some i ∧ GameCheck.play i {n} = some j ∧',
           f'    Reachable960 (position960 i) (position960 j){concl} :=',
           f'  fen960_{kind} _ {n} (by decide +kernel)', '',
           f'#print axioms {n}_{kind}', f'#print axioms {n}_names']
    print('\n'.join(out))


if __name__ == '__main__':
    sys.exit(main())
