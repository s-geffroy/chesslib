import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `ep_not_repetition.pgn`
    (sha256 77548d95c8b32c9b84b10826e99830953fe04da604ef12d0e7f95c26cdda55bc), python-chess 1.11.2 :
    12 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments

def epNotRepetition : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (4,4) (3,4) none,
  .ordinary (1,3) (3,3) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,2) (0,1) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,2) (0,1) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem epNotRepetition_names : epNotRepetition.map moveName =
    ["e2e4", "g8f6", "e4e5", "d7d5", "g1f3", "b8c6", "f3g1", "c6b8", "g1f3", "b8c6", "f3g1", "c6b8"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (Stockfish (blancs matent), 12 demi-coups) :
    certificat qu'aucune position jouée n'était morte. -/
def epNotRepetition_witness : List Move := [
  .ordinary (0,3) (2,3) none,
  .ordinary (3,4) (2,3) none,
  .ordinary (0,7) (0,6) none,
  .ordinary (6,0) (4,0) none,
  .ordinary (2,5) (4,6) none,
  .ordinary (7,5) (3,1) none,
  .ordinary (0,0) (0,1) none,
  .ordinary (2,3) (1,2) none,
  .ordinary (1,1) (2,1) none,
  .ordinary (3,1) (2,2) none,
  .ordinary (0,2) (1,3) none,
  .ordinary (1,2) (0,1) (some .queen)]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus ;
    chaque segment est vérifié séparément par le noyau (mémoire bornée).
    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/
def epNotRepetition_ms1 : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (4,4) (3,4) none,
  .ordinary (1,3) (3,3) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,2) (0,1) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,1) (2,2) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,2) (0,1) none]
def epNotRepetition_new1 : List Snap := [
  ⟨62955972279404966817051906402885150771718584569948281142441692041485498, .white, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402885150771718584569949180785697307700630426, .black, true, true, true, true, none⟩,
  ⟨60635812795017261807489827013547555782932370853916243094882074687583074, .white, true, true, true, true, none⟩,
  ⟨60635812795017261807489827013547555782932370853915343451626459028438146, .black, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402885150771718584569948281142441692041485498, .white, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402885150771718584569949180785697307700630426, .black, true, true, true, true, none⟩,
  ⟨60635812795017261807489827013547555782932370853916243094882074687583074, .white, true, true, true, true, none⟩,
  ⟨60635812795017261807489827013547555782932370853915343451626459028438146, .black, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402885150771718584569948281142441692041485498, .white, true, true, true, true, some ⟨.black, (1,3), (3,3)⟩⟩,
  ⟨62955972279404966817051906402885150771710236836900693698338322799186938, .black, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402897796990247464251282300791204014720492058, .white, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402897796990247464249305784558616411617471226, .black, true, true, true, true, some ⟨.white, (6,4), (4,4)⟩⟩]
def epNotRepetition_segs : List Seg := [(epNotRepetition_ms1, epNotRepetition_new1, 8)]

theorem epNotRepetition_seg1 : segBool initPast 0 epNotRepetition_ms1 epNotRepetition_new1 8 = true := by
  decide +kernel

theorem epNotRepetition_segs_ok : SegsOK initPast 0 epNotRepetition_segs :=
  SegsOK_cons epNotRepetition_seg1 (SegsOK_nil _ _)

theorem epNotRepetition_split : epNotRepetition = chainMoves epNotRepetition_segs := by decide +kernel

theorem epNotRepetition_witness_ok : WitnessOK epNotRepetition_segs epNotRepetition_witness := by decide +kernel

/-- Historique `GameHistory` depuis la position initiale. -/
theorem epNotRepetition_history : ∃ f, GameHistoryCheck.run h0 epNotRepetition = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet := by
  rw [epNotRepetition_split]; exact segments_history epNotRepetition_segs epNotRepetition_witness epNotRepetition_segs_ok epNotRepetition_witness_ok

#print axioms epNotRepetition_history
#print axioms epNotRepetition_names
