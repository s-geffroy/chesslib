#!/usr/bin/env python3
"""Prépare un workspace Lake hors ligne, indépendant du build direct.
Les sources verrouillées sont copiées ; les seules adaptations concernent
la résolution locale des dépendances et la génération JS de ProofWidgets.
Ne lance ni lake update, ni git, ni npm.
"""
import argparse, hashlib, json, shutil, subprocess
from pathlib import Path
from integrity import inventory, compare_inventory
from offline import config
ROOT = Path(__file__).resolve().parents[1]

def prepare(work, dest):
    m = config(work)
    if dest.exists(): raise SystemExit('Destination Lake non vierge')
    if Path(m['project']).resolve() != ROOT:
        raise SystemExit('Runtime provenant d’un autre projet')
    if m['project_manifest'] != hashlib.sha256((ROOT/'SHA256SUMS').read_bytes()).hexdigest():
        raise SystemExit('Manifest du projet modifié : refaire bootstrap')
    subprocess.run(['sha256sum','-c','--quiet','SHA256SUMS'],cwd=ROOT,check=True)
    if any(dest.is_relative_to(ROOT/sub) for sub in ('Lean','validation','vendor')) or dest.is_relative_to(work/'sources'):
        raise SystemExit('Destination dans un dossier source interdite')
    # Ne pas importer de .olean du runtime ; les ressources JS verrouillées
    # restaurées par bootstrap sont les seules ressources préconstruites.
    dest.mkdir(parents=True)
    for sub in ('Lean','validation','vendor'):
        shutil.copytree(ROOT/sub,dest/sub,ignore=shutil.ignore_patterns('__pycache__','.lake','*.olean','*.ilean'))
    shutil.copy2(ROOT/'lean-toolchain',dest/'lean-toolchain')
    local = dest/'packages'; local.mkdir()
    for name,p in m['packages'].items():
        shutil.copytree(p,local/name,ignore=shutil.ignore_patterns('.git','.lake','*.olean','*.ilean','__pycache__'))
    # Préserver le fichier de configuration upstream, en n’altérant que les
    # options Lake qui demanderaient un release distant ou un build npm.
    pw=local/'proofwidgets'; cfg=pw/'lakefile.lean'; old=cfg.read_text()
    new=old.replace('preferReleaseBuild := true','preferReleaseBuild := false')
    new=new.replace('  extraDepTargets := #[``widgetJsAll]','')
    if old==new or 'extraDepTargets := #[``widgetJsAll]' in new:
        raise SystemExit('Configuration ProofWidgets inattendue')
    cfg.write_text(new)
    js=Path(m['packages']['proofwidgets'])/'.lake/build/js'
    shutil.copytree(js,pw/'.lake/build/js')
    manifest=json.loads((ROOT/'lake-manifest.json').read_text())
    for e in manifest['packages']:
        if e['name']=='Chess': continue
        for k in ('url','rev','inputRev','subDir'): e.pop(k,None)
        e['type']='path';e['dir']='packages/'+e['name']
    (dest/'lake-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    cfg=(ROOT/'lakefile.lean').read_text()
    cfg=cfg.replace('require mathlib from git\n  "https://github.com/leanprover-community/mathlib4.git" @ "9837ca9d65d9de6fad1ef4381750ca688774e608"','require mathlib from "packages/mathlib"')
    (dest/'lakefile.lean').write_text(cfg)
    # Lake charge le manifeste racine. Il ne faut pas faire lake update dans
    # cette copie : les configurations upstream conservent leurs require git.
    receipt={'workspace':str(dest),'project_manifest':m['project_manifest'],'files':inventory(dest)}
    (work/'lake-source-receipt.json').write_text(json.dumps(receipt,sort_keys=True)+'\n')
    print('RECU SOURCES LAKE',len(receipt['files']))
    print('Workspace Lake local :',dest)
    print('Compilateur Lake :',Path(m['lean']).with_name('lake'))
    print('Utiliser lake --no-cache build dans ce workspace, sans lake update.')

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--work',type=Path,required=True);p.add_argument('--dest',type=Path,required=True)
    a=p.parse_args();prepare(a.work.resolve(),a.dest.resolve())
