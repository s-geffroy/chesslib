import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input56 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 56 " ++ toString (inCheck input56) ++ " " ++ String.intercalate "," (records input56))
def input57 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 57 " ++ toString (inCheck input57) ++ " " ++ String.intercalate "," (records input57))
def input58 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 58 " ++ toString (inCheck input58) ++ " " ++ String.intercalate "," (records input58))
def input59 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 59 " ++ toString (inCheck input59) ++ " " ++ String.intercalate "," (records input59))
def input60 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 60 " ++ toString (inCheck input60) ++ " " ++ String.intercalate "," (records input60))
def input61 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,3), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,3⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 61 " ++ toString (inCheck input61) ++ " " ++ String.intercalate "," (records input61))
def input62 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,3), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,3⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 62 " ++ toString (inCheck input62) ++ " " ++ String.intercalate "," (records input62))
def input63 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 63 " ++ toString (inCheck input63) ++ " " ++ String.intercalate "," (records input63))
