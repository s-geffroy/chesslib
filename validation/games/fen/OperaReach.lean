import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `opera.pgn`
    (sha256 d93f3238487fd5479ffaaaa84bc50b84114277b1bdc2d6f4f8f7037fd8e39cbf), python-chess 1.11.2 :
    33 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck GameSegments FenCheck

def operaReach : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (0,2) (4,6) none,
  .ordinary (4,3) (3,4) none,
  .ordinary (4,6) (5,5) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (2,3) (3,4) none,
  .ordinary (7,5) (4,2) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (5,1) none,
  .ordinary (0,3) (1,4) none,
  .ordinary (7,1) (5,2) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (7,2) (3,6) none,
  .ordinary (1,1) (3,1) none,
  .ordinary (5,2) (3,1) none,
  .ordinary (2,2) (3,1) none,
  .ordinary (4,2) (3,1) none,
  .ordinary (0,1) (1,3) none,
  .castle .long,
  .ordinary (0,0) (0,3) none,
  .ordinary (7,3) (1,3) none,
  .ordinary (0,3) (1,3) none,
  .ordinary (7,7) (7,3) none,
  .ordinary (1,4) (2,4) none,
  .ordinary (3,1) (1,3) none,
  .ordinary (2,5) (1,3) none,
  .ordinary (5,1) (0,1) none,
  .ordinary (1,3) (0,1) none,
  .ordinary (7,3) (0,3) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem operaReach_names : operaReach.map moveName =
    ["e2e4", "e7e5", "g1f3", "d7d6", "d2d4", "c8g4", "d4e5", "g4f3", "d1f3", "d6e5", "f1c4", "g8f6", "f3b3", "d8e7", "b1c3", "c7c6", "c1g5", "b7b5", "c3b5", "c6b5", "c4b5", "b8d7", "O-O-O", "a8d8", "d1d7", "d8d7", "h1d1", "e7e6", "b5d7", "f6d7", "b3b8", "d7b8", "d1d8"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (dernier coup (mat), 1 demi-coups) :
    certificat qu'aucune position jouée n'était morte. -/
def operaReach_witness : List Move := [
  .ordinary (7,3) (0,3) none]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus ;
    chaque segment est vérifié séparément par le noyau (mémoire bornée).
    Instantanés : échiquier encodé (base 13), trait, droits de roque, dernier double pas. -/
def operaReach_ms1 : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (0,2) (4,6) none,
  .ordinary (4,3) (3,4) none,
  .ordinary (4,6) (5,5) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (2,3) (3,4) none,
  .ordinary (7,5) (4,2) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (5,1) none,
  .ordinary (0,3) (1,4) none,
  .ordinary (7,1) (5,2) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (7,2) (3,6) none,
  .ordinary (1,1) (3,1) none,
  .ordinary (5,2) (3,1) none,
  .ordinary (2,2) (3,1) none,
  .ordinary (4,2) (3,1) none,
  .ordinary (0,1) (1,3) none,
  .castle .long,
  .ordinary (0,0) (0,3) none,
  .ordinary (7,3) (1,3) none,
  .ordinary (0,3) (1,3) none,
  .ordinary (7,7) (7,3) none,
  .ordinary (1,4) (2,4) none,
  .ordinary (3,1) (1,3) none,
  .ordinary (2,5) (1,3) none,
  .ordinary (5,1) (0,1) none,
  .ordinary (1,3) (0,1) none,
  .ordinary (7,3) (0,3) none]
def operaReach_new1 : List Snap := [
  ⟨243725717788760437449391054950473815355858334998085358748867789433, .black, false, false, true, false, none⟩,
  ⟨2355841770940972553817432040625571545982649359920352006270808284153, .white, false, false, true, false, none⟩,
  ⟨2355841770940972553817432040625571545982649359920352020608091436410, .black, false, false, true, false, none⟩,
  ⟨2355841770940972553840909302751066089968094216967039130783472080410, .white, false, false, true, false, none⟩,
  ⟨2355841770940972553840909302751066089968096193483271709425811745529, .black, false, false, true, false, none⟩,
  ⟨2355841770940972553840909302751066089989265423527872171969026722867, .white, false, false, true, false, none⟩,
  ⟨2355841770940972553840909302751066089989265214473270904559169243347, .black, false, false, true, false, none⟩,
  ⟨60324390319798119016025091460183542252791140936994408724131179949431827, .white, false, false, true, false, none⟩,
  ⟨60324390319798119016025091460183542252791140936994408724120426987089575, .black, false, false, true, false, none⟩,
  ⟨60326502435851271228141459501169217350521767728019330990775117569169231, .white, false, false, true, false, none⟩,
  ⟨60326502435851271228141459501169217350521767728019330990775117569147271, .black, false, false, true, true, none⟩,
  ⟨60365333838499848447897644258335074677574784270158001994155502740206759, .white, true, true, true, true, none⟩,
  ⟨60365333838499848447897644258335074677574784270158001994141165457054567, .black, true, true, true, true, none⟩,
  ⟨60365333838499848447897644258335299166661547354032101748196249014150806, .white, true, true, true, true, none⟩,
  ⟨60365333838499848447897644258335299166661512071982814601961582562204244, .black, true, true, true, true, none⟩,
  ⟨60365333838499848447897766340098351738290271667289531709017824695251847, .white, true, true, true, true, some ⟨.black, (1,1), (3,1)⟩⟩,
  ⟨60365333838499848447897766340098351738290222272419427641301236711569607, .black, true, true, true, true, none⟩,
  ⟨60365455691349068767827556804001371447607002271721030583235400986561047, .white, true, true, true, true, none⟩,
  ⟨60365455691349068767827556804001371447607002271720243395387702294252087, .black, true, true, true, true, none⟩,
  ⟨60365461940213131348336654746028217323012983954886751280008422036620415, .white, true, true, true, true, none⟩,
  ⟨60365461940213131348336654746028217323012983954886751279752143100297291, .black, true, true, true, true, none⟩,
  ⟨60365461940213131349007165352332341499237289072140135146361014294793691, .white, true, true, true, true, none⟩,
  ⟨60365461940213131349007165352332341499237289070163618913773411191772859, .black, true, true, true, true, none⟩,
  ⟨60633172649950174234756814547266435647507499974338475924558397716455031, .white, true, true, true, true, none⟩,
  ⟨60633172649950174234756814547266435647414482377532734989299408628596644, .black, true, true, true, true, none⟩,
  ⟨60635812795016614500438701865351529256192398316002232265584048314338401, .white, true, true, true, true, none⟩,
  ⟨60635812795016614499499954167593678135819649596321522382519758309726711, .black, true, true, true, true, none⟩,
  ⟨60635812795016614499499954167594650921955184912151671335894526401622194, .white, true, true, true, true, none⟩,
  ⟨60635812795016614499499954148359752503252326844877778443752151201038754, .black, true, true, true, true, some ⟨.white, (6,3), (4,3)⟩⟩,
  ⟨60635812795017261807489827013560202001569771062901717083165061754321634, .white, true, true, true, true, none⟩,
  ⟨60635812795017261807489827013560202001569771062891483641144978754305154, .black, true, true, true, true, none⟩,
  ⟨62955972279404966817051906402897796990355984778924421331960211767352506, .white, true, true, true, true, some ⟨.black, (1,4), (3,4)⟩⟩,
  ⟨62955972279404966817051906402897796990247464249305784558616411617471226, .black, true, true, true, true, some ⟨.white, (6,4), (4,4)⟩⟩]
def operaReach_segs : List Seg := [(operaReach_ms1, operaReach_new1, 1)]

theorem operaReach_seg1 : segBool initPast 0 operaReach_ms1 operaReach_new1 1 = true := by
  decide +kernel

theorem operaReach_segs_ok : SegsOK initPast 0 operaReach_segs :=
  SegsOK_cons operaReach_seg1 (SegsOK_nil _ _)

theorem operaReach_split : operaReach = chainMoves operaReach_segs := by decide +kernel

theorem operaReach_witness_ok : WitnessOK operaReach_segs operaReach_witness := by decide +kernel

theorem operaReach_final : mateBool (Final operaReach_segs).cur = true := by decide +kernel

/-- Historique `GameHistory` depuis la position initiale, terminée par un mat. -/
theorem operaReach_history : ∃ f, GameHistoryCheck.run h0 operaReach = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
    Checkmate f.cur.state := by
  rw [operaReach_split]; exact segments_mate operaReach_segs operaReach_witness operaReach_segs_ok operaReach_witness_ok operaReach_final

#print axioms operaReach_history

/-- Partie justificative : la position atteinte est équivalente (9.2.3) à la FEN
    donnée, avec le même compteur de demi-coups. -/
theorem operaReach_reach : ∃ f, GameHistoryCheck.run h0 operaReach = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
    ∃ i, fenInput "1n1Rkb1r/p4ppp/4q3/4p1B1/4P3/8/PPP2PPP/2K5 b k - 1 17" = some i ∧ RepetitionEquivalent f.cur.state i.state ∧
      fenHalf "1n1Rkb1r/p4ppp/4q3/4p1B1/4P3/8/PPP2PPP/2K5 b k - 1 17" = some f.quiet := by
  rw [operaReach_split]
  exact segments_reach _ operaReach_segs operaReach_witness operaReach_segs_ok operaReach_witness_ok (by decide +kernel)

#print axioms operaReach_reach
#print axioms operaReach_names
