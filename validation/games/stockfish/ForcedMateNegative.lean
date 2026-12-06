import Chesslib.MechanicsQualified
/-! Contrôles de la chaîne Stockfish → Lean : une proposition fausse est rejetée. -/
open Chesslib Article3 OracleMoves GameCheck FenCheck ForcedMate

def backRank : Input := (fenInput "6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1").getD startInput

/-- Le bon coup (Td8#) est accepté… -/
example : checkStrat .white 1 backRank (.node (.ordinary (7,3) (0,3) none) []) = true := by decide +kernel
/-- … un coup qui ne mate pas (Td7) est refusé… -/
example : checkStrat .white 1 backRank (.node (.ordinary (7,3) (1,3) none) []) = false := by decide +kernel
/-- … même avec plus de coups disponibles, si des réponses de la défense manquent. -/
example : checkStrat .white 2 backRank (.node (.ordinary (7,3) (1,3) none) []) = false := by decide +kernel
/-- Le mauvais camp est refusé. -/
example : checkStrat .black 1 backRank (.node (.ordinary (7,3) (0,3) none) []) = false := by decide +kernel

/-- Un pat n'est pas un mat : Dc7 pat (roi a8, roi b6) est refusé comme « mat en 1 »… -/
example : checkStrat .white 1 ((fenInput "k7/8/1K6/8/8/8/8/2Q5 w - - 0 1").getD startInput)
    (.node (.ordinary (7,2) (1,2) none) []) = false := by decide +kernel
/-- … alors que Dc8# est accepté. -/
example : checkStrat .white 1 ((fenInput "k7/8/1K6/8/8/8/8/2Q5 w - - 0 1").getD startInput)
    (.node (.ordinary (7,2) (0,2) none) []) = true := by decide +kernel

def afterE4 : Input := (GameCheck.play startInput [.ordinary (6,4) (4,4) none]).getD startInput

/-- Absence prouvée de mat en un coup pour les noirs après 1.e4. -/
example : ¬ ForcedMateIn .black 1 afterE4.state :=
  noMateIn1_sound .black afterE4 (by decide +kernel) (by decide +kernel)
