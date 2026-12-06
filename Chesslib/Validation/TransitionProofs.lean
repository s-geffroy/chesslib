import Chesslib.Validation.OracleMoves
import Chesslib.Validation.OracleBridge
import Chesslib.Validation.OracleMoveProofs
open Chesslib.Vendor.Chess
open Chesslib Chesslib.Article3 Chesslib.OracleMoves
open Chesslib.Chess960
namespace Chesslib.TransitionProofs

/-- Effet matériel orthodoxe : correction et complétude, sans hypothèse de validité locale. -/
theorem effect_orthodox (i : Input) (hv : i.variant = false) (m : Move) (b : Material) :
    effect i m = some b ↔ MaterialStep i.state m b := by
  constructor
  · intro h
    cases m with
    | ordinary s t q =>
      cases hs : i.board s with
      | none => simp [effect, hs] at h
      | some p =>
        by_cases hp : p.color = i.turn ∧ OrdinaryShape i.board p s t
        · cases hr : promote p t q with
          | none => simp [effect, hs, hp, hr] at h
          | some r =>
            simp [effect, hs, hp, hr] at h
            subst b
            exact MaterialStep.ordinary hp.1 hp.2 ((promote_iff p t q r).mp hr)
        · simp [effect, hs, hp] at h
    | enPassant s t =>
      cases hd : i.prev with
      | none => simp [effect, hd] at h
      | some d =>
        by_cases hp : i.board s = some ⟨i.turn,.pawn⟩ ∧ EpWitness i.state s t d.toSquare
        · simp [effect, hd, hp] at h
          subst b
          exact MaterialStep.enPassant hp.1 hp.2
        · simp [effect, hd, hp] at h
    | castle w =>
      simp only [effect, hv, Bool.false_eq_true, ite_false, Bool.and_eq_true, decide_eq_true_eq] at h
      split at h
      · rename_i hguard
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hguard
        simp at h
        subst b
        exact MaterialStep.castle hguard.1 hguard.2.1 hguard.2.2.1 hguard.2.2.2.1 hguard.2.2.2.2.1 hguard.2.2.2.2.2
      · simp at h
  · intro h
    cases h with
    | ordinary hc hs hp =>
      rename_i s t q p r
      have hr := (promote_iff p t q r).mpr hp
      have hboard : i.board s = some p := hs.2.1
      have hguard : p.color = i.turn ∧ OrdinaryShape i.board p s t := ⟨hc,hs⟩
      simp [effect, hboard, hguard, hr, Input.state]
    | enPassant hs he =>
      rename_i s t v
      have he' := he
      obtain ⟨d,hd,_,hvd,_⟩ := he'
      have hprev : i.prev = some d := hd
      have hguard : i.board s = some ⟨i.turn,.pawn⟩ ∧ EpWitness i.state s t d.toSquare := ⟨hs,hvd ▸ he⟩
      simp [effect, hprev, hguard]
      rw [hvd]; rfl
    | castle hr hk ht hl hs hp =>
      rename_i w
      have hguard : KingAt i.board i.turn (kingHome i.turn) ∧
          i.board (rookHome i.turn w) = some ⟨i.turn,.rook⟩ ∧ Clear i.board (kingHome i.turn) (rookHome i.turn w) ∧
          Safe i.board i.turn ∧ Safe (Relocate i.board (kingHome i.turn) (kingTransit i.turn w) ⟨i.turn,.king⟩) i.turn := ⟨hk,ht,hl,hs,hp⟩
      have hb : i.rights i.turn w = true := hr
      simp [effect,hv,hb,hguard,Input.state]

-- Port Lean 4.35.0 : instance de décidabilité passée explicitement (aucune synthèse).
private theorem decide_iff_of_inst {p : Prop} (d : Decidable p) : @decide p d = true ↔ p :=
  @decide_eq_true_iff p d

/-- Filtrage exact de l'effet par les gardes de légalité. -/
theorem legalEffect_iff (i : Input) (m : Move) (b : Material) :
    legalEffect i m = some b ↔ effect i m = some b ∧ UniqueKings i.board ∧ UniqueKings b ∧ Safe b i.turn := by
  -- Port Lean 4.35.0 : énoncé inchangé. `simp` déplie désormais le `if` booléen
  -- en `Bool.rec` et ne réécrit plus les `decide` d'instances locales à
  -- `OracleMoves` ; la preuve procède par réécritures explicites.
  cases h : effect i m with
  | none => simp [legalEffect,h]
  | some a =>
    have key : ∃ g : Bool, legalEffect i m = (if g = true then some a else none) ∧
        (g = true ↔ UniqueKings i.board ∧ UniqueKings a ∧ Safe a i.turn) := by
      refine ⟨_, by unfold legalEffect; rw [h]; rfl, ?_⟩
      rw [Bool.and_eq_true, decide_iff_of_inst]
      unfold safeFinal
      rw [decide_iff_of_inst]
    obtain ⟨g, hl, hgiff⟩ := key
    rw [hl]
    constructor
    · intro he
      cases g with
      | false => simp at he
      | true =>
        simp at he
        subst he
        exact ⟨rfl, hgiff.mp rfl⟩
    · rintro ⟨he, hc⟩
      cases he
      rw [hgiff.mpr hc]
      rfl

/-- Transition orthodoxe calculée, y compris les métadonnées historiques. -/
def resultState (i : Input) (m : Move) (b : Material) : State :=
  ⟨b,other i.turn,fun c w => nextRights i m c w = true,nextDouble i m⟩

theorem legalStep_orthodox (i : Input) (hv : i.variant = false) (m : Move) (n : State) :
    LegalStep i.state m n ↔ legalEffect i m = some n.board ∧
      n.turn = other i.turn ∧ (∀ c w, n.rights c w ↔ nextRights i m c w = true) ∧
      n.previousDouble = nextDouble i m := by
  constructor
  · intro h
    refine ⟨(legalEffect_iff i m n.board).mpr ⟨(effect_orthodox i hv m n.board).mpr h.2.1,h.1,h.2.2.1,h.2.2.2.1⟩,h.2.2.2.2.1,?_,?_⟩
    · intro c w; exact (h.2.2.2.2.2.1 c w).trans (OracleBridge.rights_orthodox i hv m c w).symm
    · exact ((nextDouble_iff i m n.previousDouble).mpr h.2.2.2.2.2.2).symm
  · rintro ⟨he,ht,hr,hd⟩
    obtain ⟨hm,hu,hn,hs⟩ := (legalEffect_iff i m n.board).mp he
    refine ⟨hu,(effect_orthodox i hv m n.board).mp hm,hn,hs,ht,?_,?_⟩
    · intro c w; exact (hr c w).trans (OracleBridge.rights_orthodox i hv m c w)
    · exact (nextDouble_iff i m n.previousDouble).mp hd.symm

theorem legalMove_orthodox (i : Input) (hv : i.variant = false) (m : Move) :
    (legalEffect i m).isSome = true ↔ LegalMove i.state m := by
  constructor
  · intro h
    cases he : legalEffect i m with
    | none => simp [he] at h
    | some b => exact ⟨resultState i m b,(legalStep_orthodox i hv m _).mpr ⟨he,rfl,fun _ _ => Iff.rfl,rfl⟩⟩
  · rintro ⟨n,hn⟩
    simp [(legalStep_orthodox i hv m n).mp hn |>.1]


/-- La variante n'affecte pas les effets matériels hors roque. -/
theorem effect_960_ordinary (i : Input) (s t : Square) (q : Option Promotion) (b : Material) :
    effect i (.ordinary s t q) = some b ↔ MaterialStep i.state (.ordinary s t q) b := by
  exact effect_orthodox {i with variant := false} rfl (.ordinary s t q) b

theorem effect_960_ep (i : Input) (s t : Square) (b : Material) :
    effect i (.enPassant s t) = some b ↔ MaterialStep i.state (.enPassant s t) b := by
  exact effect_orthodox {i with variant := false} rfl (.enPassant s t) b

def position960 (i : Input) : Chess960.Position := ⟨i.state,i.origin⟩

/-- Les gardes du roque Chess960 sont exactement CastleAllowed. -/
theorem effect_960_castle (i : Input) (hv : i.variant = true) (w : Wing) (b : Material) :
    effect i (.castle w) = some b ↔ CastleAllowed (position960 i) w ∧
      b = CastleBoard i.board i.turn (i.origin i.turn) w := by
  simp [effect,hv,CastleAllowed,position960,Input.state]
  constructor
  · rintro ⟨⟨hr,hl,hk,hu,hking,hrook,hclear,hsafe⟩,rfl⟩
    exact ⟨⟨hl,hk,hr,hu,hking,hrook,hclear,hsafe⟩,rfl⟩
  · rintro ⟨⟨hl,hk,hr,hu,hking,hrook,hclear,hsafe⟩,rfl⟩
    exact ⟨⟨hr,hl,hk,hu,hking,hrook,hclear,hsafe⟩,rfl⟩

theorem legalEffect_960_castle (i : Input) (hv : i.variant = true) (w : Wing) (b : Material) :
    legalEffect i (.castle w) = some b ↔ CastleAllowed (position960 i) w ∧
      b = CastleBoard i.board i.turn (i.origin i.turn) w := by
  rw [legalEffect_iff, effect_960_castle i hv]
  constructor
  · exact And.left
  · rintro ⟨h,rfl⟩
    exact ⟨⟨h,rfl⟩,h.2.2.2.1,OracleBridge.castle_allowed_final_guards _ _ h⟩

/-- Transition Chess960 complète : les origines ne changent pas. -/
theorem legalStep_960 (i : Input) (hv : i.variant = true) (m : Move) (n : Chess960.Position) :
    LegalStep960 (position960 i) m n ↔ legalEffect i m = some n.state.board ∧
      n.state.turn = other i.turn ∧ n.origin = i.origin ∧
      (∀ c w, n.state.rights c w ↔ nextRights i m c w = true) ∧
      n.state.previousDouble = nextDouble i m := by
  cases m with
  | ordinary s t q =>
    rw [legalEffect_iff, effect_960_ordinary]
    constructor
    · intro h
      refine ⟨⟨h.2.1,h.1,h.2.2.1,h.2.2.2.1⟩,h.2.2.2.2.1,h.2.2.2.2.2.1.1,?_,?_⟩
      · intro c w; exact (h.2.2.2.2.2.1.2 c w).trans (OracleBridge.rights_960_ordinary i hv s t q c w).symm
      · exact ((nextDouble_iff i _ _).mpr h.2.2.2.2.2.2).symm
    · rintro ⟨⟨hm,hu,hn,hs⟩,ht,ho,hr,hd⟩
      refine ⟨hu,hm,hn,hs,ht,⟨ho,?_⟩, (nextDouble_iff i _ _).mp hd.symm⟩
      intro c w; exact (hr c w).trans (OracleBridge.rights_960_ordinary i hv s t q c w)
  | enPassant s t =>
    rw [legalEffect_iff, effect_960_ep]
    constructor
    · intro h
      refine ⟨⟨h.2.1,h.1,h.2.2.1,h.2.2.2.1⟩,h.2.2.2.2.1,h.2.2.2.2.2.1,?_,h.2.2.2.2.2.2.2⟩
      intro c w; exact (h.2.2.2.2.2.2.1 c w).trans (OracleBridge.rights_960_ep i hv s t c w).symm
    · rintro ⟨⟨hm,hu,hn,hs⟩,ht,ho,hr,hd⟩
      refine ⟨hu,hm,hn,hs,ht,ho,?_,hd⟩
      intro c w; exact (hr c w).trans (OracleBridge.rights_960_ep i hv s t c w)
  | castle w =>
    rw [legalEffect_960_castle i hv]
    constructor
    · intro h
      refine ⟨⟨h.1,h.2.2.1⟩,h.2.2.2.1,h.2.1,?_,h.2.2.2.2.1⟩
      intro c v; exact (h.2.2.2.2.2 c v).trans (OracleBridge.rights_960_castle i hv w c v).symm
    · rintro ⟨⟨ha,hb⟩,ht,ho,hr,hd⟩
      refine ⟨ha,ho,hb,ht,hd,?_⟩
      intro c v; exact (hr c v).trans (OracleBridge.rights_960_castle i hv w c v)

theorem legalMove_960 (i : Input) (hv : i.variant = true) (m : Move) :
    (legalEffect i m).isSome = true ↔ LegalMove960 (position960 i) m := by
  constructor
  · intro h
    cases he : legalEffect i m with
    | none => simp [he] at h
    | some b => exact ⟨⟨resultState i m b,i.origin⟩,(legalStep_960 i hv m _).mpr ⟨he,rfl,rfl,fun _ _ => Iff.rfl,rfl⟩⟩
  · rintro ⟨n,hn⟩
    simp [(legalStep_960 i hv m n).mp hn |>.1]


open Chesslib.Oracle
/-- L'énumération des cases contient tout élément du type fini Square. -/
theorem square_mem (s : Square) : s ∈ allSquares := by
  rcases s with ⟨r,c⟩
  simp [allSquares, List.mem_flatMap]

/-- Chaque effet matériel calculé avec succès est couvert par la liste de candidats. -/
theorem candidates_complete (i : Input) (m : Move) (b : Material)
    (h : effect i m = some b) : m ∈ candidates i := by
  cases m with
  | castle w => cases w <;> simp [candidates]
  | ordinary s t q =>
    have hm := (effect_960_ordinary i s t q b).mp h
    cases hm with
    | ordinary hc hs hp =>
      rename_i p r
      have hb : i.board s = some p := hs.2.1
      have hcol : p.color = i.turn := hc
      have hq : q ∈ (if p.kind = .pawn ∧ t.1 = pawnEnd p.color then
          [some .queen,some .rook,some .bishop,some .knight] else [none] : List (Option Promotion)) := by
        unfold PromotionResult at hp
        split at hp
        · rename_i hpr
          obtain ⟨x,rfl,_⟩ := hp
          cases x <;> simp [hpr]
        · rename_i hpr
          obtain ⟨rfl,_⟩ := hp
          simp [hpr]
      rw [hcol] at hq
      apply List.mem_append_left
      apply List.mem_flatMap.mpr
      refine ⟨s,square_mem s,?_⟩
      simp only [hb,hcol,ite_true]
      apply List.mem_flatMap.mpr
      refine ⟨t,square_mem t,?_⟩
      split
      · exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨q,hq,rfl⟩)
      · exact List.mem_map.mpr ⟨q,hq,rfl⟩
  | enPassant s t =>
    have hm := (effect_960_ep i s t b).mp h
    cases hm with
    | enPassant hs he =>
      have hb : i.board s = some ⟨i.turn,.pawn⟩ := hs
      obtain ⟨d,hd,_⟩ := he
      have hd' : i.prev = some d := hd
      apply List.mem_append_left
      apply List.mem_flatMap.mpr
      refine ⟨s,square_mem s,?_⟩
      simp only [hb,ite_true]
      apply List.mem_flatMap.mpr
      refine ⟨t,square_mem t,?_⟩
      simp [hd']


/-- Liste filtrée des coups explicites, sans perte due à l'énumération. -/
def legalMoves (i : Input) : List Move := (candidates i).filter fun m => (legalEffect i m).isSome

theorem mem_legalMoves_iff (i : Input) (m : Move) :
    m ∈ legalMoves i ↔ (legalEffect i m).isSome = true := by
  simp only [legalMoves,List.mem_filter]
  constructor
  · exact And.right
  · intro h
    cases he : legalEffect i m with
    | none => simp [he] at h
    | some b => exact ⟨candidates_complete i m b ((legalEffect_iff i m b).mp he).1,rfl⟩

theorem enumerate_orthodox (i : Input) (hv : i.variant = false) (m : Move) :
    m ∈ legalMoves i ↔ LegalMove i.state m :=
  (mem_legalMoves_iff i m).trans (legalMove_orthodox i hv m)

theorem enumerate_960 (i : Input) (hv : i.variant = true) (m : Move) :
    m ∈ legalMoves i ↔ LegalMove960 (position960 i) m :=
  (mem_legalMoves_iff i m).trans (legalMove_960 i hv m)

end Chesslib.TransitionProofs
