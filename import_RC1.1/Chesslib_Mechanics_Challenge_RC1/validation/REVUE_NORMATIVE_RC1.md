# Revue normative de clôture — RC1, 3 décembre 2026

Référentiel : FIDE Laws of Chess applicables au 1er janvier 2023, https://handbook.fide.com/chapter/E012023 (texte anglais authentique consulté le 3 décembre 2026). La matrice `AUDIT_FIDE_2023_v0.18.md` et la revue v0.19 restent les documents historiques ; cette note les complète sans modifier les règles.

| Question | Conclusion technique | Réserve |
|---|---|---|
| Art. 1–3 et II.2 — géométrie, matériel, déplacements, légalité | Noyau inchangé ; preuve de cardinalité et invariants, générateurs corrects et complets relativement au modèle | Cohérence interne et tests ne valent pas certification FIDE externe |
| Art. 3.10.3 — accessibilité | Les trajectoires abstraites de coups satisfaisant l'article 3 sont distinctes de `GameHistory`, qui applique les arrêts intrinsèques | Pas d'équivalence démontrée entre accessibilité abstraite et possibilité d'une partie effective |
| Art. 5.2.2, 5.1.2, 6.9 — mat possible | `MatePossible` quantifie sur la fermeture réflexive-transitive de `LegalStep`; `DeadPosition` exclut les deux couleurs. Mat et pat ne permettent aucune sortie, et le caractère mort est préservé | Une trajectoire abstraite ne tient pas compte des seuils automatiques de 9.6. Si l'interprétation normative exige un témoin avant ces seuils, il faut une notion historique distincte ; aucune équivalence des deux notions n'est prouvée. Le certificat négatif abstrait est suffisant pour exclure également une trajectoire respectant les arrêts. |
| Art. 9.2.3 — possibilités des deux couleurs | `opposite_moves` et `opposite_moves960` montrent que l'identité conserve les possibilités de la couleur hors trait dans la projection `oppositeView` (trait inversé, double pas effacé). Les possibilités du trait effectif sont déjà équivalentes. Les droits restent explicites, même lorsqu'un roque est provisoirement impossible. | La projection est hypothétique, pas une transition légale ; l'identification de cette convention au texte FIDE est une interprétation documentée, à faire relire indépendamment. |
| Art. 3.8.2, II.3 — roque | Destinations et corridors vérifiés ; équivalence entre orthodoxe et Chess960 aux origines standard ; 1484 décisions comparées avec l'oracle v0.19 | La convention d'occupation de transit (`KingPathSafe`) suit python-chess. Les directives précisent les destinations et cases vacantes mais pas une sémantique complète des plateaux intermédiaires. Pas de preuve normative indépendante de cette convention. |
| Art. 9.3 et 9.6 — seuils | Seuils et priorité du mat, arrêt de `GameHistory`, compteurs et répétitions démontrés ; validation empirique de référence | Réclamations, horloge, décisions humaines hors périmètre. |

## Décision de livraison

RC1 = version candidate à la revue, pas version 1.0 qualifiée. G-FIDE reste ouverte pour la relecture indépendante, particulièrement les deux conventions ci-dessus. Ne pas étendre le projet à un solveur de positions mortes, à la théorie des stratégies ou aux règles de compétition. Toute correction ultérieure doit être motivée par un écart normatif ou une défaillance vérifiée.
