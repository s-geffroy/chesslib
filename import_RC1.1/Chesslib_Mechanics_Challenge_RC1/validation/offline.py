#!/usr/bin/env python3
"""Reconstruction ciblée sans réseau, sans réutiliser les anciens caches.
Toutes les dépendances sont extraites des archives verrouillées. Les modules
sont compilés par Lean ; ceci n'est pas un build Lake standard.
"""
import argparse, concurrent.futures as cf, hashlib, json, os, re, shutil, subprocess, sys, time, zipfile
from pathlib import Path
from integrity import inventory, compare_inventory, compare_reference, verify_release
if not __debug__:
    raise SystemExit("Python optimisé (-O) interdit pour la qualification")
os.environ.pop("PYTHONOPTIMIZE", None)
os.environ["PYTHONNOUSERSITE"] = "1"
os.environ["PYTHONDONTWRITEBYTECODE"] = "1"
ROOT=Path(__file__).resolve().parents[1]
LOCK=json.loads((ROOT/'validation/environment-lock.json').read_text())
def digest(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def run(cmd, **kw): return subprocess.run([str(x) for x in cmd],check=True,**kw)
def unzip(p,d):
    with zipfile.ZipFile(p) as z:
        names=z.namelist(); top={Path(n).parts[0] for n in names}
        if len(top)!=1 or any(Path(n).is_absolute() or '..' in Path(n).parts for n in names): raise ValueError(f'archive invalide : {p}')
        z.extractall(d)
    return d/next(iter(top))
def bootstrap(a):
    if a.work.exists(): raise SystemExit('Le répertoire de travail doit être neuf.')
    for item in LOCK['archives']:
        p=a.archives/item['filename']
        if p.stat().st_size!=item['size'] or digest(p)!=item['sha256']: raise SystemExit(f'Empreinte invalide : {p}')
        print('SHA256 OK',p.name,flush=True)
    a.work.mkdir(parents=True)
    sources=a.work/'sources'; sources.mkdir()
    run(['tar','--zstd','-xf',a.archives/'lean-4.15.0-linux.tar.zst','-C',a.work])
    paths={}
    for item in LOCK['packages']:
        name=item['name']; archive=next((x for x in LOCK['archives'] if item['rev'] in x['filename']),None)
        p=a.archives/(archive['filename'] if archive else 'mathlib4-4.15.0 (1).zip')
        if archive is None and name!='mathlib': raise ValueError(name)
        paths[name]=str(unzip(p,sources))
    python_chess=unzip(a.archives/'python-chess-1.11.2.zip',sources)
    # Les fichiers JS d'origine sont embarqués dans le release ProofWidgets.
    # Aucun .olean externe n'est réutilisé : les modules Lean seront recompilés.
    widgets=Path(paths['proofwidgets'])/'.lake/build'; widgets.mkdir(parents=True)
    run(['tar','-xzf',a.archives/'ProofWidgets4.tar.gz','-C',widgets,'./js'])
    lean=a.work/'lean-4.15.0-linux/bin/lean'
    run([lean,'--version']); run([lean.with_name('lake'),'--version'])
    env=dict(os.environ,PYTHONPATH=str(python_chess));run([sys.executable,'-c','import chess; assert chess.__version__=="1.11.2"; print(chess.__version__)'],env=env)
    receipt=inventory(sources)
    (a.work/'source-receipt.json').write_text(json.dumps(receipt,sort_keys=True)+'\n')
    manifest={'source_receipt_sha256':digest(a.work/'source-receipt.json'),'lean_sha256':digest(lean),'lake_sha256':digest(lean.with_name('lake')),'lean':str(lean),'packages':paths,'python_chess':str(python_chess),'project':str(ROOT),'project_manifest':digest(ROOT/'SHA256SUMS')}
    (a.work/'bootstrap.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('BOOTSTRAP OK',flush=True)
def imports(path):
    # Les imports précèdent le premier énoncé. Nettoyage des commentaires imbriqués.
    s=path.read_text(); clean=[]; i=0; depth=0
    while i<len(s):
        if s[i:i+2]=='/-': depth+=1;i+=2
        elif depth and s[i:i+2]=='-/':depth-=1;i+=2
        elif depth:i+=1
        elif s[i:i+2]=='--':
            end=s.find('\n',i);i=end if end>=0 else len(s)
        else:clean.append(s[i]);i+=1
    ds=[]
    for line in ''.join(clean).splitlines():
        l=line.strip()
        if not l or l=='prelude': continue
        if l.startswith('import '):ds.extend(l.split()[1:])
        else:break
    return ds
def config(work):
    m=json.loads((work/'bootstrap.json').read_text())
    if m['project']!=str(ROOT) or m['project_manifest']!=digest(ROOT/'SHA256SUMS'):raise SystemExit('Projet déplacé ou modifié : reconstruire dans un nouveau dossier.')
    verify_release(ROOT)
    receipt=work/'source-receipt.json'
    if digest(receipt)!=m['source_receipt_sha256']:
        raise SystemExit('Reçu des sources modifié')
    print('RUNTIME SOURCES OK', compare_inventory(work/'sources',json.loads(receipt.read_text()),'Sources runtime'),flush=True)
    if digest(Path(m['lean']))!=m['lean_sha256'] or digest(Path(m['lean']).with_name('lake'))!=m['lake_sha256']:
        raise SystemExit('Binaire Lean/Lake modifié')
    return m
def build(a):
    m=config(a.work);lean=Path(m['lean']);core=lean.parent.parent/'lib/lean';out=a.work/'olean';out.mkdir(exist_ok=True)
    roots=[ROOT/'Lean',ROOT/'vendor/Chess.lean',ROOT/'validation']+[Path(p) for p in m['packages'].values()]
    graph={}; src={}
    def visit(n):
        if n in graph or (core/(n.replace('.','/')+'.olean')).exists():return
        p=Path(n.replace('.','/')+'.lean');r=next((r for r in roots if (r/p).exists()),None)
        if r is None:raise ValueError('Module introuvable : '+n)
        graph[n]=imports(r/p);src[n]=(r,p)
        for d in graph[n]:visit(d)
    for n in ['Mechanics','OraclePrelude','OracleMoves','OracleHistoryCounter','RepetitionProofs','ResidualProofs','Chess960Closure','DeadPositionProofs','WallProofs','MechanicsQualified']:visit(n)
    # Ne réutilise que les résultats accompagnés d'un reçu du même source.
    def output(n):return out/src[n][1].with_suffix('.olean')
    def receipt(n):return output(n).with_suffix('.sha256')
    def fingerprint(n):return digest(src[n][0]/src[n][1])
    done=set()
    # Les reçus ne sont valides que si toutes les dépendances le sont également.
    def cached(n):
        if n not in graph or n in done:return True
        if not output(n).exists() or not receipt(n).exists() or receipt(n).read_text()!=fingerprint(n):return False
        if not all(cached(d) for d in graph[n]):return False
        done.add(n);return True
    for n in graph:cached(n)
    pending=set(graph)-done; failed=set();start=time.monotonic()
    print(f'Graphe : {len(graph)} modules ; cache local valide : {len(done)}',flush=True)
    env=dict(os.environ,LEAN_PATH=str(out))
    def compile(n):
        r,p=src[n]; o=output(n);o.parent.mkdir(parents=True,exist_ok=True)
        tmp=o.with_name(o.stem+'.partial.olean'); tmp.unlink(missing_ok=True)
        args=[str(lean),'-j',str(a.jobs if n=='Chess960Candidate' else 1),'--root='+str(r),'-o',str(tmp),str(r/p)]
        if r==Path(m['packages']['mathlib']):args.insert(1,'-DautoImplicit=false')
        if r==ROOT/'vendor/Chess.lean':args[1:1]=['-DautoImplicit=false','-DrelaxedAutoImplicit=false']
        t=time.monotonic();res=subprocess.run(args,env=env,cwd=r,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        if res.returncode==0:tmp.replace(o);receipt(n).write_text(fingerprint(n))
        else:tmp.unlink(missing_ok=True)
        return n,res.returncode,res.stdout,time.monotonic()-t
    with cf.ThreadPoolExecutor(max_workers=a.jobs) as ex:
        running={}
        while pending or running:
            if not failed and (a.seconds==0 or time.monotonic()-start<a.seconds):
                ready=sorted(n for n in pending if all(d not in graph or d in done for d in graph[n]))
                for n in ready[:a.jobs-len(running)]:pending.remove(n);running[ex.submit(compile,n)]=n
            if not running:break
            fs,_=cf.wait(running,return_when=cf.FIRST_COMPLETED)
            for f in fs:
                running.pop(f);n,rc,log,t=f.result()
                if rc:failed.add(n)
                else:done.add(n)
                print(f'{n}: exit={rc}, {t:.2f}s, {len(done)}/{len(graph)}',flush=True)
                if log:print(log,flush=True)
    report={'total':len(graph),'compiled_or_cached':len(done),'failed':sorted(failed),'pending':len(graph)-len(done)-len(failed)}
    (a.work/'build-status.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report),flush=True)
    return 1 if failed else 0 if len(done)==len(graph) else 2

def validate(a):
    m=config(a.work)
    if a.lake_workspace is None:
        status=json.loads((a.work/'build-status.json').read_text())
        if status['failed'] or status['pending']:raise SystemExit('Build incomplet ; validation impossible.')
        lean_path=str(a.work/'olean')
    else:
        workspace=a.lake_workspace.resolve()
        lake=Path(m['lean']).with_name('lake')
        receipt=json.loads((a.work/'lake-source-receipt.json').read_text())
        if receipt['workspace']!=str(workspace) or receipt['project_manifest']!=m['project_manifest']:
            raise SystemExit('Reçu Lake incompatible')
        print('LAKE SOURCES OK',compare_inventory(workspace,receipt['files'],'Sources workspace Lake'),flush=True)
        # Ne valide pas un workspace dont le build est incomplet ou dont
        # les sources Lean publiques diffèrent de l'archive de référence.
        for folder in ('Lean','validation','vendor'):
            for source in (ROOT/folder).rglob('*.lean'):
                if not source.is_file(): continue
                if digest(source)!=digest(workspace/source.relative_to(ROOT)):
                    raise SystemExit('Source Lake différente : '+str(source))
        run([lake,'--no-cache','--no-build','build'],cwd=workspace)
        raw=run([lake,'--no-cache','env','printenv','LEAN_PATH'],cwd=workspace,
                stdout=subprocess.PIPE,text=True).stdout.strip()
        lean_path=os.pathsep.join(str((workspace/p).resolve()) for p in raw.split(os.pathsep) if p)
    env=dict(os.environ,LEAN=m['lean'],LEAN_PATH=lean_path,PYTHONPATH=m['python_chess'],PYTHONNOUSERSITE='1',PYTHONDONTWRITEBYTECODE='1')
    out=a.work/'results';out.mkdir()  # aucun rejeu ne doit lire de résultats d'une exécution précédente
    for name in ['AxiomCheck.lean','TemporalTests.lean','TerminalTests.lean','OracleMoveProofs.lean','OracleBridgeCandidate.lean','OracleHistoryCounter.lean','TransitionProofs.lean','RepetitionProofs.lean','ResidualProofs.lean','Chess960Closure.lean','DeadPositionProofs.lean','WallProofs.lean','NormativeClosure.lean','PublicAPITest.lean','EnvironmentAxiomAudit.lean','Quickstart.lean']:
        r=subprocess.run([m['lean'],str(ROOT/'validation'/name)],env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        (out/(name+'.log')).write_text(r.stdout)
        if r.returncode or 'sorryAx' in r.stdout:raise SystemExit('Échec validation : '+name)
        if name=='EnvironmentAxiomAudit.lean' and 'ENVIRONMENT_AUDIT_OK' not in r.stdout:
            raise SystemExit('Audit automatique incomplet')
    for script,sub,result in [('replay_oracle.sh','controls','oracle_results.json'),('replay_moves.sh','moves','move_results.json')]:
        run(['bash',ROOT/'validation'/script,out/sub],env=env)
        if json.loads((out/sub/result).read_text())!=json.loads((ROOT/'validation'/result).read_text()):raise SystemExit('Divergence avec référence : '+result)
    run([sys.executable,ROOT/'validation/oracle_history.py','--lean',m['lean'],'--out',out/'history'],env=env)
    if json.loads((out/'history/history_counter_results.json').read_text())!=json.loads((ROOT/'validation/history_counter_results.json').read_text()):raise SystemExit('Divergence du compteur')
    run([sys.executable,ROOT/'validation/oracle_repetition.py','--lean',m['lean'],'--out',out/'repetitions'],env=env)
    if json.loads((out/'repetitions/repetition_results.json').read_text())!=json.loads((ROOT/'validation/repetition_results.json').read_text()):raise SystemExit('Divergence des répétitions')
    run([sys.executable,ROOT/'validation/terminal_examples.py','--out',out/'terminal_examples_results.json'],env=env)
    if json.loads((out/'terminal_examples_results.json').read_text())!=json.loads((ROOT/'validation/terminal_examples_results.json').read_text()):raise SystemExit('Divergence terminale')
    run([sys.executable,ROOT/'validation/oracle_castle_wall.py','--lean',m['lean'],'--out',out/'castle_wall','--workers','3','--batch-size','12'],env=env)
    if json.loads((out/'castle_wall/castle_wall_results.json').read_text())!=json.loads((ROOT/'validation/castle_wall_results.json').read_text()):raise SystemExit('Divergence du roque ou de la barrière')
    for sub, names in [('controls', ['oracle_corpus.json','oracle_results.json']), ('moves',['move_corpus.json','move_results.json']), ('history',['history_counter_corpus.json','history_counter_results.json']), ('repetitions',['repetition_corpus.json','repetition_results.json']), ('castle_wall',['castle_corpus.json','castle_wall_results.json']), ('',['terminal_examples_results.json'])]:
        for name in names:
            compare_reference(out/sub/name, ROOT/'validation'/name)
    run([sys.executable, ROOT/'validation/IntegrityTests.py'],env=env)
    for script, reference in [('test_transit_rank.py','transit_rank_results.json'),('test_synthetic_mate.py','synthetic_mate_results.json'),('verify_history_witness.py','verify_history_witness_results.json')]:
        folder=ROOT/'validation/challenge'
        result=run([sys.executable,folder/script],env=env,stdout=subprocess.PIPE,text=True)
        dest=out/reference; dest.write_text(result.stdout)
        compare_reference(dest,folder/reference)
    print('VALIDATION OK')
def main():
    p=argparse.ArgumentParser();p.add_argument('action',choices=['bootstrap','build','validate']);p.add_argument('--work',type=Path,required=True);p.add_argument('--archives',type=Path);p.add_argument('--jobs',type=int,default=3);p.add_argument('--seconds',type=int,default=0);p.add_argument('--lake-workspace',type=Path);a=p.parse_args();a.work=a.work.resolve();a.archives=a.archives.resolve() if a.archives else None
    if a.jobs<1 or a.seconds<0:p.error('jobs/seconds invalides')
    if a.action=='bootstrap' and a.archives is None:p.error('--archives est nécessaire')
    return {'bootstrap':bootstrap,'build':build,'validate':validate}[a.action](a)
if __name__=='__main__':sys.exit(main())
