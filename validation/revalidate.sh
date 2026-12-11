#!/usr/bin/env bash
# Revalidation complète (build, audits, rejeux RC1.1, oracles Python, empreintes).
# Usage : bash validation/revalidate.sh DOSSIER_JOURNAUX [all|lean|tools] (chemin absolu).
# Résumé : DOSSIER/00_summary.txt. Groupes (2026-12-06, CI) : `lean` = contrôles portés par le
# noyau Lean et les références RC1.1 (n'exige que Lean et Python sans paquet) ; `tools` =
# oracles python-chess, différentiels et régénération (python-chess 1.11.2, Stockfish 19) ;
# `all` (défaut) = les deux, comme auparavant. Code de sortie 1 si un contrôle échoue.
set -u
cd "$(dirname "$0")/.."
L=$1; mkdir -p $L
GROUP=${2:-all}
case $GROUP in all|lean|tools) ;; *) echo "groupe inconnu : $GROUP" >&2; exit 2;; esac
lean_g(){ [ "$GROUP" != tools ]; }
tools_g(){ [ "$GROUP" != lean ]; }
run(){ name=$1; shift; s=$(date +%s); "$@" > $L/$name.txt 2>&1; rc=$?; echo "$name exit=$rc $(( $(date +%s)-s ))s" | tee -a $L/00_summary.txt; }
: > $L/00_summary.txt
lean_g && run 01_lake_build lake build Chesslib
lean_g && run 02_elaborate_all bash -c 'for f in $(find Chesslib -name "*.lean" | sort) Chesslib.lean; do echo "== $f"; lake env lean $f || echo "FAIL $f"; done'
lean_g && run 03_environment_axiom_audit lake env lean validation/EnvironmentAxiomAudit.lean
lean_g && run 04_source_scan lake env lean validation/SourceScan.lean
lean_g && run 05_compare_sources lake env lean validation/CompareSources.lean
# C5 : rejeu des tests autonomes et fichiers générés RC1.1 par la CLI publique `lean --json`.
lean_g && run 06_replay_rc11 lake env python3 -I -B validation/python_rc1.1/replay_rc11.py --lean "$(lean --print-prefix)/bin/lean" --out $L/replay_rc11
lean_g && run 09_replay_repetition lake env lean validation/ReplayRepetition.lean
lean_g && run 11_public_api lake env lean validation/PublicAPITest.lean
lean_g && run 12_quickstart lake env lean validation/Quickstart.lean
lean_g && run 13_library_axiom_report lake env lean validation/LibraryAxiomReport.lean
tools_g && run 14_differential bash -c 'lake env lean validation/DifferentialChessOracle.lean | tee /dev/stderr | python3 -I -B validation/python_rc1.1/differential_check.py'
lean_g && run 15_fingerprint lake env lean validation/DeclarationFingerprint.lean
D=validation/python_rc1.1; O=$L/python_oracles; LEAN=$(lean --print-prefix)/bin/lean
tools_g && run 16_oracle_controls lake env python3 -I -B $D/oracle.py --lean $LEAN --out $O/controls
tools_g && run 17_oracle_history lake env python3 -I -B $D/oracle_history.py --lean $LEAN --out $O/history
tools_g && run 18_oracle_repetition lake env python3 -I -B $D/oracle_repetition.py --lean $LEAN --out $O/repetitions
tools_g && run 19_oracle_moves lake env python3 -I -B $D/oracle_moves.py --lean $LEAN --out $O/moves --batch-size 8 --workers 4
tools_g && run 20_oracle_castle_wall lake env python3 -I -B $D/oracle_castle_wall.py --lean $LEAN --out $O/castle_wall --workers 3 --batch-size 12
R=import_RC1.1/Chesslib_Mechanics_Challenge_RC1/validation
if tools_g; then
{ for p in controls/oracle_corpus.json controls/oracle_results.json controls/oracle_lean_raw.txt moves/move_corpus.json moves/move_results.json moves/move_lean_raw.txt history/history_counter_corpus.json history/history_counter_results.json history/history_counter_raw.txt repetitions/repetition_corpus.json repetitions/repetition_results.json repetitions/repetition_raw.txt castle_wall/castle_corpus.json castle_wall/castle_wall_results.json castle_wall/castle_raw.txt; do
  if cmp -s $O/$p $R/$(basename $p); then echo "IDENTIQUE $p"; else echo "DIFFÉRENT $p"; fi; done; } > $L/21_oracle_byte_compare.txt
echo "21_oracle_byte_compare identiques=$(grep -c ^IDENTIQUE $L/21_oracle_byte_compare.txt)/15" | tee -a $L/00_summary.txt
fi
# 2026-12-05 : validation formelle de parties (GameCheck), contrôles négatifs inclus,
# puis reproductibilité du convertisseur PGN -> Lean (fichiers régénérés identiques).
lean_g && run 22_games bash -c 'rc=0; for f in Opera SpecialMoves LoydStalemate GameCheckNegative GameHistoryNegative article9/OperaHistory article9/LoydHistory article9/Threefold article9/Fivefold article9/EpNotRepetition article9/FiftyRandom article9/SeventyFiveRandom article9/DeadRandom FenCheckTests fen/BackRank fen/QueenStalemate fen/BishopDead fen/EnPassant fen/OperaReach fen/FenNegative Fen960CheckTests chess960/Chess960Negative chess960/CastleMatePlay chess960/FenMate chess960/CastleMate chess960/CastleMateReach chess960/Threefold chess960/StalemateRandom chess960/DeadRandom chess960/SeventyFiveRandom stockfish/ForcedMateNegative stockfish/Mates stockfish/Lines960; do echo "== $f"; lake env lean validation/games/$f.lean || { echo "FAIL $f"; rc=1; }; done; exit $rc'
tools_g && run 23_pgn2lean_regen bash -c 'G=validation/games; A=$G/article9; g(){ python3 -I -B $G/pgn2lean.py "$@"; }; rc=0; chk(){ out=$1; shift; g "$@" | cmp - $out || { echo "DIFF $out"; rc=1; }; }
chk $G/Opera.lean --name opera $G/opera.pgn; chk $G/SpecialMoves.lean --name specialMoves $G/special_moves.pgn; chk $G/LoydStalemate.lean --name loydStalemate $G/loyd_stalemate.pgn
chk $A/OperaHistory.lean --history --name operaHistory $G/opera.pgn; chk $A/LoydHistory.lean --history --name loydHistory $G/loyd_stalemate.pgn
chk $A/Threefold.lean --history --name threefold $A/threefold.pgn; chk $A/Fivefold.lean --history --name fivefold $A/fivefold.pgn
chk $A/EpNotRepetition.lean --history --name epNotRepetition $A/ep_not_repetition.pgn; chk $A/FiftyRandom.lean --history --name fiftyRandom $A/fifty_random.pgn
chk $A/SeventyFiveRandom.lean --history --name seventyFiveRandom $A/seventyfive_random.pgn; chk $A/DeadRandom.lean --history --name deadRandom $A/dead_random.pgn
F=$G/fen; chk $F/BackRank.lean --name backRank $F/back_rank.pgn; chk $F/QueenStalemate.lean --name queenStalemate $F/queen_stalemate.pgn
chk $F/BishopDead.lean --name bishopDead $F/bishop_dead.pgn; chk $F/EnPassant.lean --name enPassant $F/en_passant.pgn
chk $F/OperaReach.lean --history --reach --name operaReach $G/opera.pgn; python3 -I -B $G/fen_check.py | cmp - $G/FenCheckTests.lean || { echo "DIFF FenCheckTests"; rc=1; }
C=$G/chess960; chk $C/CastleMatePlay.lean --name castleMate960Play $C/castle_mate.pgn; chk $C/FenMate.lean --name fenMate960 $C/fen_mate.pgn
chk $C/CastleMate.lean --history --name castleMate960 $C/castle_mate.pgn; chk $C/CastleMateReach.lean --history --reach --name castleMate960Reach $C/castle_mate.pgn
chk $C/Threefold.lean --history --name threefold960 $C/threefold.pgn; chk $C/StalemateRandom.lean --history --name stalemate960 $C/stalemate_random.pgn
chk $C/DeadRandom.lean --history --name dead960 $C/dead_random.pgn; chk $C/SeventyFiveRandom.lean --history --name seventyFive960 $C/seventyfive_random.pgn
python3 -I -B $G/fen960_check.py | cmp - $G/Fen960CheckTests.lean || { echo "DIFF Fen960CheckTests"; rc=1; }
python3 -I -B $G/stockfish_mates.py --generate 2 --forced 3 --lines | cmp - $G/stockfish/Mates.lean || { echo "DIFF stockfish/Mates"; rc=1; }
python3 -I -B $G/stockfish_mates.py --chess960 --generate 2 --lines | cmp - $G/stockfish/Lines960.lean || { echo "DIFF stockfish/Lines960"; rc=1; }
[ $rc = 0 ] && echo PGN2LEAN_REGEN_OK; exit $rc'
# 2026-12-05 (E4) : test différentiel Chess960 (coups légaux Chesslib / python-chess), réduit.
tools_g && run 24_chess960_differential lake env python3 -I -B validation/games/chess960_differential.py --lean "$(lean --print-prefix)/bin/lean" --games 20 --plies 60
# 2026-12-10 : exemple de projet tiers (README, « Use Chesslib in your Lean project »),
# élaboré contre la bibliothèque locale ; seuls les axiomes standards sont admis.
# La résolution Lake depuis GitHub est testée par .github/workflows/downstream.yml.
lean_g && run 25_downstream_example bash -c 'out=$(lake env lean examples/downstream/Downstream.lean) || exit 1; echo "$out"; [ "$(echo "$out" | grep -c "depends on axioms: \[propext, Classical.choice, Quot.sound\]")" = 3 ] && [ "$(echo "$out" | grep -c "depends on axioms")" = 3 ]'
# 2026-12-10 : exécutable `chesslib` (Chesslib/Cli.lean, applications non-Lean) : sorties
# figées (Python sans paquet), puis différentiel avec python-chess (réduit).
lean_g && run 26_cli_expected bash -c 'lake build chesslib && python3 -I -B validation/cli/cli_expected.py'
tools_g && run 27_cli_differential bash -c 'lake build chesslib && python3 -I -B validation/cli/cli_differential.py --games 10 --plies 60'
echo REVALIDATION_DONE | tee -a $L/00_summary.txt
# Verdict global : tout contrôle en échec, un module non élaboré (02) ou une comparaison
# d'oracle non identique (21) fait échouer le script.
bad=$(grep -cE 'exit=[^0 ]' $L/00_summary.txt)
[ -f $L/02_elaborate_all.txt ] && bad=$((bad + $(grep -c '^FAIL ' $L/02_elaborate_all.txt)))
grep -q '^21_oracle_byte_compare' $L/00_summary.txt && ! grep -q 'identiques=15/15' $L/00_summary.txt && bad=$((bad + 1))
if [ $bad = 0 ]; then echo "REVALIDATION_OK groupe=$GROUP" | tee -a $L/00_summary.txt; exit 0
else echo "REVALIDATION_FAILED groupe=$GROUP échecs=$bad" | tee -a $L/00_summary.txt; exit 1; fi
