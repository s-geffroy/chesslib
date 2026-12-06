#!/usr/bin/env python3
"""Comparaison du compteur certifié Lean avec python-chess 1.11.2.
Les trajectoires sont choisies par l'oracle : ceci ne valide pas leur légalité
par LegalStep, ni le comptage des répétitions. Les cas FEN sont synthétiques.
"""
import argparse,json,random,re,subprocess
from pathlib import Path
import chess
assert chess.__version__=='1.11.2'
p=argparse.ArgumentParser();p.add_argument('--lean',required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
rng=random.Random(20261202)
corpus=[]
def trace(name,b,moves,synthetic=False):
    start=b.fen(en_passant='fen',shredder=b.chess960);n=b.halfmove_clock;records=[]
    for m in moves:
        assert m in b.legal_moves,(name,m,b.fen())
        kind='castle' if b.is_castling(m) else 'enPassant' if b.is_en_passant(m) else 'ordinary'
        d=dict(fen=b.fen(en_passant='fen',shredder=b.chess960),uci=m.uci(),kind=kind,wing='short' if b.is_kingside_castling(m) else 'long',promotion=chess.piece_name(m.promotion) if m.promotion else None,zeroing=b.is_zeroing(m),before=b.halfmove_clock)
        b.push(m);d['after']=b.halfmove_clock;records.append(d)
    corpus.append(dict(name=name,start=start,initial_counter=n,chess960=b.chess960,synthetic=synthetic,records=records))
for idx in [None,0,17,518,959]:
    b=chess.Board() if idx is None else chess.Board.from_chess960_pos(idx);t=b.copy();moves=[]
    for _ in range(50):
        legal=sorted(t.legal_moves,key=lambda m:m.uci())
        if not legal or t.is_game_over():break
        m=rng.choice(legal);moves.append(m);t.push(m)
    trace('random-'+str(idx),b,moves)
# Trajectoire réelle de 16 demi-coups : 5e occurrence de la position de départ.
trace('repeated-knights',chess.Board(),[chess.Move.from_uci(m) for m in ['g1f3','g8f6','f3g1','f6g8']*4])
for name,fen,m,variant in [
 ('ep','k7/8/8/3pP3/8/8/8/4K3 w - d6 99 1','e5d6',False),
 ('promotion-capture','r6k/1P6/8/8/8/8/8/7K w - - 99 1','b7a8q',False),
 ('ordinary-capture','7k/8/8/8/8/8/r7/R6K w - - 99 1','a1a2',False),
 ('castle','1k6/8/8/8/8/8/8/R3K2R w KQ - 99 1','e1g1',False),
 ('960-swap','k7/8/8/8/8/8/8/5KR1 w G - 149 1','f1g1',True),
 ('threshold-150','7k/8/8/8/8/8/8/R6K w - - 149 1','a1a2',False),
 ('pawn-reset','7k/8/8/8/8/8/P7/7K w - - 149 1','a2a3',False)]:
    b=chess.Board(fen,chess960=variant);assert b.is_valid(),(name,b.status());trace(name,b,[chess.Move.from_uci(m)],True)
def sq(s):return f'({7-chess.square_rank(s)},{chess.square_file(s)})'
def piece(p):return '⟨.'+('white' if p.color else 'black')+', .'+chess.piece_name(p.piece_type)+'⟩'
source=['import Chesslib.Validation.OracleHistoryCounter','open Chesslib Chesslib.Article3 Chesslib.OracleHistoryCounter','set_option maxHeartbeats 0','set_option maxRecDepth 10000',
 'def ofPieces (ps : List (Square × PieceView)) : Material := fun s => (ps.find? (fun x => x.1 == s)).map Prod.snd',
 'def scanCounter (n : Nat) : List (State × Move) → List Nat | [] => [] | (s,m)::rest => let n1 := quietBool s m n; n1 :: scanCounter n1 rest']
for i,t in enumerate(corpus):
    items=[]
    for d in t['records']:
        b=chess.Board(d['fen'],chess960=t['chess960']);m=chess.Move.from_uci(d['uci'])
        ps=', '.join(f'({sq(s)}, {piece(b.piece_at(s))})' for s in sorted({m.from_square,m.to_square}) if b.piece_at(s))
        # Projection des deux seules cases consultées par Zeroing ; les droits
        # et le dernier double pas ne sont pas utilisés par ce calcul.
        state=f'(⟨ofPieces [{ps}], .{"white" if b.turn else "black"}, (fun _ _ => False), none⟩ : State)'
        move=f'(Move.castle .{d["wing"]})' if d['kind']=='castle' else f'(Move.enPassant {sq(m.from_square)} {sq(m.to_square)})' if d['kind']=='enPassant' else f'(Move.ordinary {sq(m.from_square)} {sq(m.to_square)} '+(f'(some .{d["promotion"]})' if d['promotion'] else 'none')+')'
        items.append(f'({state}, {move})')
    source.append(f'def steps{i} : List (State × Move) := [{", ".join(items)}]')
    source.append(f'#eval IO.println ("TRACE {i} " ++ toString (scanCounter {t["initial_counter"]} steps{i}))')
f=a.out/'HistoryCounterGenerated.lean';f.write_text('\n'.join(source)+'\n');(a.out/'history_counter_corpus.json').write_text(json.dumps(corpus,indent=2)+'\n')
r=subprocess.run([a.lean,str(f)],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT);(a.out/'history_counter_raw.txt').write_text(r.stdout)
if r.returncode:raise SystemExit(r.stdout)
rows=re.findall(r'^TRACE (\d+) (\[[^\n]*\])$',r.stdout,re.M);actual={int(i):json.loads(v) for i,v in rows};assert len(rows)==len(actual)==len(corpus)
diffs=[dict(trace=t['name'],expected=[d['after'] for d in t['records']],actual=actual[i]) for i,t in enumerate(corpus) if actual[i]!=[d['after'] for d in t['records']]]
report=dict(traces=len(corpus),synthetic_traces=sum(t['synthetic'] for t in corpus),halfmoves=sum(len(t['records']) for t in corpus),zeroing=sum(d['zeroing'] for t in corpus for d in t['records']),divergences=diffs,lean_exit=0)
(a.out/'history_counter_results.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));raise SystemExit(bool(diffs))
