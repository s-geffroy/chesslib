#!/usr/bin/env python3
"""Comparaison différentielle de coups et de leurs effets, oracle python-chess 1.11.2.
Les origines historiques Chess960 sont conservées depuis l'état initial, non inférées
à partir des pièces restantes. Les positions synthétiques sont localement valides,
mais leur accessibilité n'est pas revendiquée.
"""
import argparse, concurrent.futures, json, random, re, subprocess
from pathlib import Path
import chess
assert chess.__version__ == '1.11.2'
p=argparse.ArgumentParser();p.add_argument('--lean',required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--batch-size',type=int,default=8);p.add_argument('--workers',type=int,default=4);a=p.parse_args();assert a.batch_size>0 and a.workers>0;a.out.mkdir(parents=True,exist_ok=True)
rng=random.Random(20261128)
boards=[]
def origins(b):
    out={}
    for c in [chess.WHITE,chess.BLACK]:
        k=chess.square_file(b.king(c)); rr=sorted(chess.square_file(s) for s in b.pieces(chess.ROOK,c) if chess.square_rank(s)==(0 if c else 7))
        out[c]=(k,rr[0],rr[-1])
    return out
orth={True:(4,0,7),False:(4,0,7)}
for index in [None,0,17,518,959]:
    b=chess.Board() if index is None else chess.Board.from_chess960_pos(index)
    o=origins(b)
    for ply in range(25):
        if ply in [0,4,8,12,16,20,24]:boards.append((f'{index}-{ply}',b.copy(),o))
        moves=sorted(b.legal_moves,key=lambda m:m.uci())
        if not moves:break
        b.push(rng.choice(moves))
for name,fen in [('pinned','k3r3/8/8/8/8/8/4R3/4K3 w - - 0 1'),('ep','k7/8/8/3pP3/8/8/8/4K3 w - d6 0 1'),('ep-pinned','k3r3/8/8/3pP3/8/8/8/4K3 w - d6 0 1'),('mate','k7/1Q6/2K5/8/8/8/8/8 b - - 0 1'),('pat','k7/2Q5/2K5/8/8/8/8/8 b - - 0 1'),('castle','1k6/8/8/8/8/8/8/R3K2R w KQ - 0 1'),('promotion','r6k/1P6/8/8/8/8/8/7K w - - 0 1'),('castle-attacked','1k3r2/8/8/8/8/8/8/R3K2R w KQ - 0 1'),('black-promotion','7k/8/8/8/8/8/1p6/R6K b - - 0 1'),('black-ep','4k3/8/8/8/3Pp3/8/8/7K b - d3 0 1'),('rook-captured','r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1')]:boards.append((name,chess.Board(fen),orth))
# Tous les couples d'origines valides (tour gauche < roi < tour droite), deux couleurs.
# Cas de roque dégagés et quelques attaques des cases de transit ou d'arrivée.
for c in [True,False]:
    for k,l,r in [(k,l,r) for k in range(1,7) for l in range(k) for r in range(k+1,8)]:
        b=chess.Board(None,chess960=True);b.turn=c;row=0 if c else 7;other=7-row
        for f,piece in [(l,chess.ROOK),(k,chess.KING),(r,chess.ROOK)]: b.set_piece_at(chess.square(f,row),chess.Piece(piece,c))
        # Roi adverse hors des colonnes des tours.
        f=next(f for f in range(8) if f not in [l,r]);b.set_piece_at(chess.square(f,other),chess.Piece(chess.KING,not c))
        b.castling_rights=chess.BB_SQUARES[chess.square(l,row)]|chess.BB_SQUARES[chess.square(r,row)]
        o=orth.copy();o[c]=(k,l,r)
        boards.append((f'960-{int(c)}-{l}{k}{r}',b,o))
        # Ajout d'une tour adverse à distance, si la position reste localement valide.
        if (k+l+r)%3==0:
            t=b.copy();t.set_piece_at(chess.square(5,3),chess.Piece(chess.ROOK,not c))
            if t.is_valid():boards.append((f'960-att-{int(c)}-{l}{k}{r}',t,o))
assert all(b.is_valid() for _,b,_ in boards),[(n,b.status()) for n,b,_ in boards if not b.is_valid()]
def sq(s):return f'({7-chess.square_rank(s)},{chess.square_file(s)})'
def piece(p):return '⟨.'+('white' if p.color else 'black')+', .'+chess.piece_name(p.piece_type)+'⟩'
def rightbits(b):return ''.join('1' if f(c) else '0' for c in [True,False] for f in [b.has_kingside_castling_rights,b.has_queenside_castling_rights])
def double(b):
    if b.ep_square is None:return '-'
    direction=8 if not b.turn else -8
    return chess.square_name(b.ep_square-direction)+chess.square_name(b.ep_square+direction)
def boardname(b):return ''.join(b.piece_at(s).symbol() if b.piece_at(s) else '.' for r in range(7,-1,-1) for s in [chess.square(c,r) for c in range(8)])
def record(b,m):
    name='O-O' if b.is_kingside_castling(m) else 'O-O-O' if b.is_queenside_castling(m) else m.uci()
    t=b.copy();t.push(m)
    return ':'.join([name,boardname(t),rightbits(t),double(t),'w' if t.turn else 'b'])
source=['import Chesslib.Validation.OracleMoves','open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960','set_option maxRecDepth 10000','set_option maxHeartbeats 0']
corpus=[]
for i,(name,b,o) in enumerate(boards):
    ps=', '.join(f'({sq(s)}, {piece(p)})' for s,p in sorted(b.piece_map().items())); bits=rightbits(b)
    rights='fun c w => match c, w with | .white, .short => '+str(bits[0]=='1').lower()+' | .white, .long => '+str(bits[1]=='1').lower()+' | .black, .short => '+str(bits[2]=='1').lower()+' | .black, .long => '+str(bits[3]=='1').lower()
    prev='none'
    if b.ep_square is not None:
        d=8 if not b.turn else -8
        prev=f'some ⟨.{"black" if b.turn else "white"},{sq(b.ep_square-d)},{sq(b.ep_square+d)}⟩'
    ow,ob=o[True],o[False]; origin=f'fun c => match c with | .white => ⟨{ow[0]},{ow[1]},{ow[2]}⟩ | .black => ⟨{ob[0]},{ob[1]},{ob[2]}⟩'
    source.append(f'def input{i} : Input := ⟨ofPieces [{ps}], .{"white" if b.turn else "black"}, ({rights}), {prev}, ({origin}), {str(b.chess960).lower()}⟩')
    source.append(f'#eval IO.println ("CASE {i} " ++ toString (inCheck input{i}) ++ " " ++ String.intercalate "," (records input{i}))')
    corpus.append(dict(id=i,name=name,fen=b.fen(en_passant='fen',shredder=b.chess960),chess960=b.chess960,origins={str(k):v for k,v in o.items()},check=b.is_check(),mate=b.is_checkmate(),pat=b.is_stalemate(),records=sorted(record(b,m) for m in b.legal_moves)))
(a.out/'MoveOracleGenerated.lean').write_text('\n'.join(source)+'\n');(a.out/'move_corpus.json').write_text(json.dumps(corpus,indent=2)+'\n')
# Découpage reproductible : chaque lot est un fichier Lean autonome.
# Un échec de compilation ou une sortie manquante interdit de conclure.
batches=a.out/'batches';batches.mkdir(exist_ok=True)
files=[]
for start in range(4,len(source),2*a.batch_size):
    f=batches/f'batch{(start-4)//(2*a.batch_size):03}.lean'
    f.write_text('\n'.join(source[:4]+source[start:start+2*a.batch_size])+'\n');files.append(f)
def execute(f):
    run=subprocess.run([a.lean,str(f)],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    f.with_suffix('.log').write_text(run.stdout)
    return run.returncode,run.stdout
with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as pool:
    runs=list(pool.map(execute,files))
raw=''.join(log for _,log in runs);(a.out/'move_lean_raw.txt').write_text(raw)
if any(rc for rc,_ in runs):raise SystemExit(raw)
rows=re.findall(r'^CASE (\d+) (true|false) ?(.*)$',raw,re.M)
results={int(i):(check=='true',rec.split(',') if rec else []) for i,check,rec in rows}
assert len(rows)==len(results)==len(corpus) and set(results)==set(range(len(corpus))),(len(rows),len(results),len(corpus))
diffs=[]; count=0; castles=0; eps=0; promos=0; cases_check=cases_mate=cases_pat=0
for c in corpus:
    check,recs=results[c['id']]; expected=c['records']; count+=len(expected); castles+=sum(x.startswith('O-O:') or x.startswith('O-O-O:') for x in expected); promos+=sum(len(x.split(':')[0])==5 and not x.startswith('O-O') for x in expected)
    b=chess.Board(c['fen'],chess960=c['chess960']);eps+=sum(b.is_en_passant(m) for m in b.legal_moves)
    cases_check+=int(c['check']);cases_mate+=int(c['mate']);cases_pat+=int(c['pat'])
    if check!=c['check'] or sorted(recs)!=expected:diffs.append(dict(id=c['id'],name=c['name'],missing=sorted(set(expected)-set(recs)),extra=sorted(set(recs)-set(expected)),check_expected=c['check'],check_got=check,duplicates=len(recs)-len(set(recs))))
report=dict(positions=len(corpus),orthodox=sum(not c['chess960'] for c in corpus),chess960=sum(c['chess960'] for c in corpus),expected_moves=count,castle_moves=castles,promotion_moves=promos,en_passant_moves=eps,check_positions=cases_check,mate_positions=cases_mate,pat_positions=cases_pat,divergences=diffs,lean_exit=0,batches=len(files))
(a.out/'move_results.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));raise SystemExit(bool(diffs))
