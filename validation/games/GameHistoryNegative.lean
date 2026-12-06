import Chesslib.MechanicsQualified
/-! Contrôles de `Chesslib.Validation.GameHistoryCheck` (article 9), vérifiés par le noyau. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck

/-- Cf3 Cf6 Cg1 Cg8 : un aller-retour des cavaliers. -/
def cycle : List Move := [.ordinary (7,6) (5,5) none, .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none, .ordinary (2,5) (0,6) none]

/-- Après deux cycles, la position initiale est apparue trois fois (9.2). -/
example : (GameHistoryCheck.run h0 (cycle ++ cycle)).map occ = some 3 := by decide +kernel

/-- Après quatre cycles : cinq occurrences, nulle automatique (9.6.1)… -/
example : (GameHistoryCheck.run h0 (cycle ++ cycle ++ cycle ++ cycle)).any autoDrawBool = true := by
  decide +kernel

/-- … et `GameHistory` interdit de poursuivre la partie : le rejeu refuse 9.Cf3. -/
example : (GameHistoryCheck.run h0 (cycle ++ cycle ++ cycle ++ cycle ++
    [.ordinary (7,6) (5,5) none])).isSome = false := by decide +kernel

/-- Prise en passant (9.2.3) : 1.e4 Cf6 2.e5 d5 (exd6 e.p. possible), puis deux allers-retours.
La même disposition revient deux fois sans prise en passant possible : ce n'est
pas la même position que celle après 2...d5 ; on compte 2 occurrences, non 3. -/
def epGame : List Move := [.ordinary (6,4) (4,4) none, .ordinary (0,6) (2,5) none,
  .ordinary (4,4) (3,4) none, .ordinary (1,3) (3,3) none,
  .ordinary (7,6) (5,5) none, .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none, .ordinary (2,2) (0,1) none,
  .ordinary (7,6) (5,5) none, .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none, .ordinary (2,2) (0,1) none]
example : (GameHistoryCheck.run h0 epGame).map occ = some 2 := by decide +kernel

/-- Témoin invalide : une ligne qui ne mate pas ne certifie rien. -/
example : historyBool (fun _ => true) cycle [.ordinary (6,4) (4,4) none] = false := by decide +kernel

/-- Le compteur de demi-coups : 4 coups de cavaliers, puis 1.e4 le remet à zéro. -/
example : (GameHistoryCheck.run h0 cycle).map (·.quiet) = some 4 := by decide +kernel
example : (GameHistoryCheck.run h0 (cycle ++ [.ordinary (6,4) (4,4) none])).map (·.quiet) = some 0 := by
  decide +kernel

open GameSegments in
/-- Découpage (`GameSegments`) : un instantané faux est rejeté — après 1.e4, la position
n'est pas la position initiale. -/
example : segBool initPast 0 [.ordinary (6,4) (4,4) none] [snap startInput] 0 = false := by
  decide +kernel

open GameSegments in
/-- … et le bon instantané est accepté (compteur remis à zéro par le coup de pion). -/
example : segBool initPast 0 [.ordinary (6,4) (4,4) none]
    ((GameCheck.play startInput [.ordinary (6,4) (4,4) none]).toList.map snap) 0 = true := by
  decide +kernel
