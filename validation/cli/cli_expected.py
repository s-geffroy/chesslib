"""Fixed expected outputs of the `chesslib` executable (control 26, `lean` group).

Standard library only. Each case runs the executable and compares its exit code and its
whole stdout with the expected text. The expected texts were produced by `chesslib`
itself on 2026-12-10, then checked: the key facts (legal move sets, checkmate, stalemate,
counters, FEN) agree with python-chess 1.11.2 (`cli_differential.py`) and were reviewed
by hand. This control detects regressions; it is not an independent oracle.

Usage (from the project root, after `lake build chesslib`):

    python3 -I -B validation/cli/cli_expected.py [--exe PATH]
"""
import argparse
import subprocess
import sys

S = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
G960 = ['h2h4', 'a8b6', 'd2d4', 'b6a8', 'e1c3', 'f8g6', 'e2e3', 'O-O', 'h1h3', 'c7c6', 'b2b3', 'f7f5', 'a2a4', 'h7h6', 'd1f3', 'e7e5', 'a4a5', 'g6e7', 'g2g4', 'd7d6', 'e3e4', 'e8g6', 'c1d2', 'h6h5', 'f1e3', 'a7a6', 'O-O-O', 'a8b6', 'e4f5', 'f8e8', 'a5b6', 'e7d5', 'f3g2', 'd5f4', 'g4g5', 'f4h3', 'b3b4', 'e8e7', 'd1g1', 'g8h8', 'g2h3', 'e7c7', 'b6c7', 'c8f5', 'c7b8q', 'f5f6', 'g5f6', 'g6h7', 'f6g7', 'h8g8', 'h3e6']

CASES = [
    ('initial position: 20 legal moves',
     ['legal', 'S'],
     0, '["a2a4","a2a3","b2b4","b2b3","c2c4","c2c3","d2d4","d2d3","e2e4","e2e3","f2f4","f2f3","g2g4","g2g3","h2h4","h2h3","b1a3","b1c3","g1f3","g1h3"]'),
    ("fool's mate",
     ['play', 'S', 'f2f3', 'e7e5', 'g2g4', 'd8h4'],
     0, '{"check":true,"checkmate":true,"deadInsufficientMaterial":false,"fen":"rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3","fullmoveNumber":3,"halfmoveClock":1,"legalMoves":[],"stalemate":false,"turn":"white","variant":"standard"}'),
    ('stalemate',
     ['status', '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'],
     0, '{"check":false,"checkmate":false,"deadInsufficientMaterial":false,"fen":"7k/5Q2/6K1/8/8/8/8/8 b - - 0 1","fullmoveNumber":1,"halfmoveClock":0,"legalMoves":[],"stalemate":true,"turn":"black","variant":"standard"}'),
    ('en passant e5xf6',
     ['play', 'rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR b KQkq - 0 2', 'f7f5', 'e5f6'],
     0, '{"check":false,"checkmate":false,"deadInsufficientMaterial":false,"fen":"rnbqkbnr/ppp1p1pp/5P2/3p4/8/8/PPPP1PPP/RNBQKBNR b KQkq - 0 3","fullmoveNumber":3,"halfmoveClock":0,"legalMoves":["b8d7","b8a6","b8c6","c8d7","c8e6","c8f5","c8g4","c8h3","d8d7","d8d6","e8d7","e8f7","g8f6","g8h6","a7a6","a7a5","b7b6","b7b5","c7c6","c7c5","e7e6","e7f6","e7e5","g7f6","g7g6","g7g5","h7h6","h7h5","d5d4"],"stalemate":false,"turn":"black","variant":"standard"}'),
    ('promotion c7xb8=Q',
     ['play', 'S', 'e2e4', 'd7d5', 'e4d5', 'g8f6', 'd5d6', 'e7e6', 'd6c7', 'f8e7', 'c7b8q'],
     0, '{"check":false,"checkmate":false,"deadInsufficientMaterial":false,"fen":"rQbqk2r/pp2bppp/4pn2/8/8/8/PPPP1PPP/RNBQKBNR b KQkq - 0 5","fullmoveNumber":5,"halfmoveClock":0,"legalMoves":["a8b8","c8d7","d8c7","d8d7","d8b6","d8d6","d8a5","d8d5","d8d4","d8d3","d8d2","e8f8","e8d7","h8f8","h8g8","a7a6","a7a5","b7b6","b7b5","e7f8","e7d6","e7c5","e7b4","e7a3","g7g6","g7g5","h7h6","h7h5","e6e5","f6g8","f6d7","f6d5","f6h5","f6e4","f6g4","O-O"],"stalemate":false,"turn":"black","variant":"standard"}'),
    ('insufficient material K+B v K',
     ['status', '8/8/8/4k3/8/8/2B5/4K3 b - - 0 1'],
     0, '{"check":false,"checkmate":false,"deadInsufficientMaterial":true,"fen":"8/8/8/4k3/8/8/2B5/4K3 b - - 0 1","fullmoveNumber":1,"halfmoveClock":0,"legalMoves":["e5d6","e5e6","e5f6","e5d5","e5d4","e5f4"],"stalemate":false,"turn":"black","variant":"standard"}'),
    ('Chess960 initial position: 19 legal moves',
     ['legal', '--960', 'nrqbbnkr/pppppppp/8/8/8/8/PPPPPPPP/NRQBBNKR w KQkq - 0 1'],
     0, '["a2a4","a2a3","b2b4","b2b3","c2c4","c2c3","d2d4","d2d3","e2e4","e2e3","f2f4","f2f3","g2g4","g2g3","h2h4","h2h3","a1b3","f1e3","f1g3"]'),
    ('Chess960: castling on both sides, then mate (validation/games/chess960/castle_mate.pgn)',
     ['play', '--960', 'nrqbbnkr/pppppppp/8/8/8/8/PPPPPPPP/NRQBBNKR w KQkq - 0 1', 'G960'],
     0, '{"check":true,"checkmate":true,"deadInsufficientMaterial":false,"fen":null,"fullmoveNumber":26,"halfmoveClock":2,"legalMoves":[],"stalemate":false,"turn":"black","variant":"chess960"}'),
    ('illegal move',
     ['play', 'S', 'e2e5'],
     1, '{"error":"illegal move: e2e5"}'),
    ('no kings',
     ['status', '8/8/8/8/8/8/8/8 w - - 0 1'],
     1, '{"error":"illegal position: each side needs exactly one king, and the side not to move must not be in check"}'),
    ('side not to move in check',
     ['status', '4k3/8/8/8/8/8/8/4K2r b - - 0 1'],
     1, '{"error":"illegal position: each side needs exactly one king, and the side not to move must not be in check"}'),
    ('invalid FEN',
     ['status', 'garbage'],
     1, '{"error":"invalid FEN"}'),
    ('usage',
     ['foo'],
     2, ''),
]


def expand(args):
    out = []
    for x in args:
        if x == "S":
            out.append(S)
        elif x == "G960":
            out += G960
        else:
            out.append(x)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--exe", default=".lake/build/bin/chesslib")
    a = ap.parse_args()
    bad = 0
    for label, args, rc, stdout in CASES:
        r = subprocess.run([a.exe, *expand(args)], capture_output=True, text=True, check=False)
        ok = r.returncode == rc and r.stdout.strip() == stdout
        print(("OK   " if ok else "FAIL ") + label)
        if not ok:
            bad += 1
            print(f"  expected rc={rc} {stdout}")
            print(f"  got      rc={r.returncode} {r.stdout.strip()}")
    print(f"cases={len(CASES)} failures={bad}")
    if bad == 0:
        print("CLI_EXPECTED_OK")
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
