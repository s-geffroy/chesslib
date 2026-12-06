import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input72 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 72 " ++ toString (inCheck input72) ++ " " ++ String.intercalate "," (records input72))
def input73 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,1,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 73 " ++ toString (inCheck input73) ++ " " ++ String.intercalate "," (records input73))
def input74 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,1,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 74 " ++ toString (inCheck input74) ++ " " ++ String.intercalate "," (records input74))
def input75 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,1,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 75 " ++ toString (inCheck input75) ++ " " ++ String.intercalate "," (records input75))
def input76 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 76 " ++ toString (inCheck input76) ++ " " ++ String.intercalate "," (records input76))
def input77 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 77 " ++ toString (inCheck input77) ++ " " ++ String.intercalate "," (records input77))
def input78 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 78 " ++ toString (inCheck input78) ++ " " ++ String.intercalate "," (records input78))
def input79 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 79 " ++ toString (inCheck input79) ++ " " ++ String.intercalate "," (records input79))
