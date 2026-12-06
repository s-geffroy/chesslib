#!/usr/bin/env python3
"""Renommage C2, étape 3 : applique `text_rules` de `rename_map.json` aux outils de validation.

Cibles : `validation/*.lean` (sauf `CompareSources.lean` et `DeclarationFingerprint.lean`,
adaptés à la main parce qu'ils manipulent les anciens noms volontairement),
`validation/games/**/*.lean`, `validation/games/*.py`, `validation/python_rc1.1/*.py`
(sauf `replay_rc11.py`, adapté à la main). Les fichiers Lean qui utilisent un nom de
l'extrait vendu ouvrent `Chesslib.Vendor.Chess` après leurs imports.
"""
import json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
M = json.loads((ROOT / 'validation/c2/rename_map.json').read_text())
RULES = [(re.compile(p), r) for p, r in M['text_rules']]
VENDOR = re.compile(r'\b(Side|Piece|Position|Coords|Squares|game_start)\b')
SKIP = {'validation/CompareSources.lean', 'validation/DeclarationFingerprint.lean',
        'validation/python_rc1.1/replay_rc11.py'}

V = ROOT / 'validation'
targets = (sorted(V.glob('*.lean')) + sorted((V / 'games').rglob('*.lean')) +
           sorted((V / 'games').glob('*.py')) + sorted((V / 'python_rc1.1').glob('*.py')))
changed, opened = [], []
for f in targets:
    rel = str(f.relative_to(ROOT))
    if rel in SKIP:
        continue
    t = f.read_text()
    u = t
    for p, r in RULES:
        u = p.sub(r, u)
    if f.suffix == '.lean' and VENDOR.search(u) and 'open Chesslib.Vendor.Chess' not in u:
        lines = u.split('\n')
        imports = [i for i, l in enumerate(lines) if l.startswith('import ')]
        if imports:
            lines.insert(imports[-1] + 1, 'open Chesslib.Vendor.Chess')
            u = '\n'.join(lines)
            opened.append(rel)
    if u != t:
        f.write_text(u)
        changed.append(rel)
print(f'apply_rename_tools: {len(changed)} fichiers modifiés ; ouverture de Chesslib.Vendor.Chess : {opened}')
