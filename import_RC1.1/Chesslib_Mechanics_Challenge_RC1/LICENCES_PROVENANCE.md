# Licences et provenance — RC1

Inventaire des textes effectivement lus dans les archives verrouillées. Voir `validation/licences_RC1.json` pour leurs empreintes SHA-256. Aucune licence globale pour le code original Chesslib n’est décidée sans accord explicite. La livraison privée ne constitue pas une autorisation générale de redistribution.

| Archive | Licence principale relevée |
|---|---|
| `Chess.lean-main.zip` | Apache-2.0 (`Chess.lean-main/LICENSE`) |
| `mathlib4-4.15.0 (1).zip` | Apache-2.0 (`mathlib4-4.15.0/LICENSE`) |
| `python-chess-1.11.2.zip` | GPL-3.0 (`python-chess-1.11.2/LICENSE.txt`) |
| `LeanSearchClient-003ff459cdd85de551f4dcf95cdfeefe10f20531.zip` | Apache-2.0 (`LeanSearchClient-003ff459cdd85de551f4dcf95cdfeefe10f20531/LICENSE`) |
| `ProofWidgets4-2b000e02d50394af68cfb4770a291113d94801b5.zip` | Apache-2.0 (`ProofWidgets4-2b000e02d50394af68cfb4770a291113d94801b5/LICENSE`) |
| `aesop-2689851f387bb2cef351e6825fe94a56a304ca13.zip` | Apache-2.0 (`aesop-2689851f387bb2cef351e6825fe94a56a304ca13/LICENSE`) |
| `batteries-e8dc5fc16c625fc4fe08f42d625523275ddbbb4b.zip` | Apache-2.0 (`batteries-e8dc5fc16c625fc4fe08f42d625523275ddbbb4b/LICENSE`) |
| `import-graph-9a0b533c2fbd6195df067630be18e11e4349051c.zip` | Apache-2.0 (`import-graph-9a0b533c2fbd6195df067630be18e11e4349051c/LICENSE`) |
| `lean4-cli-0c8ea32a15a4f74143e4e1e107ba2c412adb90fd.zip` | MIT (`lean4-cli-0c8ea32a15a4f74143e4e1e107ba2c412adb90fd/LICENSE`) |
| `plausible-2c57364ef83406ea86d0f78ce3e342079a2fece5.zip` | Apache-2.0 (`plausible-2c57364ef83406ea86d0f78ce3e342079a2fece5/LICENSE`) |
| `quote4-f0c584bcb14c5adfb53079781eeea75b26ebbd32.zip` | Apache-2.0 (`quote4-f0c584bcb14c5adfb53079781eeea75b26ebbd32/LICENSE`) |
| `lean-4.15.0-linux.tar.zst` | Apache-2.0 (LICENSE) / notices tierces (LICENSES) (`LICENSE`) |
| `lean-4.15.0-linux.tar.zst` | Apache-2.0 (LICENSE) / notices tierces (LICENSES) (`LICENSES`) |

Le fournisseur Chess.lean est inclus avec son fichier LICENSE intact. Mathlib, ses dépendances et les binaires Lean ne sont pas redistribués dans ce ZIP. Les notices complémentaires des archives restent applicables. python-chess (texte GPL version 3 ; vérifier les en-têtes pour la clause « ou ultérieure ») reste un oracle externe ; aucun code Python de cette bibliothèque n’est incorporé au noyau Lean. Les fichiers JS ProofWidgets sont extraits de la release verrouillée à l’installation locale ; les notices de ses dépendances tierces sont à vérifier avant toute redistribution de ces fichiers. Aucun inventaire juridique exhaustif des dépendances npm n’est revendiqué.


## Complément RC1.1

Les sources vendues restent intactes, y compris les exemples upstream comportant des `sorry` qui ne sont pas importés par les deux bibliothèques. Le graphe public et Chess.Basic font l’objet de l’audit par module ; ne pas généraliser à tous les fichiers vendus. Aucune licence globale du code original n’est adoptée. Voir `PUBLICATION_GITHUB.md` pour les contrôles avant diffusion.
