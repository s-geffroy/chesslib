#!/usr/bin/env python3
"""Chaîne Stockfish → Lean : Stockfish propose, Lean vérifie (noyau).

Pour chaque position (FEN données, ou positions tirées de parties aléatoires
déterministes où Stockfish annonce un mat) :
  * niveau 1, ligne de mat (`--lines`) : la variante principale annoncée comme mat est
    prouvée légale depuis la FEN et terminée par un mat (`fen_mate`, `fen_matePossible` ;
    Chess960 : `fen960_mate`, `fen960_matePossible`). Ce n'est PAS une preuve de mat forcé ;
  * niveau 2, mat forcé (`--forced N`) : arbre de stratégie construit avec Stockfish (coup
    d'attaque ; pour CHAQUE réponse légale, sous-arbre), prouvé par
    `ForcedMate.fen_forcedMate` : `ForcedMateIn` (orthodoxe seulement).
Stockfish n'est jamais une autorité : une proposition fausse fait échouer la preuve ;
une position où Stockfish ne trouve rien est simplement omise (signalée).

Déterminisme : Stockfish 1 fil, table de 16 Mo, profondeur fixe, appels dans un ordre fixe.

Usage :
  python3 -I -B validation/games/stockfish_mates.py --generate 6 --forced 2 > Mates.lean
  python3 -I -B validation/games/stockfish_mates.py --fen "<FEN>" --lines > Line.lean
"""
import argparse, importlib.util, random, sys
from pathlib import Path
import chess, chess.engine

spec = importlib.util.spec_from_file_location('pgn2lean', Path(__file__).with_name('pgn2lean.py'))
p2l = importlib.util.module_from_spec(spec); spec.loader.exec_module(p2l)


def mate_score(engine, board, depth):
    info = engine.analyse(board, chess.engine.Limit(depth=depth))
    sc = info['score'].pov(board.turn)
    return (sc.mate() if sc.is_mate() else None), info.get('pv', [])


def mate_line(engine, board, depth):
    """Variante principale annoncée comme mat pour le camp au trait, vérifiée par python-chess."""
    m, pv = mate_score(engine, board, depth)
    if m is None or m <= 0:
        return None
    line = pv[:2 * m - 1]
    b = board.copy(stack=False)
    for mv in line:
        if mv not in b.legal_moves:
            return None
        b.push(mv)
    return line if b.is_checkmate() else None


def strat(engine, board, n, depth):
    """Arbre de mat forcé en au plus n (texte Lean), ou None."""
    if n == 0:
        return None
    m, pv = mate_score(engine, board, depth)
    if m is None or m <= 0 or m > n or not pv:
        return None
    best = pv[0]
    lm, _ = p2l.lean_move(board, best)
    board.push(best)
    try:
        if board.is_checkmate():
            return f'.node ({lm}) []'
        replies = sorted(board.legal_moves, key=lambda x: x.uci())
        if not replies:
            return None
        subs = []
        for r in replies:
            lr, _ = p2l.lean_move(board, r)
            board.push(r)
            try:
                s = strat(engine, board, n - 1, depth)
            finally:
                board.pop()
            if s is None:
                return None
            subs.append(f'({lr}, {s})')
        return f'.node ({lm}) [' + ', '.join(subs) + ']'
    finally:
        board.pop()


def generate(engine, count, maxn, seed, depth, chess960):
    """Positions tirées de parties aléatoires où Stockfish annonce un mat en 1..maxn."""
    random.seed(seed)
    found = {k: [] for k in range(1, maxn + 1)}
    for g in range(400):
        b = chess.Board.from_chess960_pos(random.randrange(960)) if chess960 else chess.Board()
        for ply in range(random.randint(10, 80)):
            ms = sorted(b.legal_moves, key=lambda x: x.uci())
            if not ms:
                break
            b.push(random.choice(ms))
        for ply in range(40):
            if b.is_game_over():
                break
            m, _ = mate_score(engine, b, depth)
            if m is not None and 0 < m <= maxn and len(found[m]) < count:
                found[m].append(b.fen())
                break
            b.push(sorted(b.legal_moves, key=lambda x: x.uci())[random.randrange(b.legal_moves.count())])
        if all(len(v) >= count for v in found.values()):
            break
    return [f for k in sorted(found) for f in found[k]]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fen', action='append', default=[])
    ap.add_argument('--generate', type=int, default=0, help='positions par longueur de mat')
    ap.add_argument('--forced', type=int, default=0, help='mat forcé en au plus N (niveau 2)')
    ap.add_argument('--lines', action='store_true', help='lignes de mat (niveau 1)')
    ap.add_argument('--chess960', action='store_true')
    ap.add_argument('--seed', type=int, default=20261205)
    ap.add_argument('--depth', type=int, default=14)
    ap.add_argument('--stockfish', default='stockfish')
    a = ap.parse_args()
    if a.chess960 and a.forced:
        raise SystemExit('--forced : orthodoxe seulement (ForcedMateIn est défini sur la relation orthodoxe).')
    with chess.engine.SimpleEngine.popen_uci(a.stockfish) as engine:
        engine.configure({'Threads': 1, 'Hash': 16})
        maxn = a.forced or 3
        fens = a.fen + (generate(engine, a.generate, maxn, a.seed, a.depth, a.chess960) if a.generate else [])
        out = ['import Chesslib.MechanicsQualified',
               '/-! Généré par `validation/games/stockfish_mates.py` '
               f'(Stockfish proposant, Lean vérifiant ; graine {a.seed}, profondeur {a.depth}). -/',
               'open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck FenCheck ForcedMate'
               + (' Chess960 Fen960Check' if a.chess960 else ''), '']
        skipped = []
        for k, fen in enumerate(fens):
            board = chess.Board(fen, chess960=a.chess960)
            side = '.white' if board.turn else '.black'
            if a.lines:
                line = mate_line(engine, board, a.depth)
                if line is None:
                    skipped.append(fen)
                else:
                    ll = p2l.lean_line(board, line)
                    fi, mate, poss, Rch, Ck, pos = (('fen960Input', 'fen960_mate', 'fen960_matePossible',
                                                    'Reachable960', 'Checkmate960', 'position960')
                                                   if a.chess960 else
                                                   ('fenInput', 'fen_mate', 'fen_matePossible',
                                                    'Reachable', 'Checkmate', ''))
                    wrap = (lambda x: f'({pos} {x})') if a.chess960 else (lambda x: f'{x}.state')
                    out += [f'/-- Ligne de mat proposée par Stockfish ({len(line)} demi-coups) : '
                            + ' '.join(m.uci() for m in line) + ' -/',
                            f'def line{k} : List Move := [' + ', '.join(ll) + ']',
                            f'theorem line{k}_mate : ∃ i j, {fi} "{fen}" = some i ∧ GameCheck.play i line{k} = some j ∧',
                            f'    {Rch} {wrap("i")} {wrap("j")} ∧ {Ck} {wrap("j")} :=',
                            f'  {mate} _ _ (by decide +kernel)',
                            f'theorem line{k}_possible : ∃ i, {fi} "{fen}" = some i ∧ ∃ c, '
                            + ('MatePossible960' if a.chess960 else 'Article5.MatePossible') + f' c {wrap("i")} :=',
                            f'  {poss} _ line{k} (by decide +kernel)',
                            f'#print axioms line{k}_mate', f'#print axioms line{k}_possible', '']
            if a.forced:
                s = strat(engine, board.copy(), a.forced, a.depth)
                if s is None:
                    skipped.append(fen)
                else:
                    out += [f'/-- Stratégie de mat forcé en au plus {a.forced} proposée par Stockfish. -/',
                            f'def strat{k} : Strat := {s}',
                            f'theorem forced{k} : ∃ i, fenInput "{fen}" = some i ∧ ForcedMateIn i.turn {a.forced} i.state :=',
                            f'  fen_forcedMate _ {a.forced} strat{k} (by decide +kernel)',
                            f'theorem forced{k}_side : (fenInput "{fen}").map (·.turn) = some {side} := by decide +kernel',
                            f'#print axioms forced{k}', '']
        if skipped:
            out.append('/-! Positions sans proposition exploitable de Stockfish (omises) :')
            out += [f'    {f}' for f in skipped]
            out.append('-/')
        print('\n'.join(out))


if __name__ == '__main__':
    sys.exit(main())
