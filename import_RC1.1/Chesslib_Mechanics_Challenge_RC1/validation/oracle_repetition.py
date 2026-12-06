#!/usr/bin/env python3
"""Comparaison de compteurs certifiés avec python-chess 1.11.2.
Les trajectoires conservent leurs origines de roque. Les paires synthétiques
comparent des clés, et ne prétendent pas constituer un historique légal.
"""
import argparse, concurrent.futures, json, re, subprocess
from pathlib import Path
import chess
assert chess.__version__=='1.11.2'
p=argparse.ArgumentParser();p.add_argument('--lean',required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--workers',type=int,default=3);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
orth={True:(4,0,7),False:(4,0,7)}
def origins(b):
    out={}
    for c in [True,False]:
        k=chess.square_file(b.king(c)); rr=sorted(chess.square_file(s) for s in b.pieces(chess.ROOK,c) if chess.square_rank(s)==(0 if c else 7))
        out[c]=(k,rr[0],rr[-1])
    return out
# Clé de référence explicite issue des fonctions publiques de python-chess.
# Les droits effectifs sont les cases des tours historiques actives.
def refkey(b):
    return (b.board_fen(), b.turn, b.clean_castling_rights(), b.ep_square if b.has_legal_en_passant() else None)
traces=[]
def trace(name,b,uci,o):
    boards=[b.copy()]
    for m in uci:
        move=chess.Move.from_uci(m);assert move in b.legal_moves,(name,m,b.fen());b.push(move);boards.append(b.copy())
    keys=[refkey(x) for x in boards];expected=[keys[:i+1].count(k) for i,k in enumerate(keys)]
    # Vérification supplémentaire avec la méthode historique publique de l'oracle.
    for i,board in enumerate(boards):
        assert all(board.is_repetition(n)==(expected[i]>=n) for n in range(1,7)),(name,i,expected[i])
    traces.append((name,boards,[o]*len(boards),expected,False))
cycle=['g1f3','g8f6','f3g1','f6g8']
trace('orthodox-knights',chess.Board(),cycle*4,orth)
b=chess.Board.from_chess960_pos(518);trace('960-518-knights',b,cycle*4,origins(b))
# Choisir automatiquement deux cavaliers pouvant aller puis revenir.
for idx in [0,17,959]:
    b=chess.Board.from_chess960_pos(idx);o=origins(b);t=b.copy();moves=[]
    for _ in range(2):
        m=next(m for m in sorted(t.legal_moves,key=lambda m:m.uci()) if t.piece_type_at(m.from_square)==chess.KNIGHT);moves.append(m);t.push(m)
    back=[chess.Move(m.to_square,m.from_square) for m in moves]
    trace('960-'+str(idx),b,[m.uci() for m in moves+back]*4,o)
# Même plateau et trait après le retour des tours, mais droits perdus.
trace('orthodox-rights-lost',chess.Board('r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1'),['h1h2','h8h7','h2h1','h7h8']*3,orth)
# Même plateau et trait après retour, origine des tours non orthodoxe.
b=chess.Board('1r2k1r1/8/8/8/8/8/8/1R2K1R1 w GBgb - 0 1',chess960=True);o=origins(b)
trace('960-rights-lost',b,['g1g2','g8g7','g2g1','g7g8']*3,o)
def pair(name,fen,variant=False,second=None,o=None):
    b=chess.Board(fen,chess960=variant);c=chess.Board(second,chess960=variant) if second else b.copy();c.ep_square=None if second is None else c.ep_square
    assert b.is_valid() and c.is_valid(),(name,b.status(),c.status())
    expected=[1,1+int(refkey(b)==refkey(c))]
    traces.append((name,[b,c],[o or orth]*2,expected,True))
for v in [False,True]:
    tag='960' if v else 'orth'
    pair(tag+'-legal-ep','k7/8/8/3pP3/8/8/8/4K3 w - d6 0 1',v)
    pair(tag+'-pinned-ep','k3r3/8/8/3pP3/8/8/8/4K3 w - d6 0 1',v)
    pair(tag+'-no-ep-capture','k7/8/8/3p4/8/8/8/4K3 w - d6 0 1',v)
    pair(tag+'-different-turn','k7/8/8/8/8/8/8/4K3 w - - 0 1',v,'k7/8/8/8/8/8/8/4K3 b - - 0 1')
    pair(tag+'-different-material','k7/8/8/8/8/8/8/4K3 w - - 0 1',v,'k7/8/8/8/8/8/8/5K2 w - - 0 1')
# Les deux positions sont identiques sauf pour la tour encore habilitée au roque.
pair('960-different-active-origin','k7/8/8/8/8/8/8/3K1R1R w H - 0 1',True,'k7/8/8/8/8/8/8/3K1R1R w F - 0 1',o={True:(3,0,7),False:(4,0,7)})
# Seule cette paire exige deux origines historiques différentes.
name,boards,oo,expected,synthetic=traces[-1];oo[1]={True:(3,0,5),False:(4,0,7)}

def sq(s):return f'({7-chess.square_rank(s)},{chess.square_file(s)})'
def piece(p):return '⟨.'+('white' if p.color else 'black')+', .'+chess.piece_name(p.piece_type)+'⟩'
def lean_input(b,o):
    ps=', '.join(f'({sq(s)}, {piece(p)})' for s,p in sorted(b.piece_map().items()));bits=[f(c) for c in [True,False] for f in [b.has_kingside_castling_rights,b.has_queenside_castling_rights]]
    rights='fun c w => match c, w with '+' '.join(f'| .{c}, .{w} => {str(bit).lower()}' for (c,w),bit in zip([('white','short'),('white','long'),('black','short'),('black','long')],bits))
    prev='none'
    if b.ep_square is not None:
        d=8 if not b.turn else -8
        prev=f'some ⟨.{"black" if b.turn else "white"},{sq(b.ep_square-d)},{sq(b.ep_square+d)}⟩'
    ow,ob=o[True],o[False];origin=f'fun c => match c with | .white => ⟨{ow[0]},{ow[1]},{ow[2]}⟩ | .black => ⟨{ob[0]},{ob[1]},{ob[2]}⟩'
    return f'⟨ofPieces [{ps}], .{"white" if b.turn else "black"}, ({rights}), {prev}, ({origin}), {str(b.chess960).lower()}⟩'
header='''import RepetitionProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Oracle Chesslib.M00.OracleMoves Chesslib.M00.Chess960 Chesslib.M00.RepetitionProofs
set_option maxHeartbeats 0
set_option maxRecDepth 10000
-- Utilisation directe des compteurs dont l'équivalence est démontrée.
def scan (count : List Input → Input → Nat) (past : List Input) : List Input → List Nat
| [] => []
| i::is => let p := i::past; count p i :: scan count p is
'''
corpus=[];files=[]
for i,(name,boards,oo,expected,synthetic) in enumerate(traces):
    f=a.out/f'repetition_{i:02}.lean';rows=',\n'.join(lean_input(b,o) for b,o in zip(boards,oo));count='count960' if boards[0].chess960 else 'countOrthodox'
    f.write_text(header+f'def inputs : List Input := [{rows}]\n#eval IO.println ("TRACE {i} " ++ toString (scan {count} [] inputs))\n');files.append(f)
    corpus.append(dict(name=name,chess960=boards[0].chess960,synthetic=synthetic,fen=[b.fen(en_passant='fen',shredder=b.chess960) for b in boards],origins=oo,expected=expected))
(a.out/'repetition_corpus.json').write_text(json.dumps(corpus,indent=2)+'\n')
def run(f):
    r=subprocess.run([a.lean,str(f)],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT);f.with_suffix('.log').write_text(r.stdout);return r.returncode,r.stdout
with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as pool:runs=list(pool.map(run,files))
raw=''.join(x[1] for x in runs);(a.out/'repetition_raw.txt').write_text(raw)
if any(x[0] for x in runs):raise SystemExit(raw)
rows=re.findall(r'^TRACE (\d+) (\[[^\n]*\])$',raw,re.M);actual={int(i):json.loads(v) for i,v in rows};assert len(rows)==len(actual)==len(corpus)
diffs=[dict(name=t['name'],expected=t['expected'],actual=actual[i]) for i,t in enumerate(corpus) if t['expected']!=actual[i]]
report=dict(traces=len(corpus),synthetic_pairs=sum(t['synthetic'] for t in corpus),positions=sum(len(t['expected']) for t in corpus),orthodox_positions=sum(len(t['expected']) for t in corpus if not t['chess960']),chess960_positions=sum(len(t['expected']) for t in corpus if t['chess960']),third_occurrence=sum(n==3 for t in corpus for n in t['expected']),fifth_occurrence=sum(n==5 for t in corpus for n in t['expected']),divergences=diffs,lean_exit=0)
(a.out/'repetition_results.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));raise SystemExit(bool(diffs))
