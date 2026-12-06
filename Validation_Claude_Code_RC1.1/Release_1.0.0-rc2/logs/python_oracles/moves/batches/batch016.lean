import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input128 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨1,0,6⟩), true⟩
#eval IO.println ("CASE 128 " ++ toString (inCheck input128) ++ " " ++ String.intercalate "," (records input128))
def input129 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨1,0,7⟩), true⟩
#eval IO.println ("CASE 129 " ++ toString (inCheck input129) ++ " " ++ String.intercalate "," (records input129))
def input130 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,3), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,3⟩), true⟩
#eval IO.println ("CASE 130 " ++ toString (inCheck input130) ++ " " ++ String.intercalate "," (records input130))
def input131 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,4⟩), true⟩
#eval IO.println ("CASE 131 " ++ toString (inCheck input131) ++ " " ++ String.intercalate "," (records input131))
def input132 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,4⟩), true⟩
#eval IO.println ("CASE 132 " ++ toString (inCheck input132) ++ " " ++ String.intercalate "," (records input132))
def input133 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,5⟩), true⟩
#eval IO.println ("CASE 133 " ++ toString (inCheck input133) ++ " " ++ String.intercalate "," (records input133))
def input134 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,6⟩), true⟩
#eval IO.println ("CASE 134 " ++ toString (inCheck input134) ++ " " ++ String.intercalate "," (records input134))
def input135 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,2), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨2,0,7⟩), true⟩
#eval IO.println ("CASE 135 " ++ toString (inCheck input135) ++ " " ++ String.intercalate "," (records input135))
