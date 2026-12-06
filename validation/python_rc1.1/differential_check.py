#!/usr/bin/env python3
"""Compare la sortie de validation/DifferentialChessOracle.lean (lue sur stdin)
aux coups légaux de python-chess 1.11.2 (notation UCI, roques e1g1/e1c1/e8g8/e8c8).
Code de sortie 0 si tous les ensembles sont identiques."""
import sys, chess
assert chess.__version__ == '1.11.2'
lines = sys.stdin.read().splitlines(); fen = None; n = bad = 0
for l in lines:
    if l.startswith('FEN '): fen = l[4:]
    elif l.startswith('LEAN '):
        got = set(l.split('moves=', 1)[1].split())
        exp = {m.uci() for m in chess.Board(fen).legal_moves}
        n += 1; ok = got == exp; bad += not ok
        print(f"{'IDENTIQUE' if ok else 'DIVERGENT'} perft1={len(exp)} {fen}" + ('' if ok else f" manquants={sorted(exp-got)} en_trop={sorted(got-exp)}"))
print(f"DIFFERENTIAL positions={n} divergences={bad}")
sys.exit(1 if bad or n == 0 else 0)
