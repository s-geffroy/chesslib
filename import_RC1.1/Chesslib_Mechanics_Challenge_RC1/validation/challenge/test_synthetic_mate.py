import chess, json, collections
# Synthetic positions identical except halfmove counter.  No assertion about reachability from the initial game.
fen='k7/8/2K5/8/8/8/8/4R3 w - - 149 80'
b=chess.Board(fen)
assert b.is_valid() and not b.is_game_over() and b.halfmove_clock==149
out=[]
for m in list(b.legal_moves):
    san=b.san(m); zero=b.is_zeroing(m); b.push(m)
    result=b.outcome()
    out.append(dict(uci=m.uci(),san=san,zeroing=zero,halfmove=b.halfmove_clock,mate=b.is_checkmate(),termination=result.termination.name if result else None))
    b.pop()
assert out and all(not x['zeroing'] and x['halfmove']==150 and not x['mate'] and x['termination']=='SEVENTYFIVE_MOVES' for x in out)
# BFS ignoring stop counters, only Article 3 moves. Each visited position identified by piece placement/turn, no rights or ep.
q=collections.deque([(b.copy(stack=False),[])])
seen=set(); found=None
while q:
    x, seq=q.popleft()
    key=(x.board_fen(),x.turn)
    if key in seen: continue
    seen.add(key)
    if x.is_checkmate(): found=seq;break
    if len(seq)>=5: continue
    for m in x.legal_moves:
        y=x.copy(stack=False);y.push(m);q.append((y,seq+[m.uci()]))
assert found is not None and len(found)>1
x=b.copy(stack=False); witness=[]
for u in found:
    m=chess.Move.from_uci(u); assert m in x.legal_moves
    san=x.san(m);x.push(m);witness.append(dict(uci=u,san=san,fen=x.fen(),checkmate=x.is_checkmate()))
assert x.is_checkmate()
print(json.dumps(dict(python_chess=chess.__version__,synthetic_fen=fen,legal_first_moves=len(out),first_moves=out,abstract_mate=witness,positions_visited=len(seen)),indent=2))
