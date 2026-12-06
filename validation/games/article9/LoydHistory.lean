import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `loyd_stalemate.pgn`
    (sha256 7dd0d9f80816f58c6c7c84247d8c3ce3d4eb71ce9f15b35dbc55e1b05a7ed45b), python-chess 1.11.2 :
    19 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments

def loydHistory : List Move := [
  .ordinary (6,4) (5,4) none,
  .ordinary (1,0) (3,0) none,
  .ordinary (7,3) (3,7) none,
  .ordinary (0,0) (2,0) none,
  .ordinary (3,7) (3,0) none,
  .ordinary (1,7) (3,7) none,
  .ordinary (6,7) (4,7) none,
  .ordinary (2,0) (2,7) none,
  .ordinary (3,0) (1,2) none,
  .ordinary (1,5) (2,5) none,
  .ordinary (1,2) (1,3) none,
  .ordinary (0,4) (1,5) none,
  .ordinary (1,3) (1,1) none,
  .ordinary (0,3) (5,3) none,
  .ordinary (1,1) (0,1) none,
  .ordinary (5,3) (1,7) none,
  .ordinary (0,1) (0,2) none,
  .ordinary (1,5) (2,6) none,
  .ordinary (0,2) (2,4) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem loydHistory_names : loydHistory.map moveName =
    ["e2e3", "a7a5", "d1h5", "a8a6", "h5a5", "h7h5", "h2h4", "a6h6", "a5c7", "f7f6", "c7d7", "e8f7", "d7b7", "d8d3", "b7b8", "d3h7", "b8c8", "f7g6", "c8e6"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (Stockfish (blancs matent), 3 demi-coups) :
    certificat qu'aucune position jouée n'était morte. -/
def loydHistory_witness : List Move := [
  .ordinary (7,5) (5,3) none,
  .ordinary (2,5) (3,5) none,
  .ordinary (0,2) (3,5) none]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus ;
    chaque segment est vérifié séparément par le noyau (mémoire bornée).
    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/
def loydHistory_ms1 : List Move := [
  .ordinary (6,4) (5,4) none,
  .ordinary (1,0) (3,0) none,
  .ordinary (7,3) (3,7) none,
  .ordinary (0,0) (2,0) none,
  .ordinary (3,7) (3,0) none,
  .ordinary (1,7) (3,7) none,
  .ordinary (6,7) (4,7) none,
  .ordinary (2,0) (2,7) none,
  .ordinary (3,0) (1,2) none,
  .ordinary (1,5) (2,5) none,
  .ordinary (1,2) (1,3) none,
  .ordinary (0,4) (1,5) none,
  .ordinary (1,3) (1,1) none,
  .ordinary (0,3) (5,3) none,
  .ordinary (1,1) (0,1) none,
  .ordinary (5,3) (1,7) none,
  .ordinary (0,1) (0,2) none,
  .ordinary (1,5) (2,6) none,
  .ordinary (0,2) (2,4) none]
def loydHistory_new1 : List Snap := [
  ⟨62953332115850763053157859270592877996053947931865785069516815980413297, .black, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947931770760250642411983220137, .white, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693718818652000438745, .black, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693718818652000439486, .white, true, true, false, false, none⟩,
  ⟨62953332115850763053166588116651136867507736291078651423337035368904526, .black, true, true, false, false, none⟩,
  ⟨62953332115850763053166588116651136867507736291078651423337088391401430, .white, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693155773881867962230, .black, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693155782863878931161, .white, true, true, false, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693152148362600166857, .black, true, true, true, false, none⟩,
  ⟨62953332115850763053157859270592877996053947893228693152152636213414176, .white, true, true, true, false, none⟩,
  ⟨62953332115850763053157859270592877996053947891499241450758609210629056, .black, true, true, true, false, none⟩,
  ⟨62953332115850763053157859270592877996053950605503093322611448785589559, .white, true, true, true, false, none⟩,
  ⟨62953332115850763053157859270592877996053950187964045842646376946929999, .black, true, true, true, false, some ⟨.white, (6,7), (4,7)⟩⟩,
  ⟨62953332134338526551916762260630999440578261169675526114784689259265679, .white, true, true, true, false, some ⟨.black, (1,7), (3,7)⟩⟩,
  ⟨62953332134338526551916762260630999202158657597530535078455759970093519, .black, true, true, true, false, none⟩,
  ⟨62953332134338526551916762260630999372458375520378498251932628647432426, .white, true, true, true, false, none⟩,
  ⟨62953332134338526551916762260630999372458375520378491597766536815634026, .black, true, true, true, true, none⟩,
  ⟨62955972279404966817062222311863093074321942171913222006340096107115226, .white, true, true, true, true, some ⟨.black, (1,0), (3,0)⟩⟩,
  ⟨62955972279404966817062222311863093074321938372307829385746512416062746, .black, true, true, true, true, none⟩]
def loydHistory_segs : List Seg := [(loydHistory_ms1, loydHistory_new1, 2)]

theorem loydHistory_seg1 : segBool initPast 0 loydHistory_ms1 loydHistory_new1 2 = true := by
  decide +kernel

theorem loydHistory_segs_ok : SegsOK initPast 0 loydHistory_segs :=
  SegsOK_cons loydHistory_seg1 (SegsOK_nil _ _)

theorem loydHistory_split : loydHistory = chainMoves loydHistory_segs := by decide +kernel

theorem loydHistory_witness_ok : WitnessOK loydHistory_segs loydHistory_witness := by decide +kernel

theorem loydHistory_final : stalemateBool (Final loydHistory_segs).cur = true := by decide +kernel

/-- Historique `GameHistory` depuis la position initiale, terminée par un pat. -/
theorem loydHistory_history : ∃ f, GameHistoryCheck.run h0 loydHistory = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
    Stalemate f.cur.state := by
  rw [loydHistory_split]; exact segments_stalemate loydHistory_segs loydHistory_witness loydHistory_segs_ok loydHistory_witness_ok loydHistory_final

#print axioms loydHistory_history
#print axioms loydHistory_names
