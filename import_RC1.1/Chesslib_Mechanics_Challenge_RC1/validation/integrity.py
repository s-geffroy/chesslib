#!/usr/bin/env python3
"""Contrôles de provenance locaux. Ne constitue pas un sandbox ni une signature.
Les reçus détectent les modifications accidentelles entre phases ; une machine
hostile pourrait modifier simultanément le code, les reçus et les journaux.
"""
import hashlib
import json
from pathlib import Path


def digest(p):
    with Path(p).open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def inventory(root, workspace=False):
    """Tous les fichiers sources/config/ressources, hors résultats générés.
    Les JS ProofWidgets sont l'unique exception à l'exclusion de .lake.
    Les chemins symboliques sont refusés (les archives qualifiées n'en ont pas).
    """
    root = Path(root).resolve()
    result = {}
    for p in sorted(root.rglob('*')):
        rel = p.relative_to(root)
        parts = rel.parts
        if '.git' in parts or '__pycache__' in parts:
            continue
        if '.lake' in parts:
            i = parts.index('.lake')
            if parts[i+1:i+3] != ('build', 'js'):
                continue
        if p.is_symlink():
            raise SystemExit(f'Lien symbolique non autorisé dans les entrées : {p}')
        if p.is_file():
            result[rel.as_posix()] = digest(p)
    if not result:
        raise SystemExit(f'Inventaire vide : {root}')
    return result


def compare_inventory(root, expected, label):
    actual = inventory(root)
    if actual != expected:
        diff = sorted(k for k in actual.keys() | expected.keys() if actual.get(k) != expected.get(k))
        raise SystemExit(f'{label} : {len(diff)} entrées différentes : {diff[:8]}')
    return len(actual)


def verify_release(root):
    """Contrôle exact du ZIP décompressé, pas d'un arbre de travail édité."""
    root = Path(root).resolve()
    expected = {}
    for line in (root/'SHA256SUMS').read_text().splitlines():
        h, name = line.split('  ', 1)
        p = Path(name)
        if p.is_absolute() or '..' in p.parts or name == 'SHA256SUMS' or name in expected:
            raise SystemExit(f'Entrée de manifeste invalide : {name}')
        if len(h) != 64 or any(c not in '0123456789abcdef' for c in h):
            raise SystemExit(f'Empreinte invalide : {name}')
        expected[name] = h
    actual = inventory(root)
    actual.pop('SHA256SUMS', None)
    if actual != expected:
        diff = sorted(k for k in actual.keys() | expected.keys() if actual.get(k) != expected.get(k))
        raise SystemExit(f'Archive extraite non conforme : {len(diff)} différences : {diff[:8]}')
    print(f'RELEASE INTEGRITY OK {len(expected)} fichiers')
    return len(expected)


def compare_reference(actual, expected):
    if Path(actual).read_bytes() != Path(expected).read_bytes():
        raise SystemExit(f'Référence différente (octets) : {Path(expected).name}')
    print('REFERENCE EXACTE', Path(expected).name, flush=True)


if __name__ == '__main__':
    import sys
    if len(sys.argv) != 2:
        raise SystemExit('Usage: integrity.py RACINE_RELEASE')
    verify_release(sys.argv[1])
