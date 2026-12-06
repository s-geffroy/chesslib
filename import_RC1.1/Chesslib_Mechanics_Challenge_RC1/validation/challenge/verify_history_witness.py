"""Vérification indépendante du témoin figé, sans reconstruire la recherche aléatoire."""
import chess, chess.pgn, json
from pathlib import Path
ROOT = Path(__file__).resolve().parent
assert chess.__version__ == '1.11.2'
reference = json.loads((ROOT/'history_witness_results.json').read_text())
with (ROOT/'history_witness.pgn').open() as f:
    game = chess.pgn.read_game(f)
assert game is not None and not game.errors
board = game.board()
assert board.fen() == chess.Board().fen()
uci=[]
for m in game.mainline_moves():
    assert not board.is_game_over(), board.fen()
    assert m in board.legal_moves
    uci.append(m.uci())
    board.push(m)
assert uci == reference['history_uci'] and len(uci)==423
assert board.fen()==reference['fen'] and board.halfmove_clock==149 and not board.is_game_over()
first=[]
for m in list(board.legal_moves):
    assert not board.is_zeroing(m)
    board.push(m)
    o=board.outcome()
    assert o is not None and o.termination == chess.Termination.SEVENTYFIVE_MOVES
    first.append([m.uci(),o.termination.name]);board.pop()
assert sorted(first)==sorted(reference['first_moves']) and len(first)==7
line=[]
for u in reference['abstract_mate_uci']:
    m=chess.Move.from_uci(u)
    assert m in board.legal_moves
    line.append(board.san(m));board.push(m)
assert board.is_checkmate()
print(json.dumps({'history_plies':len(uci),'all_first_moves_stop':len(first),'abstract_mate_SAN':line,'result':'PASS'},indent=2))
