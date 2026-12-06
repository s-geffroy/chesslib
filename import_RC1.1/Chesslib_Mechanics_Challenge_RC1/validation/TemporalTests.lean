import Article9Candidate

/-! Cas limites de l'article 9 : contrôles complémentaires, distincts du module de production. -/
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article9 Chesslib.M00.ArticleOneTwo
open Classical
noncomputable section

-- Les seuils portent sur les demi-coups, non sur le nombre de tours complets.
example : ¬ FiftyMoveGround 99 := by unfold FiftyMoveGround; decide
example : FiftyMoveGround 100 := by unfold FiftyMoveGround; decide
example : ¬ SeventyFiveMoveGround 149 := by unfold SeventyFiveMoveGround; decide
example : SeventyFiveMoveGround 150 := by unfold SeventyFiveMoveGround; decide

-- Les listes synthétiques ci-dessous vérifient le comptage, pas leur accessibilité.
example (s : State) : ¬ Threefold [s,s] s := by
  simp [Threefold, occurrences, repetition_refl]
example (s : State) : Threefold [s,s,s] s := by
  simp [Threefold, occurrences, repetition_refl]
example (s : State) : ¬ Fivefold [s,s,s,s] s := by
  simp [Fivefold, occurrences, repetition_refl]
example (s : State) : Fivefold [s,s,s,s,s] s := by
  simp [Fivefold, occurrences, repetition_refl]

-- Après e2-e4, le dernier double pas existe ; aucun pion noir ne peut pourtant
-- prendre en passant. Comparer avec une copie sans métadonnée ne change rien.
example : RepetitionEquivalent afterE2E4 {afterE2E4 with previousDouble := none} := by
  apply unavailable_ep_repetition
  intro src dst h
  obtain ⟨next, hn⟩ := h
  have hm := hn.2.1
  generalize hb : next.board = b at hm
  cases hm with
  | enPassant hp hw =>
    obtain ⟨d,hd,_,hv,_,_,_,_,_,hsrow,_⟩ := hw
    have hd' : d = ⟨.white,(6,4),(4,4)⟩ := (Option.some.inj hd).symm
    subst d
    have hv' : _ = ((4,4) : Square) := hv.symm
    subst_vars
    have hp' : ∀ c : Fin 8, afterE2E4.board (4,c) ≠ some ⟨.black,.pawn⟩ := by decide
    rcases src with ⟨r,c⟩
    change r = (4 : Fin 8) at hsrow
    subst r
    exact hp' c hp

-- Le pion e5 cloué possède un témoin géométrique d'en passant mais aucun
-- en passant légal ; seule l'égalité des possibilités légales importe.
example : RepetitionEquivalent epPinnedState {epPinnedState with previousDouble := none} := by
  apply unavailable_ep_repetition
  intro src dst h
  obtain ⟨next, hn⟩ := h
  have hm := hn.2.1
  generalize hb : next.board = b at hm
  cases hm with
  | enPassant hp hw =>
    obtain ⟨d,hd,_,hv,_,_,_,_,_,_,_,htcol,hpc,_⟩ := hw
    have hd' : d = ⟨.black,(1,3),(3,3)⟩ := (Option.some.inj hd).symm
    subst d
    have hv' : _ = ((3,3) : Square) := hv.symm
    subst_vars
    have hs : ∀ q : Square, epPinnedState.board q = some ⟨.white,.pawn⟩ → q = (3,4) := by decide
    have hs' := hs src hp
    subst src
    have ht : ∀ q : Square, q.2 = (3 : Fin 8) → PawnControl (forward .white) (3,4) q → q = (2,3) := by unfold PawnControl; decide
    have ht' := ht dst htcol hpc
    subst dst
    exact ep_pinned_illegal ⟨next,hn⟩

-- Une remise à zéro ne peut satisfaire la condition prospective des 50 coups.
example (s : State) (src dst : Square) (n : Nat) : ¬ ProspectiveFifty s (.enPassant src dst) n := by
  rw [prospective_fifty_iff]
  simp [Zeroing]
end
