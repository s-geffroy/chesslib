import pathlib,re,os,subprocess,concurrent.futures,time,sys,shutil
base=pathlib.Path('/tmp/chesslib_offline'); math=next(pathlib.Path('/tmp').glob('mechanics_mathlib.*/mathlib*')); proj=base/'mechanics'
if not proj.exists():
 shutil.copytree('/mnt/data/Chesslib_Mechanics_v0.3',proj)
 f=proj/'Lean/FoundationsCandidate.lean'; f.write_text(f.read_text().replace('import Mathlib\n','import Mathlib.Data.Fintype.Prod\nimport Mathlib.Logic.Relation\n'))
lean=pathlib.Path('/mnt/data/lean_runtime/lean-4.15.0-linux/bin/lean'); out=base/'olean'; out.mkdir(exist_ok=True)
roots=[math,proj/'Lean',proj/'vendor/Chess.lean']+[base/p for p in ['batteries','aesop','Qq','proofwidgets','importGraph','plausible','Cli','LeanSearchClient']]; core=lean.parent.parent/'lib/lean'; env=dict(os.environ,LEAN_PATH=str(out)+':'+str(pathlib.Path('/tmp/chesslib_build')))
graph={}; sources={}
def visit(n):
 if n in graph or (core/pathlib.Path(n.replace('.','/')+'.olean')).exists() or (pathlib.Path('/tmp/chesslib_build')/pathlib.Path(n.replace('.','/')+'.olean')).exists():return
 p=pathlib.Path(n.replace('.','/')+'.lean'); r=next((r for r in roots if (r/p).exists()),None)
 if r is None:raise Exception('missing '+n)
 text=(r/p).read_text(); depth=0; pos=0; clean=[]
 while pos<len(text):
  if text[pos:pos+2]=='/-':depth+=1;pos+=2
  elif depth and text[pos:pos+2]=='-/':depth-=1;pos+=2
  elif depth:pos+=1
  elif text[pos:pos+2]=='--':
   end=text.find('\n',pos);pos=end if end>=0 else len(text)
  else:clean.append(text[pos]);pos+=1
 ds=[]
 for l in ''.join(clean).splitlines():
  l=l.strip()
  if not l or l=='prelude':continue
  if l.startswith('import '):ds.extend(l.split()[1:])
  else:break
 graph[n]=ds;sources[n]=(r,p)
 for d in ds:visit(d)
visit('Mechanics'); print('Closure:',len(graph),flush=True)
def build(n):
 r,p=sources[n]; o=out/p.with_suffix('.olean');o.parent.mkdir(parents=True,exist_ok=True)
 args=[str(lean),'--root='+str(r),'-o',str(o),str(r/p)]
 if r==math:args.insert(1,'-DautoImplicit=false')
 t=time.monotonic(); a=subprocess.run(args,env=env,cwd=r,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True);return n,a.returncode,a.stdout,time.monotonic()-t
pending=set(graph); done={n for n,(r,p) in sources.items() if (out/p.with_suffix('.olean')).exists()};pending-=done;fail=set(); workers=4; start=time.monotonic()
with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as ex:
 running={}
 while pending or running:
  ready=sorted(n for n in pending if all(d not in graph or d in done for d in graph[n]))
  if time.monotonic()-start<12:
   for n in ready[:workers-len(running)]:
    pending.remove(n); running[ex.submit(build,n)]=n
  if not running:print('pending',len(pending),'failed',fail,flush=True);break
  fs,_=concurrent.futures.wait(running,return_when=concurrent.futures.FIRST_COMPLETED)
  for f in fs:
   running.pop(f);n,rc,log,t=f.result();print(f'{n} exit={rc} {t:.2f}s completed={len(done)}',flush=True)
   if log:print(log,flush=True)
   if rc:fail.add(n)
   else:done.add(n)
print('DONE',len(done),'FAIL',len(fail),'TOTAL',len(graph),flush=True)
