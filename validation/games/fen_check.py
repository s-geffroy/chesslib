#!/usr/bin/env python3
"""Test différentiel de l'analyseur FEN Lean (`Chesslib.Validation.FenCheck.parseFEN`).

Produit `validation/games/FenCheckTests.lean` (sortie standard). Pour chaque FEN, le
noyau Lean vérifie :
  1. `parseFEN fen` = l'instantané calculé ici depuis l'interprétation de python-chess
     (disposition, trait) et les champs bruts (roques, prise en passant, compteurs) ;
  2. l'aller-retour `toFEN (parseFEN fen) = fen` ;
et, pour des FEN invalides, `parseFEN fen = none`.
FEN : positions tirées de parties aléatoires déterministes (graine 20261205), avec le
champ de prise en passant écrit tantôt seulement s'il est légal (python-chess par
défaut), tantôt après tout double pas ; plus des positions de référence.

Usage : python3 -I -B validation/games/fen_check.py > validation/games/FenCheckTests.lean
"""
import importlib.util, random, sys
from pathlib import Path
import chess

spec = importlib.util.spec_from_file_location('pgn2lean', Path(__file__).with_name('pgn2lean.py'))
p2l = importlib.util.module_from_spec(spec); spec.loader.exec_module(p2l)


def expected(fen):
    board = chess.Board(fen)
    f = fen.split(' ')
    rights = {(chess.WHITE, 'short'): 'K' in f[2], (chess.WHITE, 'long'): 'Q' in f[2],
              (chess.BLACK, 'short'): 'k' in f[2], (chess.BLACK, 'long'): 'q' in f[2]}
    prev = None
    if f[3] != '-':
        file = 'abcdefgh'.index(f[3][0])
        if f[3][1] == '3':
            prev = (chess.WHITE, chess.square(file, 1), chess.square(file, 3))
        else:
            prev = (chess.BLACK, chess.square(file, 6), chess.square(file, 4))
    return f'some ((({p2l.snap_text(board, rights, prev)}) : Snap), {int(f[4])}, {int(f[5])})'


def fens():
    out = ['rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
           'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1',
           'rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3',
           'rnbqkbnr/pppp1ppp/8/8/3pP3/8/PPP2PPP/RNBQKBNR b KQkq e3 0 3',
           '8/8/8/8/8/8/8/K6k b - - 99 150',
           '4k3/1P6/8/8/8/8/6p1/4K3 w - - 0 60',
           'r3k3/8/8/8/8/8/8/4K2R b Kq - 7 40']
    random.seed(20261205)
    for g in range(12):
        b = chess.Board()
        for ply in range(random.randint(20, 160)):
            ms = sorted(b.legal_moves, key=lambda m: m.uci())
            if not ms:
                break
            b.push(random.choice(ms))
            if ply % 9 == 4:
                out.append(b.fen())
            if ply % 13 == 6:
                out.append(b.fen(en_passant='fen'))
    seen, res = set(), []
    for x in out:
        if x not in seen:
            seen.add(x); res.append(x)
    return res


INVALID = [
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP w KQkq - 0 1',            # 7 rangées
    'rnbqkbnr/pppppppp/9/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',   # 9 cases
    'rnbqkbnr/ppppxppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',   # pièce inconnue
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR x KQkq - 0 1',   # trait
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KKq - 0 1',    # droit répété
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkX - 0 1',   # droit inconnu
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e4 0 1',  # rangée e.p.
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e3 0 1',  # e.p. / trait
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - a 1',   # compteur
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 0',   # numéro de coup 0
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0',     # 5 champs
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -  0 1',  # double espace
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1 ',  # espace final
    'rnbqkbnr/pppppppp/71/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',  # 8 + 1 cases
    'rnbqkbnr/pppppppp/08/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',  # chiffre 0
]


def main():
    fs = fens()
    out = ['import Chesslib.MechanicsQualified',
           '/-! Généré par `validation/games/fen_check.py` (graine 20261205) : test différentiel de',
           f'    `parseFEN` contre python-chess {chess.__version__} ({len(fs)} FEN valides, aller-retour',
           f'    `toFEN`, {len(INVALID)} FEN invalides). Tout est vérifié par le noyau Lean. -/',
           'open Chesslib FenCheck GameSegments', '']
    for x in fs:
        out += [f'example : parseFEN "{x}" =', f'    {expected(x)} := by decide +kernel',
                f'example : (parseFEN "{x}").map (fun (s, h, f) => toFEN s h f) = some "{x}" := by',
                '  decide +kernel']
    out.append('')
    for x in INVALID:
        out.append(f'example : parseFEN "{x}" = none := by decide +kernel')
    print('\n'.join(out))


if __name__ == '__main__':
    sys.exit(main())
