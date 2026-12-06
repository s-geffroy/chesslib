import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input152 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,1,6⟩), true⟩
#eval IO.println ("CASE 152 " ++ toString (inCheck input152) ++ " " ++ String.intercalate "," (records input152))
def input153 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,1,7⟩), true⟩
#eval IO.println ("CASE 153 " ++ toString (inCheck input153) ++ " " ++ String.intercalate "," (records input153))
def input154 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,4⟩), true⟩
#eval IO.println ("CASE 154 " ++ toString (inCheck input154) ++ " " ++ String.intercalate "," (records input154))
def input155 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,4⟩), true⟩
#eval IO.println ("CASE 155 " ++ toString (inCheck input155) ++ " " ++ String.intercalate "," (records input155))
def input156 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,5⟩), true⟩
#eval IO.println ("CASE 156 " ++ toString (inCheck input156) ++ " " ++ String.intercalate "," (records input156))
def input157 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,6⟩), true⟩
#eval IO.println ("CASE 157 " ++ toString (inCheck input157) ++ " " ++ String.intercalate "," (records input157))
def input158 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,7⟩), true⟩
#eval IO.println ("CASE 158 " ++ toString (inCheck input158) ++ " " ++ String.intercalate "," (records input158))
def input159 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,2), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,2,7⟩), true⟩
#eval IO.println ("CASE 159 " ++ toString (inCheck input159) ++ " " ++ String.intercalate "," (records input159))
