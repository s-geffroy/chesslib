# Validation reports / Rapports de validation

*English summary below.*

Rapports de validation de Chesslib, rédigés en français, du portage RC1.1 vers Lean 4.35.0
(2026-12-04) aux pré-releases `1.0.0-rc2` (2026-12-06) et `1.0.0-rc3` (2026-12-11).
Validation réalisée avec l'assistance de Claude Code (Anthropic), sous la supervision de
l'auteur ; chaque résultat repose sur des commandes rejouables (`validation/revalidate.sh`).

| Dossier | Objet |
|---|---|
| `VALIDATION_CLAUDE_CODE_RC1.1.md` | rapport principal : portage, réserves (A, B, C), verdict |
| `logs/` | journaux de la validation initiale du portage |
| `A3/` | rejeu des oracles Python RC1.1 |
| `C1_C3_C4/`, `C5_B4/` | corrections de maintenabilité |
| `GameCheck/`, `GameCheck_extensions/` | validation formelle de parties ; extensions E1–E5 |
| `C2/` | renommage des noms historiques (correspondance, empreintes) |
| `Release_1.0.0-rc2/logs/` | journaux de la revalidation complète de la pré-release (21 contrôles) |
| `Release_1.0.0-rc3/logs/` | journaux de la revalidation complète de `1.0.0-rc3` (24 contrôles) |

Dans le dépôt public, seuls les journaux `logs/`, `Release_1.0.0-rc2/logs/` et
`Release_1.0.0-rc3/logs/` sont inclus. Les journaux bruts des étapes antérieures (`*/logs/`,
`A3/runs/`), cités par les rapports, sont fournis dans l'archive jointe à la release GitHub /
Zenodo `1.0.0-rc2`. Les journaux contiennent les chemins absolus de l'environnement d'origine
(`/workspaces/lean-lite/projects/Chesslib`). Les rapports citent aussi des fichiers de travail
non publiés (`CLAUDE.md`, instructions de projet de l'agent ; notes de continuité
`share-memory/`).

## English summary

Validation reports (in French) from the port of RC1.1 to Lean 4.35.0 to the `1.0.0-rc2` and
`1.0.0-rc3` pre-releases, produced with the assistance of Claude Code (Anthropic) under the
author's supervision; every result is backed by replayable commands
(`validation/revalidate.sh`). The public repository includes only `logs/`,
`Release_1.0.0-rc2/logs/` and `Release_1.0.0-rc3/logs/`; the raw logs of earlier steps are
provided as an archive attached to the `1.0.0-rc2` GitHub / Zenodo release. Logs contain
absolute paths of the original environment; reports mention unpublished working files
(`CLAUDE.md`, `share-memory/` notes).
