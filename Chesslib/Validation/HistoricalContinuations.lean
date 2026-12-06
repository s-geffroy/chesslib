import Chesslib.Validation.NormativeClosure
open Chesslib.Vendor.Chess

/-! # Continuations historiques bornées par les nulles automatiques
Ce module distingue deux lectures de « mat possible ». La mécanique de
production reste inchangée. La seconde relation exclut les prolongements
après une nulle automatique (FIDE 9.6), sans faire intervenir `DeadPosition`
dans sa propre définition. Les mats et pats n'ont déjà aucun successeur.
Les historiques initiaux arbitraires doivent être qualifiés séparément par
`ValidHistory` ou `GameHistory` ; ce module ne valide pas un FEN historique.
Il ne prétend pas arbitrer l'interprétation normative de l'article 5.2.2. -/
namespace Chesslib.HistoricalContinuations
open Article3 Article5 Article9 Chess960

/-- Contexte d'une continuation ; l'historique inclut normalement l'état courant. -/
structure Context (α : Type) where
  current : α
  past : List α
  quiet : Nat

/-- Une seule transition orthodoxe respectant les nulles automatiques. -/
def Step (a b : Context State) : Prop :=
  ¬ AutomaticDrawGround a.past a.current a.quiet ∧
  ∃ m, LegalStep a.current m b.current ∧
    b.past = b.current :: a.past ∧ b.quiet = nextQuiet a.current m a.quiet

/-- Lecture historique, sans arrêt circulaire par `DeadPosition`. -/
def HistoricalMatePossible (c : Color) (a : Context State) : Prop :=
  ∃ b, Relation.ReflTransGen Step a b ∧ Mates c b.current

/-- Toute continuation historique se projette sur une trajectoire abstraite. -/
theorem projects {a b : Context State} (h : Relation.ReflTransGen Step a b) :
    Reachable a.current b.current := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hstep ih =>
    obtain ⟨_,m,hm,_,_⟩ := hstep
    exact ih.tail ⟨m,hm⟩

/-- L'existence historique implique l'existence abstraite, pas l'inverse. -/
theorem historical_implies_abstract {a : Context State} {c : Color}
    (h : HistoricalMatePossible c a) : Article5.MatePossible c a.current := by
  obtain ⟨b,hb,hm⟩ := h
  exact ⟨b.current,projects hb,hm⟩

/-- Un certificat négatif abstrait suffit également pour cette lecture historique. -/
theorem dead_excludes_historical {a : Context State} (h : DeadPosition a.current) :
    ¬ HistoricalMatePossible .white a ∧ ¬ HistoricalMatePossible .black a :=
  ⟨fun hm => h.1 (historical_implies_abstract hm),
   fun hm => h.2 (historical_implies_abstract hm)⟩

/-- Aucun mat n'est possible depuis une nulle automatique déjà acquise.
La priorité du mat est contenue dans `AutomaticDrawGround`. -/
theorem automatic_excludes_historical {a : Context State} {c : Color}
    (h : AutomaticDrawGround a.past a.current a.quiet) : ¬ HistoricalMatePossible c a := by
  rintro ⟨b,hb,hm⟩
  have he : b = a := by
    clear hm
    induction hb with
    | refl => rfl
    | tail _ hs ih =>
      rw [ih] at hs
      exact False.elim (hs.1 h)
  subst b
  exact h.1 hm.1

/-- Même relation de continuation en Chess960. -/
def Step960 (a b : Context Chess960.Position) : Prop :=
  ¬ AutomaticDrawGround960 a.past a.current a.quiet ∧
  ∃ m, LegalStep960 a.current m b.current ∧
    b.past = b.current :: a.past ∧ b.quiet = nextQuiet a.current.state m a.quiet

def HistoricalMatePossible960 (c : Color) (a : Context Chess960.Position) : Prop :=
  ∃ b, Relation.ReflTransGen Step960 a b ∧ Checkmate960 b.current ∧ other b.current.state.turn = c

theorem projects960 {a b : Context Chess960.Position} (h : Relation.ReflTransGen Step960 a b) :
    Reachable960 a.current b.current := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hs ih =>
    obtain ⟨_,m,hm,_,_⟩ := hs
    exact ih.tail ⟨m,hm⟩

theorem historical_implies_abstract960 {a : Context Chess960.Position} {c : Color}
    (h : HistoricalMatePossible960 c a) : MatePossible960 c a.current := by
  obtain ⟨b,hb,hm,hc⟩ := h
  exact ⟨b.current,projects960 hb,hm,hc⟩

theorem dead_excludes_historical960 {a : Context Chess960.Position} (h : DeadPosition960 a.current) :
    ¬ HistoricalMatePossible960 .white a ∧ ¬ HistoricalMatePossible960 .black a :=
  ⟨fun hm => h.1 (historical_implies_abstract960 hm),
   fun hm => h.2 (historical_implies_abstract960 hm)⟩

theorem automatic_excludes_historical960 {a : Context Chess960.Position} {c : Color}
    (h : AutomaticDrawGround960 a.past a.current a.quiet) : ¬ HistoricalMatePossible960 c a := by
  rintro ⟨b,hb,hm,hc⟩
  have he : b = a := by
    clear hm hc
    induction hb with
    | refl => rfl
    | tail _ hs ih =>
      rw [ih] at hs
      exact False.elim (hs.1 h)
  subst b
  exact h.1 hm
/-- Un pas qui appartient à un témoin historique de mat ne peut partir
    d'une fin mécanique, y compris d'une position morte abstraite. -/
theorem step_to_mate_not_stop {a b : Context State} {c : Color}
    (hs : Step a b) (hm : HistoricalMatePossible c b) :
    ¬ MechanicalStop a.past a.current a.quiet := by
  obtain ⟨ha,m,hl,_,_⟩ := hs
  have hp : Article5.MatePossible c a.current :=
    mate_possible_predecessor (Relation.ReflTransGen.single ⟨m,hl⟩)
      (historical_implies_abstract hm)
  rintro (hc | hp' | hd | hn)
  · exact hc.2.2 m ⟨b.current,hl⟩
  · exact hp'.2.2 m ⟨b.current,hl⟩
  · cases c with
    | white => exact hd.1 hp
    | black => exact hd.2 hp
  · exact ha hn

/-- Le même argument pour Chess960 : un témoin positif exclut toute
    fin intrinsèque avant son dernier état. -/
theorem step_to_mate_not_stop960 {a b : Context Chess960.Position} {c : Color}
    (hs : Step960 a b) (hm : HistoricalMatePossible960 c b) :
    ¬ MechanicalStop960 a.past a.current a.quiet := by
  obtain ⟨ha,m,hl,_,_⟩ := hs
  obtain ⟨t,ht,htm,htc⟩ := historical_implies_abstract960 hm
  have hp : MatePossible960 c a.current :=
    ⟨t,Relation.ReflTransGen.head ⟨m,hl⟩ ht,htm,htc⟩
  rintro (hc | hp' | hd | hn)
  · exact hc.2.2 m ⟨b.current,hl⟩
  · exact hp'.2.2 m ⟨b.current,hl⟩
  · cases c with
    | white => exact hd.1 hp
    | black => exact hd.2 hp
  · exact ha hn

end Chesslib.HistoricalContinuations
