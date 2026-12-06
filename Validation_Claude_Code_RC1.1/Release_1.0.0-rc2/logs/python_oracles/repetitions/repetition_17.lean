import Chesslib.Validation.RepetitionProofs
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960 Chesslib.RepetitionProofs
set_option maxHeartbeats 0
set_option maxRecDepth 10000
-- Utilisation directe des compteurs dont l'équivalence est démontrée.
def scan (count : List Input → Input → Nat) (past : List Input) : List Input → List Nat
| [] => []
| i::is => let p := i::past; count p i :: scan count p is
def inputs : List Input := [⟨ofPieces [((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => false | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,7⟩ | .black => ⟨4,0,7⟩), true⟩,
⟨ofPieces [((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => false | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,5⟩ | .black => ⟨4,0,7⟩), true⟩]
#eval IO.println ("TRACE 17 " ++ toString (scan count960 [] inputs))
