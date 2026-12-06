import Chesslib.Validation.RepetitionProofs
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960 Chesslib.RepetitionProofs
set_option maxHeartbeats 0
set_option maxRecDepth 10000
-- Utilisation directe des compteurs dont l'équivalence est démontrée.
def scan (count : List Input → Input → Nat) (past : List Input) : List Input → List Nat
| [] => []
| i::is => let p := i::past; count p i :: scan count p is
def inputs : List Input := [⟨ofPieces [((7,4), ⟨.white, .king⟩), ((3,3), ⟨.black, .pawn⟩), ((3,4), ⟨.white, .pawn⟩), ((0,0), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .white, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => false | .black, .long => false), some ⟨.black,(1,3),(3,3)⟩, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,7⟩), false⟩,
⟨ofPieces [((7,4), ⟨.white, .king⟩), ((3,3), ⟨.black, .pawn⟩), ((3,4), ⟨.white, .pawn⟩), ((0,0), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .white, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,7⟩), false⟩]
#eval IO.println ("TRACE 8 " ++ toString (scan countOrthodox [] inputs))
