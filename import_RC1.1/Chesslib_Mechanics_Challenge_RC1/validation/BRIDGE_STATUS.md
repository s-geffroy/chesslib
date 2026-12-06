> **Archive historique v0.13 — non normative pour RC1.1.** Les obligations 1–5 ci-dessous ont été traitées aux v0.14–v0.15 ; voir `TransitionProofs.lean`, `RepetitionProofs.lean`, `ResidualProofs.lean` et le rapport de challenge.

# Qualification de la correspondance exécutable v0.13

Sept nouveaux théorèmes compilés et audités (hors production) : quatre équivalences des droits calculés, redondance des gardes finales Chess960, équivalence du test de remise à zéro, égalité du compteur calculé avec nextQuiet. Les 251 théorèmes de production sont inchangés. L'audit AxiomCheck a été exécuté après reconstruction ; 251 commandes #print axioms, aucune occurrence de sorryAx.

## Obligations ouvertes

1. `effect i m = some b ↔ MaterialStep i.state m b` en orthodoxe. Décomposer par constructeur ; réutiliser enemy_iff, ep_iff, promote_iff. Pour le sens réciproque, l'égalité board src = some p provient de OrdinaryShape ; pour EP, l'unicité de previousDouble fixe la victime.
2. Correspondance de `legalEffect` avec la sécurité et l'unicité ; définir la transition calculée complète via nextRights et nextDouble ; prouver la relation LegalStep pour l'état construit et réciproquement (extensionalité des champs Prop pour les droits).
3. Chess960 : branches ordinaire et EP réutilisent MaterialStep. Roque : CastleAllowed correspond aux gardes de effect ; `castle_allowed_final_guards` justifie la redondance de safeFinal. `rights_960_castle` aligne la conjonction des droits, et l'origine reste immuable.
4. Complétude de `candidates` : allSquares contient toutes les cases, branche source imposée par OrdinaryShape ou EpWitness, choix de promotion caractérisés par PromotionResult, deux ailes systématiquement énumérées. Prouver séparément absence de doublons et correspondance de la liste de transitions, pas seulement les noms UCI.
5. Répétitions : définir clé calculable à partir du plateau, trait, droits (origines pertinentes seulement) et ensemble effectif des EP ; la prouver équivalente à RepetitionEquivalent et RepetitionEquivalent960, puis comparer les comptages sur des historiques. L'oracle de compteur v0.13 ne vérifie PAS ce point.
6. Certificats terminaux et autres obligations antérieures inchangées.
