import Article9Candidate

/-! Adaptateur exécutable pour le compteur des demi-coups. L'égalité avec
le compteur mathématique classique est démontrée séparément ; aucune règle
de légalité n'est remplacée par cette fonction. -/
namespace Chesslib.M00.OracleHistoryCounter
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article9

/-- Vrai pour un déplacement de pion ou une capture. Le roque n'est jamais
une capture, y compris en Chess960 si sa notation désigne la tour. -/
def zeroingBool (s : State) : Move → Bool
  | .ordinary src dst _ =>
      (match s.board src with
      | none => false
      | some p => decide (p.kind = .pawn)) || (s.board dst).isSome
  | .enPassant _ _ => true
  | .castle _ => false

theorem zeroingBool_iff (s : State) (m : Move) :
    zeroingBool s m = true ↔ Zeroing s m := by
  cases m with
  | ordinary src dst q =>
    cases hs : s.board src <;> cases ht : s.board dst <;>
      simp [zeroingBool, Zeroing, hs, ht]
  | enPassant src dst => simp [zeroingBool, Zeroing]
  | castle w => simp [zeroingBool, Zeroing]

def quietBool (s : State) (m : Move) (n : Nat) : Nat :=
  if zeroingBool s m then 0 else n + 1

/-- Le compteur calculé est exactement celui de l'article 9, pour tout
état et tout coup représentables (sans hypothèse de légalité). -/
theorem quietBool_eq (s : State) (m : Move) (n : Nat) :
    quietBool s m n = nextQuiet s m n := by
  by_cases h : Zeroing s m
  · have hz := (zeroingBool_iff s m).2 h
    simp [quietBool, hz, nextQuiet, h]
  · have hz : zeroingBool s m = false := by
      cases e : zeroingBool s m with
      | false => rfl
      | true => exact False.elim (h ((zeroingBool_iff s m).1 e))
    simp [quietBool, hz, nextQuiet, h]

#print axioms zeroingBool_iff
#print axioms quietBool_eq
end Chesslib.M00.OracleHistoryCounter
