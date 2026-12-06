import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input48 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,3), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,3⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 48 " ++ toString (inCheck input48) ++ " " ++ String.intercalate "," (records input48))
def input49 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 49 " ++ toString (inCheck input49) ++ " " ++ String.intercalate "," (records input49))
def input50 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 50 " ++ toString (inCheck input50) ++ " " ++ String.intercalate "," (records input50))
def input51 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 51 " ++ toString (inCheck input51) ++ " " ++ String.intercalate "," (records input51))
def input52 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 52 " ++ toString (inCheck input52) ++ " " ++ String.intercalate "," (records input52))
def input53 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,1), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨1,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 53 " ++ toString (inCheck input53) ++ " " ++ String.intercalate "," (records input53))
def input54 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,3), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,3⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 54 " ++ toString (inCheck input54) ++ " " ++ String.intercalate "," (records input54))
def input55 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 55 " ++ toString (inCheck input55) ++ " " ++ String.intercalate "," (records input55))
