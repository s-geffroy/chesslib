import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `fivefold.pgn`
    (sha256 d007747553eafa1506b12e3879d3ba75d0a65d18a763d0d5292c14f85dcd164d), python-chess 1.11.2 :
    16 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments

def fivefold : List Move := [
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem fivefold_names : fivefold.map moveName =
    ["g1f3", "g8f6", "f3g1", "f6g8", "g1f3", "g8f6", "f3g1", "f6g8", "g1f3", "g8f6", "f3g1", "f6g8", "g1f3", "g8f6", "f3g1", "f6g8"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (Stockfish (blancs matent), 8 demi-coups) :
    certificat qu'aucune position jouée n'était morte. -/
def fivefold_witness : List Move := [
  .ordinary (2,5) (3,7) none,
  .ordinary (6,4) (4,4) none,
  .ordinary (3,7) (5,6) none,
  .ordinary (6,7) (5,6) none,
  .ordinary (1,5) (3,5) none,
  .ordinary (4,4) (3,5) none,
  .ordinary (1,6) (3,6) none,
  .ordinary (7,3) (3,7) none]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus ;
    chaque segment est vérifié séparément par le noyau (mémoire bornée).
    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/
def fivefold_ms1 : List Move := [
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (7,6) none,
  .ordinary (2,5) (0,6) none]
def fivefold_new1 : List Snap := [
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩,
  ⟨62955972279413381820920253650503640468374239085593503103571851913169498, .black, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025369560565412756618900122146, .white, true, true, true, true, none⟩,
  ⟨60635812795025676811358174261166045479588025367584049180169015797101314, .black, true, true, true, true, none⟩]
def fivefold_segs : List Seg := [(fivefold_ms1, fivefold_new1, 16)]

theorem fivefold_seg1 : segBool initPast 0 fivefold_ms1 fivefold_new1 16 = true := by
  decide +kernel

theorem fivefold_segs_ok : SegsOK initPast 0 fivefold_segs :=
  SegsOK_cons fivefold_seg1 (SegsOK_nil _ _)

theorem fivefold_split : fivefold = chainMoves fivefold_segs := by decide +kernel

theorem fivefold_witness_ok : WitnessOK fivefold_segs fivefold_witness := by decide +kernel

theorem fivefold_final : autoDrawBool (Final fivefold_segs) = true := by decide +kernel

/-- Historique `GameHistory` depuis la position initiale, terminée par une nulle automatique (9.6). -/
theorem fivefold_history : ∃ f, GameHistoryCheck.run h0 fivefold = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
    AutomaticDrawGround (f.past.map Input.state) f.cur.state f.quiet := by
  rw [fivefold_split]; exact segments_autoDraw fivefold_segs fivefold_witness fivefold_segs_ok fivefold_witness_ok fivefold_final

#print axioms fivefold_history
#print axioms fivefold_names
