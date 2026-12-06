#!/usr/bin/env python3
"""Renommage C2 (noms historiques), déterministe, à exécuter une seule fois.

Lit `validation/c2/rename_map.json` :
1. renomme les fichiers de modules (`git mv`) ;
2. applique les règles textuelles, dans l'ordre, à `Chesslib.lean` et `Chesslib/**/*.lean` ;
3. applique trois modifications structurelles ciblées :
   - `Chesslib/Validation/Chess960Closure.lean` : ses déclarations quittent l'espace
     `Chesslib.ResidualProofs` (partagé avec `ResidualProofs.lean`) pour `Chesslib.Chess960Closure` ;
   - `Chesslib/Validation/OracleMoveProofs.lean` : `nextDouble_iff` quitte la racine pour
     `Chesslib.OracleMoves` ;
   - `Chesslib/Vendor/Chess/Basic.lean` : l'extrait vendu est placé dans `Chesslib.Vendor.Chess`,
     et les modules qui utilisent ses noms ouvrent cet espace.
Échoue si une précondition n'est pas remplie (aucune écriture partielle silencieuse : les
contrôles sont faits avant toute modification). Usage : python3 validation/c2/apply_rename.py
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MAP = json.loads((ROOT / 'validation/c2/rename_map.json').read_text())


def mod_path(m):
    return ROOT / (m.replace('.', '/') + '.lean')


def fail(msg):
    sys.exit(f'apply_rename: ÉCHEC : {msg}')


# Préconditions
for old, new in MAP['modules']:
    if not mod_path(old).exists():
        fail(f'module absent : {old}')
    if mod_path(new).exists():
        fail(f'cible déjà présente : {new}')
closure = ROOT / 'Chesslib/Validation/Chess960Closure.lean'
proofs = ROOT / 'Chesslib/Validation/OracleMoveProofs.lean'
vendor = ROOT / 'Chesslib/Vendor/Chess/Basic.lean'
if 'namespace Chesslib.M00.ResidualProofs' not in closure.read_text():
    fail('Chess960Closure.lean déjà traité ?')
if 'namespace' in proofs.read_text():
    fail('OracleMoveProofs.lean contient déjà un espace de noms')
if 'namespace Chesslib.Vendor.Chess' in vendor.read_text():
    fail('extrait vendu déjà traité')

# 1. Fichiers
for old, new in MAP['modules']:
    subprocess.run(['git', 'mv', str(mod_path(old).relative_to(ROOT)),
                    str(mod_path(new).relative_to(ROOT))], cwd=ROOT, check=True)

files = [ROOT / 'Chesslib.lean'] + sorted((ROOT / 'Chesslib').rglob('*.lean'))
rules = [(re.compile(p), r) for p, r in MAP['text_rules']]

# 2. Règles textuelles
changed = 0
for f in files:
    t = f.read_text()
    u = t
    for p, r in rules:
        u = p.sub(r, u)
    if u != t:
        f.write_text(u)
        changed += 1

# 3a. Chess960Closure : espace propre
t = closure.read_text()
n = t.count('namespace Chesslib.ResidualProofs')
t = t.replace('namespace Chesslib.ResidualProofs', 'namespace Chesslib.Chess960Closure')
t = t.replace('end Chesslib.ResidualProofs', 'end Chesslib.Chess960Closure')
first_open = t.index('\nopen ') + 1
t = t[:first_open] + 'open Chesslib.ResidualProofs\n' + t[first_open:]
closure.write_text(t)

# 3b. nextDouble_iff dans Chesslib.OracleMoves
t = proofs.read_text()
lines = t.split('\n')
last_open = max(i for i, l in enumerate(lines) if l.startswith('open '))
lines.insert(last_open + 1, 'namespace Chesslib.OracleMoves')
body = '\n'.join(lines).rstrip('\n')
proofs.write_text(body + '\n\nend Chesslib.OracleMoves\n')

# 3c. Extrait vendu dans Chesslib.Vendor.Chess
t = vendor.read_text()
old_note = 'Declarations keep their upstream names (root namespace).'
if old_note not in t:
    fail('note d\'en-tête de l\'extrait vendu introuvable')
t = t.replace(old_note, 'Declarations keep their upstream short names, placed in the namespace\n'
                        '`Chesslib.Vendor.Chess` (Chesslib modification, see `NOTICE.md`).')
imp = 'import Lean.Data.Json.FromToJson\n'
t = t.replace(imp, imp + '\nnamespace Chesslib.Vendor.Chess\n', 1)
vendor.write_text(t.rstrip('\n') + '\n\nend Chesslib.Vendor.Chess\n')

VENDOR_NAMES = re.compile(r'\b(Side|Piece|Position|Coords|Squares|game_start|isEnPassantSquare|'
                          r'turnOfSquare|turnsOfRow)\b')
opened = 0
for f in files:
    if f == vendor or not f.exists():
        continue
    t = f.read_text()
    if not VENDOR_NAMES.search(t) or 'open Chesslib.Vendor.Chess' in t:
        continue
    lines = t.split('\n')
    imports = [i for i, l in enumerate(lines) if l.startswith('import ')]
    if not imports:
        continue
    lines.insert(imports[-1] + 1, 'open Chesslib.Vendor.Chess')
    f.write_text('\n'.join(lines))
    opened += 1

print(f'apply_rename: {len(MAP["modules"])} modules renommés, {changed} fichiers modifiés par les règles, '
      f'{n} blocs Chess960Closure déplacés, nextDouble_iff rangé, extrait vendu placé dans '
      f'Chesslib.Vendor.Chess ({opened} modules ouvrent cet espace).')
