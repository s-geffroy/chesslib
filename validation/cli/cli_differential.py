"""Differential test of the `chesslib` executable against python-chess 1.11.2.

Plays seeded random games (standard and Chess960). After each half-move it runs
`chesslib play [--960] START MOVES...` and compares the reported position with
python-chess: set of legal moves, check, checkmate, stalemate, half-move clock,
full-move number and, in standard chess, the FEN (python-chess `en_passant="fen"`,
which follows the FEN standard like `FenCheck.toFEN`). `deadInsufficientMaterial`
is a sufficient condition: it must imply python-chess `is_insufficient_material()`.

python-chess is an external oracle, outside the trusted base: a disagreement points to
a bug on either side. Usage (from the project root, after `lake build chesslib`):

    python3 -I -B validation/cli/cli_differential.py [--exe PATH] [--games N] [--plies N]

Exit code 0 and `CLI_DIFFERENTIAL_OK` if there is no disagreement, 1 otherwise.
"""
import argparse
import json
import random
import subprocess
import sys

import chess

START = chess.STARTING_FEN

# Standard games also start from these endgames, so that insufficient material (and the
# `deadInsufficientMaterial` implication) is exercised: K+B v K, K+N v K, K+R v K,
# bishops on squares of one colour, K+N v K+N.
ENDGAMES = [
    "8/8/8/4k3/8/8/2B5/4K3 w - - 0 1",
    "8/8/3k4/8/8/2N5/8/4K3 w - - 0 1",
    "8/8/3k4/8/8/2R5/8/4K3 w - - 0 1",
    "4k3/8/8/8/8/8/1b6/2B1K3 w - - 0 1",
    "4k3/2n5/8/8/8/8/5N2/4K3 w - - 0 1",
]


def name(board, move):
    """Chesslib move name (`OracleMoves.moveName`) of a python-chess move."""
    if board.is_castling(move):
        return "O-O" if board.is_kingside_castling(move) else "O-O-O"
    return move.uci()


def expected(board, chess960):
    return {
        "legal": sorted(name(board, m) for m in board.legal_moves),
        "check": board.is_check(),
        "checkmate": board.is_checkmate(),
        "stalemate": board.is_stalemate(),
        "halfmoveClock": board.halfmove_clock,
        "fullmoveNumber": board.fullmove_number,
        "fen": None if chess960 else board.fen(en_passant="fen"),
    }


def observed(exe, chess960, start, moves):
    args = [exe, "play"] + (["--960"] if chess960 else []) + [start] + moves
    out = subprocess.run(args, capture_output=True, text=True, check=False)
    if out.returncode != 0:
        return None, out.stdout + out.stderr
    d = json.loads(out.stdout)
    got = {k: d[k] for k in ["check", "checkmate", "stalemate", "halfmoveClock", "fullmoveNumber", "fen"]}
    got["legal"] = sorted(d["legalMoves"])
    return got, d["deadInsufficientMaterial"]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--exe", default=".lake/build/bin/chesslib")
    ap.add_argument("--games", type=int, default=20, help="games per variant")
    ap.add_argument("--plies", type=int, default=80)
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    rng = random.Random(a.seed)
    positions = bad = dead = missed = 0
    games = ([(False, START)] * a.games + [(False, fen) for fen in ENDGAMES] +
             [(True, None)] * a.games)
    for g, (chess960, fen) in enumerate(games):
        if chess960:
            board = chess.Board.from_chess960_pos(rng.randrange(960))
            start = board.fen(shredder=True)
        else:
            board = chess.Board(fen)
            start = fen
        moves = []
        for _ in range(a.plies + 1):
            want = expected(board, chess960)
            got, extra = observed(a.exe, chess960, start, moves)
            positions += 1
            if got is None:
                bad += 1
                print(f"ERROR 960={chess960} game={g} moves={' '.join(moves)}: {extra.strip()}")
            elif got != want:
                bad += 1
                diff = {k: (got[k], want[k]) for k in want if got[k] != want[k]}
                print(f"DIFF 960={chess960} game={g} start={start} moves={' '.join(moves)}: {diff}")
            elif extra:
                dead += 1
                if not board.is_insufficient_material():
                    bad += 1
                    print(f"DEAD-UNSOUND 960={chess960} game={g} fen={board.fen()}")
            legal = list(board.legal_moves)
            if not legal:
                break
            m = rng.choice(legal)
            moves.append(name(board, m))
            board.push(m)
    print(f"positions={positions} disagreements={bad} dead_reported={dead} "
          f"insufficient_not_reported={missed}")
    if bad == 0:
        print("CLI_DIFFERENTIAL_OK")
        return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
