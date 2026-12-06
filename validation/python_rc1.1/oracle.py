#!/usr/bin/env python3
"""Oracle externe 1.11.2 : contrôles par pièce et ensemble des rangées Chess960.
Le code python-chess n'est pas embarqué. PYTHONPATH doit le rendre accessible.
"""
import argparse, json, os, random, re, subprocess
from pathlib import Path
import chess
assert chess.__version__ == '1.11.2'
HERE = Path(__file__).resolve().parent
p=argparse.ArgumentParser(); p.add_argument('--lean', required=True); p.add_argument('--out', type=Path, default=HERE); args=p.parse_args(); args.out.mkdir(parents=True, exist_ok=True)
rng=random.Random(20261128)
boards=[]
for index in [None, 0, 17, 518, 959]:
    b=chess.Board() if index is None else chess.Board.from_chess960_pos(index)
    for ply in range(25):
        if ply in [0, 4, 8, 12, 16, 20, 24]: boards.append((f'{index}-{ply}', b.copy()))
        moves=sorted(b.legal_moves,key=lambda m:m.uci())
        if not moves: break
        b.push(rng.choice(moves))
for name,fen in [('pinned','k3r3/8/8/8/8/8/4R3/4K3 w - - 0 1'),('ep','k7/8/8/3pP3/8/8/8/4K3 w - d6 0 1'),('ep-pinned','k3r3/8/8/3pP3/8/8/8/4K3 w - d6 0 1'),('mate','k7/1Q6/2K5/8/8/8/8/8 b - - 0 1'),('pat','k7/2Q5/2K5/8/8/8/8/8 b - - 0 1'),('castle','1k6/8/8/8/8/8/8/R3K2R w KQ - 0 1'),('promotion','r6k/1P6/8/8/8/8/8/7K w - - 0 1')]: boards.append((name,chess.Board(fen)))
assert all(b.is_valid() for _,b in boards)
def sq(s): return f'({7-chess.square_rank(s)},{chess.square_file(s)})'
def piece(p): return '⟨.'+('white' if p.color else 'black')+', .'+chess.piece_name(p.piece_type)+'⟩'
source=['import Chesslib.Validation.OraclePrelude','open Chesslib Chesslib.Article3 Chesslib.Oracle','set_option maxRecDepth 10000','set_option maxHeartbeats 0']
corpus=[]
for i,(name,b) in enumerate(boards):
    ps=', '.join(f'({sq(s)}, {piece(p)})' for s,p in sorted(b.piece_map().items()))
    masks=[int(b.attacks(s)) for s in chess.SQUARES]
    source.append(f'def board{i} : Material := ofPieces [{ps}]')
    # Compare masks at every source square, including empty ones.
    source.append(f'def expected{i} : List Nat := {masks}')
    source.append(f'#eval IO.println ("CASE {i} " ++ toString ((List.finRange 8).reverse.flatMap (fun r => (List.finRange 8).map (fun c => mask (controlTargets board{i} (r,c)))) == expected{i}))')
    corpus.append({'id':i,'name':name,'fen':b.fen(en_passant='fen'),'chess960':b.chess960,'attack_masks_a1_to_h8':masks})
expected=[''.join(chess.Board.from_chess960_pos(i).piece_at(s).symbol().lower() for s in chess.SquareSet(chess.BB_RANK_1)) for i in range(960)]
assert len(set(expected))==960
source.append('#eval IO.println ("RANKS " ++ String.intercalate "," ranks)')
f=args.out/'OracleGenerated.lean';f.write_text('\n'.join(source)+'\n')
(args.out/'oracle_corpus.json').write_text(json.dumps({'version':chess.__version__,'seed':20261128,'positions':corpus,'ranks':expected},indent=2)+'\n')
run=subprocess.run([args.lean,str(f)],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
(args.out/'oracle_lean_raw.txt').write_text(run.stdout)
if run.returncode: raise SystemExit(run.stdout)
results=re.findall(r'^CASE (\d+) (true|false)$',run.stdout,re.M)
rankline=re.search(r'^RANKS (.*)$',run.stdout,re.M)
assert len(results)==len(boards), run.stdout
assert rankline,run.stdout
ranks=rankline.group(1).split(","); mismatch=[i for i,s in results if s!='true']
report={'positions':len(boards),'source_masks_compared':64*len(boards),'source_target_pairs':4096*len(boards),'mismatching_positions':mismatch,'rank_count':len(ranks),'rank_unique':len(set(ranks)),'rank_sets_equal':set(ranks)==set(expected),'lean_exit':run.returncode}
(args.out/'oracle_results.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
assert not mismatch and report['rank_sets_equal'] and report['rank_unique']==960
