#!/usr/bin/env python3
"""Rejeu des tests autonomes et des fichiers d'oracle générés de RC1.1 contre le
portage Lean 4.35.0, par la seule interface publique `lean --json` (C5, 2026-12-04).

Remplace les rejeux internes `ReplayStandaloneTests.lean`, `ReplayControls.lean`,
`ReplayMoves.lean`, `ReplayOracles.lean`, qui reposaient sur l'API interne
`IO.processCommands`. Chaque fichier d'origine de l'archive est recopié dans
`--out` ; ses lignes `import` sont réécrites vers le module porté
correspondant (table IMPORTS) et, depuis le renommage C2 (2026-12-06), les règles
textuelles `text_rules` de `validation/c2/rename_map.json` sont appliquées au reste du
texte (anciens noms -> nouveaux noms, rien d'autre). Le fichier est élaboré par un processus `lean`
séparé ; les messages JSON (sévérité, texte) sont analysés.

- Tests autonomes : erreurs, avertissements, audits `#print axioms` et axiomes
  hors {propext, Classical.choice, Quot.sound}.
- Fichiers générés : lignes produites comparées en multiensemble aux sorties
  brutes de référence de l'archive.
- Contrôle négatif : une preuve fausse doit produire exactement une erreur.

Usage (depuis la racine du projet) :
  lake env python3 -I -B validation/python_rc1.1/replay_rc11.py --lean "$(lean --print-prefix)/bin/lean" --out DOSSIER
Code de sortie 0 si et seulement si tous les contrôles sont conformes.
"""
import argparse, collections, json, re, subprocess, sys
from pathlib import Path

RC11 = Path('import_RC1.1/Chesslib_Mechanics_Challenge_RC1/validation')
IMPORTS = {
    'Mechanics': 'Chesslib.Mechanics',
    'MechanicsQualified': 'Chesslib.MechanicsQualified',
    'Article5Candidate': 'Chesslib.Mechanics.Article5',
    'Article9Candidate': 'Chesslib.Mechanics.Article9',
    'ArticleOneTwoCandidate': 'Chesslib.Mechanics.Article2',
    'OraclePrelude': 'Chesslib.Validation.OraclePrelude',
    'OracleMoves': 'Chesslib.Validation.OracleMoves',
    'OracleHistoryCounter': 'Chesslib.Validation.OracleHistoryCounter',
}
# Renommage C2 : table unique de correspondance des noms.
RENAME = [(re.compile(p), r) for p, r in json.loads(
    Path('validation/c2/rename_map.json').read_text())['text_rules']]
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
STANDALONE = ['AxiomCheck.lean', 'TemporalTests.lean', 'TerminalTests.lean',
              'PublicAPITest.lean', 'Quickstart.lean']
GENERATED = [('controls', 'OracleGenerated.lean', 'oracle_lean_raw.txt'),
             ('moves', 'MoveOracleGenerated.lean', 'move_lean_raw.txt'),
             ('counter', 'HistoryCounterGenerated.lean', 'history_counter_raw.txt'),
             ('castle', 'CastleOracleGenerated.lean', 'castle_raw.txt')]


def port(text):
    """Réécrit les lignes `import X` ; échoue sur un import inconnu. Applique ensuite les
    règles de renommage C2 aux autres lignes."""
    out = []
    for line in text.split('\n'):
        if line.startswith('import '):
            mods = line.split()[1:]
            missing = [m for m in mods if m not in IMPORTS]
            if missing:
                raise SystemExit(f'Import sans correspondance : {missing}')
            line = 'import ' + ' '.join(IMPORTS[m] for m in mods)
        else:
            for p, r in RENAME:
                line = p.sub(r, line)
        out.append(line)
    return '\n'.join(out)


def elaborate(lean, path):
    r = subprocess.run([lean, '--json', str(path)], text=True,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    msgs = []
    for line in r.stdout.splitlines():
        try:
            msgs.append(json.loads(line))
        except json.JSONDecodeError:
            # Sortie hors message (ex. panique) : traitée comme une erreur.
            msgs.append({'severity': 'error', 'data': 'NON-JSON ' + line})
    path.with_suffix('.json.log').write_text(r.stdout)
    return r.returncode, msgs


def axioms_in(s):
    m = re.search(r'depends on axioms: \[([^\]]*)\]', s)
    return [a.strip() for a in m.group(1).split(',')] if m else []


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--lean', required=True)
    ap.add_argument('--out', type=Path, required=True)
    a = ap.parse_args()
    a.out.mkdir(parents=True, exist_ok=True)
    ok = True

    # Contrôle négatif : le mécanisme doit signaler une preuve fausse.
    neg = a.out / 'NegativeControl.lean'
    neg.write_text('import Chesslib.Mechanics\nexample : (1 : Nat) = 2 := rfl\n')
    rc, msgs = elaborate(a.lean, neg)
    n = sum(m['severity'] == 'error' for m in msgs)
    print(f'NEGATIVE_CONTROL exit={rc} errors={n} (attendu : exit≠0, 1 erreur)')
    ok &= rc != 0 and n == 1

    for name in STANDALONE:
        f = a.out / name
        f.write_text(port((RC11 / name).read_text()))
        rc, msgs = elaborate(a.lean, f)
        err = [m for m in msgs if m['severity'] == 'error']
        warn = [m for m in msgs if m['severity'] == 'warning']
        audits = [m for m in msgs if m['severity'] == 'information' and
                  ('depends on axioms' in m['data'] or 'does not depend on any axioms' in m['data'])]
        bad = [(x, m['data'][:120]) for m in audits for x in axioms_in(m['data']) if x not in ALLOWED]
        sorry = [m for m in msgs if 'sorryAx' in m['data']]
        print(f'REPLAY {name} exit={rc} errors={len(err)} warnings={len(warn)} '
              f'axiom_audits={len(audits)} violations={len(bad)} sorryAx={len(sorry)}')
        for m in err[:3]:
            print('  ERROR', m['data'][:200].replace('\n', ' '))
        for x in bad[:3]:
            print('  AXIOM', x)
        ok &= rc == 0 and not err and not warn and not bad and not sorry

    for label, gen, raw in GENERATED:
        f = a.out / gen
        f.write_text(port((RC11 / gen).read_text()))
        rc, msgs = elaborate(a.lean, f)
        err = [m for m in msgs if m['severity'] == 'error']
        got = [l.strip() for m in msgs if m['severity'] == 'information'
               for l in m['data'].split('\n') if l.strip()]
        ref = [l.strip() for l in (RC11 / raw).read_text().split('\n') if l.strip()]
        g, r = collections.Counter(got), collections.Counter(ref)
        same = g == r
        print(f'REPLAY {label} ({gen}) exit={rc} produced={len(got)} reference={len(ref)} '
              f'identical={str(same).lower()} missing={sum((r - g).values())} '
              f'extra={sum((g - r).values())} errors={len(err)}')
        for m in err[:3]:
            print('  ERROR', m['data'][:200].replace('\n', ' '))
        ok &= rc == 0 and same and not err
        if label == 'controls':
            # Contrôle négatif du comparateur : une référence amputée d'une ligne doit différer.
            detected = collections.Counter(ref[1:]) != g
            print(f'COMPARATOR_NEGATIVE_CONTROL detected={str(detected).lower()} (attendu : true)')
            ok &= detected

    print('REPLAY_RC11_OK' if ok else 'REPLAY_RC11_FAILED')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
