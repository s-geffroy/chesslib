import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `threefold.pgn`
    (sha256 992432c6547bbaa128e63327fbb94732c5f213b99952bb622b31bc52279d0496), python-chess 1.11.2 :
    8 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments

def threefold : List Move := [
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem threefold_names : threefold.map moveName =
    ["g1f3", "g8f6", "f3g1", "f6g8", "g1f3", "g8f6", "f3g1", "f6g8"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (Stockfish (blancs matent), 8 demi-coups) :
    certificat qu'aucune position jouée n'était morte. -/
def threefold_witness : List Move := [
  .ordinary (2,5) (3,3) none,
  .ordinary (6,4) (4,4) none,
  .ordinary (3,3) (5,2) none,
  .ordinary (7,1) (5,2) none,
  .ordinary (1,5) (3,5) none,
  .ordinary (4,4) (3,5) none,
  .ordinary (1,6) (3,6) none,
  .ordinary (7,3) (3,7) none]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus ;
    chaque segment est vérifié séparément par le noyau (mémoire bornée).
    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/
def threefold_ms1 : List Move := [
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none]
def threefold_new1 : List Snap := [
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩]
def threefold_segs : List Seg := [(threefold_ms1, threefold_new1, 8)]

theorem threefold_seg1 : segBool initPast 0 threefold_ms1 threefold_new1 8 = true := by
  decide +kernel

theorem threefold_segs_ok : SegsOK initPast 0 threefold_segs :=
  SegsOK_cons threefold_seg1 (SegsOK_nil _ _)

theorem threefold_split : threefold = chainMoves threefold_segs := by decide +kernel

theorem threefold_witness_ok : WitnessOK threefold_segs threefold_witness := by decide +kernel

theorem threefold_final : (3 ≤ occ (Final threefold_segs) : Bool) = true := by decide +kernel

/-- Historique `GameHistory` depuis la position initiale, position finale en triple répétition (9.2). -/
theorem threefold_history : ∃ f, GameHistoryCheck.run h0 threefold = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
    Threefold (f.past.map Input.state) f.cur.state := by
  rw [threefold_split]; exact segments_threefold threefold_segs threefold_witness threefold_segs_ok threefold_witness_ok threefold_final

#print axioms threefold_history
#print axioms threefold_names
