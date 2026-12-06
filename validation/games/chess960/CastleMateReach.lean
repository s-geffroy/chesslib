import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `castle_mate.pgn`
    (sha256 35608b56b5f61dba5a55c17093ab20ef385b4055d491e7b34d925dfc7835fc67), python-chess 1.11.2 :
    Chess960, rangée NRQBBNKR (n° 137), 51 demi-coups.
    Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open GameSegments Chess960 Game960Check Game960Segments Fen960Check

/-- Rangée de départ NRQBBNKR : code [1, 6, 7, 3, 4, 2, 0, 5]. -/
theorem castleMate960Reach_rank : (List.finRange 8).map (rankOfCode [1, 6, 7, 3, 4, 2, 0, 5]) =
    [.knight, .rook, .queen, .bishop, .bishop, .knight, .king, .rook] := by decide +kernel

def castleMate960Reach : List Move := [
  .ordinary (6,7) (4,7) none,
  .ordinary (0,0) (2,1) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (2,1) (0,0) none,
  .ordinary (7,4) (5,2) none,
  .ordinary (0,5) (2,6) none,
  .ordinary (6,4) (5,4) none,
  .castle .short,
  .ordinary (7,7) (5,7) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (6,1) (5,1) none,
  .ordinary (1,5) (3,5) none,
  .ordinary (6,0) (4,0) none,
  .ordinary (1,7) (2,7) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (4,0) (3,0) none,
  .ordinary (2,6) (1,4) none,
  .ordinary (6,6) (4,6) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (5,4) (4,4) none,
  .ordinary (0,4) (2,6) none,
  .ordinary (7,2) (6,3) none,
  .ordinary (2,7) (3,7) none,
  .ordinary (7,5) (5,4) none,
  .ordinary (1,0) (2,0) none,
  .castle .long,
  .ordinary (0,0) (2,1) none,
  .ordinary (4,4) (3,5) none,
  .ordinary (0,5) (0,4) none,
  .ordinary (3,0) (2,1) none,
  .ordinary (1,4) (3,3) none,
  .ordinary (5,5) (6,6) none,
  .ordinary (3,3) (4,5) none,
  .ordinary (4,6) (3,6) none,
  .ordinary (4,5) (5,7) none,
  .ordinary (5,1) (4,1) none,
  .ordinary (0,4) (1,4) none,
  .ordinary (7,3) (7,6) none,
  .ordinary (0,6) (0,7) none,
  .ordinary (6,6) (5,7) none,
  .ordinary (1,4) (1,2) none,
  .ordinary (2,1) (1,2) none,
  .ordinary (0,2) (3,5) none,
  .ordinary (1,2) (0,1) (some .queen),
  .ordinary (3,5) (2,5) none,
  .ordinary (3,6) (2,5) none,
  .ordinary (2,6) (1,7) none,
  .ordinary (2,5) (1,6) none,
  .ordinary (0,7) (0,6) none,
  .ordinary (5,7) (2,4) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem castleMate960Reach_names : castleMate960Reach.map moveName =
    ["h2h4", "a8b6", "d2d4", "b6a8", "e1c3", "f8g6", "e2e3", "O-O", "h1h3", "c7c6", "b2b3", "f7f5", "a2a4", "h7h6", "d1f3", "e7e5", "a4a5", "g6e7", "g2g4", "d7d6", "e3e4", "e8g6", "c1d2", "h6h5", "f1e3", "a7a6", "O-O-O", "a8b6", "e4f5", "f8e8", "a5b6", "e7d5", "f3g2", "d5f4", "g4g5", "f4h3", "b3b4", "e8e7", "d1g1", "g8h8", "g2h3", "e7c7", "b6c7", "c8f5", "c7b8q", "f5f6", "g5f6", "g6h7", "f6g7", "h8g8", "h3e6"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (dernier coup (mat), 1 demi-coups). -/
def castleMate960Reach_witness : List Move := [
  .ordinary (5,7) (2,4) none]

/-! Preuve découpée en 2 segment(s) de 40 demi-coups au plus. -/
def castleMate960Reach_ms1 : List Move := [
  .ordinary (6,7) (4,7) none,
  .ordinary (0,0) (2,1) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (2,1) (0,0) none,
  .ordinary (7,4) (5,2) none,
  .ordinary (0,5) (2,6) none,
  .ordinary (6,4) (5,4) none,
  .castle .short,
  .ordinary (7,7) (5,7) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (6,1) (5,1) none,
  .ordinary (1,5) (3,5) none,
  .ordinary (6,0) (4,0) none,
  .ordinary (1,7) (2,7) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (4,0) (3,0) none,
  .ordinary (2,6) (1,4) none,
  .ordinary (6,6) (4,6) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (5,4) (4,4) none,
  .ordinary (0,4) (2,6) none,
  .ordinary (7,2) (6,3) none,
  .ordinary (2,7) (3,7) none,
  .ordinary (7,5) (5,4) none,
  .ordinary (1,0) (2,0) none,
  .castle .long,
  .ordinary (0,0) (2,1) none,
  .ordinary (4,4) (3,5) none,
  .ordinary (0,5) (0,4) none,
  .ordinary (3,0) (2,1) none,
  .ordinary (1,4) (3,3) none,
  .ordinary (5,5) (6,6) none,
  .ordinary (3,3) (4,5) none,
  .ordinary (4,6) (3,6) none,
  .ordinary (4,5) (5,7) none,
  .ordinary (5,1) (4,1) none,
  .ordinary (0,4) (1,4) none,
  .ordinary (7,3) (7,6) none,
  .ordinary (0,6) (0,7) none]
def castleMate960Reach_new1 : List Snap := [
  ⟨4640563159534790152997107601731333666874051610518659768538022506382859, .white, false, false, false, false, none⟩,
  ⟨4640563159534790152997107601731333666874051610518659768538021811322363, .black, false, false, false, false, none⟩,
  ⟨2356306812532345452889597188819050417618519789362210579840465618795, .white, false, false, false, false, none⟩,
  ⟨2356306812532345452889597188819050417618519789362210346859614679595, .black, false, false, false, false, none⟩,
  ⟨2356306812532345452894292641238393195986509831693591697396756599755, .white, false, false, false, false, none⟩,
  ⟨2356306812532254796686195799489634807058619665509593302291264315551, .black, false, false, false, false, none⟩,
  ⟨2356306812532254796686197936700567598491650157108287604225964880831, .white, false, false, false, false, none⟩,
  ⟨2356306812532254796686196621493838124075809333181359316708058239103, .black, false, false, false, false, none⟩,
  ⟨2356302546125293946952104186967424075923128395236357007220915666315, .white, false, false, false, false, none⟩,
  ⟨2356302546125293946952104186967424066382862055136421061132036581227, .black, false, false, false, false, none⟩,
  ⟨2356302546125293946952104186967424066383404855967348343080477542119, .white, false, false, false, false, none⟩,
  ⟨2356302546125293946952104186967424066383404855967348343080480969439, .black, false, false, false, false, none⟩,
  ⟨2356302546125293946952104199613643828342510647903742215065675610718, .white, false, false, false, false, none⟩,
  ⟨2356302546125293946952104199613643828342510647834538887710624907262, .black, false, false, false, false, none⟩,
  ⟨6960491431685772632480322251279980577094183674597667678184369910168126, .white, false, true, false, false, none⟩,
  ⟨6960491431685772632480322251279980577094183674597663020268111338024286, .black, false, true, false, false, none⟩,
  ⟨7138965238177134556292789896613641730077738575830965919561590800566390, .white, false, true, false, false, none⟩,
  ⟨7138965238177134556292789896613641491658135295963312418823224982079510, .black, false, true, false, false, none⟩,
  ⟨7139168326255931882893076343778229598486270494525142713135948765170970, .white, false, true, false, false, none⟩,
  ⟨7139168326255931882893076343778229598486270465618592811542252819011698, .black, false, true, false, false, none⟩,
  ⟨7139168326255931882903392252743525682560744588620637638672353617603218, .white, false, true, false, false, none⟩,
  ⟨7139168326255931882903392252743525682560744588610404196652270617586738, .black, false, true, false, false, some ⟨.white, (6,6), (4,6)⟩⟩,
  ⟨7139168327678067536654077098131073485985691587203594986816756180074098, .white, false, true, false, false, none⟩,
  ⟨7139168327678067536654077098131073485985691612898306010269212340353202, .black, false, true, false, false, none⟩,
  ⟨7139168327678067536654077098131073928764954846938233940211891717543122, .white, false, true, false, false, some ⟨.black, (1,4), (3,4)⟩⟩,
  ⟨7139168327678067536654077098131073928656434317319597166868091567661842, .black, false, true, false, false, none⟩,
  ⟨7140752414717931695339032678730580449493430073322030534622305077955194, .white, false, true, false, false, none⟩,
  ⟨7140752414717931695339032678730580449493429781044692999031741607269914, .black, false, true, false, false, some ⟨.white, (6,0), (4,0)⟩⟩,
  ⟨7140752414717931989971708997740685342301038995527179998867614575204954, .white, false, true, false, false, some ⟨.black, (1,5), (3,5)⟩⟩,
  ⟨7140752414717931989971708997740685340890272110484901945398212626748314, .black, false, true, false, false, none⟩,
  ⟨7140752414717935820196496449419629604610823908714901561914024067983674, .white, false, true, false, false, none⟩,
  ⟨7140752414717935820196496449419629604610823908714114374066325375674714, .black, false, true, false, false, none⟩,
  ⟨67464899008798265985127906943129140401169718374188761231125371137375834, .white, true, true, false, false, none⟩,
  ⟨67464899008798265985127906943129140401169718374188761231125371761148074, .black, true, true, true, true, none⟩,
  ⟨67464899008806680988985938281769687795222019085497918716363108155233994, .white, true, true, true, true, none⟩,
  ⟨67464899008806680988985938281769687795222019059803207692724267316945386, .black, true, true, true, true, none⟩,
  ⟨67485492140324915057120343558735441140652543802411235633078238267830882, .white, true, true, true, true, none⟩,
  ⟨67485492140324915057120343558735441140652543802411304836405593318534338, .black, true, true, true, true, some ⟨.white, (6,3), (4,3)⟩⟩,
  ⟨67485492140325562365110216423935890638969988020435243475818503871817218, .white, true, true, true, true, none⟩,
  ⟨67485492140325562365110216423935890638969988020435174272491148821113762, .black, true, true, true, true, some ⟨.white, (6,7), (4,7)⟩⟩]
def castleMate960Reach_ms2 : List Move := [
  .ordinary (6,6) (5,7) none,
  .ordinary (1,4) (1,2) none,
  .ordinary (2,1) (1,2) none,
  .ordinary (0,2) (3,5) none,
  .ordinary (1,2) (0,1) (some .queen),
  .ordinary (3,5) (2,5) none,
  .ordinary (3,6) (2,5) none,
  .ordinary (2,6) (1,7) none,
  .ordinary (2,5) (1,6) none,
  .ordinary (0,7) (0,6) none,
  .ordinary (5,7) (2,4) none]
def castleMate960Reach_new2 : List Snap := [
  ⟨4640563155268383010432636862843146471797622798719935373318682448435232, .black, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863087702285796660578629105362769361980, .white, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863087702285796660578629105363464422476, .black, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863087702285796907643181803072171322623, .white, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863087702285825814192622723730990922131, .black, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863090322281471934782873838786350799310, .white, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863092539200859997795712814375551140270, .black, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863092539200859997795712814513409632184, .white, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863090523819595651684204829473845916313, .black, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863090523819595651692855246633953680887, .white, false, false, false, false, none⟩,
  ⟨4640563155268383078424792936460863090523819595651692855478236219987207, .black, false, false, false, false, none⟩]
def castleMate960Reach_segs : List Seg := [(castleMate960Reach_ms1, castleMate960Reach_new1, 3), (castleMate960Reach_ms2, castleMate960Reach_new2, 2)]

theorem castleMate960Reach_seg1 : segBool960 (originOf [1, 6, 7, 3, 4, 2, 0, 5]) (initPast960 [1, 6, 7, 3, 4, 2, 0, 5]) 0 castleMate960Reach_ms1 castleMate960Reach_new1 3 = true := by
  decide +kernel
theorem castleMate960Reach_seg2 : segBool960 (originOf [1, 6, 7, 3, 4, 2, 0, 5]) (castleMate960Reach_new1 ++ (initPast960 [1, 6, 7, 3, 4, 2, 0, 5])) 3 castleMate960Reach_ms2 castleMate960Reach_new2 2 = true := by
  decide +kernel

theorem castleMate960Reach_segs_ok : SegsOK960 (originOf [1, 6, 7, 3, 4, 2, 0, 5]) (initPast960 [1, 6, 7, 3, 4, 2, 0, 5]) 0 castleMate960Reach_segs :=
  SegsOK960_cons castleMate960Reach_seg1 (SegsOK960_cons castleMate960Reach_seg2 (SegsOK960_nil _ _ _))

theorem castleMate960Reach_split : castleMate960Reach = chainMoves castleMate960Reach_segs := by decide +kernel

theorem castleMate960Reach_witness_ok : WitnessOK960 [1, 6, 7, 3, 4, 2, 0, 5] castleMate960Reach_segs castleMate960Reach_witness := by decide +kernel

theorem castleMate960Reach_final : mateBool (Final960 [1, 6, 7, 3, 4, 2, 0, 5] castleMate960Reach_segs).cur = true := by decide +kernel

/-- Historique `GameHistory960` depuis la rangée NRQBBNKR, terminée par un mat. -/
theorem castleMate960Reach_history : ∃ f, run960 (h0_960 [1, 6, 7, 3, 4, 2, 0, 5]) castleMate960Reach = some f ∧
    GameHistory960 (rankOfCode [1, 6, 7, 3, 4, 2, 0, 5]) (position960 f.cur) (f.past.map position960) f.quiet ∧
    Checkmate960 (position960 f.cur) := by
  rw [castleMate960Reach_split]; exact segments960_mate [1, 6, 7, 3, 4, 2, 0, 5] castleMate960Reach_segs castleMate960Reach_witness (by decide +kernel) castleMate960Reach_segs_ok castleMate960Reach_witness_ok castleMate960Reach_final

#print axioms castleMate960Reach_history

/-- Partie justificative : la position atteinte est équivalente (9.2.3) à la FEN
    Chess960 donnée, avec le même compteur de demi-coups. -/
theorem castleMate960Reach_reach : ∃ f, run960 (h0_960 [1, 6, 7, 3, 4, 2, 0, 5]) castleMate960Reach = some f ∧
    GameHistory960 (rankOfCode [1, 6, 7, 3, 4, 2, 0, 5]) (position960 f.cur) (f.past.map position960) f.quiet ∧
    ∃ i, fen960Input "1Q1b2k1/1p4Pb/p1ppB3/4p2p/1P1P3P/2B1N3/2PQ1P2/N1K3R1 b - - 2 26" = some i ∧
      RepetitionEquivalent960 (position960 f.cur) (position960 i) ∧
      fen960Half "1Q1b2k1/1p4Pb/p1ppB3/4p2p/1P1P3P/2B1N3/2PQ1P2/N1K3R1 b - - 2 26" = some f.quiet := by
  rw [castleMate960Reach_split]
  exact segments960_reach _ [1, 6, 7, 3, 4, 2, 0, 5] castleMate960Reach_segs castleMate960Reach_witness (by decide +kernel) castleMate960Reach_segs_ok castleMate960Reach_witness_ok (by decide +kernel)

#print axioms castleMate960Reach_reach
#print axioms castleMate960Reach_names
#print axioms castleMate960Reach_rank
