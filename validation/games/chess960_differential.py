#!/usr/bin/env python3
"""Test différentiel Chess960 : coups légaux de Chesslib (`TransitionProofs.legalMoves`,
variante 960, prouvée équivalente à `LegalMove960` par `enumerate_960`) contre
python-chess (chess960=True), à chaque position de parties aléatoires.

Parties : graine 20261205 ; rangée de départ tirée parmi les 960 ; le roque est joué
dès qu'il est légal (pour éprouver les cas de transit), sinon coup au hasard.
Les roques sont comparés sous les noms O-O / O-O-O.

Usage (racine du projet) :
  lake env python3 -I -B validation/games/chess960_differential.py --lean "$(lean --print-prefix)/bin/lean"
Code de sortie 0 si et seulement si aucune divergence.
"""
import argparse, importlib.util, random, subprocess, sys, tempfile
from pathlib import Path
import chess

spec = importlib.util.spec_from_file_location('pgn2lean', Path(__file__).with_name('pgn2lean.py'))
p2l = importlib.util.module_from_spec(spec); spec.loader.exec_module(p2l)


def code_of(board):
    """Code `[l, k, r, fou, fou, dame, cavalier, cavalier]` de la rangée blanche."""
    files = {t: [] for t in (chess.ROOK, chess.KING, chess.BISHOP, chess.QUEEN, chess.KNIGHT)}
    for f in range(8):
        p = board.piece_at(chess.square(f, 0))
        files[p.piece_type].append(f)
    (l, r), (k,), bs, (q,), ns = files[chess.ROOK], files[chess.KING], files[chess.BISHOP], files[chess.QUEEN], files[chess.KNIGHT]
    return [l, k, r, bs[0], bs[1], q, ns[0], ns[1]]


def name(board, m):
    if board.is_castling(m):
        return 'O-O' if board.is_kingside_castling(m) else 'O-O-O'
    return m.uci()


def games(n, plies):
    random.seed(20261205)
    out = []
    for g in range(n):
        idx = random.randrange(960)
        b = chess.Board.from_chess960_pos(idx)
        start = b.copy()
        ms = []
        for _ in range(plies):
            legal = sorted(b.legal_moves, key=lambda m: m.uci())
            if not legal:
                break
            castles = [m for m in legal if b.is_castling(m)]
            m = random.choice(castles) if castles and random.random() < 0.7 else random.choice(legal)
            ms.append(m); b.push(m)
        out.append((idx, start, ms))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--lean', required=True)
    ap.add_argument('--games', type=int, default=60)
    ap.add_argument('--plies', type=int, default=80)
    a = ap.parse_args()
    gs = games(a.games, a.plies)
    lines = ['import Chesslib.MechanicsQualified',
             'open Chesslib Article3 OracleMoves TransitionProofs GameCheck Game960Check',
             'def line (i : Input) (k : Nat) : String := s!"{k} " ++ " ".intercalate ((legalMoves i).map moveName)',
             'def go : Input → Nat → List Move → List String',
             '  | i, k, [] => [line i k]',
             '  | i, k, m :: rest => match step i m with',
             '    | some j => line i k :: go j (k + 1) rest',
             '    | none => [line i k, s!"{k} ILLEGAL {moveName m}"]',
             'def report (code : List (Fin 8)) (ms : List Move) : List String := go (start960 code) 0 ms']
    expected = []
    for g, (idx, start, ms) in enumerate(gs):
        code = code_of(start)
        lm = p2l.lean_line(start, ms)
        lines.append(f'#eval IO.println ("G{g}\\n" ++ "\\n".intercalate (report {code} [{", ".join(lm)}]))')
        b = start.copy(); exp = [f'G{g}']
        for k in range(len(ms) + 1):
            exp.append((k, sorted(name(b, m) for m in b.legal_moves)))
            if k < len(ms):
                b.push(ms[k])
        expected.append(exp)
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / 'Diff960.lean'; f.write_text('\n'.join(lines) + '\n')
        r = subprocess.run([a.lean, str(f)], capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout[-2000:], r.stderr[-2000:]); return 1
    got, cur = {}, None
    for ln in r.stdout.splitlines():
        if ln.startswith('G'):
            cur = int(ln[1:]); got[cur] = {}
        elif ln.strip():
            k, *rest = ln.split(' ')
            got[cur][int(k)] = [x for x in rest if x]  # position sans coup légal : ligne vide
    positions = diverg = castles = 0
    for g, exp in enumerate(expected):
        for k, moves in exp[1:]:
            positions += 1
            castles += sum(1 for m in moves if m.startswith('O-O'))
            mine = sorted(got.get(g, {}).get(k, ['<absent>']))
            if 'ILLEGAL' in mine or mine != moves:
                diverg += 1
                if diverg <= 10:
                    print(f'DIVERGENCE partie {g} (rangée {gs[g][0]}) position {k} : '
                          f'Lean-python={sorted(set(mine) - set(moves))} python-Lean={sorted(set(moves) - set(mine))}')
    print(f'CHESS960_DIFFERENTIAL games={len(gs)} positions={positions} castling_moves_offered={castles} divergences={diverg}')
    return 0 if diverg == 0 else 1


if __name__ == '__main__':
    sys.exit(main())
