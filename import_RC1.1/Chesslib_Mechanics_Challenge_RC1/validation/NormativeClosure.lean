import ResidualProofs

/-! # Identité des possibilités des deux couleurs
Pour FIDE 9.2.3, comparer les coups légaux au trait réel et les coups
hypothétiques de l'autre couleur, sans transmettre un droit de prise en
passant à celle-ci. Cette seconde projection ne prétend pas être un état
atteignable ni un changement de trait légal. -/
namespace Chesslib.M00.NormativeClosure
open Chesslib.M00 Article3 Article9 Chess960 ResidualProofs

/-- Projection hypothétique : l'autre couleur, sans mémoire du double pas. -/
def oppositeView (s : State) : State :=
  {s with turn := other s.turn, previousDouble := none}

/-- L'identité de répétition conserve aussi les possibilités de la couleur
hors trait dans cette projection, sans créer de prise en passant fictive. -/
theorem opposite_moves {s t : State} (h : RepetitionEquivalent s t) (m : Move) :
    LegalMove (oppositeView s) m ↔ LegalMove (oppositeView t) m := by
  apply repetition_same_legal_moves
  refine ⟨h.1, congrArg other h.2.1, h.2.2.1, ?_⟩
  intro src dst
  exact ⟨fun hm => (no_double_no_legal_ep rfl src dst hm).elim,
    fun hm => (no_double_no_legal_ep rfl src dst hm).elim⟩

/-- La projection conserve les origines historiques du Chess960. -/
def oppositeView960 (p : Chess960.Position) : Chess960.Position :=
  {p with state := oppositeView p.state}

private theorem opposite_no_ep960 (p : Chess960.Position) (s t : Square) :
    ¬ LegalMove960 (oppositeView960 p) (.enPassant s t) := by
  rintro ⟨q,h⟩
  obtain ⟨x,hx,_,_,_⟩ := noncastle_to_orthodox (fun w h => Move.noConfusion h) h
  exact no_double_no_legal_ep rfl s t ⟨x,hx⟩

/-- L'identité conserve les possibilités de l'autre couleur en Chess960,
avec les origines bien ordonnées exigées par la qualification du roque. -/
theorem opposite_moves960 {p q : Chess960.Position}
    (hp : ∀ c, (p.origin c).left < (p.origin c).king ∧ (p.origin c).king < (p.origin c).right)
    (hq : ∀ c, (q.origin c).left < (q.origin c).king ∧ (q.origin c).king < (q.origin c).right)
    (h : RepetitionEquivalent960 p q) (m : Move) :
    LegalMove960 (oppositeView960 p) m ↔ LegalMove960 (oppositeView960 q) m := by
  apply repetition960_same_legal_moves (p := oppositeView960 p) (q := oppositeView960 q) hp hq
  refine ⟨h.1, congrArg other h.2.1, h.2.2.1, ?_⟩
  intro s t
  exact ⟨fun hm => (opposite_no_ep960 p s t hm).elim,
    fun hm => (opposite_no_ep960 q s t hm).elim⟩

#print axioms opposite_moves
#print axioms opposite_moves960
end Chesslib.M00.NormativeClosure
