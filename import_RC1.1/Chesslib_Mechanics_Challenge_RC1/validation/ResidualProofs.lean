import RepetitionProofs

/-! # Clôture de trois obligations résiduelles (v0.15)
Preuves auxiliaires de qualification ; les huit modules de production restent inchangés. -/

open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.ArticleOneThreeV026
open Chesslib.M00.Chess960
namespace Chesslib.M00.ResidualProofs

/-- Pour les coups autres que le roque, les effets matériels et la mémoire
 du double pas sont identiques dans les deux variantes. Les droits orthodoxes
 auxiliaires ne sont pas assimilés aux droits Chess960. -/
theorem noncastle_to_orthodox {p q : Chess960.Position} {m : Move}
    (hn : ∀ w, m ≠ .castle w) (h : LegalStep960 p m q) :
    ∃ t : State, LegalStep p.state m t ∧ t.board = q.state.board ∧
      t.turn = q.state.turn ∧ t.previousDouble = q.state.previousDouble := by
  let t : State := { q.state with rights := fun c w => p.state.rights c w ∧ ¬ LeavesHome p.state m c w }
  refine ⟨t, ?_, rfl, rfl, rfl⟩
  cases m with
  | castle w => exact (hn w rfl).elim
  | ordinary s d o =>
    exact ⟨h.1,h.2.1,h.2.2.1,h.2.2.2.1,h.2.2.2.2.1,fun _ _ => Iff.rfl,h.2.2.2.2.2.2⟩
  | enPassant s d =>
    exact ⟨h.1,h.2.1,h.2.2.1,h.2.2.2.1,h.2.2.2.2.1,fun _ _ => Iff.rfl,h.2.2.2.2.2.2.2⟩

/-- Invariance du domaine Chess960 sur un coup légal, sans garde de sortie. -/
theorem legal960_preserves_localDomain {p q : Chess960.Position} {m : Move}
    (hp : LocalDomain960 p) (h : LegalStep960 p m q) : LocalDomain960 q := by
  have ho := legal960_origin h
  have hord : ∀ c, (q.origin c).left < (q.origin c).king ∧ (q.origin c).king < (q.origin c).right := by
    rw [ho]; exact hp.2.2.2.2.1
  have hrights := legal960_rightsCoherent hp.2.2.2.2.2.1 h
  by_cases hn : ∀ w, m ≠ .castle w
  · obtain ⟨t, ht, hb, hturn, hd⟩ := noncastle_to_orthodox hn h
    refine ⟨?_,?_,?_,?_,hord,hrights,?_⟩
    · rw [← hb]; exact ht.2.2.1
    · rw [← hb,← hturn,ht.2.2.2.2.1,other_other]; exact ht.2.2.2.1
    · rw [← hb]; exact material_preserves_pawnRanks hp.2.2.1 ht.2.1
    · intro c; rw [← hb]; exact material_preserves_budget ht.2.1 c (hp.2.2.2.1 c)
    · intro d hprev
      have hdc := legal_preserves_double ht d (hd.trans hprev)
      simpa only [hb,hturn] using hdc
  · push_neg at hn
    obtain ⟨w,rfl⟩ := hn
    change CastleStep p q w at h
    have ha := h.1
    change _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ at ha
    refine ⟨?_,?_,?_,?_,hord,hrights,?_⟩
    · rw [h.2.2.1]
      exact castle_board_preserves_kings ha.2.2.2.1 ha.2.2.2.2.1 ha.2.2.2.2.2.1 ha.2.2.2.2.2.2.1
    · rw [h.2.2.1,h.2.2.2.1,other_other]
      exact ha.2.2.2.2.2.2.2.2.2
    · rw [h.2.2.1]
      unfold CastleBoard Strip
      apply pawnRank_put_nonpawn
      · apply pawnRank_put_nonpawn
        · apply pawnRank_put_nonpawn
          · apply pawnRank_put_nonpawn hp.2.2.1
            intro c hh; cases hh
          · intro c hh; cases hh
        · intro c hh; cases hh
      · intro c hh; cases hh
    · intro c; rw [h.2.2.1]
      exact castle_board_preserves_budget ha.1 ha.2.1 ha.2.2.2.2.1 ha.2.2.2.2.2.1 ha.2.2.2.2.2.2.1 c (hp.2.2.2.1 c)
    · intro d hd; rw [h.2.2.2.2.1] at hd; contradiction

/-- Conservation sur toute trajectoire, quelle que soit sa longueur. -/
theorem reachable960_localDomain {p q : Chess960.Position} (h : Reachable960 p q)
    (hp : LocalDomain960 p) : LocalDomain960 q := by
  induction h with
  | refl => exact hp
  | tail _ hstep ih => obtain ⟨m,hm⟩ := hstep; exact legal960_preserves_localDomain ih hm

end Chesslib.M00.ResidualProofs

open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Oracle Chesslib.M00.OracleMoves Chesslib.M00.TransitionProofs
namespace Chesslib.M00.ResidualProofs

/-- Les blocs indexés sont disjoints lorsque chaque élément porte son indice. -/
theorem nodup_flatMap_key {α β : Type} {l : List α} {f : α → List β} (key : β → α)
    (hl : l.Nodup) (hf : ∀ a ∈ l, (f a).Nodup)
    (hk : ∀ a ∈ l, ∀ b ∈ f a, key b = a) : (l.flatMap f).Nodup := by
  apply List.nodup_flatMap.mpr
  refine ⟨hf, ?_⟩
  apply hl.imp_of_mem
  intro a b ha hb hn
  intro x hx hy
  exact hn ((hk a ha x hx).symm.trans (hk b hb x hy))

/-- L'énumération des cases est sans doublon. -/
theorem allSquares_nodup : allSquares.Nodup := by
  unfold allSquares
  apply nodup_flatMap_key Prod.fst (List.nodup_finRange 8)
  · intro r _; apply List.Nodup.map _ (List.nodup_finRange 8)
    intro a b h; exact congrArg Prod.snd h
  · intro r _ s hs; obtain ⟨c,_,rfl⟩ := List.mem_map.mp hs; rfl

private def srcKey : Move → Square
  | .ordinary s _ _ | .enPassant s _ => s
  | .castle _ => (0,0)
private def dstKey : Move → Square
  | .ordinary _ t _ | .enPassant _ t => t
  | .castle _ => (0,0)
private def noncastle : Move → Prop
  | .castle _ => False
  | _ => True

/-- Bloc d'une paire de cases : un coup par choix de promotion, et au plus
 une prise en passant. Les constructeurs distincts ne peuvent se confondre. -/
def pairMoves (i : Input) (p : PieceView) (s t : Square) : List Move :=
  let qs : List (Option Promotion) := if p.kind = .pawn ∧ t.1 = pawnEnd p.color then
    [some .queen,some .rook,some .bishop,some .knight] else [none]
  let ordinary := qs.map fun q => Move.ordinary s t q
  if p.kind = .pawn && i.prev.isSome then Move.enPassant s t :: ordinary else ordinary

theorem pairMoves_nodup (i : Input) (p : PieceView) (s t : Square) : (pairMoves i p s t).Nodup := by
  unfold pairMoves
  split <;> split <;> simp [List.nodup_cons]

theorem pairMoves_keys (i : Input) (p : PieceView) (s t : Square) (m : Move)
    (hm : m ∈ pairMoves i p s t) : srcKey m = s ∧ dstKey m = t ∧ noncastle m := by
  unfold pairMoves at hm
  split at hm <;> split at hm <;> simp at hm <;> (first | subst m | skip) <;> (first | (rcases hm with rfl|rfl|rfl|rfl|rfl) | skip) <;> simp [srcKey,dstKey,noncastle]

def sourceMoves (i : Input) (s : Square) : List Move :=
  match i.board s with
  | some p => if p.color = i.turn then allSquares.flatMap (pairMoves i p s) else []
  | none => []

theorem sourceMoves_nodup (i : Input) (s : Square) : (sourceMoves i s).Nodup := by
  unfold sourceMoves
  split
  · split
    · apply nodup_flatMap_key dstKey allSquares_nodup
      · intro t _; apply pairMoves_nodup
      · intro t _ m hm; exact (pairMoves_keys _ _ _ _ _ hm).2.1
    · simp
  · simp

theorem sourceMoves_keys (i : Input) (s : Square) (m : Move) (hm : m ∈ sourceMoves i s) :
    srcKey m = s ∧ noncastle m := by
  unfold sourceMoves at hm
  split at hm
  · split at hm
    · obtain ⟨t,_,ht⟩ := List.mem_flatMap.mp hm
      have h := pairMoves_keys _ _ _ _ _ ht
      exact ⟨h.1,h.2.2⟩
    · simp at hm
  · simp at hm

/-- Absence de doublons dans la liste originale, sans opération de déduplication. -/
theorem candidates_nodup (i : Input) : (candidates i).Nodup := by
  change ((allSquares.flatMap (sourceMoves i)) ++ [Move.castle .short,Move.castle .long]).Nodup
  apply List.nodup_append.mpr
  refine ⟨?_,by decide,?_⟩
  · apply nodup_flatMap_key srcKey allSquares_nodup
    · intro s _; exact sourceMoves_nodup i s
    · intro s _ m hm; exact (sourceMoves_keys i s m hm).1
  · intro m hm hc
    obtain ⟨s,_,hs⟩ := List.mem_flatMap.mp hm
    have hn := (sourceMoves_keys i s m hs).2
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hc
    rcases hc with rfl|rfl <;> exact hn

/-- Le filtrage de légalité conserve l'absence de doublons. -/
theorem legalMoves_nodup (i : Input) : (legalMoves i).Nodup :=
  List.Nodup.filter _ (candidates_nodup i)
end Chesslib.M00.ResidualProofs

open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Chess960
namespace Chesslib.M00.ResidualProofs

/-- Pour les coups ordinaires, le placement et le trait suffisent à
 déterminer l'existence d'une transition. Les droits et le double pas
 résultants sont calculés, et non supposés identiques. -/
theorem ordinary960_transfer {p q : Chess960.Position} {s t : Square} {o : Option Promotion}
    (hb : p.state.board = q.state.board) (hc : p.state.turn = q.state.turn)
    (h : LegalMove960 p (.ordinary s t o)) : LegalMove960 q (.ordinary s t o) := by
  obtain ⟨n,hn⟩ := h
  let r : Chess960.Position := ⟨⟨n.state.board,other q.state.turn,
    fun c w => q.state.rights c w ∧ s ≠ ks c (q.origin c) ∧ s ≠ rs c (q.origin c) w ∧ t ≠ rs c (q.origin c) w,
    n.state.previousDouble⟩,q.origin⟩
  refine ⟨r,?_,?_,hn.2.2.1,?_,rfl,⟨rfl,fun _ _ => Iff.rfl⟩,?_⟩
  · rw [← hb]; exact hn.1
  · have hm := hn.2.1
    generalize he : n.state.board = b at hm ⊢
    cases hm with
    | ordinary hcol hs hp => rw [hb]; exact MaterialStep.ordinary (hc ▸ hcol) (hb ▸ hs) hp
  · rw [← hc]; exact hn.2.2.2.1
  · have hd := hn.2.2.2.2.2.2
    simpa only [NextDouble,hb,hc] using hd

/-- Un droit actif identifie les deux origines utiles au roque. Les origines
 inactives ne sont pas pertinentes, à condition que l'ordre soit cohérent. -/
theorem castleAllowed_transfer {p q : Chess960.Position} {w : Wing}
    (hb : p.state.board = q.state.board) (hc : p.state.turn = q.state.turn)
    (hr : SameRights960 p q)
    (hq : ∀ c, (q.origin c).left < (q.origin c).king ∧ (q.origin c).king < (q.origin c).right)
    (h : CastleAllowed p w) : CastleAllowed q w := by
  have hright := h.2.2.1
  obtain ⟨hk,ht⟩ := hr.2 p.state.turn w hright
  rw [hc] at hk ht
  have hright' := (hr.1 p.state.turn w).mp hright
  have hpaths := h.2.2.2.2.2.2.1
  have hsafe := h.2.2.2.2.2.2.2
  refine ⟨(hq _).1,(hq _).2,hc ▸ hright',?_,?_,?_,?_,?_⟩
  · rw [← hb]; exact h.2.2.2.1
  · rw [← hb,← hk,← hc]; exact h.2.2.2.2.1
  · rw [← hb,← ht,← hc]; exact h.2.2.2.2.2.1
  · simpa only [PathsClear,hb,hc,hk,ht] using hpaths
  · simpa only [KingPathSafe,CastleBoard,hb,hc,hk,ht] using hsafe

/-- L'existence du roque est équivalente à ses gardes, sans dépendance
 sur la construction d'un état futur choisi arbitrairement. -/
theorem legalCastle960_iff (p : Chess960.Position) (w : Wing) :
    LegalMove960 p (.castle w) ↔ CastleAllowed p w := by
  constructor
  · rintro ⟨q,h⟩; exact h.1
  · intro h
    let q : Chess960.Position := ⟨⟨CastleBoard p.state.board p.state.turn (p.origin p.state.turn) w,
      other p.state.turn,fun c v => c ≠ p.state.turn ∧ p.state.rights c v,none⟩,p.origin⟩
    exact ⟨q,h,rfl,rfl,rfl,rfl,fun _ _ => Iff.rfl⟩

/-- Identité Chess960 caractérisée par les coups légaux, en conservant
 les droits historiques et la cohérence des origines comme hypothèses. -/
theorem repetition960_same_legal_moves {p q : Chess960.Position}
    (hp : ∀ c, (p.origin c).left < (p.origin c).king ∧ (p.origin c).king < (p.origin c).right)
    (hq : ∀ c, (q.origin c).left < (q.origin c).king ∧ (q.origin c).king < (q.origin c).right)
    (h : RepetitionEquivalent960 p q) (m : Move) :
    LegalMove960 p m ↔ LegalMove960 q m := by
  have hs := repetition960_symm h
  cases m with
  | ordinary s t o => exact ⟨ordinary960_transfer h.1 h.2.1,ordinary960_transfer hs.1 hs.2.1⟩
  | enPassant s t => exact h.2.2.2 s t
  | castle w =>
    rw [legalCastle960_iff,legalCastle960_iff]
    exact ⟨castleAllowed_transfer h.1 h.2.1 h.2.2.1 hq,castleAllowed_transfer hs.1 hs.2.1 hs.2.2.1 hp⟩

theorem repetition960_iff_same_moves {p q : Chess960.Position}
    (hp : LocalDomain960 p) (hq : LocalDomain960 q) :
    RepetitionEquivalent960 p q ↔ p.state.board = q.state.board ∧ p.state.turn = q.state.turn ∧
      SameRights960 p q ∧ (∀ m, LegalMove960 p m ↔ LegalMove960 q m) := by
  constructor
  · intro h; exact ⟨h.1,h.2.1,h.2.2.1,repetition960_same_legal_moves hp.2.2.2.2.1 hq.2.2.2.2.1 h⟩
  · rintro ⟨hb,hc,hr,hm⟩; exact ⟨hb,hc,hr,fun s t => hm (.enPassant s t)⟩
end Chesslib.M00.ResidualProofs

namespace Chesslib.M00.ResidualProofs
#print axioms noncastle_to_orthodox
#print axioms legal960_preserves_localDomain
#print axioms reachable960_localDomain
#print axioms nodup_flatMap_key
#print axioms allSquares_nodup
#print axioms pairMoves_nodup
#print axioms pairMoves_keys
#print axioms sourceMoves_nodup
#print axioms sourceMoves_keys
#print axioms candidates_nodup
#print axioms legalMoves_nodup
#print axioms ordinary960_transfer
#print axioms castleAllowed_transfer
#print axioms legalCastle960_iff
#print axioms repetition960_same_legal_moves
#print axioms repetition960_iff_same_moves
end Chesslib.M00.ResidualProofs
