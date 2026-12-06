import Chesslib.MechanicsQualified
/-! Généré par `validation/games/fen_check.py` (graine 20261205) : test différentiel de
    `parseFEN` contre python-chess 1.11.2 (194 FEN valides, aller-retour
    `toFEN`, 15 FEN invalides). Tout est vérifié par le noyau Lean. -/
open Chesslib FenCheck GameSegments

example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" =
    some (((⟨62955972279413381820920253650503640468374239083616986870984248810148666, .white, true, true, true, true, none⟩) : Snap), 0, 1) := by decide +kernel
example : (parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" := by
  decide +kernel
example : parseFEN "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1" =
    some (((⟨60365333838527035542791301456636699757300435535815501150104994061374898, .white, true, true, true, true, none⟩) : Snap), 0, 1) := by decide +kernel
example : (parseFEN "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1").map (fun (s, h, f) => toFEN s h f) = some "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1" := by
  decide +kernel
example : parseFEN "rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3" =
    some (((⟨62955972279404966817051906402885150771718584567971764909854088938464666, .white, true, true, true, true, some ⟨.black, (1,3), (3,3)⟩⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/ppp1pppp/8/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/pppp1ppp/8/8/3pP3/8/PPP2PPP/RNBQKBNR b KQkq e3 0 3" =
    some (((⟨62955972279404319509062033537703184208185126345366893375539319755905121, .black, true, true, true, true, some ⟨.white, (6,4), (4,4)⟩⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/pppp1ppp/8/8/3pP3/8/PPP2PPP/RNBQKBNR b KQkq e3 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/pppp1ppp/8/8/3pP3/8/PPP2PPP/RNBQKBNR b KQkq e3 0 3" := by
  decide +kernel
example : parseFEN "8/8/8/8/8/8/8/K6k b - - 99 150" =
    some (((⟨180972441224286543669957291165704760033380267541435300234451727790164610, .black, false, false, false, false, none⟩) : Snap), 99, 150) := by decide +kernel
example : (parseFEN "8/8/8/8/8/8/8/K6k b - - 99 150").map (fun (s, h, f) => toFEN s h f) = some "8/8/8/8/8/8/8/K6k b - - 99 150" := by
  decide +kernel
example : parseFEN "4k3/1P6/8/8/8/8/6p1/4K3 w - - 0 60" =
    some (((⟨41186272991417712523970731893975577601852134129125313555490315860334, .white, false, false, false, false, none⟩) : Snap), 0, 60) := by decide +kernel
example : (parseFEN "4k3/1P6/8/8/8/8/6p1/4K3 w - - 0 60").map (fun (s, h, f) => toFEN s h f) = some "4k3/1P6/8/8/8/8/6p1/4K3 w - - 0 60" := by
  decide +kernel
example : parseFEN "r3k3/8/8/8/8/8/8/4K2R b Kq - 7 40" =
    some (((⟨60365332857116798391856795391087130690179000887790841919500820560853136, .black, true, false, false, true, none⟩) : Snap), 7, 40) := by decide +kernel
example : (parseFEN "r3k3/8/8/8/8/8/8/4K2R b Kq - 7 40").map (fun (s, h, f) => toFEN s h f) = some "r3k3/8/8/8/8/8/8/4K2R b Kq - 7 40" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1pppppp1/7p/p4P2/8/P7/1PPPP1PP/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972279303986475999063473641817160686786881090887096323608917710426, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/1pppppp1/7p/p4P2/8/P7/1PPPP1PP/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1pppppp1/7p/p4P2/8/P7/1PPPP1PP/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1ppppp2/7p/p4Pp1/8/P6P/1PPPP1P1/RNBQKBNR b KQkq - 0 4" =
    some (((⟨62955972260816222999904212480359192446122093640421506724118976440880506, .black, true, true, true, true, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/1ppppp2/7p/p4Pp1/8/P6P/1PPPP1P1/RNBQKBNR b KQkq - 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1ppppp2/7p/p4Pp1/8/P6P/1PPPP1P1/RNBQKBNR b KQkq - 0 4" := by
  decide +kernel
example : parseFEN "rnbqkbnr/2pppp2/1p5p/p4P2/3P2pP/PP6/2P1P1P1/RNBQKBNR w KQkq - 0 8" =
    some (((⟨62955972260815571839025500181684778502004480602116334676383704282619706, .white, true, true, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rnbqkbnr/2pppp2/1p5p/p4P2/3P2pP/PP6/2P1P1P1/RNBQKBNR w KQkq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/2pppp2/1p5p/p4P2/3P2pP/PP6/2P1P1P1/RNBQKBNR w KQkq - 0 8" := by
  decide +kernel
example : parseFEN "rnbqk1nr/2pp1pb1/1p5p/4pP2/p1PP2pP/PP6/2Q1PKP1/RNB2BNR w kq - 2 11" =
    some (((⟨62912145853369232911031140296305501351080462433445409508530353951854402, .white, false, false, true, true, none⟩) : Snap), 2, 11) := by decide +kernel
example : (parseFEN "rnbqk1nr/2pp1pb1/1p5p/4pP2/p1PP2pP/PP6/2Q1PKP1/RNB2BNR w kq - 2 11").map (fun (s, h, f) => toFEN s h f) = some "rnbqk1nr/2pp1pb1/1p5p/4pP2/p1PP2pP/PP6/2Q1PKP1/RNB2BNR w kq - 2 11" := by
  decide +kernel
example : parseFEN "rnbqk2r/2ppnpb1/1p5p/4pP2/p1PPQ1pP/PP2P3/5KP1/RNB2BNR b kq - 2 12" =
    some (((⟨62912145853360568942561619394189176478884135789966017462923785853515818, .black, false, false, true, true, none⟩) : Snap), 2, 12) := by decide +kernel
example : (parseFEN "rnbqk2r/2ppnpb1/1p5p/4pP2/p1PPQ1pP/PP2P3/5KP1/RNB2BNR b kq - 2 12").map (fun (s, h, f) => toFEN s h f) = some "rnbqk2r/2ppnpb1/1p5p/4pP2/p1PPQ1pP/PP2P3/5KP1/RNB2BNR b kq - 2 12" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1pp1pppp/p2p4/8/8/4P3/PPPP1PPP/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972279404966817062222311863093074321938372318067485682853988223066, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/1pp1pppp/p2p4/8/8/4P3/PPPP1PPP/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1pp1pppp/p2p4/8/8/4P3/PPPP1PPP/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1pp2ppp/p2pp3/8/6P1/4P3/PPPP1P1P/RNBQKBNR b KQkq g3 0 4" =
    some (((⟨62955972277982831163311537466475545270896991373857911441779447425949946, .black, true, true, true, true, some ⟨.white, (6,6), (4,6)⟩⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/1pp2ppp/p2pp3/8/6P1/4P3/PPPP1P1P/RNBQKBNR b KQkq g3 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1pp2ppp/p2pp3/8/6P1/4P3/PPPP1P1P/RNBQKBNR b KQkq g3 0 4" := by
  decide +kernel
example : parseFEN "rnbq1bnr/1pp2kpp/p2pp3/5p2/B5P1/2P1P3/PP1P1P1P/RNBQK1NR w KQ - 5 8" =
    some (((⟨62688261568245738484639651399714952534921430450023392099543972404647414, .white, true, true, false, false, none⟩) : Snap), 5, 8) := by decide +kernel
example : (parseFEN "rnbq1bnr/1pp2kpp/p2pp3/5p2/B5P1/2P1P3/PP1P1P1P/RNBQK1NR w KQ - 5 8").map (fun (s, h, f) => toFEN s h f) = some "rnbq1bnr/1pp2kpp/p2pp3/5p2/B5P1/2P1P3/PP1P1P1P/RNBQK1NR w KQ - 5 8" := by
  decide +kernel
example : parseFEN "rnbq1bnr/2p2kpp/3pp3/pp6/B3p1P1/2PQ4/PP1P1P1P/RNB1K1NR w KQ - 0 11" =
    some (((⟨62685621423179298219487843096892648466522881411619915470014262655725809, .white, true, true, false, false, none⟩) : Snap), 0, 11) := by decide +kernel
example : (parseFEN "rnbq1bnr/2p2kpp/3pp3/pp6/B3p1P1/2PQ4/PP1P1P1P/RNB1K1NR w KQ - 0 11").map (fun (s, h, f) => toFEN s h f) = some "rnbq1bnr/2p2kpp/3pp3/pp6/B3p1P1/2PQ4/PP1P1P1P/RNB1K1NR w KQ - 0 11" := by
  decide +kernel
example : parseFEN "rnbq1b1r/2p1nkpp/3pp3/pp6/B3p1PP/2P5/PP1PQP2/RNB1K1NR b KQ - 2 12" =
    some (((⟨62685621404733609740066708687647766927462556156544904083686688902348925, .black, true, true, false, false, none⟩) : Snap), 2, 12) := by decide +kernel
example : (parseFEN "rnbq1b1r/2p1nkpp/3pp3/pp6/B3p1PP/2P5/PP1PQP2/RNB1K1NR b KQ - 2 12").map (fun (s, h, f) => toFEN s h f) = some "rnbq1b1r/2p1nkpp/3pp3/pp6/B3p1PP/2P5/PP1PQP2/RNB1K1NR b KQ - 2 12" := by
  decide +kernel
example : parseFEN "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4p3/PP1P1P2/RNBQK1NR w KQ - 0 17" =
    some (((⟨62688261549757974985942582822663035219747854440806180079489625899988698, .white, true, true, false, false, none⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4p3/PP1P1P2/RNBQK1NR w KQ - 0 17").map (fun (s, h, f) => toFEN s h f) = some "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4p3/PP1P1P2/RNBQK1NR w KQ - 0 17" := by
  decide +kernel
example : parseFEN "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4P3/PP1P4/RNBQK1NR b KQ - 0 17" =
    some (((⟨62688261549648579935592173149755015347151060260247160763388869931830679, .black, true, true, false, false, none⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4P3/PP1P4/RNBQK1NR b KQ - 0 17").map (fun (s, h, f) => toFEN s h f) = some "rnbq1b1r/4nkpp/2ppp3/p7/p1P3PP/4P3/PP1P4/RNBQK1NR b KQ - 0 17" := by
  decide +kernel
example : parseFEN "rnbq1bnr/5k2/3pp1pp/p1p5/p1P3PP/BP1PP2R/P7/RN1QK1N1 b Q - 1 21" =
    some (((⟨2363993102718378312517106490287904254516573403254549545581005179667199, .black, false, true, false, false, none⟩) : Snap), 1, 21) := by decide +kernel
example : (parseFEN "rnbq1bnr/5k2/3pp1pp/p1p5/p1P3PP/BP1PP2R/P7/RN1QK1N1 b Q - 1 21").map (fun (s, h, f) => toFEN s h f) = some "rnbq1bnr/5k2/3pp1pp/p1p5/p1P3PP/BP1PP2R/P7/RN1QK1N1 b Q - 1 21" := by
  decide +kernel
example : parseFEN "rnb2bnr/5k2/3pp1pp/p1p5/p1P3P1/BP1PP1Nq/P7/RN1QK3 w Q - 0 24" =
    some (((⟨43833618330673464821954846059237628847128616839480011671295671325654, .white, false, true, false, false, none⟩) : Snap), 0, 24) := by decide +kernel
example : (parseFEN "rnb2bnr/5k2/3pp1pp/p1p5/p1P3P1/BP1PP1Nq/P7/RN1QK3 w Q - 0 24").map (fun (s, h, f) => toFEN s h f) = some "rnb2bnr/5k2/3pp1pp/p1p5/p1P3P1/BP1PP1Nq/P7/RN1QK3 w Q - 0 24" := by
  decide +kernel
example : parseFEN "rn3bnr/1b3k2/3p2pp/p1p1p1P1/p1P5/BP1PP1Nq/P2K4/RN1Q4 w - - 0 26" =
    some (((⟨2647355298089176492015235909895996576765313076178437801868328373266, .white, false, false, false, false, none⟩) : Snap), 0, 26) := by decide +kernel
example : (parseFEN "rn3bnr/1b3k2/3p2pp/p1p1p1P1/p1P5/BP1PP1Nq/P2K4/RN1Q4 w - - 0 26").map (fun (s, h, f) => toFEN s h f) = some "rn3bnr/1b3k2/3p2pp/p1p1p1P1/p1P5/BP1PP1Nq/P2K4/RN1Q4 w - - 0 26" := by
  decide +kernel
example : parseFEN "rn4nr/5k2/3p2pb/p2PpN2/ppP5/B3Pb2/P2K4/RN1Q1q2 b - - 1 30" =
    some (((⟨984253291000579505988875903033294670824077198147464217348481950100653, .black, false, false, false, false, none⟩) : Snap), 1, 30) := by decide +kernel
example : (parseFEN "rn4nr/5k2/3p2pb/p2PpN2/ppP5/B3Pb2/P2K4/RN1Q1q2 b - - 1 30").map (fun (s, h, f) => toFEN s h f) = some "rn4nr/5k2/3p2pb/p2PpN2/ppP5/B3Pb2/P2K4/RN1Q1q2 b - - 1 30" := by
  decide +kernel
example : parseFEN "rn4nr/5k2/3p2pb/p1PPp3/1p3qb1/p3P3/PB6/RNK1Q3 w - - 1 35" =
    some (((⟨34572801789940388040109763096105955489236013574332814898335410437399, .white, false, false, false, false, none⟩) : Snap), 1, 35) := by decide +kernel
example : (parseFEN "rn4nr/5k2/3p2pb/p1PPp3/1p3qb1/p3P3/PB6/RNK1Q3 w - - 1 35").map (fun (s, h, f) => toFEN s h f) = some "rn4nr/5k2/3p2pb/p1PPp3/1p3qb1/p3P3/PB6/RNK1Q3 w - - 1 35" := by
  decide +kernel
example : parseFEN "1n4nr/5k2/r2P2pb/p2Pp3/1p4b1/p3P1q1/PB1N4/R1K1Q3 w - - 3 37" =
    some (((⟨34566552927172442687910257895383408107032586896227349891251095624372, .white, false, false, false, false, none⟩) : Snap), 3, 37) := by decide +kernel
example : (parseFEN "1n4nr/5k2/r2P2pb/p2Pp3/1p4b1/p3P1q1/PB1N4/R1K1Q3 w - - 3 37").map (fun (s, h, f) => toFEN s h f) = some "1n4nr/5k2/r2P2pb/p2Pp3/1p4b1/p3P1q1/PB1N4/R1K1Q3 w - - 3 37" := by
  decide +kernel
example : parseFEN "1n4nr/5k2/r2P2pb/p2Pp3/1p1BP1b1/p5q1/P2N4/R1K1Q3 b - - 4 39" =
    some (((⟨34566552927160952003217907538897594272064959332479389197063388727404, .black, false, false, false, false, none⟩) : Snap), 4, 39) := by decide +kernel
example : (parseFEN "1n4nr/5k2/r2P2pb/p2Pp3/1p1BP1b1/p5q1/P2N4/R1K1Q3 b - - 4 39").map (fun (s, h, f) => toFEN s h f) = some "1n4nr/5k2/r2P2pb/p2Pp3/1p1BP1b1/p5q1/P2N4/R1K1Q3 b - - 4 39" := by
  decide +kernel
example : parseFEN "1n2k1nr/B7/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 b - - 3 43" =
    some (((⟨19723600676780067536249044371336679497845150192312424003638750567, .black, false, false, false, false, none⟩) : Snap), 3, 43) := by decide +kernel
example : (parseFEN "1n2k1nr/B7/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 b - - 3 43").map (fun (s, h, f) => toFEN s h f) = some "1n2k1nr/B7/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 b - - 3 43" := by
  decide +kernel
example : parseFEN "1n2k2r/B3n3/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 w - - 4 44" =
    some (((⟨19723600676780067536249044371336679497845150192312610388281115943, .white, false, false, false, false, none⟩) : Snap), 4, 44) := by decide +kernel
example : (parseFEN "1n2k2r/B3n3/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 w - - 4 44").map (fun (s, h, f) => toFEN s h f) = some "1n2k2r/B3n3/r2P2pb/p2Pp3/1p2P3/p4b2/P2N2q1/RK6 w - - 4 44" := by
  decide +kernel
example : parseFEN "rn2k1r1/4n3/3P2pb/p2Pp3/1p2P3/p4b2/PB1N2q1/RK6 b - - 13 48" =
    some (((⟨19723600688270741912690438479424567544506754412520257832975000819, .black, false, false, false, false, none⟩) : Snap), 13, 48) := by decide +kernel
example : (parseFEN "rn2k1r1/4n3/3P2pb/p2Pp3/1p2P3/p4b2/PB1N2q1/RK6 b - - 13 48").map (fun (s, h, f) => toFEN s h f) = some "rn2k1r1/4n3/3P2pb/p2Pp3/1p2P3/p4b2/PB1N2q1/RK6 b - - 13 48" := by
  decide +kernel
example : parseFEN "rn2k1r1/4n3/3P2pb/p2Pp3/1p2q3/p7/P2Nb3/RKB5 w - - 0 50" =
    some (((⟨141560882139942347957268448664974916059468822710695357941912302610, .white, false, false, false, false, none⟩) : Snap), 0, 50) := by decide +kernel
example : (parseFEN "rn2k1r1/4n3/3P2pb/p2Pp3/1p2q3/p7/P2Nb3/RKB5 w - - 0 50").map (fun (s, h, f) => toFEN s h f) = some "rn2k1r1/4n3/3P2pb/p2Pp3/1p2q3/p7/P2Nb3/RKB5 w - - 0 50" := by
  decide +kernel
example : parseFEN "r3kbr1/8/N1nP2p1/p2Ppn2/1p6/p7/P3b3/RKB5 w - - 5 53" =
    some (((⟨141560880845326368211537906712003728406411412161344047676718123495, .white, false, false, false, false, none⟩) : Snap), 5, 53) := by decide +kernel
example : (parseFEN "r3kbr1/8/N1nP2p1/p2Ppn2/1p6/p7/P3b3/RKB5 w - - 5 53").map (fun (s, h, f) => toFEN s h f) = some "r3kbr1/8/N1nP2p1/p2Ppn2/1p6/p7/P3b3/RKB5 w - - 5 53" := by
  decide +kernel
example : parseFEN "rnbqkbnr/2pppppp/p7/1p6/8/P2P3P/1PP1PPP1/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972260924970742203647365657977915640944769995857675329195418029946, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/2pppppp/p7/1p6/8/P2P3P/1PP1PPP1/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/2pppppp/p7/1p6/8/P2P3P/1PP1PPP1/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/2ppppp1/p7/1p5p/5P2/P2P3P/1PP1P1P1/RNBQKBNR b KQkq f3 0 4" =
    some (((⟨62955972260815575691915133146782012938412475496095218650876241202395386, .black, true, true, true, true, some ⟨.white, (6,5), (4,5)⟩⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/2ppppp1/p7/1p5p/5P2/P2P3P/1PP1P1P1/RNBQKBNR b KQkq f3 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/2ppppp1/p7/1p5p/5P2/P2P3P/1PP1P1P1/RNBQKBNR b KQkq f3 0 4" := by
  decide +kernel
example : parseFEN "r1bqkbnr/2p1p1p1/p1n5/3p1p1p/1p2PP2/P2P3P/1PP1BKP1/RNBQ2NR w kq - 0 8" =
    some (((⟨62647075288715264979364086962118892142553521091246557524273220961397310, .white, false, false, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "r1bqkbnr/2p1p1p1/p1n5/3p1p1p/1p2PP2/P2P3P/1PP1BKP1/RNBQ2NR w kq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "r1bqkbnr/2p1p1p1/p1n5/3p1p1p/1p2PP2/P2P3P/1PP1BKP1/RNBQ2NR w kq - 0 8" := by
  decide +kernel
example : parseFEN "r1bqkbnr/2p3p1/p1n5/3ppp1p/1p1PPP2/P1N4P/1PP1BKP1/1RBQ2NR w kq - 3 11" =
    some (((⟨62647080576215625624409678609476066778391326844710499563389921409112390, .white, false, false, true, true, none⟩) : Snap), 3, 11) := by decide +kernel
example : (parseFEN "r1bqkbnr/2p3p1/p1n5/3ppp1p/1p1PPP2/P1N4P/1PP1BKP1/1RBQ2NR w kq - 3 11").map (fun (s, h, f) => toFEN s h f) = some "r1bqkbnr/2p3p1/p1n5/3ppp1p/1p1PPP2/P1N4P/1PP1BKP1/1RBQ2NR w kq - 3 11" := by
  decide +kernel
example : parseFEN "r1bqk1nr/2p3p1/p1n5/2bppp1p/1p1PPPB1/P1N1B2P/1PP2KP1/1R1Q2NR b kq - 6 12" =
    some (((⟨62646958723341160292905794136063037685292769402927959666198277646761474, .black, false, false, true, true, none⟩) : Snap), 6, 12) := by decide +kernel
example : (parseFEN "r1bqk1nr/2p3p1/p1n5/2bppp1p/1p1PPPB1/P1N1B2P/1PP2KP1/1R1Q2NR b kq - 6 12").map (fun (s, h, f) => toFEN s h f) = some "r1bqk1nr/2p3p1/p1n5/2bppp1p/1p1PPPB1/P1N1B2P/1PP2KP1/1R1Q2NR b kq - 6 12" := by
  decide +kernel
example : parseFEN "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1p2PPB1/P3B2P/1PP2KP1/2RQ2NR w q - 5 17" =
    some (((⟨62647108696078662225126952625256575056360646960802548806634289373726903, .white, false, false, false, true, none⟩) : Snap), 5, 17) := by decide +kernel
example : (parseFEN "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1p2PPB1/P3B2P/1PP2KP1/2RQ2NR w q - 5 17").map (fun (s, h, f) => toFEN s h f) = some "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1p2PPB1/P3B2P/1PP2KP1/2RQ2NR w q - 5 17" := by
  decide +kernel
example : parseFEN "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1P2PPB1/4B2P/1PP2KP1/2RQ2NR b q - 0 17" =
    some (((⟨62647108696078662225126952264067892435046626437307203428865145224157384, .black, false, false, false, true, none⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1P2PPB1/4B2P/1PP2KP1/2RQ2NR b q - 0 17").map (fun (s, h, f) => toFEN s h f) = some "rq2k1n1/1bp3p1/p2b3r/nN1pPp1p/1P2PPB1/4B2P/1PP2KP1/2RQ2NR b q - 0 17" := by
  decide +kernel
example : parseFEN "rq2k1n1/1bp3p1/p3P3/nNbp4/1P2pPp1/4B2r/1PP3PR/2RQK1N1 b q - 0 21" =
    some (((⟨2364148438329484003089505457945219295683238791161087640348881423269355, .black, false, false, false, true, none⟩) : Snap), 0, 21) := by decide +kernel
example : (parseFEN "rq2k1n1/1bp3p1/p3P3/nNbp4/1P2pPp1/4B2r/1PP3PR/2RQK1N1 b q - 0 21").map (fun (s, h, f) => toFEN s h f) = some "rq2k1n1/1bp3p1/p3P3/nNbp4/1P2pPp1/4B2r/1PP3PR/2RQK1N1 b q - 0 21" := by
  decide +kernel
example : parseFEN "rq2k1n1/1bp1b1p1/p3P2r/1N1p1P2/1P2p1p1/1n6/1PPB2PR/2RQK1N1 w q - 1 24" =
    some (((⟨2364148438331425700387693644678270471484891998362491395115240863738687, .white, false, false, false, true, none⟩) : Snap), 1, 24) := by decide +kernel
example : (parseFEN "rq2k1n1/1bp1b1p1/p3P2r/1N1p1P2/1P2p1p1/1n6/1PPB2PR/2RQK1N1 w q - 1 24").map (fun (s, h, f) => toFEN s h f) = some "rq2k1n1/1bp1b1p1/p3P2r/1N1p1P2/1P2p1p1/1n6/1PPB2PR/2RQK1N1 w q - 1 24" := by
  decide +kernel
example : parseFEN "rq2k1n1/1b2b1p1/p1p1P2r/3p1P2/1P2p3/Nn3Np1/1PPB2PR/2RQK3 w q - 0 26" =
    some (((⟨43988953943720703029335283663239111864443540771096936103932303924271, .white, false, false, false, true, none⟩) : Snap), 0, 26) := by decide +kernel
example : (parseFEN "rq2k1n1/1b2b1p1/p1p1P2r/3p1P2/1P2p3/Nn3Np1/1PPB2PR/2RQK3 w q - 0 26").map (fun (s, h, f) => toFEN s h f) = some "rq2k1n1/1b2b1p1/p1p1P2r/3p1P2/1P2p3/Nn3Np1/1PPB2PR/2RQK3 w q - 0 26" := by
  decide +kernel
example : parseFEN "rnb1kbnr/pppqpppp/3p4/8/7P/1P4P1/P1PPPP2/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972259503478839929266978534065165290556092438125419192471220383866, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnb1kbnr/pppqpppp/3p4/8/7P/1P4P1/P1PPPP2/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnb1kbnr/pppqpppp/3p4/8/7P/1P4P1/P1PPPP2/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnb1kbnr/ppp1pppp/3p4/8/6qP/1P4PR/P1PPPP2/RNBQKBN1 b Qkq - 2 4" =
    some (((⟨2631825665423148674997856508333874658257377042520458763621059161729958, .black, false, true, true, true, none⟩) : Snap), 2, 4) := by decide +kernel
example : (parseFEN "rnb1kbnr/ppp1pppp/3p4/8/6qP/1P4PR/P1PPPP2/RNBQKBN1 b Qkq - 2 4").map (fun (s, h, f) => toFEN s h f) = some "rnb1kbnr/ppp1pppp/3p4/8/6qP/1P4PR/P1PPPP2/RNBQKBN1 b Qkq - 2 4" := by
  decide +kernel
example : parseFEN "r2k1bnr/p1pnpppp/b2p4/1p6/P4PqP/1P4PR/R1PPP3/1NBQKBN1 w - - 3 8" =
    some (((⟨2631824703950052573144414319751318438759281573474708259527104652278830, .white, false, false, false, false, none⟩) : Snap), 3, 8) := by decide +kernel
example : (parseFEN "r2k1bnr/p1pnpppp/b2p4/1p6/P4PqP/1P4PR/R1PPP3/1NBQKBN1 w - - 3 8").map (fun (s, h, f) => toFEN s h f) = some "r2k1bnr/p1pnpppp/b2p4/1p6/P4PqP/1P4PR/R1PPP3/1NBQKBN1 w - - 3 8" := by
  decide +kernel
example : parseFEN "r2k1bnr/p1pnppp1/b2p4/5P1p/Pp5P/1PP3R1/R2PP3/1NBQKBN1 w - - 0 11" =
    some (((⟨2631824703950002694796135177911154355334776650876420953366432412430610, .white, false, false, false, false, none⟩) : Snap), 0, 11) := by decide +kernel
example : (parseFEN "r2k1bnr/p1pnppp1/b2p4/5P1p/Pp5P/1PP3R1/R2PP3/1NBQKBN1 w - - 0 11").map (fun (s, h, f) => toFEN s h f) = some "r2k1bnr/p1pnppp1/b2p4/5P1p/Pp5P/1PP3R1/R2PP3/1NBQKBN1 w - - 0 11" := by
  decide +kernel
example : parseFEN "rn1k1bnr/p1p1ppp1/b2p4/P4P1p/1p5P/1PP2NR1/R2PP3/1NBQKB2 b - - 2 12" =
    some (((⟨311665219562297685234055788573558923769299700803555332594182739041146, .black, false, false, false, false, none⟩) : Snap), 2, 12) := by decide +kernel
example : (parseFEN "rn1k1bnr/p1p1ppp1/b2p4/P4P1p/1p5P/1PP2NR1/R2PP3/1NBQKB2 b - - 2 12").map (fun (s, h, f) => toFEN s h f) = some "rn1k1bnr/p1p1ppp1/b2p4/P4P1p/1p5P/1PP2NR1/R2PP3/1NBQKB2 b - - 2 12" := by
  decide +kernel
example : parseFEN "rn1k1br1/p1p2pp1/b2pp2n/P4P1p/1p2P2P/1PP2NR1/RB1P2B1/1N1QK3 w - - 5 17" =
    some (((⟨43832661234037927612699866098761395505986187804726149497584972552130, .white, false, false, false, false, none⟩) : Snap), 5, 17) := by decide +kernel
example : (parseFEN "rn1k1br1/p1p2pp1/b2pp2n/P4P1p/1p2P2P/1PP2NR1/RB1P2B1/1N1QK3 w - - 5 17").map (fun (s, h, f) => toFEN s h f) = some "rn1k1br1/p1p2pp1/b2pp2n/P4P1p/1p2P2P/1PP2NR1/RB1P2B1/1N1QK3 w - - 5 17" := by
  decide +kernel
example : parseFEN "rn1k1br1/p1p2pp1/b2pp2n/P4PRp/1p2P2P/1PP2N2/RB1P2B1/1N1QK3 b - - 6 17" =
    some (((⟨43832661234037920639145397009764829995746916456028232341706322423490, .black, false, false, false, false, none⟩) : Snap), 6, 17) := by decide +kernel
example : (parseFEN "rn1k1br1/p1p2pp1/b2pp2n/P4PRp/1p2P2P/1PP2N2/RB1P2B1/1N1QK3 b - - 6 17").map (fun (s, h, f) => toFEN s h f) = some "rn1k1br1/p1p2pp1/b2pp2n/P4PRp/1p2P2P/1PP2N2/RB1P2B1/1N1QK3 b - - 6 17" := by
  decide +kernel
example : parseFEN "rn1kr1n1/p1p2pp1/b2pp3/P4P1p/1p2P2R/1PP2N1B/R2P4/1NBQK3 b - - 2 21" =
    some (((⟨43954509816839856634661033913343329245738547785873389964215497534256, .black, false, false, false, false, none⟩) : Snap), 2, 21) := by decide +kernel
example : (parseFEN "rn1kr1n1/p1p2pp1/b2pp3/P4P1p/1p2P2R/1PP2N1B/R2P4/1NBQK3 b - - 2 21").map (fun (s, h, f) => toFEN s h f) = some "rn1kr1n1/p1p2pp1/b2pp3/P4P1p/1p2P2R/1PP2N1B/R2P4/1NBQK3 b - - 2 21" := by
  decide +kernel
example : parseFEN "rn1k1rn1/p4pp1/b2p4/P1p2p1p/Rp2P2R/1PP2N1B/3P1K2/1NBQ4 w - - 2 24" =
    some (((⟨2768247436740843565864272894455694479354313302726742682842348301479, .white, false, false, false, false, none⟩) : Snap), 2, 24) := by decide +kernel
example : (parseFEN "rn1k1rn1/p4pp1/b2p4/P1p2p1p/Rp2P2R/1PP2N1B/3P1K2/1NBQ4 w - - 2 24").map (fun (s, h, f) => toFEN s h f) = some "rn1k1rn1/p4pp1/b2p4/P1p2p1p/Rp2P2R/1PP2N1B/3P1K2/1NBQ4 w - - 2 24" := by
  decide +kernel
example : parseFEN "rn1k1r2/pb2npp1/3p4/P1p2p1B/Rp2P2R/1PP2N2/3P1K2/1NBQ4 w - - 1 26" =
    some (((⟨2768247436740775573708199276738942334917845507924667219842555980944, .white, false, false, false, false, none⟩) : Snap), 1, 26) := by decide +kernel
example : (parseFEN "rn1k1r2/pb2npp1/3p4/P1p2p1B/Rp2P2R/1PP2N2/3P1K2/1NBQ4 w - - 1 26").map (fun (s, h, f) => toFEN s h f) = some "rn1k1r2/pb2npp1/3p4/P1p2p1B/Rp2P2R/1PP2N2/3P1K2/1NBQ4 w - - 1 26" := by
  decide +kernel
example : parseFEN "rn3rn1/pbk2p2/3p4/P1p2p1B/1P2Pp2/1P6/3P1K2/RNBQ2N1 b - - 2 30" =
    some (((⟨2322928693188147720598683364485516037701265011064018169551578353957097, .black, false, false, false, false, none⟩) : Snap), 2, 30) := by decide +kernel
example : (parseFEN "rn3rn1/pbk2p2/3p4/P1p2p1B/1P2Pp2/1P6/3P1K2/RNBQ2N1 b - - 2 30").map (fun (s, h, f) => toFEN s h f) = some "rn3rn1/pbk2p2/3p4/P1p2p1B/1P2Pp2/1P6/3P1K2/RNBQ2N1 b - - 2 30" := by
  decide +kernel
example : parseFEN "rnb5/p1krnp2/3p4/P1p2P1B/1P6/NP3p2/3P1K1N/R1BQ4 w - - 3 35" =
    some (((⟨2762996911907128715724791781843543396874512102751323528070450086230, .white, false, false, false, false, none⟩) : Snap), 3, 35) := by decide +kernel
example : (parseFEN "rnb5/p1krnp2/3p4/P1p2P1B/1P6/NP3p2/3P1K1N/R1BQ4 w - - 3 35").map (fun (s, h, f) => toFEN s h f) = some "rnb5/p1krnp2/3p4/P1p2P1B/1P6/NP3p2/3P1K1N/R1BQ4 w - - 3 35" := by
  decide +kernel
example : parseFEN "rnbk4/p2r1p2/3p4/P1P2n1B/8/NP1P1p2/5K1N/R1BQ4 w - - 1 37" =
    some (((⟨2762996911259820726645458040257219903407997364856619985977261152422, .white, false, false, false, false, none⟩) : Snap), 1, 37) := by decide +kernel
example : (parseFEN "rnbk4/p2r1p2/3p4/P1P2n1B/8/NP1P1p2/5K1N/R1BQ4 w - - 1 37").map (fun (s, h, f) => toFEN s h f) = some "rnbk4/p2r1p2/3p4/P1P2n1B/8/NP1P1p2/5K1N/R1BQ4 w - - 1 37" := by
  decide +kernel
example : parseFEN "r1b5/p2rkp2/n2p3B/P1P2n1B/8/NP1P1pQ1/5K1N/R7 b - - 6 39" =
    some (((⟨998995599244368338029266389350551135011029584725800161326877918, .black, false, false, false, false, none⟩) : Snap), 6, 39) := by decide +kernel
example : (parseFEN "r1b5/p2rkp2/n2p3B/P1P2n1B/8/NP1P1pQ1/5K1N/R7 b - - 6 39").map (fun (s, h, f) => toFEN s h f) = some "r1b5/p2rkp2/n2p3B/P1P2n1B/8/NP1P1pQ1/5K1N/R7 b - - 6 39" := by
  decide +kernel
example : parseFEN "r1b2B2/p2r1p2/n3k3/P1p4B/8/NP1P1pn1/7N/R3K3 b - - 3 43" =
    some (((⟨41187261375697084136595366061604845677864927290507019488041919641092, .black, false, false, false, false, none⟩) : Snap), 3, 43) := by decide +kernel
example : (parseFEN "r1b2B2/p2r1p2/n3k3/P1p4B/8/NP1P1pn1/7N/R3K3 b - - 3 43").map (fun (s, h, f) => toFEN s h f) = some "r1b2B2/p2r1p2/n3k3/P1p4B/8/NP1P1pn1/7N/R3K3 b - - 3 43" := by
  decide +kernel
example : parseFEN "r1b2B2/p2r1p2/n3k3/P1p4n/8/NP1P1p2/7N/R3K3 w - - 0 44" =
    some (((⟨41187261375697070189486427883611863997138072639973926867716290867605, .white, false, false, false, false, none⟩) : Snap), 0, 44) := by decide +kernel
example : (parseFEN "r1b2B2/p2r1p2/n3k3/P1p4n/8/NP1P1p2/7N/R3K3 w - - 0 44").map (fun (s, h, f) => toFEN s h f) = some "r1b2B2/p2r1p2/n3k3/P1p4n/8/NP1P1p2/7N/R3K3 w - - 0 44" := by
  decide +kernel
example : parseFEN "r1b5/p2kB3/n1r2p2/P1p4n/1P6/N2P1p2/7N/1R2K3 b - - 0 48" =
    some (((⟨41198797740120295744964853274081961898227308265975834390031732149049, .black, false, false, false, false, none⟩) : Snap), 0, 48) := by decide +kernel
example : (parseFEN "r1b5/p2kB3/n1r2p2/P1p4n/1P6/N2P1p2/7N/1R2K3 b - - 0 48").map (fun (s, h, f) => toFEN s h f) = some "r1b5/p2kB3/n1r2p2/P1p4n/1P6/N2P1p2/7N/1R2K3 b - - 0 48" := by
  decide +kernel
example : parseFEN "r7/pb1k2n1/n1r2p2/P1B5/1P6/N2P1p2/7N/1R2K3 w - - 1 50" =
    some (((⟨41198797740120295744964853274081689418313435350926911775261389767622, .white, false, false, false, false, none⟩) : Snap), 1, 50) := by decide +kernel
example : (parseFEN "r7/pb1k2n1/n1r2p2/P1B5/1P6/N2P1p2/7N/1R2K3 w - - 1 50").map (fun (s, h, f) => toFEN s h f) = some "r7/pb1k2n1/n1r2p2/P1B5/1P6/N2P1p2/7N/1R2K3 w - - 1 50" := by
  decide +kernel
example : parseFEN "3r4/pb4n1/n1r1k3/P4p2/1P1B4/NR1P1p2/7N/5K2 w - - 2 53" =
    some (((⟨535421456449612769956665178154876419488803738814903181548188387838506, .white, false, false, false, false, none⟩) : Snap), 2, 53) := by decide +kernel
example : (parseFEN "3r4/pb4n1/n1r1k3/P4p2/1P1B4/NR1P1p2/7N/5K2 w - - 2 53").map (fun (s, h, f) => toFEN s h f) = some "3r4/pb4n1/n1r1k3/P4p2/1P1B4/NR1P1p2/7N/5K2 w - - 2 53" := by
  decide +kernel
example : parseFEN "8/pb2k1n1/n1r5/P4p2/RP1N4/3r1p2/7N/5K2 b - - 3 56" =
    some (((⟨535421456449612769963787457105484280145633236721671844245710928673582, .black, false, false, false, false, none⟩) : Snap), 3, 56) := by decide +kernel
example : (parseFEN "8/pb2k1n1/n1r5/P4p2/RP1N4/3r1p2/7N/5K2 b - - 3 56").map (fun (s, h, f) => toFEN s h f) = some "8/pb2k1n1/n1r5/P4p2/RP1N4/3r1p2/7N/5K2 b - - 3 56" := by
  decide +kernel
example : parseFEN "8/pb2k1n1/nr6/P4p2/RP1N4/3r1p2/7N/4K3 b - - 5 57" =
    some (((⟨41186300011995134733665866457511411178964136888823398815251090300750, .black, false, false, false, false, none⟩) : Snap), 5, 57) := by decide +kernel
example : (parseFEN "8/pb2k1n1/nr6/P4p2/RP1N4/3r1p2/7N/4K3 b - - 5 57").map (fun (s, h, f) => toFEN s h f) = some "8/pb2k1n1/nr6/P4p2/RP1N4/3r1p2/7N/4K3 b - - 5 57" := by
  decide +kernel
example : parseFEN "8/p3k1n1/n1b3r1/P4p2/1P1N4/3r4/8/R3K3 w - - 0 62" =
    some (((⟨41187224400170071740069040557940344630489552268130930939249029898989, .white, false, false, false, false, none⟩) : Snap), 0, 62) := by decide +kernel
example : (parseFEN "8/p3k1n1/n1b3r1/P4p2/1P1N4/3r4/8/R3K3 w - - 0 62").map (fun (s, h, f) => toFEN s h f) = some "8/p3k1n1/n1b3r1/P4p2/1P1N4/3r4/8/R3K3 w - - 0 62" := by
  decide +kernel
example : parseFEN "3k4/p5n1/n1b3r1/P4p2/1P1N4/3r4/8/R4K2 w - - 2 63" =
    some (((⟨535422380837787706970190631205913213597158652099941326179806086276453, .white, false, false, false, false, none⟩) : Snap), 2, 63) := by decide +kernel
example : (parseFEN "3k4/p5n1/n1b3r1/P4p2/1P1N4/3r4/8/R4K2 w - - 2 63").map (fun (s, h, f) => toFEN s h f) = some "3k4/p5n1/n1b3r1/P4p2/1P1N4/3r4/8/R4K2 w - - 2 63" := by
  decide +kernel
example : parseFEN "rnbqkbnr/ppp2ppp/8/3pp3/1P5P/3P4/P1P1PPP1/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972260924967183947479179592574848694622675429464627254623738061466, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/ppp2ppp/8/3pp3/1P5P/3P4/P1P1PPP1/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/ppp2ppp/8/3pp3/1P5P/3P4/P1P1PPP1/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/ppp2ppp/8/3p4/1P2p2P/P2P4/2P1PPP1/RNBQKBNR b KQkq - 0 4" =
    some (((⟨62955972260924966889314803221859641127399787514698406614505558614794586, .black, true, true, true, true, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/ppp2ppp/8/3p4/1P2p2P/P2P4/2P1PPP1/RNBQKBNR b KQkq - 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/ppp2ppp/8/3p4/1P2p2P/P2P4/2P1PPP1/RNBQKBNR b KQkq - 0 4" := by
  decide +kernel
example : parseFEN "rnbq1b1r/ppp2ppp/3k1n2/3p4/1P4PP/P2PB3/R1P1PP2/1N1QKBNR w K - 1 8" =
    some (((⟨62955849445289910158733023988717890873768111764729150302447213553110379, .white, true, false, false, false, none⟩) : Snap), 1, 8) := by decide +kernel
example : (parseFEN "rnbq1b1r/ppp2ppp/3k1n2/3p4/1P4PP/P2PB3/R1P1PP2/1N1QKBNR w K - 1 8").map (fun (s, h, f) => toFEN s h f) = some "rnbq1b1r/ppp2ppp/3k1n2/3p4/1P4PP/P2PB3/R1P1PP2/1N1QKBNR w K - 1 8" := by
  decide +kernel
example : parseFEN "rn1qnb1r/pppb1ppp/1B1k4/3p3P/1P4P1/P2P4/R1PQPP2/1N2KBNR w K - 3 11" =
    some (((⟨62953209300226706433505980508775339389234395152212347290736064874003851, .white, true, false, false, false, none⟩) : Snap), 3, 11) := by decide +kernel
example : (parseFEN "rn1qnb1r/pppb1ppp/1B1k4/3p3P/1P4P1/P2P4/R1PQPP2/1N2KBNR w K - 3 11").map (fun (s, h, f) => toFEN s h f) = some "rn1qnb1r/pppb1ppp/1B1k4/3p3P/1P4P1/P2P4/R1PQPP2/1N2KBNR w K - 3 11" := by
  decide +kernel
example : parseFEN "rn1qnb1r/ppp2ppp/1B1kb3/3p2PP/1P6/P2P1N2/R1PQPP2/1N2KB1R b K - 0 12" =
    some (((⟨60633049815839001423943901117300533467656748405858855579576694911794095, .black, true, false, false, false, none⟩) : Snap), 0, 12) := by decide +kernel
example : (parseFEN "rn1qnb1r/ppp2ppp/1B1kb3/3p2PP/1P6/P2P1N2/R1PQPP2/1N2KB1R b K - 0 12").map (fun (s, h, f) => toFEN s h f) = some "rn1qnb1r/ppp2ppp/1B1kb3/3p2PP/1P6/P2P1N2/R1PQPP2/1N2KB1R b K - 0 12" := by
  decide +kernel
example : parseFEN "r2qnb1r/1ppn1ppp/1B1k4/p2p2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 w - - 2 17" =
    some (((⟨311543440772929092563665011340784971249781205124094687301360582539011, .white, false, false, false, false, none⟩) : Snap), 2, 17) := by decide +kernel
example : (parseFEN "r2qnb1r/1ppn1ppp/1B1k4/p2p2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 w - - 2 17").map (fun (s, h, f) => toFEN s h f) = some "r2qnb1r/1ppn1ppp/1B1k4/p2p2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 w - - 2 17" := by
  decide +kernel
example : parseFEN "r2qnb1r/1ppn1ppp/3k4/p1Bp2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 b - - 3 17" =
    some (((⟨311543440772929092563665011340784971250056405114648541903577637373239, .black, false, false, false, false, none⟩) : Snap), 3, 17) := by decide +kernel
example : (parseFEN "r2qnb1r/1ppn1ppp/3k4/p1Bp2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 b - - 3 17").map (fun (s, h, f) => toFEN s h f) = some "r2qnb1r/1ppn1ppp/3k4/p1Bp2PP/1P1P4/P4N1b/R1P1PP1R/1N1QKB2 b - - 3 17" := by
  decide +kernel
example : parseFEN "2rqnb1r/2p2ppp/1p1k4/p1npN1PP/1P1PP3/P6R/R1PK1P2/1N1Q1b2 b - - 1 21" =
    some (((⟨805778523254961463240590718181299420641230621407160674394080337947885, .black, false, false, false, false, none⟩) : Snap), 1, 21) := by decide +kernel
example : (parseFEN "2rqnb1r/2p2ppp/1p1k4/p1npN1PP/1P1PP3/P6R/R1PK1P2/1N1Q1b2 b - - 1 21").map (fun (s, h, f) => toFEN s h f) = some "2rqnb1r/2p2ppp/1p1k4/p1npN1PP/1P1PP3/P6R/R1PK1P2/1N1Q1b2 b - - 1 21" := by
  decide +kernel
example : parseFEN "2rq1b1r/2k2ppp/1pp2n2/p1npN1PP/1P1PP1Q1/P6R/R1PK1P2/1N3b2 w - - 4 24" =
    some (((⟨803138378188521198095130677635260225535090505293486491449559361599985, .white, false, false, false, false, none⟩) : Snap), 4, 24) := by decide +kernel
example : (parseFEN "2rq1b1r/2k2ppp/1pp2n2/p1npN1PP/1P1PP1Q1/P6R/R1PK1P2/1N3b2 w - - 4 24").map (fun (s, h, f) => toFEN s h f) = some "2rq1b1r/2k2ppp/1pp2n2/p1npN1PP/1P1PP1Q1/P6R/R1PK1P2/1N3b2 w - - 4 24" := by
  decide +kernel
example : parseFEN "1krq1b1r/5ppp/1pp2n2/p2pNQPP/1P1PP3/PnK4R/R1P2P2/1N3b2 w - - 8 26" =
    some (((⟨803138378184637350156297284649230349481681929429801548413374917443597, .white, false, false, false, false, none⟩) : Snap), 8, 26) := by decide +kernel
example : (parseFEN "1krq1b1r/5ppp/1pp2n2/p2pNQPP/1P1PP3/PnK4R/R1P2P2/1N3b2 w - - 8 26").map (fun (s, h, f) => toFEN s h f) = some "1krq1b1r/5ppp/1pp2n2/p2pNQPP/1P1PP3/PnK4R/R1P2P2/1N3b2 w - - 8 26" := by
  decide +kernel
example : parseFEN "2rq1b1r/2kQ1pp1/1pN4p/p2P2PP/1P1n3R/P7/RKP2P2/1N3b2 b - - 0 30" =
    some (((⟨803138378184660240848438371501064455321674937808867505377115788536754, .black, false, false, false, false, none⟩) : Snap), 0, 30) := by decide +kernel
example : (parseFEN "2rq1b1r/2kQ1pp1/1pN4p/p2P2PP/1P1n3R/P7/RKP2P2/1N3b2 b - - 0 30").map (fun (s, h, f) => toFEN s h f) = some "2rq1b1r/2kQ1pp1/1pN4p/p2P2PP/1P1n3R/P7/RKP2P2/1N3b2 b - - 0 30" := by
  decide +kernel
example : parseFEN "2r2b1r/n2k1pp1/1p5p/P2P2qP/2b5/P7/1KP2PR1/RN6 w - - 2 35" =
    some (((⟨7216025774955534481716351546417234098992902835590920096159506595, .white, false, false, false, false, none⟩) : Snap), 2, 35) := by decide +kernel
example : (parseFEN "2r2b1r/n2k1pp1/1p5p/P2P2qP/2b5/P7/1KP2PR1/RN6 w - - 2 35").map (fun (s, h, f) => toFEN s h f) = some "2r2b1r/n2k1pp1/1p5p/P2P2qP/2b5/P7/1KP2PR1/RN6 w - - 2 35" := by
  decide +kernel
example : parseFEN "2r2b1r/n2k1pp1/1p3q1p/P2P3P/2b5/P1K2P2/2P3R1/RN6 w - - 3 37" =
    some (((⟨7215916356924031687676525371804844317285013578133743068428837015, .white, false, false, false, false, none⟩) : Snap), 3, 37) := by decide +kernel
example : (parseFEN "2r2b1r/n2k1pp1/1p3q1p/P2P3P/2b5/P1K2P2/2P3R1/RN6 w - - 3 37").map (fun (s, h, f) => toFEN s h f) = some "2r2b1r/n2k1pp1/1p3q1p/P2P3P/2b5/P1K2P2/2P3R1/RN6 w - - 3 37" := by
  decide +kernel
example : parseFEN "5b1r/n2k1pp1/bP1P1q1p/2r4P/8/P4P2/2PK2R1/RN6 b - - 0 39" =
    some (((⟨7215920240771970558622444074328857435649980274073759296631905192, .black, false, false, false, false, none⟩) : Snap), 0, 39) := by decide +kernel
example : (parseFEN "5b1r/n2k1pp1/bP1P1q1p/2r4P/8/P4P2/2PK2R1/RN6 b - - 0 39").map (fun (s, h, f) => toFEN s h f) = some "5b1r/n2k1pp1/bP1P1q1p/2r4P/8/P4P2/2PK2R1/RN6 b - - 0 39" := by
  decide +kernel
example : parseFEN "2k2b1r/5p2/bPnP2Pp/2r5/2P5/P4P2/3R4/qN2K3 b - - 2 43" =
    some (((⟨41195155653300271395127010244720335425751740647383533583150138095709, .black, false, false, false, false, none⟩) : Snap), 2, 43) := by decide +kernel
example : (parseFEN "2k2b1r/5p2/bPnP2Pp/2r5/2P5/P4P2/3R4/qN2K3 b - - 2 43").map (fun (s, h, f) => toFEN s h f) = some "2k2b1r/5p2/bPnP2Pp/2r5/2P5/P4P2/3R4/qN2K3 b - - 2 43" := by
  decide +kernel
example : parseFEN "2k2b1r/5p2/bPnP2Pp/5r2/2P5/P4P2/3R4/qN2K3 w - - 3 44" =
    some (((⟨41195155653300271395127010244720337440215671691562355401605705653349, .white, false, false, false, false, none⟩) : Snap), 3, 44) := by decide +kernel
example : (parseFEN "2k2b1r/5p2/bPnP2Pp/5r2/2P5/P4P2/3R4/qN2K3 w - - 3 44").map (fun (s, h, f) => toFEN s h f) = some "2k2b1r/5p2/bPnP2Pp/5r2/2P5/P4P2/3R4/qN2K3 w - - 3 44" := by
  decide +kernel
example : parseFEN "3k1b1r/3P1P2/bP5p/5r2/2Pn1P2/P7/7R/qN2K3 b - - 2 48" =
    some (((⟨41195229601765034337140804185418814863881055617914038117480132389102, .black, false, false, false, false, none⟩) : Snap), 2, 48) := by decide +kernel
example : (parseFEN "3k1b1r/3P1P2/bP5p/5r2/2Pn1P2/P7/7R/qN2K3 b - - 2 48").map (fun (s, h, f) => toFEN s h f) = some "3k1b1r/3P1P2/bP5p/5r2/2Pn1P2/P7/7R/qN2K3 b - - 2 48" := by
  decide +kernel
example : parseFEN "3k3r/3P1P2/bP5p/7r/1bPn1P2/P7/3R4/qN2K3 w - - 5 50" =
    some (((⟨41195155653300271261020193703705676570108122072610714189325793629102, .white, false, false, false, false, none⟩) : Snap), 5, 50) := by decide +kernel
example : (parseFEN "3k3r/3P1P2/bP5p/7r/1bPn1P2/P7/3R4/qN2K3 w - - 5 50").map (fun (s, h, f) => toFEN s h f) = some "3k3r/3P1P2/bP5p/7r/1bPn1P2/P7/3R4/qN2K3 w - - 5 50" := by
  decide +kernel
example : parseFEN "3k3r/3P1P2/1P2n2p/1b5r/1bP2P2/P7/1q2R3/1N3K2 w - - 11 53" =
    some (((⟨535427668371850499954621383930733398575334100806791890450688742581622, .white, false, false, false, false, none⟩) : Snap), 11, 53) := by decide +kernel
example : (parseFEN "3k3r/3P1P2/1P2n2p/1b5r/1bP2P2/P7/1q2R3/1N3K2 w - - 11 53").map (fun (s, h, f) => toFEN s h f) = some "3k3r/3P1P2/1P2n2p/1b5r/1bP2P2/P7/1q2R3/1N3K2 w - - 11 53" := by
  decide +kernel
example : parseFEN "3k4/1P1P1P1r/4n2p/2P2P1r/bb6/P7/4q3/1N4K1 b - - 0 56" =
    some (((⟨6960484702119742652551919177074273897309598454040561580382656683794714, .black, false, false, false, false, none⟩) : Snap), 0, 56) := by decide +kernel
example : (parseFEN "3k4/1P1P1P1r/4n2p/2P2P1r/bb6/P7/4q3/1N4K1 b - - 0 56").map (fun (s, h, f) => toFEN s h f) = some "3k4/1P1P1P1r/4n2p/2P2P1r/bb6/P7/4q3/1N4K1 b - - 0 56" := by
  decide +kernel
example : parseFEN "8/1P1k1P1r/2P1n2p/5P1r/bb6/P7/4q3/1N4K1 b - - 0 57" =
    some (((⟨6960484702119742652551919177074273897309506720710480767192664005879877, .black, false, false, false, false, none⟩) : Snap), 0, 57) := by decide +kernel
example : (parseFEN "8/1P1k1P1r/2P1n2p/5P1r/bb6/P7/4q3/1N4K1 b - - 0 57").map (fun (s, h, f) => toFEN s h f) = some "8/1P1k1P1r/2P1n2p/5P1r/bb6/P7/4q3/1N4K1 b - - 0 57" := by
  decide +kernel
example : parseFEN "3k4/1P5r/2P1n2p/5P1r/b7/b2q4/3N4/6K1 w - - 2 62" =
    some (((⟨6960478453164409645479356895451225098051661548768644517970966452115959, .white, false, false, false, false, none⟩) : Snap), 2, 62) := by decide +kernel
example : (parseFEN "3k4/1P5r/2P1n2p/5P1r/b7/b2q4/3N4/6K1 w - - 2 62").map (fun (s, h, f) => toFEN s h f) = some "3k4/1P5r/2P1n2p/5P1r/b7/b2q4/3N4/6K1 w - - 2 62" := by
  decide +kernel
example : parseFEN "1B1k4/7r/2P1n2p/5P1r/bb6/3q4/3N4/6K1 w - - 1 63" =
    some (((⟨6960478453164409645479353644753444142442510069842447350553028356636093, .white, false, false, false, false, none⟩) : Snap), 1, 63) := by decide +kernel
example : (parseFEN "1B1k4/7r/2P1n2p/5P1r/bb6/3q4/3N4/6K1 w - - 1 63").map (fun (s, h, f) => toFEN s h f) = some "1B1k4/7r/2P1n2p/5P1r/bb6/3q4/3N4/6K1 w - - 1 63" := by
  decide +kernel
example : parseFEN "3k4/6r1/2P1n2p/3q1P2/bb6/8/7K/1N6 b - - 0 66" =
    some (((⟨6359790643573062638130721135866673900636742162360971866628451044, .black, false, false, false, false, none⟩) : Snap), 0, 66) := by decide +kernel
example : (parseFEN "3k4/6r1/2P1n2p/3q1P2/bb6/8/7K/1N6 b - - 0 66").map (fun (s, h, f) => toFEN s h f) = some "3k4/6r1/2P1n2p/3q1P2/bb6/8/7K/1N6 b - - 0 66" := by
  decide +kernel
example : parseFEN "3k4/4b3/2P1P1r1/1N1q3p/b7/8/7K/8 b - - 0 69" =
    some (((⟨110926580992553418106931185852683412048195736176268251787061716, .black, false, false, false, false, none⟩) : Snap), 0, 69) := by decide +kernel
example : (parseFEN "3k4/4b3/2P1P1r1/1N1q3p/b7/8/7K/8 b - - 0 69").map (fun (s, h, f) => toFEN s h f) = some "3k4/4b3/2P1P1r1/1N1q3p/b7/8/7K/8 b - - 0 69" := by
  decide +kernel
example : parseFEN "3k4/3q4/2P1Pbr1/7p/b2N4/8/7K/8 w - - 3 71" =
    some (((⟨110926580992553418106933131424755315509409998944090154875589552, .white, false, false, false, false, none⟩) : Snap), 3, 71) := by decide +kernel
example : (parseFEN "3k4/3q4/2P1Pbr1/7p/b2N4/8/7K/8 w - - 3 71").map (fun (s, h, f) => toFEN s h f) = some "3k4/3q4/2P1Pbr1/7p/b2N4/8/7K/8 w - - 3 71" := by
  decide +kernel
example : parseFEN "8/2kq2r1/4PbN1/8/b7/7p/8/7K b - - 1 75" =
    some (((⟨90486219891120495542029792059574375515438588689767703849297139565662271, .black, false, false, false, false, none⟩) : Snap), 1, 75) := by decide +kernel
example : (parseFEN "8/2kq2r1/4PbN1/8/b7/7p/8/7K b - - 1 75").map (fun (s, h, f) => toFEN s h f) = some "8/2kq2r1/4PbN1/8/b7/7p/8/7K b - - 1 75" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1pppppp1/8/p6p/4N2P/8/PPPPPPP1/R1BQKBNR b KQkq - 1 3" =
    some (((⟨62955966012061555741652130636700913252340290171601278576336740669141442, .black, true, true, true, true, none⟩) : Snap), 1, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/1pppppp1/8/p6p/4N2P/8/PPPPPPP1/R1BQKBNR b KQkq - 1 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1pppppp1/8/p6p/4N2P/8/PPPPPPP1/R1BQKBNR b KQkq - 1 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1p1pppp1/2p5/p6p/4N2P/1P6/P1PPPPP1/R1BQKBNR b KQkq - 0 4" =
    some (((⟨62955966012061551911427343185021968988619738373372066147668627920215042, .black, true, true, true, true, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/1p1pppp1/2p5/p6p/4N2P/1P6/P1PPPPP1/R1BQKBNR b KQkq - 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1p1pppp1/2p5/p6p/4N2P/1P6/P1PPPPP1/R1BQKBNR b KQkq - 0 4" := by
  decide +kernel
example : parseFEN "rnb1kbnr/1p1p1pp1/2p1p3/7p/p3N2P/BPP3qR/P2PPPP1/R2QKBN1 w Qkq - 0 8" =
    some (((⟨2631697565131951652821181229143850983539194105189463469073251171453270, .white, false, true, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rnb1kbnr/1p1p1pp1/2p1p3/7p/p3N2P/BPP3qR/P2PPPP1/R2QKBN1 w Qkq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rnb1kbnr/1p1p1pp1/2p1p3/7p/p3N2P/BPP3qR/P2PPPP1/R2QKBN1 w Qkq - 0 8" := by
  decide +kernel
example : parseFEN "r1b1kbnr/1p1p1p2/n1pB4/4p1pp/p3N2P/1PP3qR/PQ1PPPP1/R3KBN1 w Qkq - 0 11" =
    some (((⟨2629057420065530538799680830002659689376807297692330287821557983065962, .white, false, true, true, true, none⟩) : Snap), 0, 11) := by decide +kernel
example : (parseFEN "r1b1kbnr/1p1p1p2/n1pB4/4p1pp/p3N2P/1PP3qR/PQ1PPPP1/R3KBN1 w Qkq - 0 11").map (fun (s, h, f) => toFEN s h f) = some "r1b1kbnr/1p1p1p2/n1pB4/4p1pp/p3N2P/1PP3qR/PQ1PPPP1/R3KBN1 w Qkq - 0 11" := by
  decide +kernel
example : parseFEN "r1b1kbnr/1p1p1p2/n1p5/4B1Pp/p3N3/1PP4R/PQ1PPPq1/R3KBN1 b Qkq - 0 12" =
    some (((⟨2629057434286887057129254487471764317636895591726588281038710082974867, .black, false, true, true, true, none⟩) : Snap), 0, 12) := by decide +kernel
example : (parseFEN "r1b1kbnr/1p1p1p2/n1p5/4B1Pp/p3N3/1PP4R/PQ1PPPq1/R3KBN1 b Qkq - 0 12").map (fun (s, h, f) => toFEN s h f) = some "r1b1kbnr/1p1p1p2/n1p5/4B1Pp/p3N3/1PP4R/PQ1PPPq1/R3KBN1 b Qkq - 0 12" := by
  decide +kernel
example : parseFEN "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP1R3/2QPPP2/R3KBq1 w Qk - 1 17" =
    some (((⟨13069775098388296838347948174953363278110680464702797439595215894322849, .white, false, true, true, false, none⟩) : Snap), 1, 17) := by decide +kernel
example : (parseFEN "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP1R3/2QPPP2/R3KBq1 w Qk - 1 17").map (fun (s, h, f) => toFEN s h f) = some "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP1R3/2QPPP2/R3KBq1 w Qk - 1 17" := by
  decide +kernel
example : parseFEN "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP3R1/2QPPP2/R3KBq1 b Qk - 2 17" =
    some (((⟨13069775098388296845280239008130590643592084429906017933429051255775041, .black, false, true, true, false, none⟩) : Snap), 2, 17) := by decide +kernel
example : (parseFEN "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP3R1/2QPPP2/R3KBq1 b Qk - 2 17").map (fun (s, h, f) => toFEN s h f) = some "1rb1k1nr/1p1p4/n1p5/2b1BpPp/p3N3/PPP3R1/2QPPP2/R3KBq1 b Qk - 2 17" := by
  decide +kernel
example : parseFEN "r1b3n1/1p1pk3/n1p4r/4BpPp/pP2N3/b1P4R/3PPP2/RQ2KBq1 b Q - 0 21" =
    some (((⟨13069790720548204415624451327191052435626208171146050141821649189103780, .black, false, true, false, false, none⟩) : Snap), 0, 21) := by decide +kernel
example : (parseFEN "r1b3n1/1p1pk3/n1p4r/4BpPp/pP2N3/b1P4R/3PPP2/RQ2KBq1 b Q - 0 21").map (fun (s, h, f) => toFEN s h f) = some "r1b3n1/1p1pk3/n1p4r/4BpPp/pP2N3/b1P4R/3PPP2/RQ2KBq1 b Q - 0 21" := by
  decide +kernel
example : parseFEN "r1b5/1p1pk2r/n1p2n2/4BpPp/pP2N3/b1P1R3/1Q1PPPq1/R3KB2 w Q - 5 24" =
    some (((⟨308897949899181662051339238697791267007838809205701655522328723792308, .white, false, true, false, false, none⟩) : Snap), 5, 24) := by decide +kernel
example : (parseFEN "r1b5/1p1pk2r/n1p2n2/4BpPp/pP2N3/b1P1R3/1Q1PPPq1/R3KB2 w Q - 5 24").map (fun (s, h, f) => toFEN s h f) = some "r1b5/1p1pk2r/n1p2n2/4BpPp/pP2N3/b1P1R3/1Q1PPPq1/R3KB2 w Q - 5 24" := by
  decide +kernel
example : parseFEN "r1b5/1p1pk2r/n1p2n2/4B1Pp/pP2pPq1/b1P4R/1Q1PP3/R3KB2 w Q - 0 26" =
    some (((⟨308897934146294511120236182867217582402299946098995890717231558057646, .white, false, true, false, false, none⟩) : Snap), 0, 26) := by decide +kernel
example : (parseFEN "r1b5/1p1pk2r/n1p2n2/4B1Pp/pP2pPq1/b1P4R/1Q1PP3/R3KB2 w Q - 0 26").map (fun (s, h, f) => toFEN s h f) = some "r1b5/1p1pk2r/n1p2n2/4B1Pp/pP2pPq1/b1P4R/1Q1PP3/R3KB2 w Q - 0 26" := by
  decide +kernel
example : parseFEN "r1b4r/1p1p4/n1pk1P2/2q4p/pP1BpP2/b1P4R/1Q1PP3/2KR1B2 b - - 2 30" =
    some (((⟨270066531497717291364051402194958321285625768308153047667679990535158, .black, false, false, false, false, none⟩) : Snap), 2, 30) := by decide +kernel
example : (parseFEN "r1b4r/1p1p4/n1pk1P2/2q4p/pP1BpP2/b1P4R/1Q1PP3/2KR1B2 b - - 2 30").map (fun (s, h, f) => toFEN s h f) = some "r1b4r/1p1p4/n1pk1P2/2q4p/pP1BpP2/b1P4R/1Q1PP3/2KR1B2 b - - 2 30" := by
  decide +kernel
example : parseFEN "1rb4r/1p1p4/n1p1kP2/7p/pP2pP2/b1q1PR2/1Q1P3B/2KR1B2 w - - 0 35" =
    some (((⟨270066586952592693663558694528390490608784088830853195267909134232741, .white, false, false, false, false, none⟩) : Snap), 0, 35) := by decide +kernel
example : (parseFEN "1rb4r/1p1p4/n1p1kP2/7p/pP2pP2/b1q1PR2/1Q1P3B/2KR1B2 w - - 0 35").map (fun (s, h, f) => toFEN s h f) = some "1rb4r/1p1p4/n1p1kP2/7p/pP2pP2/b1q1PR2/1Q1P3B/2KR1B2 w - - 0 35" := by
  decide +kernel
example : parseFEN "1rb4r/1p6/2ppkP2/2P4p/p3pP2/b1q1PR2/1Q1P3B/1K1R1B2 w - - 0 37" =
    some (((⟨269841627846339795331637838092040641229030852008772953129537152389073, .white, false, false, false, false, none⟩) : Snap), 0, 37) := by decide +kernel
example : (parseFEN "1rb4r/1p6/2ppkP2/2P4p/p3pP2/b1q1PR2/1Q1P3B/1K1R1B2 w - - 0 37").map (fun (s, h, f) => toFEN s h f) = some "1rb4r/1p6/2ppkP2/2P4p/p3pP2/b1q1PR2/1Q1P3B/1K1R1B2 w - - 0 37" := by
  decide +kernel
example : parseFEN "1rb4r/1p6/2pp1Pk1/2PP3p/p3pP2/b1q1PR2/Q6B/1K1R1B2 b - - 0 39" =
    some (((⟨269841627845674809381185832284298221657882007186060950865819578255509, .black, false, false, false, false, none⟩) : Snap), 0, 39) := by decide +kernel
example : (parseFEN "1rb4r/1p6/2pp1Pk1/2PP3p/p3pP2/b1q1PR2/Q6B/1K1R1B2 b - - 0 39").map (fun (s, h, f) => toFEN s h f) = some "1rb4r/1p6/2pp1Pk1/2PP3p/p3pP2/b1q1PR2/Q6B/1K1R1B2 b - - 0 39" := by
  decide +kernel
example : parseFEN "1rb3r1/8/2pp1k2/qpPP3p/p3pP2/b3P1R1/3Q3B/1KR2B2 b - - 1 43" =
    some (((⟨267891982261384763726976893331775186112716854940514872881456176333148, .black, false, false, false, false, none⟩) : Snap), 1, 43) := by decide +kernel
example : (parseFEN "1rb3r1/8/2pp1k2/qpPP3p/p3pP2/b3P1R1/3Q3B/1KR2B2 b - - 1 43").map (fun (s, h, f) => toFEN s h f) = some "1rb3r1/8/2pp1k2/qpPP3p/p3pP2/b3P1R1/3Q3B/1KR2B2 b - - 1 43" := by
  decide +kernel
example : parseFEN "1rb3r1/8/2pp1k2/1pPP3p/pq2pP2/b3P1R1/3Q3B/1KR2B2 w - - 2 44" =
    some (((⟨267891982261384763726976893331838503547430972351898271592292965079360, .white, false, false, false, false, none⟩) : Snap), 2, 44) := by decide +kernel
example : (parseFEN "1rb3r1/8/2pp1k2/1pPP3p/pq2pP2/b3P1R1/3Q3B/1KR2B2 w - - 2 44").map (fun (s, h, f) => toFEN s h f) = some "1rb3r1/8/2pp1k2/1pPP3p/pq2pP2/b3P1R1/3Q3B/1KR2B2 w - - 2 44" := by
  decide +kernel
example : parseFEN "2b3R1/1r3k2/2pp4/1pqP4/p3pP1p/b2QP3/4B2B/K1R5 b - - 0 48" =
    some (((⟨163967999715504330193816677886941939926584735319771484302245112389, .black, false, false, false, false, none⟩) : Snap), 0, 48) := by decide +kernel
example : (parseFEN "2b3R1/1r3k2/2pp4/1pqP4/p3pP1p/b2QP3/4B2B/K1R5 b - - 0 48").map (fun (s, h, f) => toFEN s h f) = some "2b3R1/1r3k2/2pp4/1pqP4/p3pP1p/b2QP3/4B2B/K1R5 b - - 0 48" := by
  decide +kernel
example : parseFEN "8/qr3k2/2pp4/1p1P4/p3pPRp/b2QP2b/4B2B/K1R5 w - - 3 50" =
    some (((⟨163967999715708306662046079880531298621208662342876764981494388233, .white, false, false, false, false, none⟩) : Snap), 3, 50) := by decide +kernel
example : (parseFEN "8/qr3k2/2pp4/1p1P4/p3pPRp/b2QP2b/4B2B/K1R5 w - - 3 50").map (fun (s, h, f) => toFEN s h f) = some "8/qr3k2/2pp4/1p1P4/p3pPRp/b2QP2b/4B2B/K1R5 w - - 3 50" := by
  decide +kernel
example : parseFEN "8/2q2k2/1rpp4/1p1P4/p3QPRp/b3P3/4B1bB/K3R3 w - - 5 53" =
    some (((⟨27459019024288052355453709901474965668804770394708212416152058611210, .white, false, false, false, false, none⟩) : Snap), 5, 53) := by decide +kernel
example : (parseFEN "8/2q2k2/1rpp4/1p1P4/p3QPRp/b3P3/4B1bB/K3R3 w - - 5 53").map (fun (s, h, f) => toFEN s h f) = some "8/2q2k2/1rpp4/1p1P4/p3QPRp/b3P3/4B1bB/K3R3 w - - 5 53" := by
  decide +kernel
example : parseFEN "2q5/8/1rpp1kR1/1p1P4/p3QP1p/b3Pb2/4B2B/K2R4 b - - 12 56" =
    some (((⟨2113613587240624409834932220950809111110554527761244052290221824350, .black, false, false, false, false, none⟩) : Snap), 12, 56) := by decide +kernel
example : (parseFEN "2q5/8/1rpp1kR1/1p1P4/p3QP1p/b3Pb2/4B2B/K2R4 b - - 12 56").map (fun (s, h, f) => toFEN s h f) = some "2q5/8/1rpp1kR1/1p1P4/p3QP1p/b3Pb2/4B2B/K2R4 b - - 12 56" := by
  decide +kernel
example : parseFEN "2q5/5k2/1rpp2R1/1p1P4/p3QP1p/b3PB2/7B/K2R4 b - - 0 57" =
    some (((⟨2113613561995612000152289085982114150646332544054829996134951045629, .black, false, false, false, false, none⟩) : Snap), 0, 57) := by decide +kernel
example : (parseFEN "2q5/5k2/1rpp2R1/1p1P4/p3QP1p/b3PB2/7B/K2R4 b - - 0 57").map (fun (s, h, f) => toFEN s h f) = some "2q5/5k2/1rpp2R1/1p1P4/p3QP1p/b3PB2/7B/K2R4 b - - 0 57" := by
  decide +kernel
example : parseFEN "4q3/5k2/1rpp4/1p1P2R1/p2b1P1p/4PB2/K6B/3R4 w - - 6 62" =
    some (((⟨2112171516444476601771562288944178902929055133188877046153084743540, .white, false, false, false, false, none⟩) : Snap), 6, 62) := by decide +kernel
example : (parseFEN "4q3/5k2/1rpp4/1p1P2R1/p2b1P1p/4PB2/K6B/3R4 w - - 6 62").map (fun (s, h, f) => toFEN s h f) = some "4q3/5k2/1rpp4/1p1P2R1/p2b1P1p/4PB2/K6B/3R4 w - - 6 62" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1pppppp1/p7/7p/8/2P3PN/PP1PPP1P/RNBQKB1R b KQkq - 0 3" =
    some (((⟨60635812793603491411488531574739238570430761125312368064451134171276402, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/1pppppp1/p7/7p/8/2P3PN/PP1PPP1P/RNBQKB1R b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1pppppp1/p7/7p/8/2P3PN/PP1PPP1P/RNBQKB1R b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbn1/1pppppp1/p6r/7p/8/2PP2PN/PP2PP1P/RNBQKB1R b KQq - 0 4" =
    some (((⟨60635812793602844103499452240997658001657507641981487007410163645473362, .black, true, true, false, true, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbn1/1pppppp1/p6r/7p/8/2PP2PN/PP2PP1P/RNBQKB1R b KQq - 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbn1/1pppppp1/p6r/7p/8/2PP2PN/PP2PP1P/RNBQKB1R b KQq - 0 4" := by
  decide +kernel
example : parseFEN "rnbqkb2/2ppp1p1/p2r1p1n/7p/2Q5/2PP2PN/PP2PP1P/RNB1KB1R w KQq - 0 8" =
    some (((⟨60633172648536403838353992189765938277972115501826661396219601403096635, .white, true, true, false, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rnbqkb2/2ppp1p1/p2r1p1n/7p/2Q5/2PP2PN/PP2PP1P/RNB1KB1R w KQq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rnbqkb2/2ppp1p1/p2r1p1n/7p/2Q5/2PP2PN/PP2PP1P/RNB1KB1R w KQq - 0 8" := by
  decide +kernel
example : parseFEN "1nbqkb2/r2pp1p1/p2r3n/2p2Q1p/8/2PP2P1/PP2PP1P/RNB1KBNR w KQ - 1 11" =
    some (((⟨62953332132924108802856181163451181243659644777403555663261557821246588, .white, true, true, false, false, none⟩) : Snap), 1, 11) := by decide +kernel
example : (parseFEN "1nbqkb2/r2pp1p1/p2r3n/2p2Q1p/8/2PP2P1/PP2PP1P/RNB1KBNR w KQ - 1 11").map (fun (s, h, f) => toFEN s h f) = some "1nbqkb2/r2pp1p1/p2r3n/2p2Q1p/8/2PP2P1/PP2PP1P/RNB1KBNR w KQ - 1 11" := by
  decide +kernel
example : parseFEN "1nbqkb2/r2pp1p1/p2r3B/2p2n1p/4Q3/2PP2P1/PP2PP1P/RN2KBNR b KQ - 4 12" =
    some (((⟨62953210280074888482926390699611392619851143753607771670920476563695540, .black, true, true, false, false, none⟩) : Snap), 4, 12) := by decide +kernel
example : (parseFEN "1nbqkb2/r2pp1p1/p2r3B/2p2n1p/4Q3/2PP2P1/PP2PP1P/RN2KBNR b KQ - 4 12").map (fun (s, h, f) => toFEN s h f) = some "1nbqkb2/r2pp1p1/p2r3B/2p2n1p/4Q3/2PP2P1/PP2PP1P/RN2KBNR b KQ - 4 12" := by
  decide +kernel
example : parseFEN "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN2KBNR w KQ - 3 17" =
    some (((⟨62953210280074888189366569275432703747649024844169297039365449141517450, .white, true, true, false, false, none⟩) : Snap), 3, 17) := by decide +kernel
example : (parseFEN "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN2KBNR w KQ - 3 17").map (fun (s, h, f) => toFEN s h f) = some "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN2KBNR w KQ - 3 17" := by
  decide +kernel
example : parseFEN "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN1K1BNR b - - 4 17" =
    some (((⟨62915192191118148371271944537690551988497742605720696239710054212454306, .black, false, false, false, false, none⟩) : Snap), 4, 17) := by decide +kernel
example : (parseFEN "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN1K1BNR b - - 4 17").map (fun (s, h, f) => toFEN s h f) = some "1nbqkbQ1/r2pp1p1/p6B/2p4p/8/P1PP1nP1/1P2PP1P/RN1K1BNR b - - 4 17" := by
  decide +kernel
example : parseFEN "rnbq1k2/3p2p1/p3p2B/2p4p/8/P1PP2P1/1P1NPPBP/R3K1NR b - - 1 21" =
    some (((⟨62685493325741484299266645795979607975257159078374024710042045717047284, .black, false, false, false, false, none⟩) : Snap), 1, 21) := by decide +kernel
example : (parseFEN "rnbq1k2/3p2p1/p3p2B/2p4p/8/P1PP2P1/1P1NPPBP/R3K1NR b - - 1 21").map (fun (s, h, f) => toFEN s h f) = some "rnbq1k2/3p2p1/p3p2B/2p4p/8/P1PP2P1/1P1NPPBP/R3K1NR b - - 1 21" := by
  decide +kernel
example : parseFEN "rnb5/3p1kp1/1q2p2B/p1p4p/P3P3/2PP2P1/1P1N1PBP/R3K1NR w - - 1 24" =
    some (((⟨62685493325733069295398298187185116855378205890588126181534183717090780, .white, false, false, false, false, none⟩) : Snap), 1, 24) := by decide +kernel
example : (parseFEN "rnb5/3p1kp1/1q2p2B/p1p4p/P3P3/2PP2P1/1P1N1PBP/R3K1NR w - - 1 24").map (fun (s, h, f) => toFEN s h f) = some "rnb5/3p1kp1/1q2p2B/p1p4p/P3P3/2PP2P1/1P1N1PBP/R3K1NR w - - 1 24" := by
  decide +kernel
example : parseFEN "rnb5/1q1p2p1/4p1kB/p1p4p/P3P3/2PP1PP1/1P4BP/R3KNNR w - - 1 26" =
    some (((⟨62863967132113741553097244517744701922216336649640755351415855134987004, .white, false, false, false, false, none⟩) : Snap), 1, 26) := by decide +kernel
example : (parseFEN "rnb5/1q1p2p1/4p1kB/p1p4p/P3P3/2PP1PP1/1P4BP/R3KNNR w - - 1 26").map (fun (s, h, f) => toFEN s h f) = some "rnb5/1q1p2p1/4p1kB/p1p4p/P3P3/2PP1PP1/1P4BP/R3KNNR w - - 1 26" := by
  decide +kernel
example : parseFEN "rn6/q2p2p1/4p1k1/p2b2Bp/P1p1P1P1/2PP1P2/1P2N1BP/R3KN1R b - - 4 30" =
    some (((⟨60543807647742866549260257375083072065634815758964485448264499319746224, .black, false, false, false, false, none⟩) : Snap), 4, 30) := by decide +kernel
example : (parseFEN "rn6/q2p2p1/4p1k1/p2b2Bp/P1p1P1P1/2PP1P2/1P2N1BP/R3KN1R b - - 4 30").map (fun (s, h, f) => toFEN s h f) = some "rn6/q2p2p1/4p1k1/p2b2Bp/P1p1P1P1/2PP1P2/1P2N1BP/R3KN1R b - - 4 30" := by
  decide +kernel
example : parseFEN "r7/3p1kp1/q1n1p2B/p2b3P/P1p1P2P/2PP1P2/1P2N1B1/2R1KN1R w - - 1 35" =
    some (((⟨60543969138357028208278118074708191642991830192507908782754489979904845, .white, false, false, false, false, none⟩) : Snap), 1, 35) := by decide +kernel
example : (parseFEN "r7/3p1kp1/q1n1p2B/p2b3P/P1p1P2P/2PP1P2/1P2N1B1/2R1KN1R w - - 1 35").map (fun (s, h, f) => toFEN s h f) = some "r7/3p1kp1/q1n1p2B/p2b3P/P1p1P2P/2PP1P2/1P2N1B1/2R1KN1R w - - 1 35" := by
  decide +kernel
example : parseFEN "r7/1q1p1kp1/2n1p2B/p6P/P1p1b2P/1PPP1PN1/4N1B1/2R1K2R w - - 0 37" =
    some (((⟨60365495331865662457707008394385369657439535453487752678778191287580404, .white, false, false, false, false, none⟩) : Snap), 0, 37) := by decide +kernel
example : (parseFEN "r7/1q1p1kp1/2n1p2B/p6P/P1p1b2P/1PPP1PN1/4N1B1/2R1K2R w - - 0 37").map (fun (s, h, f) => toFEN s h f) = some "r7/1q1p1kp1/2n1p2B/p6P/P1p1b2P/1PPP1PN1/4N1B1/2R1K2R w - - 0 37" := by
  decide +kernel
example : parseFEN "5r2/1q1p1kp1/2n1p3/p6P/P1p1b2P/1PPP1PN1/4NBB1/R3K2R b - - 5 39" =
    some (((⟨60365333823091922450795787359706015658427836268228004314160431158662740, .black, false, false, false, false, none⟩) : Snap), 5, 39) := by decide +kernel
example : (parseFEN "5r2/1q1p1kp1/2n1p3/p6P/P1p1b2P/1PPP1PN1/4NBB1/R3K2R b - - 5 39").map (fun (s, h, f) => toFEN s h f) = some "5r2/1q1p1kp1/2n1p3/p6P/P1p1b2P/1PPP1PN1/4NBB1/R3K2R b - - 5 39" := by
  decide +kernel
example : parseFEN "5r2/3p1kp1/q1n5/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 b - - 0 43" =
    some (((⟨41187298696239228996426444429802607224017022127243376728991257303899, .black, false, false, false, false, none⟩) : Snap), 0, 43) := by decide +kernel
example : (parseFEN "5r2/3p1kp1/q1n5/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 b - - 0 43").map (fun (s, h, f) => toFEN s h f) = some "5r2/3p1kp1/q1n5/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 b - - 0 43" := by
  decide +kernel
example : parseFEN "5r2/3p1k2/q1n3p1/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 w - - 0 44" =
    some (((⟨41187298696239228996426444429802607224017044610115494851342293510459, .white, false, false, false, false, none⟩) : Snap), 0, 44) := by decide +kernel
example : (parseFEN "5r2/3p1k2/q1n3p1/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 w - - 0 44").map (fun (s, h, f) => toFEN s h f) = some "5r2/3p1k2/q1n3p1/p3pB1P/P1P1b2P/1P1p1PN1/4NB1R/R3K3 w - - 0 44" := by
  decide +kernel
example : parseFEN "5r1N/3pk3/2n3p1/p2bpB2/P1Pq3P/1P1p1PN1/R4B1R/4K1N1 b - - 2 48" =
    some (((⟨2361345821703413474157773321157316605359985035789353859750236253908448, .black, false, false, false, false, none⟩) : Snap), 2, 48) := by decide +kernel
example : (parseFEN "5r1N/3pk3/2n3p1/p2bpB2/P1Pq3P/1P1p1PN1/R4B1R/4K1N1 b - - 2 48").map (fun (s, h, f) => toFEN s h f) = some "5r1N/3pk3/2n3p1/p2bpB2/P1Pq3P/1P1p1PN1/R4B1R/4K1N1 b - - 2 48" := by
  decide +kernel
example : parseFEN "5r1N/3p4/2n2kp1/p2bpB2/P1P2P1P/1P1pq1N1/R4B1R/4K1N1 w - - 1 50" =
    some (((⟨2361345821703413474137141503355132194823375702621082597067778674339716, .white, false, false, false, false, none⟩) : Snap), 1, 50) := by decide +kernel
example : (parseFEN "5r1N/3p4/2n2kp1/p2bpB2/P1P2P1P/1P1pq1N1/R4B1R/4K1N1 w - - 1 50").map (fun (s, h, f) => toFEN s h f) = some "5r1N/3p4/2n2kp1/p2bpB2/P1P2P1P/1P1pq1N1/R4B1R/4K1N1 w - - 1 50" := by
  decide +kernel
example : parseFEN "rnbqkb1r/pppppp1p/5n2/3N2p1/P7/8/1PPPPPPP/R1BQKBNR b KQkq - 1 3" =
    some (((⟨62955966030549318945778357307703637146874278446822505125277690943469546, .black, true, true, true, true, none⟩) : Snap), 1, 3) := by decide +kernel
example : (parseFEN "rnbqkb1r/pppppp1p/5n2/3N2p1/P7/8/1PPPPPPP/R1BQKBNR b KQkq - 1 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkb1r/pppppp1p/5n2/3N2p1/P7/8/1PPPPPPP/R1BQKBNR b KQkq - 1 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/pppppp1p/8/3N2p1/P7/8/RPPPPPPP/2BQKBNR b Kkq - 3 4" =
    some (((⟨62955965069185618188846105657007151035831815641458245392733481888604234, .black, true, false, true, true, none⟩) : Snap), 3, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/pppppp1p/8/3N2p1/P7/8/RPPPPPPP/2BQKBNR b Kkq - 3 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/pppppp1p/8/3N2p1/P7/8/RPPPPPPP/2BQKBNR b Kkq - 3 4" := by
  decide +kernel
example : parseFEN "rnbqk1nr/pp1p1pbp/8/3Np1p1/P1pP2P1/1P6/R1P1PP1P/2BQKBNR w Kkq - 0 8" =
    some (((⟨62955965067762831396880760494740733278346441158775847157925808952976358, .white, true, false, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rnbqk1nr/pp1p1pbp/8/3Np1p1/P1pP2P1/1P6/R1P1PP1P/2BQKBNR w Kkq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rnbqk1nr/pp1p1pbp/8/3Np1p1/P1pP2P1/1P6/R1P1PP1P/2BQKBNR w Kkq - 0 8" := by
  decide +kernel
example : parseFEN "rnbk2nr/pp1p1pb1/7p/q2Np1p1/P1pP2P1/1P2K3/1RP1PP1P/2BQ1BNR w - - 4 11" =
    some (((⟨62914778804726377403041942461872778796532355401506455108386834203640042, .white, false, false, false, false, none⟩) : Snap), 4, 11) := by decide +kernel
example : (parseFEN "rnbk2nr/pp1p1pb1/7p/q2Np1p1/P1pP2P1/1P2K3/1RP1PP1P/2BQ1BNR w - - 4 11").map (fun (s, h, f) => toFEN s h f) = some "rnbk2nr/pp1p1pb1/7p/q2Np1p1/P1pP2P1/1P2K3/1RP1PP1P/2BQ1BNR w - - 4 11" := by
  decide +kernel
example : parseFEN "rnbk2nr/p2p1pb1/7p/qp2p1p1/P1pP2P1/1P2K2N/1RP1PP1P/2BQ1BNR b - - 1 12" =
    some (((⟨62914778804726377448370046510951256540466461728456639623477852276801482, .black, false, false, false, false, none⟩) : Snap), 1, 12) := by decide +kernel
example : (parseFEN "rnbk2nr/p2p1pb1/7p/qp2p1p1/P1pP2P1/1P2K2N/1RP1PP1P/2BQ1BNR b - - 1 12").map (fun (s, h, f) => toFEN s h f) = some "rnbk2nr/p2p1pb1/7p/qp2p1p1/P1pP2P1/1P2K2N/1RP1PP1P/2BQ1BNR b - - 1 12" := by
  decide +kernel
example : parseFEN "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/2P1PP1P/1RB2BNR w - - 1 17" =
    some (((⟨62912151157388046978019749700037045841599605883103725953962528714252090, .white, false, false, false, false, none⟩) : Snap), 1, 17) := by decide +kernel
example : (parseFEN "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/2P1PP1P/1RB2BNR w - - 1 17").map (fun (s, h, f) => toFEN s h f) = some "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/2P1PP1P/1RB2BNR w - - 1 17" := by
  decide +kernel
example : parseFEN "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/1BP1PP1P/1R3BNR b - - 2 17" =
    some (((⟨62912029304538838148764335677528134212310885614456514992700249692854022, .black, false, false, false, false, none⟩) : Snap), 2, 17) := by decide +kernel
example : (parseFEN "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/1BP1PP1P/1R3BNR b - - 2 17").map (fun (s, h, f) => toFEN s h f) = some "rnbk2n1/p2p1pbr/7p/1P2p1p1/q2P1NP1/1p1QK3/1BP1PP1P/1R3BNR b - - 2 17" := by
  decide +kernel
example : parseFEN "r1bk2nb/p2p1p1r/n6p/1P2P1p1/5NP1/1p1QP3/qBPK1P1P/3R1BNR b - - 2 21" =
    some (((⟨62914128922859337284841013578744525947064510545913985187349087987366767, .black, false, false, false, false, none⟩) : Snap), 2, 21) := by decide +kernel
example : (parseFEN "r1bk2nb/p2p1p1r/n6p/1P2P1p1/5NP1/1p1QP3/qBPK1P1P/3R1BNR b - - 2 21").map (fun (s, h, f) => toFEN s h f) = some "r1bk2nb/p2p1p1r/n6p/1P2P1p1/5NP1/1p1QP3/qBPK1P1P/3R1BNR b - - 2 21" := by
  decide +kernel
example : parseFEN "r1bk3b/p2p1p1r/n1n4p/1P2P1p1/q2Q1NP1/1pP1P3/1B1K1P1P/3R1BNR w - - 1 24" =
    some (((⟨62914128922859284250955369540512752050092684223847515576500667302017007, .white, false, false, false, false, none⟩) : Snap), 1, 24) := by decide +kernel
example : (parseFEN "r1bk3b/p2p1p1r/n1n4p/1P2P1p1/q2Q1NP1/1pP1P3/1B1K1P1P/3R1BNR w - - 1 24").map (fun (s, h, f) => toFEN s h f) = some "r1bk3b/p2p1p1r/n1n4p/1P2P1p1/q2Q1NP1/1pP1P3/1B1K1P1P/3R1BNR w - - 1 24" := by
  decide +kernel
example : parseFEN "r1bk3b/p2p3r/n1n1p3/1PQ1P1pp/q5P1/1pP1P3/1B1K1P1P/3R1BNR w - - 0 26" =
    some (((⟨62914128922859284250955369540179086675929168548637290568105612695521317, .white, false, false, false, false, none⟩) : Snap), 0, 26) := by decide +kernel
example : (parseFEN "r1bk3b/p2p3r/n1n1p3/1PQ1P1pp/q5P1/1pP1P3/1B1K1P1P/3R1BNR w - - 0 26").map (fun (s, h, f) => toFEN s h f) = some "r1bk3b/p2p3r/n1n1p3/1PQ1P1pp/q5P1/1pP1P3/1B1K1P1P/3R1BNR w - - 0 26" := by
  decide +kernel
example : parseFEN "Q1bk3b/p2p2r1/n3p3/qP2P1Pp/6P1/BpP1P3/2nK1P2/3R1BNR b - - 0 30" =
    some (((⟨62914128904371907604900474466191468063922532097199936606361092848514460, .black, false, false, false, false, none⟩) : Snap), 0, 30) := by decide +kernel
example : (parseFEN "Q1bk3b/p2p2r1/n3p3/qP2P1Pp/6P1/BpP1P3/2nK1P2/3R1BNR b - - 0 30").map (fun (s, h, f) => toFEN s h f) = some "Q1bk3b/p2p2r1/n3p3/qP2P1Pp/6P1/BpP1P3/2nK1P2/3R1BNR b - - 0 30" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1ppppp1p/p5p1/8/3P3P/8/PPPNPPP1/R1BQKBNR b KQkq - 1 3" =
    some (((⟨62955966012062203049642003501878015647217701784017520508870126700253514, .black, true, true, true, true, none⟩) : Snap), 1, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/1ppppp1p/p5p1/8/3P3P/8/PPPNPPP1/R1BQKBNR b KQkq - 1 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1ppppp1p/p5p1/8/3P3P/8/PPPNPPP1/R1BQKBNR b KQkq - 1 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/1ppppp1p/p7/6p1/3P3P/2P5/PP1NPPP1/R1BQKBNR b KQkq - 0 4" =
    some (((⟨62955966012062153256719766630051740237190497890094268071144452257923594, .black, true, true, true, true, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/1ppppp1p/p7/6p1/3P3P/2P5/PP1NPPP1/R1BQKBNR b KQkq - 0 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/1ppppp1p/p7/6p1/3P3P/2P5/PP1NPPP1/R1BQKBNR b KQkq - 0 4" := by
  decide +kernel
example : parseFEN "rnbqkbnr/p1pppppp/8/8/1p6/PP4P1/2PPPP1P/RNBQKBNR b KQkq - 0 3" =
    some (((⟨62955972277991242044055494010750769651672443705240610278982489503955066, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkbnr/p1pppppp/8/8/1p6/PP4P1/2PPPP1P/RNBQKBNR b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/p1pppppp/8/8/1p6/PP4P1/2PPPP1P/RNBQKBNR b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkbnr/p2ppppp/8/2p5/1p6/PPN3P1/2PPPP1P/R1BQKBNR b KQkq - 1 4" =
    some (((⟨62955966029127179463546396068723923776267104155385455274677413549455858, .black, true, true, true, true, none⟩) : Snap), 1, 4) := by decide +kernel
example : (parseFEN "rnbqkbnr/p2ppppp/8/2p5/1p6/PPN3P1/2PPPP1P/R1BQKBNR b KQkq - 1 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkbnr/p2ppppp/8/2p5/1p6/PPN3P1/2PPPP1P/R1BQKBNR b KQkq - 1 4" := by
  decide +kernel
example : parseFEN "rn1qkbnr/1b1ppp1p/6p1/p1p5/1p2P2P/PPN3P1/R1PP1P2/2BQKBNR w Kkq - 0 8" =
    some (((⟨62955965049267300203986894180383472742573559358063293928930688260350134, .white, true, false, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rn1qkbnr/1b1ppp1p/6p1/p1p5/1p2P2P/PPN3P1/R1PP1P2/2BQKBNR w Kkq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rn1qkbnr/1b1ppp1p/6p1/p1p5/1p2P2P/PPN3P1/R1PP1P2/2BQKBNR w Kkq - 0 8" := by
  decide +kernel
example : parseFEN "rn1qkb1r/4pp1p/2b3pn/pBpp4/1P2P1QP/1PN3P1/R1PP1P2/2B1K1NR w Kkq - 4 11" =
    some (((⟨62685614194463817053091784583714432288804822190395504144211936801636583, .white, true, false, true, true, none⟩) : Snap), 4, 11) := by decide +kernel
example : (parseFEN "rn1qkb1r/4pp1p/2b3pn/pBpp4/1P2P1QP/1PN3P1/R1PP1P2/2B1K1NR w Kkq - 4 11").map (fun (s, h, f) => toFEN s h f) = some "rn1qkb1r/4pp1p/2b3pn/pBpp4/1P2P1QP/1PN3P1/R1PP1P2/2B1K1NR w Kkq - 4 11" := by
  decide +kernel
example : parseFEN "rn1qkb1r/4pp1p/2b3pn/pB1p4/1p2PPQP/1PN3P1/2PP4/R1B1K1NR b Kkq - 1 12" =
    some (((⟨62685615155718122759735522015534987720981144608000732439499038056614198, .black, true, false, true, true, none⟩) : Snap), 1, 12) := by decide +kernel
example : (parseFEN "rn1qkb1r/4pp1p/2b3pn/pB1p4/1p2PPQP/1PN3P1/2PP4/R1B1K1NR b Kkq - 1 12").map (fun (s, h, f) => toFEN s h f) = some "rn1qkb1r/4pp1p/2b3pn/pB1p4/1p2PPQP/1PN3P1/2PP4/R1B1K1NR b Kkq - 1 12" := by
  decide +kernel
example : parseFEN "r2qkb1r/2n1p2p/2b2pp1/p4Q2/Rp2pPnP/1PNB2PN/2PP4/2B1K2R w Kkq - 4 17" =
    some (((⟨60365454709966715859772756715979500190861270616099450534325454064324877, .white, true, false, true, true, none⟩) : Snap), 4, 17) := by decide +kernel
example : (parseFEN "r2qkb1r/2n1p2p/2b2pp1/p4Q2/Rp2pPnP/1PNB2PN/2PP4/2B1K2R w Kkq - 4 17").map (fun (s, h, f) => toFEN s h f) = some "r2qkb1r/2n1p2p/2b2pp1/p4Q2/Rp2pPnP/1PNB2PN/2PP4/2B1K2R w Kkq - 4 17" := by
  decide +kernel
example : parseFEN "r1Qqkb1r/2n1p2p/2b2pp1/p7/Rp2pPnP/1PNB2PN/2PP4/2B1K2R b Kkq - 5 17" =
    some (((⟨60365454709966715859772756715979500189853579983926394780332934282466857, .black, true, false, true, true, none⟩) : Snap), 5, 17) := by decide +kernel
example : (parseFEN "r1Qqkb1r/2n1p2p/2b2pp1/p7/Rp2pPnP/1PNB2PN/2PP4/2B1K2R b Kkq - 5 17").map (fun (s, h, f) => toFEN s h f) = some "r1Qqkb1r/2n1p2p/2b2pp1/p7/Rp2pPnP/1PNB2PN/2PP4/2B1K2R b Kkq - 5 17" := by
  decide +kernel
example : parseFEN "r2qk2r/1Qn4p/B1bbppp1/8/1p2pPnP/RpN3PN/2PP4/2B2RK1 b kq - 1 21" =
    some (((⟨7317547918995756345070688342853361601132479840164186365370910220690608, .black, false, false, true, true, none⟩) : Snap), 1, 21) := by decide +kernel
example : (parseFEN "r2qk2r/1Qn4p/B1bbppp1/8/1p2pPnP/RpN3PN/2PP4/2B2RK1 b kq - 1 21").map (fun (s, h, f) => toFEN s h f) = some "r2qk2r/1Qn4p/B1bbppp1/8/1p2pPnP/RpN3PN/2PP4/2B2RK1 b kq - 1 21" := by
  decide +kernel
example : parseFEN "r2q1b1r/1Qnk3p/2b1ppp1/8/1pB2PnP/RpNp2PN/2P5/2B2RK1 w - - 0 24" =
    some (((⟨7317547918995109037086370197782532285097096584234313904522332448985863, .white, false, false, false, false, none⟩) : Snap), 0, 24) := by decide +kernel
example : (parseFEN "r2q1b1r/1Qnk3p/2b1ppp1/8/1pB2PnP/RpNp2PN/2P5/2B2RK1 w - - 0 24").map (fun (s, h, f) => toFEN s h f) = some "r2q1b1r/1Qnk3p/2b1ppp1/8/1pB2PnP/RpNp2PN/2P5/2B2RK1 w - - 0 24" := by
  decide +kernel
example : parseFEN "r1Qqkb1r/2n4p/2b1p1p1/5pN1/1pB2PnP/RpNp2P1/2P5/2B2RK1 w - - 0 26" =
    some (((⟨7317547918995108991758266148704054547811412756181924745929702833946315, .white, false, false, false, false, none⟩) : Snap), 0, 26) := by decide +kernel
example : (parseFEN "r1Qqkb1r/2n4p/2b1p1p1/5pN1/1pB2PnP/RpNp2P1/2P5/2B2RK1 w - - 0 26").map (fun (s, h, f) => toFEN s h f) = some "r1Qqkb1r/2n4p/2b1p1p1/5pN1/1pB2PnP/RpNp2P1/2P5/2B2RK1 w - - 0 26" := by
  decide +kernel
example : parseFEN "3q1b1r/2n2k1p/2b1p1p1/3BNp2/1p3PnP/1RNp2P1/2PB4/r4RK1 b - - 7 30" =
    some (((⟨7317428469557085434455471066135478188045100892097231847662698839444283, .black, false, false, false, false, none⟩) : Snap), 7, 30) := by decide +kernel
example : (parseFEN "3q1b1r/2n2k1p/2b1p1p1/3BNp2/1p3PnP/1RNp2P1/2PB4/r4RK1 b - - 7 30").map (fun (s, h, f) => toFEN s h f) = some "3q1b1r/2n2k1p/2b1p1p1/3BNp2/1p3PnP/1RNp2P1/2PB4/r4RK1 b - - 7 30" := by
  decide +kernel
example : parseFEN "4qb1r/4k2p/n3p1p1/1N1bnp2/1p3P1P/1R1p2P1/2PB4/rR4K1 w - - 2 35" =
    some (((⟨6960493354302486747807590088275443510818618404732750373324536457030322, .white, false, false, false, false, none⟩) : Snap), 2, 35) := by decide +kernel
example : (parseFEN "4qb1r/4k2p/n3p1p1/1N1bnp2/1p3P1P/1R1p2P1/2PB4/rR4K1 w - - 2 35").map (fun (s, h, f) => toFEN s h f) = some "4qb1r/4k2p/n3p1p1/1N1bnp2/1p3P1P/1R1p2P1/2PB4/rR4K1 w - - 2 35" := by
  decide +kernel
example : parseFEN "4q2r/4k2p/n3p1pb/1N1bnp2/1pP2P1P/1R1p2P1/3B4/1r2R1K1 w - - 1 37" =
    some (((⟨6987967206176348615268344462908919604460040883869825769596566520962690, .white, false, false, false, false, none⟩) : Snap), 1, 37) := by decide +kernel
example : (parseFEN "4q2r/4k2p/n3p1pb/1N1bnp2/1pP2P1P/1R1p2P1/3B4/1r2R1K1 w - - 1 37").map (fun (s, h, f) => toFEN s h f) = some "4q2r/4k2p/n3p1pb/1N1bnp2/1pP2P1P/1R1p2P1/3B4/1r2R1K1 w - - 1 37" := by
  decide +kernel
example : parseFEN "7r/N3k2p/n3p1pb/3bnp1P/1pq2P2/R2p2P1/3B4/1r2R1K1 b - - 1 39" =
    some (((⟨6987967206176348615268327098070817717617775599237020515005302303161977, .black, false, false, false, false, none⟩) : Snap), 1, 39) := by decide +kernel
example : (parseFEN "7r/N3k2p/n3p1pb/3bnp1P/1pq2P2/R2p2P1/3B4/1r2R1K1 b - - 1 39").map (fun (s, h, f) => toFEN s h f) = some "7r/N3k2p/n3p1pb/3bnp1P/1pq2P2/R2p2P1/3B4/1r2R1K1 b - - 1 39" := by
  decide +kernel
example : parseFEN "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/Rr1pB1P1/5K2/7R b - - 3 43" =
    some (((⟨60324146594736700559098643370091554295292198052083709762798041457221577, .black, false, false, false, false, none⟩) : Snap), 3, 43) := by decide +kernel
example : (parseFEN "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/Rr1pB1P1/5K2/7R b - - 3 43").map (fun (s, h, f) => toFEN s h f) = some "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/Rr1pB1P1/5K2/7R b - - 3 43" := by
  decide +kernel
example : parseFEN "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/R2pB1P1/5K2/1r5R w - - 4 44" =
    some (((⟨60324177839057013461644696534516795541377757144485369676545849304520777, .white, false, false, false, false, none⟩) : Snap), 4, 44) := by decide +kernel
example : (parseFEN "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/R2pB1P1/5K2/1r5R w - - 4 44").map (fun (s, h, f) => toFEN s h f) = some "5b1r/N3k2p/n3p3/4nppP/1pq1bP2/R2pB1P1/5K2/1r5R w - - 4 44" := by
  decide +kernel
example : parseFEN "7r/N3k2p/n1b1p2b/2B1npp1/1pq2P2/Rr1p2P1/5K2/3R4 b - - 1 48" =
    some (((⟨2112116709522515596445092163120199675192053413862099493002292957932, .black, false, false, false, false, none⟩) : Snap), 1, 48) := by decide +kernel
example : (parseFEN "7r/N3k2p/n1b1p2b/2B1npp1/1pq2P2/Rr1p2P1/5K2/3R4 b - - 1 48").map (fun (s, h, f) => toFEN s h f) = some "7r/N3k2p/n1b1p2b/2B1npp1/1pq2P2/Rr1p2P1/5K2/3R4 b - - 1 48" := by
  decide +kernel
example : parseFEN "7r/N3k2p/2b1p2b/2n2pp1/1pq2P2/Rr1p1nP1/5K2/5R2 w - - 2 50" =
    some (((⟨356947613639094152219130511462536091526193049207153632255425069569169, .white, false, false, false, false, none⟩) : Snap), 2, 50) := by decide +kernel
example : (parseFEN "7r/N3k2p/2b1p2b/2n2pp1/1pq2P2/Rr1p1nP1/5K2/5R2 w - - 2 50").map (fun (s, h, f) => toFEN s h f) = some "7r/N3k2p/2b1p2b/2n2pp1/1pq2P2/Rr1p1nP1/5K2/5R2 w - - 2 50" := by
  decide +kernel
example : parseFEN "3r4/N6p/3kp2b/2n2pp1/1pq1bPP1/Rr1p1n2/5K2/3R4 w - - 1 53" =
    some (((⟨2112116709522514925911010847897431169338494349593396755717298565705, .white, false, false, false, false, none⟩) : Snap), 1, 53) := by decide +kernel
example : (parseFEN "3r4/N6p/3kp2b/2n2pp1/1pq1bPP1/Rr1p1n2/5K2/3R4 w - - 1 53").map (fun (s, h, f) => toFEN s h f) = some "3r4/N6p/3kp2b/2n2pp1/1pq1bPP1/Rr1p1n2/5K2/3R4 w - - 1 53" := by
  decide +kernel
example : parseFEN "3r4/rb5p/3kp2b/2n2Pp1/1pq2P2/3p1n2/8/3R3K b - - 1 56" =
    some (((⟨90488332007173647596576205182875530286006616865104839562777598799190224, .black, false, false, false, false, none⟩) : Snap), 1, 56) := by decide +kernel
example : (parseFEN "3r4/rb5p/3kp2b/2n2Pp1/1pq2P2/3p1n2/8/3R3K b - - 1 56").map (fun (s, h, f) => toFEN s h f) = some "3r4/rb5p/3kp2b/2n2Pp1/1pq2P2/3p1n2/8/3R3K b - - 1 56" := by
  decide +kernel
example : parseFEN "3r4/rb4bp/3kp3/2n2PP1/1pq5/3p1n2/8/3R3K b - - 0 57" =
    some (((⟨90488332007173647596576205182711129429101148114024517757160131436735025, .black, false, false, false, false, none⟩) : Snap), 0, 57) := by decide +kernel
example : (parseFEN "3r4/rb4bp/3kp3/2n2PP1/1pq5/3p1n2/8/3R3K b - - 0 57").map (fun (s, h, f) => toFEN s h f) = some "3r4/rb4bp/3kp3/2n2PP1/1pq5/3p1n2/8/3R3K b - - 0 57" := by
  decide +kernel
example : parseFEN "b2r4/r5bp/4pP2/4k1P1/1p1qn3/3p4/7K/2R1n3 w - - 7 62" =
    some (((⟨55077598774165600824262511426896492851483416932044224863168011979881, .white, false, false, false, false, none⟩) : Snap), 7, 62) := by decide +kernel
example : (parseFEN "b2r4/r5bp/4pP2/4k1P1/1p1qn3/3p4/7K/2R1n3 w - - 7 62").map (fun (s, h, f) => toFEN s h f) = some "b2r4/r5bp/4pP2/4k1P1/1p1qn3/3p4/7K/2R1n3 w - - 7 62" := by
  decide +kernel
example : parseFEN "b7/r5bp/4pP2/3rk1P1/1p1qn3/3p4/8/2R1n2K w - - 9 63" =
    some (((⟨90541297378968079991652272292295414290273773970755169026776181763993321, .white, false, false, false, false, none⟩) : Snap), 9, 63) := by decide +kernel
example : (parseFEN "b7/r5bp/4pP2/3rk1P1/1p1qn3/3p4/8/2R1n2K w - - 9 63").map (fun (s, h, f) => toFEN s h f) = some "b7/r5bp/4pP2/3rk1P1/1p1qn3/3p4/8/2R1n2K w - - 9 63" := by
  decide +kernel
example : parseFEN "b7/r5bp/3kpq2/3r2P1/1p2n3/8/3p3R/7K b - - 1 66" =
    some (((⟨90486219965076080534346150015598319880625703685101329709474764878954780, .black, false, false, false, false, none⟩) : Snap), 1, 66) := by decide +kernel
example : (parseFEN "b7/r5bp/3kpq2/3r2P1/1p2n3/8/3p3R/7K b - - 1 66").map (fun (s, h, f) => toFEN s h f) = some "b7/r5bp/3kpq2/3r2P1/1p2n3/8/3p3R/7K b - - 1 66" := by
  decide +kernel
example : parseFEN "b7/4rqbp/3kp1P1/3r4/1p6/2n1R3/3p4/7K b - - 4 69" =
    some (((⟨90486219891125026539352289907173675207116045416036995122851390198027180, .black, false, false, false, false, none⟩) : Snap), 4, 69) := by decide +kernel
example : (parseFEN "b7/4rqbp/3kp1P1/3r4/1p6/2n1R3/3p4/7K b - - 4 69").map (fun (s, h, f) => toFEN s h f) = some "b7/4rqbp/3kp1P1/3r4/1p6/2n1R3/3p4/7K b - - 4 69" := by
  decide +kernel
example : parseFEN "b7/4rq1p/3kp1P1/3r4/1p1bn3/8/3p4/4R2K w - - 7 71" =
    some (((⟨90513677399816005296823322477133396803394980814190883294492940598520328, .white, false, false, false, false, none⟩) : Snap), 7, 71) := by decide +kernel
example : (parseFEN "b7/4rq1p/3kp1P1/3r4/1p1bn3/8/3p4/4R2K w - - 7 71").map (fun (s, h, f) => toFEN s h f) = some "b7/4rq1p/3kp1P1/3r4/1p1bn3/8/3p4/4R2K w - - 7 71" := by
  decide +kernel
example : parseFEN "b7/r3kq1p/4p1P1/5r2/1p1R4/8/3p1n1K/8 b - - 0 75" =
    some (((⟨111806272550790641915667997513524030744356376048320893605444603, .black, false, false, false, false, none⟩) : Snap), 0, 75) := by decide +kernel
example : (parseFEN "b7/r3kq1p/4p1P1/5r2/1p1R4/8/3p1n1K/8 b - - 0 75").map (fun (s, h, f) => toFEN s h f) = some "b7/r3kq1p/4p1P1/5r2/1p1R4/8/3p1n1K/8 b - - 0 75" := by
  decide +kernel
example : parseFEN "b7/r3kq1p/4p1P1/7r/1p1R4/8/3p1n1K/8 w - - 1 76" =
    some (((⟨111806272550790641915667997852108083154503109389807540310023243, .white, false, false, false, false, none⟩) : Snap), 1, 76) := by decide +kernel
example : (parseFEN "b7/r3kq1p/4p1P1/7r/1p1R4/8/3p1n1K/8 w - - 1 76").map (fun (s, h, f) => toFEN s h f) = some "b7/r3kq1p/4p1P1/7r/1p1R4/8/3p1n1K/8 w - - 1 76" := by
  decide +kernel
example : parseFEN "1nbqkbnr/rppppppp/p7/8/8/1P3P1N/P1PPP1PP/RNBQKB1R b KQk - 0 3" =
    some (((⟨60635812794916277976038869822811962968816690096155940123398827811639282, .black, true, true, true, false, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "1nbqkbnr/rppppppp/p7/8/8/1P3P1N/P1PPP1PP/RNBQKB1R b KQk - 0 3").map (fun (s, h, f) => toFEN s h f) = some "1nbqkbnr/rppppppp/p7/8/8/1P3P1N/P1PPP1PP/RNBQKB1R b KQk - 0 3" := by
  decide +kernel
example : parseFEN "1nbqkbnr/rp1ppppp/p1p5/8/8/1P3PPN/P1PPP2P/RNBQKB1R b KQk - 0 4" =
    some (((⟨60635812793494142324031573592559453373977869884909112306069075903427762, .black, true, true, true, false, none⟩) : Snap), 0, 4) := by decide +kernel
example : (parseFEN "1nbqkbnr/rp1ppppp/p1p5/8/8/1P3PPN/P1PPP2P/RNBQKB1R b KQk - 0 4").map (fun (s, h, f) => toFEN s h f) = some "1nbqkbnr/rp1ppppp/p1p5/8/8/1P3PPN/P1PPP2P/RNBQKB1R b KQk - 0 4" := by
  decide +kernel
example : parseFEN "1nbqk1nr/rp3ppp/p1ppp3/6N1/8/NP3PPP/P1PbP3/R1BQKB1R w KQk - 0 8" =
    some (((⟨60635806526147494686018382170397126899284637787191680265452107323000901, .white, true, true, true, false, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "1nbqk1nr/rp3ppp/p1ppp3/6N1/8/NP3PPP/P1PbP3/R1BQKB1R w KQk - 0 8").map (fun (s, h, f) => toFEN s h f) = some "1nbqk1nr/rp3ppp/p1ppp3/6N1/8/NP3PPP/P1PbP3/R1BQKB1R w KQk - 0 8" := by
  decide +kernel
example : parseFEN "1n2k1nr/rp1b1ppp/p1ppp3/1q4N1/5P2/NP4PP/P1PKP3/R1B1QB1R w k - 3 11" =
    some (((⟨60626302003906367807391000573808473013448845437948771201358219687066912, .white, false, false, true, false, none⟩) : Snap), 3, 11) := by decide +kernel
example : (parseFEN "1n2k1nr/rp1b1ppp/p1ppp3/1q4N1/5P2/NP4PP/P1PKP3/R1B1QB1R w k - 3 11").map (fun (s, h, f) => toFEN s h f) = some "1n2k1nr/rp1b1ppp/p1ppp3/1q4N1/5P2/NP4PP/P1PKP3/R1B1QB1R w k - 3 11" := by
  decide +kernel
example : parseFEN "1n2k1nr/rp1b1ppp/p1p1p3/1q1p1PN1/8/NP4PP/P1PKP3/1RB1QB1R b k - 0 12" =
    some (((⟨60626313540270791032946483694486961613152694008191049594821907977091600, .black, false, false, true, false, none⟩) : Snap), 0, 12) := by decide +kernel
example : (parseFEN "1n2k1nr/rp1b1ppp/p1p1p3/1q1p1PN1/8/NP4PP/P1PKP3/1RB1QB1R b k - 0 12").map (fun (s, h, f) => toFEN s h f) = some "1n2k1nr/rp1b1ppp/p1p1p3/1q1p1PN1/8/NP4PP/P1PKP3/1RB1QB1R b k - 0 12" := by
  decide +kernel
example : parseFEN "1n1k2r1/rp1b1ppN/2p1p1n1/pq1p1P2/8/NPP3PP/PB2P3/1RK1QB1R w - - 0 17" =
    some (((⟨60626435393116089202689176536749280278450575138828248781654946165243393, .white, false, false, false, false, none⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "1n1k2r1/rp1b1ppN/2p1p1n1/pq1p1P2/8/NPP3PP/PB2P3/1RK1QB1R w - - 0 17").map (fun (s, h, f) => toFEN s h f) = some "1n1k2r1/rp1b1ppN/2p1p1n1/pq1p1P2/8/NPP3PP/PB2P3/1RK1QB1R w - - 0 17" := by
  decide +kernel
example : parseFEN "rnbqkb1r/ppp1pppp/3p1n2/8/5N2/1P6/P1PPPPPP/RNBQKB1R b KQkq - 0 3" =
    some (((⟨60635812795025672980865173176389403029931146373287633732878269695523746, .black, true, true, true, true, none⟩) : Snap), 0, 3) := by decide +kernel
example : (parseFEN "rnbqkb1r/ppp1pppp/3p1n2/8/5N2/1P6/P1PPPPPP/RNBQKB1R b KQkq - 0 3").map (fun (s, h, f) => toFEN s h f) = some "rnbqkb1r/ppp1pppp/3p1n2/8/5N2/1P6/P1PPPPPP/RNBQKB1R b KQkq - 0 3" := by
  decide +kernel
example : parseFEN "rnbqkb1r/pppnpppp/3pN3/8/8/1P6/P1PPPPPP/RNBQKB1R b KQkq - 2 4" =
    some (((⟨60635812795025672980865173176060601347560157344558120711749767569241674, .black, true, true, true, true, none⟩) : Snap), 2, 4) := by decide +kernel
example : (parseFEN "rnbqkb1r/pppnpppp/3pN3/8/8/1P6/P1PPPPPP/RNBQKB1R b KQkq - 2 4").map (fun (s, h, f) => toFEN s h f) = some "rnbqkb1r/pppnpppp/3pN3/8/8/1P6/P1PPPPPP/RNBQKB1R b KQkq - 2 4" := by
  decide +kernel
example : parseFEN "rn1qkb1r/ppp2ppp/3p1n2/4pbN1/8/1P5P/P1PPPPP1/RNBQKBR1 w Qkq - 0 8" =
    some (((⟨4951985151232989268843289636439700051573130974057021105489413210487742, .white, false, true, true, true, none⟩) : Snap), 0, 8) := by decide +kernel
example : (parseFEN "rn1qkb1r/ppp2ppp/3p1n2/4pbN1/8/1P5P/P1PPPPP1/RNBQKBR1 w Qkq - 0 8").map (fun (s, h, f) => toFEN s h f) = some "rn1qkb1r/ppp2ppp/3p1n2/4pbN1/8/1P5P/P1PPPPP1/RNBQKBR1 w Qkq - 0 8" := by
  decide +kernel
example : parseFEN "rn1qkbr1/ppp2Np1/5n1p/3ppb2/3P4/PP5P/2P1PPP1/RNBQKBR1 w Qq - 0 11" =
    some (((⟨4951985151232341666220740813417793296968616432645576418665964819925059, .white, false, true, false, true, none⟩) : Snap), 0, 11) := by decide +kernel
example : (parseFEN "rn1qkbr1/ppp2Np1/5n1p/3ppb2/3P4/PP5P/2P1PPP1/RNBQKBR1 w Qq - 0 11").map (fun (s, h, f) => toFEN s h f) = some "rn1qkbr1/ppp2Np1/5n1p/3ppb2/3P4/PP5P/2P1PPP1/RNBQKBR1 w Qq - 0 11" := by
  decide +kernel
example : parseFEN "rn1qkbrN/ppp5/5n1p/3ppbp1/1P1P4/P6P/2P1PPP1/RNBQKBR1 b Qq - 1 12" =
    some (((⟨4951985151232341666220736117965373972530217948152859731811902920253747, .black, false, true, false, true, none⟩) : Snap), 1, 12) := by decide +kernel
example : (parseFEN "rn1qkbrN/ppp5/5n1p/3ppbp1/1P1P4/P6P/2P1PPP1/RNBQKBR1 b Qq - 1 12").map (fun (s, h, f) => toFEN s h f) = some "rn1qkbrN/ppp5/5n1p/3ppbp1/1P1P4/P6P/2P1PPP1/RNBQKBR1 b Qq - 1 12" := by
  decide +kernel
example : parseFEN "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P2P4/N3P2P/2P2PP1/R1BQKBR1 w Qq - 0 17" =
    some (((⟨4951978902359864081853485116723570900809655766767705764314137211245841, .white, false, true, false, true, none⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P2P4/N3P2P/2P2PP1/R1BQKBR1 w Qq - 0 17").map (fun (s, h, f) => toFEN s h f) = some "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P2P4/N3P2P/2P2PP1/R1BQKBR1 w Qq - 0 17" := by
  decide +kernel
example : parseFEN "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P1PP4/N3P2P/5PP1/R1BQKBR1 b Qq c3 0 17" =
    some (((⟨4951978902359814288931187204015844016323698519227402792051605630224081, .black, false, true, false, true, some ⟨.white, (6,2), (4,2)⟩⟩) : Snap), 0, 17) := by decide +kernel
example : (parseFEN "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P1PP4/N3P2P/5PP1/R1BQKBR1 b Qq c3 0 17").map (fun (s, h, f) => toFEN s h f) = some "rn2k1rb/p1pb4/1p1q1n1p/1P1pp1p1/P1PP4/N3P2P/5PP1/R1BQKBR1 b Qq c3 0 17" := by
  decide +kernel
example : parseFEN "rn2k1qb/p1pb2r1/Pp3n1p/1P1pp3/2PP2p1/N2BP2P/5PP1/R1BQK2R b Qq - 3 21" =
    some (((⟨60368095817927691639110951164759803182732362882958089600115016596151317, .black, false, true, false, true, none⟩) : Snap), 3, 21) := by decide +kernel
example : (parseFEN "rn2k1qb/p1pb2r1/Pp3n1p/1P1pp3/2PP2p1/N2BP2P/5PP1/R1BQK2R b Qq - 3 21").map (fun (s, h, f) => toFEN s h f) = some "rn2k1qb/p1pb2r1/Pp3n1p/1P1pp3/2PP2p1/N2BP2P/5PP1/R1BQK2R b Qq - 3 21" := by
  decide +kernel
example : parseFEN "rn4qb/p1pbk1r1/Pp3n2/1P2p2p/2pP1Pp1/N2BP2P/6P1/R1BQK2R w Q - 0 24" =
    some (((⟨60368095817818296588822436945884287183669015300200606169812000434176632, .white, false, true, false, false, none⟩) : Snap), 0, 24) := by decide +kernel
example : (parseFEN "rn4qb/p1pbk1r1/Pp3n2/1P2p2p/2pP1Pp1/N2BP2P/6P1/R1BQK2R w Q - 0 24").map (fun (s, h, f) => toFEN s h f) = some "rn4qb/p1pbk1r1/Pp3n2/1P2p2p/2pP1Pp1/N2BP2P/6P1/R1BQK2R w Q - 0 24" := by
  decide +kernel
example : parseFEN "rn4qb/p1p1k1rn/Pp2b3/1P2p2p/2pP1Pp1/3BP2P/3Q2P1/RNB1K2R w Q - 4 26" =
    some (((⟨60365461921619155444135560522071907011277355631385943639753562536849324, .white, false, true, false, false, none⟩) : Snap), 4, 26) := by decide +kernel
example : (parseFEN "rn4qb/p1p1k1rn/Pp2b3/1P2p2p/2pP1Pp1/3BP2P/3Q2P1/RNB1K2R w Q - 4 26").map (fun (s, h, f) => toFEN s h f) = some "rn4qb/p1p1k1rn/Pp2b3/1P2p2p/2pP1Pp1/3BP2P/3Q2P1/RNB1K2R w Q - 4 26" := by
  decide +kernel
example : parseFEN "r5qb/p2nk1rn/Ppp1b3/1P2p2p/2BP1Pp1/4P2P/1R1Q2P1/1NB1K2R b - - 1 30" =
    some (((⟨60365460960255468829569391589480652542862359158695294138124441986883257, .black, false, false, false, false, none⟩) : Snap), 1, 30) := by decide +kernel
example : (parseFEN "r5qb/p2nk1rn/Ppp1b3/1P2p2p/2BP1Pp1/4P2P/1R1Q2P1/1NB1K2R b - - 1 30").map (fun (s, h, f) => toFEN s h f) = some "r5qb/p2nk1rn/Ppp1b3/1P2p2p/2BP1Pp1/4P2P/1R1Q2P1/1NB1K2R b - - 1 30" := by
  decide +kernel
example : parseFEN "r3k1qb/p7/Ppp2nr1/1P2pbnp/3P1Pp1/4PQ1P/R5P1/1NB1KB1R w - - 10 35" =
    some (((⟨60633171669989261033671747229488828854704955677312040955231394105676153, .white, false, false, false, false, none⟩) : Snap), 10, 35) := by decide +kernel
example : (parseFEN "r3k1qb/p7/Ppp2nr1/1P2pbnp/3P1Pp1/4PQ1P/R5P1/1NB1KB1R w - - 10 35").map (fun (s, h, f) => toFEN s h f) = some "r3k1qb/p7/Ppp2nr1/1P2pbnp/3P1Pp1/4PQ1P/R5P1/1NB1KB1R w - - 10 35" := by
  decide +kernel
example : parseFEN "r3kq1b/p7/Ppp1nnr1/1P2pb1p/3P1Pp1/4PQ1P/RB3KP1/1N3B1R w - - 14 37" =
    some (((⟨60591863554759954369878241722001449139710451991278126334503366757165337, .white, false, false, false, false, none⟩) : Snap), 14, 37) := by decide +kernel
example : (parseFEN "r3kq1b/p7/Ppp1nnr1/1P2pb1p/3P1Pp1/4PQ1P/RB3KP1/1N3B1R w - - 14 37").map (fun (s, h, f) => toFEN s h f) = some "r3kq1b/p7/Ppp1nnr1/1P2pb1p/3P1Pp1/4PQ1P/RB3KP1/1N3B1R w - - 14 37" := by
  decide +kernel
example : parseFEN "r6b/p4k2/Ppp1nnr1/1P2pb1p/2BP1Pp1/R3PQ1P/1B3KP1/7R b - - 2 39" =
    some (((⟨60324146596158847725088668671991627540183826845070888018523615495834900, .black, false, false, false, false, none⟩) : Snap), 2, 39) := by decide +kernel
example : (parseFEN "r6b/p4k2/Ppp1nnr1/1P2pb1p/2BP1Pp1/R3PQ1P/1B3KP1/7R b - - 2 39").map (fun (s, h, f) => toFEN s h f) = some "r6b/p4k2/Ppp1nnr1/1P2pb1p/2BP1Pp1/R3PQ1P/1B3KP1/7R b - - 2 39" := by
  decide +kernel
example : parseFEN "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPPp1/1R3QPP/1B3K2/7R b - - 0 43" =
    some (((⟨60324146594736712073071073869828929918779930058988405681685435868304525, .black, false, false, false, false, none⟩) : Snap), 0, 43) := by decide +kernel
example : (parseFEN "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPPp1/1R3QPP/1B3K2/7R b - - 0 43").map (fun (s, h, f) => toFEN s h f) = some "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPPp1/1R3QPP/1B3K2/7R b - - 0 43" := by
  decide +kernel
example : parseFEN "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPP2/1R3pPP/1B3K2/7R w - - 0 44" =
    some (((⟨60324146594736712073339287488294953239207245564841772320395651564572408, .white, false, false, false, false, none⟩) : Snap), 0, 44) := by decide +kernel
example : (parseFEN "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPP2/1R3pPP/1B3K2/7R w - - 0 44").map (fun (s, h, f) => toFEN s h f) = some "r3n1k1/p5b1/PpP1nr2/4pb1p/2BPPP2/1R3pPP/1B3K2/7R w - - 0 44" := by
  decide +kernel

example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP w KQkq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/9/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/ppppxppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR x KQkq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KKq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkX - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e4 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e3 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - a 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 0" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -  0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1 " = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/71/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" = none := by decide +kernel
example : parseFEN "rnbqkbnr/pppppppp/08/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" = none := by decide +kernel
