#!/usr/bin/env python3
"""Oracle ciblé du roque et de la région fermée des pions, python-chess 1.11.2.
Les entrées synthétiques sont valides selon python-chess, sans preuve de rétroaccessibilité.
Le test de la région de pions ne repose pas sur is_insufficient_material.
"""
import argparse, concurrent.futures, json, os, re, subprocess
from pathlib import Path
import chess

def require(h, message):
    if not h: raise RuntimeError(message)

def sq(s): return f'({7-chess.square_rank(s)},{chess.square_file(s)})'
def piece(p): return '⟨.'+('white' if p.color else 'black')+', .'+chess.piece_name(p.piece_type)+'⟩'
def castles(b):
    return [any(f(m) for m in b.legal_moves) for f in (b.is_kingside_castling,b.is_queenside_castling)]

def build_castles():
    result=[]
    for variant in (False,True):
        triples=[(4,0,7)] if not variant else [(k,l,r) for k in range(1,7) for l in range(k) for r in range(k+1,8)]
        for c in (True,False):
            row=0 if c else 7
            for k,l,r in triples:
                base=chess.Board(None,chess960=variant); base.turn=c
                for f,kind in ((l,chess.ROOK),(k,chess.KING),(r,chess.ROOK)):
                    base.set_piece_at(chess.square(f,row),chess.Piece(kind,c))
                f=next(f for f in range(8) if f not in (l,r))
                base.set_piece_at(chess.square(f,7-row),chess.Piece(chess.KING,not c))
                base.castling_rights=chess.BB_SQUARES[chess.square(l,row)]|chess.BB_SQUARES[chess.square(r,row)]
                def add(tag,b):
                    if b.is_valid():result.append((f'{int(variant)}-{int(c)}-{l}{k}{r}-{tag}',b,(k,l,r)))
                add('base',base)
                # Toutes les colonnes pour les roques orthodoxes ; quatre colonnes
                # distinctes, liées aux chemins roi/tour, pour chaque origine 960.
                files=range(8) if not variant else sorted({k,2,6,(k+l+r)%8})
                for col in files:
                    b=base.copy(); b.set_piece_at(chess.square(col,3 if c else 4),chess.Piece(chess.ROOK,not c));add(f'attaque-tour-{col}',b)
                # Obstacle sur une case libre du segment, ou hors segment.
                for col in (range(8) if not variant else [next(f for f in range(8) if f not in (l,k,r))]):
                    if col in (l,k,r):continue
                    b=base.copy(); b.set_piece_at(chess.square(col,row),chess.Piece(chess.KNIGHT,c));add(f'obstacle-{col}',b)
                # Un droit historique perdu ne renaît pas quand la tour est à son origine.
                b=base.copy();b.castling_rights &= ~chess.BB_SQUARES[chess.square(r,row)];add('droit-perdu',b)
    # Tour masquant une attaque horizontale, dévoilée au moment de son déplacement.
    # Les Noirs sont hors trait ; le roi adverse doit rester hors échec.
    for name,fen,o in [('masque-tour','7k/8/8/8/8/8/8/rR2K2R w BH - 0 1',(4,1,7)),
                      ('roi-immobile-masque','7k/8/8/8/8/8/8/rRK4R w BH - 0 1',(2,1,7))]:
        b=chess.Board(fen,chess960=True)
        # Le roi noir h8 serait en échec de la tour h1 : le placer en d8.
        b.remove_piece_at(chess.H8);b.set_piece_at(chess.D8,chess.Piece(chess.KING,False))
        require(b.is_valid(),name);result.append((name,b,o))
    return result

def wall_region():
    # Toute combinaison des 24 cases de chaque roi, avec les deux traits.
    fixed={chess.square(f,r):chess.Piece(chess.PAWN,c) for f in (0,2,4,6) for r,c in ((3,True),(4,False))}
    totals={'positions':0,'transitions':0,'check_positions':0,'no_legal_move':0,'insufficient_material':0}
    for variant in (False,True):
        for w in range(24):
            for k in range(40,64):
                for turn in (True,False):
                    b=chess.Board(None,chess960=variant);b.turn=turn
                    for s,p in fixed.items():b.set_piece_at(s,p)
                    b.set_piece_at(w,chess.Piece(chess.KING,True));b.set_piece_at(k,chess.Piece(chess.KING,False))
                    require(b.is_valid(),'position wall invalide')
                    totals['positions']+=1;totals['check_positions']+=int(b.is_check());totals['insufficient_material']+=int(b.is_insufficient_material())
                    moves=list(b.legal_moves);totals['no_legal_move']+=int(not moves)
                    for m in moves:
                        require(b.piece_type_at(m.from_square)==chess.KING,'pion mobile')
                        b.push(m);totals['transitions']+=1
                        require(all(b.piece_at(s)==p for s,p in fixed.items()),'barrière modifiée')
                        require(b.king(True)<24 and b.king(False)>=40,'roi a franchi la barrière')
                        require(not b.is_check(),'échec dans la région')
                        b.pop()
    require(totals['check_positions']==0,'échec initial dans la région')
    return totals

def main():
    p=argparse.ArgumentParser();p.add_argument('--lean',required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--workers',type=int,default=3);p.add_argument('--batch-size',type=int,default=16);p.add_argument('--resume',action='store_true');a=p.parse_args()
    require(chess.__version__=='1.11.2','version oracle');require(a.workers>0 and a.batch_size>0,'lots invalides');a.out.mkdir(parents=True,exist_ok=True)
    boards=build_castles();source=['import Chesslib.Validation.OracleMoves','open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960','set_option maxRecDepth 10000','set_option maxHeartbeats 0'];corpus=[]
    for i,(name,b,o) in enumerate(boards):
        ps=', '.join(f'({sq(s)}, {piece(p)})' for s,p in sorted(b.piece_map().items()))
        bits=[f(c) for c in (True,False) for f in (b.has_kingside_castling_rights,b.has_queenside_castling_rights)]
        rights='fun c w => match c, w with | .white, .short => '+str(bits[0]).lower()+' | .white, .long => '+str(bits[1]).lower()+' | .black, .short => '+str(bits[2]).lower()+' | .black, .long => '+str(bits[3]).lower()
        ow,ob=(o,(4,0,7)) if b.turn else ((4,0,7),o); origin=f'fun c => match c with | .white => ⟨{ow[0]},{ow[1]},{ow[2]}⟩ | .black => ⟨{ob[0]},{ob[1]},{ob[2]}⟩'
        source.append(f'def input{i} : Input := ⟨ofPieces [{ps}], .{"white" if b.turn else "black"}, ({rights}), none, ({origin}), {str(b.chess960).lower()}⟩')
        source.append(f'#eval IO.println ("CASTLE {i} " ++ toString ((legalEffect input{i} (.castle .short)).isSome) ++ " " ++ toString ((legalEffect input{i} (.castle .long)).isSome))')
        corpus.append(dict(id=i,case=name,fen=b.fen(shredder=b.chess960),variant=b.chess960,origin=o,expected=castles(b)))
    (a.out/'castle_corpus.json').write_text(json.dumps(corpus,indent=2)+'\n');(a.out/'CastleOracleGenerated.lean').write_text('\n'.join(source)+'\n')
    batches=a.out/'batches';batches.mkdir(exist_ok=True);files=[]
    for start in range(4,len(source),2*a.batch_size):
        f=batches/f'batch{(start-4)//(2*a.batch_size):03}.lean';payload='\n'.join(source[:4]+source[start:start+2*a.batch_size])+'\n'
        if not (a.resume and f.exists() and f.read_text()==payload):f.with_suffix('.log').unlink(missing_ok=True)
        f.write_text(payload);files.append(f)
    def run(f):
        log=f.with_suffix('.log')
        if a.resume and log.exists():
            old=log.read_text();expected=re.findall(r'IO.println \(\"CASTLE (\d+) ',f.read_text())
            # Le reçu doit contenir exactement les identifiants attendus et aucune erreur.
            if expected and re.findall(r'^CASTLE (\d+) (?:true|false) (?:true|false)$',old,re.M)==expected and 'error:' not in old:return 0,old
        p=subprocess.run([a.lean,str(f)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True);f.with_suffix('.log').write_text(p.stdout);return p.returncode,p.stdout
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as pool:runs=list(pool.map(run,files))
    raw=''.join(x[1] for x in runs);(a.out/'castle_raw.txt').write_text(raw)
    require(not any(x[0] for x in runs),'échec Lean (voir journaux)');rows=re.findall(r'^CASTLE (\d+) (true|false) (true|false)$',raw,re.M);got={int(i):[s=='true',t=='true'] for i,s,t in rows}
    require(len(rows)==len(got)==len(corpus) and set(got)==set(range(len(corpus))),'résultats incomplets')
    diffs=[dict(case=c['case'],expected=c['expected'],got=got[c['id']]) for c in corpus if c['expected']!=got[c['id']]]
    report={'python_chess':chess.__version__,'castle_positions':len(corpus),'orthodox':sum(not c['variant'] for c in corpus),'chess960':sum(c['variant'] for c in corpus),'castle_decisions':2*len(corpus),'allowed':sum(sum(c['expected']) for c in corpus),'divergences':diffs,'wall_region':wall_region()}
    (a.out/'castle_wall_results.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2));require(not diffs,'divergences de roque')
if __name__=='__main__':main()
