#!/usr/bin/env python3
"""Test différentiel de l'analyseur FEN Chess960 (`Fen960Check.parseFEN960`).

Produit `validation/games/Fen960CheckTests.lean`. Pour chaque FEN (X-FEN et Shredder-FEN
de positions tirées de parties Chess960 aléatoires, graine 20261205), le noyau Lean vérifie
que `fen960View fen` (instantané, origines des deux couleurs, compteurs) est égal à
l'interprétation de python-chess : droits de roque = `castling_rights` de python-chess,
origines = colonnes du roi et des tours ayant un droit (valeurs par défaut sinon :
colonne du roi sur sa rangée initiale ou e, tours a et h). FEN invalides : `none`.

Usage : python3 -I -B validation/games/fen960_check.py > validation/games/Fen960CheckTests.lean
"""
import importlib.util, random, sys
from pathlib import Path
import chess

spec = importlib.util.spec_from_file_location('pgn2lean', Path(__file__).with_name('pgn2lean.py'))
p2l = importlib.util.module_from_spec(spec); spec.loader.exec_module(p2l)


def expected(fen):
    b = chess.Board(fen, chess960=True)
    f = fen.split(' ')
    rights, origins = {}, []
    for c in (chess.WHITE, chess.BLACK):
        rank = 0 if c else 7
        kings = [x for x in range(8) if b.piece_at(chess.square(x, rank)) == chess.Piece(chess.KING, c)]
        k = kings[0] if len(kings) == 1 else 4
        rook_files = [chess.square_file(s) for s in chess.SquareSet(b.castling_rights & chess.BB_RANKS[rank])]
        short = [x for x in rook_files if x > k]
        long_ = [x for x in rook_files if x < k]
        rights[(c, 'short')], rights[(c, 'long')] = bool(short), bool(long_)
        origins.append(f'({k}, {long_[0] if long_ else 0}, {short[0] if short else 7})')
    prev = None
    if f[3] != '-':
        file = 'abcdefgh'.index(f[3][0])
        prev = ((chess.WHITE, chess.square(file, 1), chess.square(file, 3)) if f[3][1] == '3'
                else (chess.BLACK, chess.square(file, 6), chess.square(file, 4)))
    return (f'some ((({p2l.snap_text(b, rights, prev)}) : Snap), [{", ".join(origins)}], '
            f'{int(f[4])}, {int(f[5])})')


def fens():
    out = []
    random.seed(20261205)
    for g in range(10):
        b = chess.Board.from_chess960_pos(random.randrange(960))
        out += [b.fen(), b.fen(shredder=True)]
        for ply in range(random.randint(20, 120)):
            ms = sorted(b.legal_moves, key=lambda m: m.uci())
            if not ms:
                break
            cs = [m for m in ms if b.is_castling(m)]
            b.push(random.choice(cs) if cs and random.random() < 0.5 else random.choice(ms))
            if ply % 7 == 3:
                out.append(b.fen())
            if ply % 11 == 5:
                out.append(b.fen(shredder=True))
    seen, res = set(), []
    for x in out:
        if x not in seen:
            seen.add(x); res.append(x)
    return res


INVALID = [
    'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w HHhf - 0 1',   # droit répété
    'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w Ghf - 0 1',    # colonne du roi
    'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w Ehf - 0 1',    # pas de tour en e1
    'bbqnnrk1/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KQkq - 0 1',   # k sans tour côté roi
    'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KX - 0 1',     # symbole inconnu
    'bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KQkq - 0 0',   # numéro de coup 0
]


def main():
    fs = fens()
    out = ['import Chesslib.MechanicsQualified',
           '/-! Généré par `validation/games/fen960_check.py` (graine 20261205) : test différentiel de',
           f'    `parseFEN960` contre python-chess {chess.__version__} ({len(fs)} FEN valides, X-FEN et',
           f'    Shredder-FEN ; {len(INVALID)} FEN invalides). Vérifié par le noyau Lean. -/',
           'open Chesslib GameSegments Fen960Check', '']
    for x in fs:
        out += [f'example : fen960View "{x}" =', f'    {expected(x)} := by decide +kernel']
    out.append('')
    for x in INVALID:
        out.append(f'example : fen960View "{x}" = none := by decide +kernel')
    print('\n'.join(out))


if __name__ == '__main__':
    sys.exit(main())
