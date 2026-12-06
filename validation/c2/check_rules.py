#!/usr/bin/env python3
"""Vérifie que `source_rules` (sous-chaînes, pour CompareSources) et `text_rules` (regex)
donnent le même texte sur toutes les sources RC1.1 comparées et sur les tests RC1.1 rejoués."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
M = json.loads((ROOT / 'validation/c2/rename_map.json').read_text())
RC = ROOT / 'import_RC1.1/Chesslib_Mechanics_Challenge_RC1'
files = sorted(RC.glob('Lean/*.lean')) + sorted(RC.glob('validation/*.lean')) + [RC / 'vendor/Chess.lean/Chess/Basic.lean']
bad = 0
for f in files:
    t = f.read_text()
    a = t
    for p, r in M['text_rules']:
        a = re.sub(p, r, a)
    b = t
    for o, n in M['source_rules']:
        b = b.replace(o, n)
    # Les deux dernières règles regex (ajoutées à l'étape 3) ne concernent pas les sources de bibliothèque ;
    # on compare donc aussi en les appliquant à b.
    for p, r in M['text_rules'][-2:]:
        b = re.sub(p, r, b)
    if a != b:
        bad += 1
        print('DIFFÉRENT', f.relative_to(ROOT))
print(f'CHECK_RULES fichiers={len(files)} différents={bad}')
sys.exit(1 if bad else 0)
