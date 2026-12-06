import DeadPositionProofs
namespace Chesslib.M00.WallProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article5 Chesslib.M00.Chess960
set_option maxHeartbeats 8000000
set_option maxRecDepth 10000

def ownSide (c : Color) (s : Square) : Prop := match c with
 | .white => 5 ≤ s.1.val
 | .black => s.1.val ≤ 2

def wallPawn (s : Square) : Option PieceView :=
 if s.2.val % 2 = 0 then
   if s.1.val = 4 then some ⟨.white,.pawn⟩
   else if s.1.val = 3 then some ⟨.black,.pawn⟩ else none
 else none

def WallBoard (b : Material) : Prop :=
 (∀ s p, wallPawn s = some p → b s = some p) ∧
 (∀ s p, b s = some p → wallPawn s = some p ∨ (p.kind = .king ∧ ownSide p.color s))

def WallState (st : State) : Prop := WallBoard st.board ∧ st.previousDouble = none

private theorem pawn_info {s : Square} {p : PieceView} (h : wallPawn s = some p) :
 p.kind = .pawn ∧ s.2.val % 2 = 0 ∧ (if p.color = .white then s.1.val = 4 else s.1.val = 3) := by
 unfold wallPawn at h
 split at h <;> try contradiction
 split at h
 · cases h; simp_all
 · split at h <;> try contradiction
   cases h; simp_all

private theorem no_pawn_side {s : Square} {p : PieceView} {c : Color} (h : wallPawn s = some p) (hs : ownSide c s) : False := by
 have hi := pawn_info h
 cases hc : p.color <;> cases c <;> simp [ownSide,hc] at hs hi <;> omega

private theorem no_rook {b : Material} (h : WallBoard b) (s : Square) (c : Color) : b s ≠ some ⟨c,.rook⟩ := by
 intro he; rcases h.2 s _ he with hp|hk
 · have := (pawn_info hp).1; cases this
 · cases hk.1

private theorem pawn_stuck {b : Material} {s t : Square} {p : PieceView}
 (h : WallBoard b) (hp : wallPawn s = some p) (hm : OrdinaryShape b p s t) : False := by
 have hi := pawn_info hp
 have hg := hm.2.2.2
 rw [if_pos hi.1] at hg
 rcases hg with hf|⟨hc,enemy,he,hek⟩
 · rcases hf with ⟨hd,ht,hf⟩
   unfold dc at hd; unfold dr at hf
   have hcol : t.2.val = s.2.val := by omega
   cases hcolor : p.color <;> simp [hcolor,forward,pawnHome] at hi hf
   · have hr : t.1.val = 3 := by omega
     have hw : wallPawn t = some ⟨.black,.pawn⟩ := by simp [wallPawn,hcol,hi.2.1,hr]
     rw [h.1 _ _ hw] at ht; contradiction
   · have hr : t.1.val = 4 := by omega
     have hw : wallPawn t = some ⟨.white,.pawn⟩ := by simp [wallPawn,hcol,hi.2.1,hr]
     rw [h.1 _ _ hw] at ht; contradiction
 · rcases h.2 _ _ he with hw|hk
   · have hj := pawn_info hw
     unfold PawnControl dc at hc; omega
   · exact hek.2 hk.1

private theorem separated_king {s t : Square} {c : Color}
 (hs : ownSide c s) (ht : ownSide (other c) t) : ¬ KingGeometry s t := by
 intro h; have hr := h.2.1
 cases c <;> simp [ownSide,other,Side.other] at hs ht <;> unfold dr at hr <;> omega

private theorem pawn_no_check {s t : Square} {p : PieceView}
 (hp : wallPawn s = some p) (ht : ownSide (other p.color) t) : ¬ PawnControl (forward p.color) s t := by
 intro h; have hi := pawn_info hp
 cases hc : p.color <;> simp [hc,ownSide,other,Side.other] at ht hi <;> simp [PawnControl,forward,hc,dr] at h <;> omega

private theorem wall_safe {b : Material} (hb : WallBoard b) (hu : UniqueKings b) (c : Color) : Safe b c := by
 refine ⟨hu c,?_⟩
 intro t ht
 have hs : ownSide c t := by
   rcases hb.2 t _ ht with h|h
   · have := (pawn_info h).1; cases this
   · exact h.2
 rintro ⟨s,p,hc,hctrl⟩
 rcases hb.2 s p hctrl.1 with h|h
 · have hpc := (pawn_info h).1
   have hp := pawn_no_check h (by rw [hc,other_other]; exact hs)
   exact hp (by simpa [Control,hpc] using hctrl.2)
 · have hg : KingGeometry s t := by simpa [Control,h.1] using hctrl.2
   exact separated_king h.2 (by rw [hc,other_other]; exact hs) hg

private theorem blocked_boundary {c : Color} {s t : Square} (hs : ownSide c s) (hg : KingGeometry s t)
 (ht : ¬ ownSide c t) : wallPawn t = some ⟨c,.pawn⟩ ∨ ∃ u, wallPawn u = some ⟨other c,.pawn⟩ ∧ PawnControl (forward (other c)) u t ∧ u ≠ s ∧ u ≠ t := by
 have hr := hg.2.1
 have hrow : t.1.val = (if c = .white then 4 else 3) := by
   cases c <;> simp [ownSide] at hs ht ⊢ <;> unfold dr at hr <;> omega
 by_cases he : t.2.val % 2 = 0
 · left; cases c <;> simp [wallPawn,he] at hrow ⊢ <;> simp_all
 · right
   let u : Square := (if c = .white then 3 else 4, ⟨t.2.val - 1,by omega⟩)
   have heu : u.2.val % 2 = 0 := by dsimp [u]; omega
   refine ⟨u,?_,?_,?_,?_⟩
   · cases c <;> simp [u,wallPawn,other,Side.other] <;> dsimp [u] at heu <;> simp [heu] <;> decide
   · cases c <;> simp [u,PawnControl,forward,other,Side.other,dr,dc] at hrow ⊢ <;> omega
   · intro e; have hh := congrArg (fun x : Square => x.1.val) e
     cases c <;> simp [u,ownSide] at hh hs <;> omega
   · intro e; have hh := congrArg (fun x : Square => x.1.val) e
     cases c <;> simp [u] at hh hrow <;> omega

private theorem king_stays {b : Material} {c : Color} {s t : Square} (hb : WallBoard b)
 (hs : ownSide c s) (ha : Available b c t) (hg : KingGeometry s t)
 (hf : Safe (Relocate b s t ⟨c,.king⟩) c) : ownSide c t := by
 by_contra ht
 rcases blocked_boundary hs hg ht with hp|⟨u,hu,hctrl,hus,hut⟩
 · have he := hb.1 _ _ hp
   rcases ha with ha|⟨p,hp',hc,_⟩
   · rw [he] at ha; contradiction
   · have hh := Option.some.inj (he.symm.trans hp'); subst p
     cases c <;> contradiction
 · apply hf.2 t (relocate_dst _ _ _ _)
   exact ⟨u,⟨other c,.pawn⟩,rfl,⟨by rw [relocate_other _ _ _ _ _ hus hut]; exact hb.1 _ _ hu,hctrl⟩⟩

private theorem wall_relocate {b : Material} {s t : Square} {c : Color}
 (hb : WallBoard b) (hs : ownSide c s) (ht : ownSide c t) : WallBoard (Relocate b s t ⟨c,.king⟩) := by
 refine ⟨?_,?_⟩
 · intro u p hp
   have h1 : u ≠ s := fun h => no_pawn_side hp (h ▸ hs)
   have h2 : u ≠ t := fun h => no_pawn_side hp (h ▸ ht)
   rw [relocate_other _ _ _ _ _ h1 h2]; exact hb.1 _ _ hp
 · intro u p hp
   by_cases h : u = t
   · subst u; rw [relocate_dst] at hp; cases hp; exact Or.inr ⟨rfl,ht⟩
   by_cases h' : u = s
   · subst u; rw [relocate_src _ _ _ _ h] at hp; contradiction
   · rw [relocate_other _ _ _ _ _ h' h] at hp; exact hb.2 _ _ hp

/-- La barrière est fermée sous tous les coups légaux orthodoxes. -/
theorem wall_closed {s t : State} {m : Move} (hs : WallState s) (h : LegalStep s m t) : WallState t := by
 have hm := h.2.1
 have hf := h.2.2.2.1
 have hd := h.2.2.2.2.2.2
 generalize he : t.board = b at hm hf
 cases hm with
 | ordinary hc hshape hp =>
   rename_i src dst choice piece result
   rcases hs.1.2 _ _ hshape.2.1 with hw|hk
   · exact (pawn_stuck hs.1 hw hshape).elim
   have hpiece : piece = ⟨s.turn,.king⟩ := by cases piece; simp_all
   subst piece
   have hr : result = ⟨s.turn,.king⟩ := by simpa [PromotionResult] using hp.2
   subst result
   have hg : KingGeometry src dst := by simpa [Control] using (show Control s.board ⟨s.turn,.king⟩ src dst from hshape.2.2.2).2
   have hdst := king_stays hs.1 hk.2 hshape.2.2.1 hg hf
   refine ⟨he.symm ▸ wall_relocate hs.1 hk.2 hdst,?_⟩
   change (if s.board src = some ⟨s.turn,.pawn⟩ ∧ dr src dst = 2 * forward s.turn then t.previousDouble = some ⟨s.turn,src,dst⟩ else t.previousDouble = none) at hd
   rw [hshape.2.1] at hd
   simpa using hd
 | enPassant _ hw =>
   obtain ⟨d,hprev,_⟩ := hw; rw [hs.2] at hprev; contradiction
 | castle _ _ hr _ _ _ => exact (no_rook hs.1 _ _ hr).elim

/-- Une barrière de quatre paires de pions immobilisés interdit tout mat futur. -/
theorem wall_dead {s : State} (h : WallState s) : DeadPosition s := by
 have hn : ∀ c t, WallState t → ¬ Mates c t := by
   intro c t ht hm
   obtain ⟨q,hq,ha⟩ := hm.1.2.1
   exact (wall_safe ht.1 hm.1.1 t.turn).2 q hq ha
 exact ⟨certificate_no_mate (fun _ _ _ => wall_closed) h (hn .white),certificate_no_mate (fun _ _ _ => wall_closed) h (hn .black)⟩

/-- La même barrière est fermée en Chess960 ; aucun roque n'est possible sans tour. -/
theorem wall960_closed {p q : Chess960.Position} {m : Move}
 (hp : WallState p.state) (h : LegalStep960 p m q) : WallState q.state := by
 by_cases hn : ∀ w, m ≠ .castle w
 · obtain ⟨t,ht,hb,_,hd⟩ := ResidualProofs.noncastle_to_orthodox hn h
   have hh := wall_closed hp ht
   exact ⟨hb ▸ hh.1,hd ▸ hh.2⟩
 · push_neg at hn
   obtain ⟨w,rfl⟩ := hn
   change CastleStep p q w at h
   exact (no_rook hp.1 _ _ h.1.2.2.2.2.2.1).elim

/-- Le certificat ne dépend pas des origines historiques du roque. -/
theorem wall960_dead {p : Chess960.Position} (hp : WallState p.state) : DeadPosition960 p := by
 have hn : ∀ c q, WallState q.state → ¬ (Checkmate960 q ∧ other q.state.turn = c) := by
   intro c q hq hm
   exact hm.1.2.1 (wall_safe hq.1 hm.1.1 q.state.turn)
 exact ⟨certificate960_no_mate (fun _ _ _ => wall960_closed) hp (hn .white),certificate960_no_mate (fun _ _ _ => wall960_closed) hp (hn .black)⟩

-- Exemple synthétique : pions sur a,c,e,g aux rangées 4 et 5, rois h1/h8.
def wallExample : State := ⟨fun s => if s = (7,7) then some ⟨.white,.king⟩ else if s = (0,7) then some ⟨.black,.king⟩ else wallPawn s,.white,fun _ _ => False,none⟩
local instance (c : Color) (s : Square) : Decidable (ownSide c s) := by cases c <;> unfold ownSide <;> infer_instance
local instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance

theorem wallExample_wall : WallState wallExample := by
 refine ⟨⟨?_,?_⟩,rfl⟩
 · intro s p hp
   have hh : ∀ s : Square, (wallPawn s).isSome = true → wallExample.board s = wallPawn s := by decide
   exact (hh s (by simp [hp])).trans hp
 · intro s p hp
   have hh : ∀ s : Square, wallExample.board s = wallPawn s ∨ wallExample.board s = some ⟨.white,.king⟩ ∧ ownSide .white s ∨ wallExample.board s = some ⟨.black,.king⟩ ∧ ownSide .black s := by decide
   rcases hh s with h|⟨h,hs⟩|⟨h,hs⟩
   · exact Or.inl (h.symm.trans hp)
   · have he := Option.some.inj (hp.symm.trans h); subst p; exact Or.inr ⟨rfl,hs⟩
   · have he := Option.some.inj (hp.symm.trans h); subst p; exact Or.inr ⟨rfl,hs⟩

theorem wallExample_dead : DeadPosition wallExample := wall_dead wallExample_wall

def wallAfter : State := {wallExample with board := Relocate wallExample.board (7,7) (7,6) ⟨.white,.king⟩, turn := .black}

/-- h1-g1 est une transition abstraite légale bien que la partie soit déjà nulle. -/
theorem wallExample_move : LegalStep wallExample (.ordinary (7,7) (7,6) none) wallAfter := by
 have hu : UniqueKings wallExample.board := by
   apply ArticleOneTwo.unique_from_locations (wk := (7,7)) (bk := (0,7)) <;> unfold KingAt <;> decide
 have ha : UniqueKings wallAfter.board := by
   apply ArticleOneTwo.unique_from_locations (wk := (7,6)) (bk := (0,7)) <;> unfold KingAt <;> decide
 refine ⟨hu,?_,ha,?_,rfl,?_,rfl⟩
 · exact MaterialStep.ordinary (p := ⟨.white,.king⟩) rfl ⟨by decide,rfl,Or.inl rfl,⟨rfl,by change KingGeometry (7,7) (7,6); decide⟩⟩ (by simp [PromotionResult])
 · exact wall_safe (wall_relocate wallExample_wall.1 (c := .white) (s := (7,7)) (t := (7,6)) (by decide) (by decide)) ha .white
 · intro c w; exact ⟨False.elim,fun h => h.1⟩

#print axioms wall_closed
#print axioms wall_dead
#print axioms wall960_closed
#print axioms wall960_dead
#print axioms wallExample_wall
#print axioms wallExample_dead
#print axioms wallExample_move
end Chesslib.M00.WallProofs

/-! # Lemmata de qualification du roque
Le contenu de la case visée n'affecte pas son contrôle : aucun mouvement
ne contrôle sa propre origine et la case finale n'est pas un obstacle intermédiaire.
Ces résultats justifient le test de transit avec ou sans le roi sur la case visée. -/
namespace Chesslib.M00.CastleAudit
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Chess960
set_option maxHeartbeats 2000000
set_option maxRecDepth 10000

private theorem control_ne {b : Material} {p : PieceView} {s t : Square} (h : Control b p s t) : s ≠ t := by
 intro he; subst t
 cases hk : p.kind <;> simp [Control,hk,KingGeometry,KnightGeometry,RookGeometry,BishopGeometry,PawnControl,dr,dc] at h

private theorem clear_put_target_iff (b : Material) (s t : Square) (v : Option PieceView) :
 Clear (put b t v) s t ↔ Clear b s t := by
 constructor
 · intro h u hu; have hh := h u hu; rwa [put_other _ _ _ _ hu.2.1] at hh
 · intro h u hu; rw [put_other _ _ _ _ hu.2.1]; exact h u hu

private theorem control_put_target_iff (b : Material) (p : PieceView) (s t : Square) (v : Option PieceView) (hne : s ≠ t) :
 Control (put b t v) p s t ↔ Control b p s t := by
 unfold Control
 rw [put_other _ _ _ _ hne]
 cases p.kind <;> simp only [clear_put_target_iff]

/-- Le contrôle d'une case est invariant sous tout changement de son contenu. -/
theorem attacked_put_target_iff (b : Material) (c : Color) (t : Square) (v : Option PieceView) :
 AttackedBy (put b t v) c t ↔ AttackedBy b c t := by
 constructor <;> rintro ⟨s,p,hc,hctrl⟩
 · exact ⟨s,p,hc,(control_put_target_iff b p s t v (control_ne hctrl)).mp hctrl⟩
 · exact ⟨s,p,hc,(control_put_target_iff b p s t v (control_ne hctrl)).mpr hctrl⟩

/-- La présence du roi sur la case de transit orthodoxe est indifférente
au test d'attaque de cette case, une fois son origine libérée. -/
theorem orthodox_transit_attack_iff (b : Material) (c : Color) (w : Wing) :
 AttackedBy (Relocate b (kingHome c) (kingTransit c w) ⟨c,.king⟩) (other c) (kingTransit c w) ↔
 AttackedBy (put b (kingHome c) none) (other c) (kingTransit c w) :=
 attacked_put_target_iff _ _ _ _

def orthodoxOrigin : Origin := ⟨4,0,7⟩
local instance (a x b : Int) : Decidable (Within a x b) := by unfold Within; infer_instance
local instance (s u t : Square) : Decidable (Between s u t) := by unfold Between; infer_instance
local instance (s t x : Square) : Decidable (OnSegment s t x) := by unfold OnSegment; infer_instance

private theorem orthodox_segments (c : Color) (w : Wing) (x : Square) :
 Between (kingHome c) x (rookHome c w) ↔
 ((OnSegment (ks c orthodoxOrigin) (kt c w) x ∨ OnSegment (rs c orthodoxOrigin w) (rt c w) x) ∧
 x ≠ ks c orthodoxOrigin ∧ x ≠ rs c orthodoxOrigin w) := by
 revert x
 cases c <;> cases w <;> decide

/-- Les deux corridors Chess960, dans la configuration orthodoxe, couvrent
exactement les cases strictement entre roi et tour. -/
theorem orthodox_paths_clear_iff (b : Material) (c : Color) (w : Wing) :
 PathsClear b c orthodoxOrigin w ↔ Clear b (kingHome c) (rookHome c w) := by
 constructor
 · intro h x hx; have hh := (orthodox_segments c w x).mp hx; exact h x hh.1 hh.2.1 hh.2.2
 · intro h x hx hk hr; exact h x ((orthodox_segments c w x).mpr ⟨hx,hk,hr⟩)

#print axioms attacked_put_target_iff
#print axioms orthodox_transit_attack_iff
#print axioms orthodox_paths_clear_iff

/-- L'effet matériel Chess960 coïncide avec l'effet orthodoxe sur les origines standard. -/
theorem orthodox_castleBoard_eq (b : Material) (c : Color) (w : Wing) :
 CastleBoard b c orthodoxOrigin w = Relocate (Relocate b (kingHome c) (kingTarget c w) ⟨c,.king⟩) (rookHome c w) (kingTransit c w) ⟨c,.rook⟩ := by
 change put (put (put (put b (kingHome c) none) (rookHome c w) none) (kingTarget c w) (some ⟨c,.king⟩)) (kingTransit c w) (some ⟨c,.rook⟩) = _
 unfold Relocate put
 rw [Function.update_comm (castle_geometry c w).2.2.2.1]

private theorem orthodox_king_segment (c : Color) (w : Wing) (x : Square) :
 (OnSegment (ks c orthodoxOrigin) (kt c w) x ∧ x ≠ kt c w) ↔
 (x = kingHome c ∨ x = kingTransit c w) := by
 revert x; cases c <;> cases w <;> decide

/-- Sous les gardes matérielles du roque orthodoxe, les tests de sécurité
Chess960 et orthodoxe sont équivalents, y compris le plateau final. -/
theorem orthodox_path_safe_iff {b : Material} {c : Color} {w : Wing}
 (hu : UniqueKings b) (hk : KingAt b c (kingHome c)) (hl : Clear b (kingHome c) (rookHome c w)) :
 KingPathSafe b c orthodoxOrigin w ↔
 (Safe b c ∧ Safe (Relocate b (kingHome c) (kingTransit c w) ⟨c,.king⟩) c ∧
 Safe (Relocate (Relocate b (kingHome c) (kingTarget c w) ⟨c,.king⟩) (rookHome c w) (kingTransit c w) ⟨c,.rook⟩) c) := by
 have geom := castle_geometry c w
 have ht : b (kingTransit c w) = none := hl _ geom.2.2.2.2.2.2.2
 have hu' := relocation_preserves_unique_kings hu (Ne.symm geom.2.2.2.2.1) hk (Or.inl ht) rfl Iff.rfl
 constructor
 · rintro ⟨hpath,hstart,hfinal⟩
   refine ⟨ArticleOneTwo.safe_at_known_king hu hk hstart, ?_, ?_⟩
   · apply ArticleOneTwo.safe_at_known_king hu' (relocate_dst _ _ _ _)
     intro ha
     have hh := (orthodox_king_segment c w (kingTransit c w)).mpr (Or.inr rfl)
     exact hpath _ hh.1 hh.2 ((orthodox_transit_attack_iff b c w).mp ha)
   · rw [← orthodox_castleBoard_eq]; exact hfinal
 · rintro ⟨hs,hts,hf⟩
   refine ⟨?_,hs.2 _ hk,?_⟩
   · intro x hx hne
     rcases (orthodox_king_segment c w x).mp ⟨hx,hne⟩ with rfl|rfl
     · intro ha; exact hs.2 _ hk ((attacked_put_target_iff _ _ _ _).mp ha)
     · intro ha; exact hts.2 _ (relocate_dst _ _ _ _) ((orthodox_transit_attack_iff b c w).mpr ha)
   · rw [orthodox_castleBoard_eq]; exact hf

/-- La légalité du roque orthodoxe est exactement celle du Chess960 aux
origines orthodoxes, pour tout état représenté. Les droits restent les mêmes. -/
theorem orthodox_castle_iff_960 (s : State) (w : Wing) :
 LegalMove s (.castle w) ↔ LegalMove960 ⟨s,fun _ => orthodoxOrigin⟩ (.castle w) := by
 rw [ResidualProofs.legalCastle960_iff]
 constructor
 · rintro ⟨n,h⟩
   have hm := h.2.1
   generalize he : n.board = b at hm
   cases hm with
   | castle hr hk hrook hclear hs ht =>
     refine ⟨by change orthodoxOrigin.left < orthodoxOrigin.king; decide,by change orthodoxOrigin.king < orthodoxOrigin.right; decide,hr,h.1,hk,hrook,(orthodox_paths_clear_iff _ _ _).mpr hclear,?_⟩
     apply (orthodox_path_safe_iff h.1 hk hclear).mpr
     exact ⟨hs,ht,he ▸ h.2.2.2.1⟩
 · intro h
   obtain ⟨_,_,hr,hu,hk,hrook,hclear,hs⟩ := h
   have hc := (orthodox_paths_clear_iff _ _ _).mp hclear
   obtain ⟨hs,ht,hf⟩ := (orthodox_path_safe_iff hu hk hc).mp hs
   let n : State := ⟨Relocate (Relocate s.board (kingHome s.turn) (kingTarget s.turn w) ⟨s.turn,.king⟩) (rookHome s.turn w) (kingTransit s.turn w) ⟨s.turn,.rook⟩,other s.turn,fun c v => s.rights c v ∧ ¬ LeavesHome s (.castle w) c v,none⟩
   exact ⟨n,hu,MaterialStep.castle hr hk hrook hc hs ht,castle_preserves_unique_kings hu hk hrook hc,hf,rfl,fun _ _ => Iff.rfl,rfl⟩

#print axioms orthodox_castleBoard_eq
#print axioms orthodox_path_safe_iff
#print axioms orthodox_castle_iff_960
end Chesslib.M00.CastleAudit
