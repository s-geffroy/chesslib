import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input168 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,2,5⟩), true⟩
#eval IO.println ("CASE 168 " ++ toString (inCheck input168) ++ " " ++ String.intercalate "," (records input168))
def input169 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,2,6⟩), true⟩
#eval IO.println ("CASE 169 " ++ toString (inCheck input169) ++ " " ++ String.intercalate "," (records input169))
def input170 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,2), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,2,6⟩), true⟩
#eval IO.println ("CASE 170 " ++ toString (inCheck input170) ++ " " ++ String.intercalate "," (records input170))
def input171 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,2,7⟩), true⟩
#eval IO.println ("CASE 171 " ++ toString (inCheck input171) ++ " " ++ String.intercalate "," (records input171))
def input172 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,3,5⟩), true⟩
#eval IO.println ("CASE 172 " ++ toString (inCheck input172) ++ " " ++ String.intercalate "," (records input172))
def input173 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,3), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,3,5⟩), true⟩
#eval IO.println ("CASE 173 " ++ toString (inCheck input173) ++ " " ++ String.intercalate "," (records input173))
def input174 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,3,6⟩), true⟩
#eval IO.println ("CASE 174 " ++ toString (inCheck input174) ++ " " ++ String.intercalate "," (records input174))
def input175 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,3,7⟩), true⟩
#eval IO.println ("CASE 175 " ++ toString (inCheck input175) ++ " " ++ String.intercalate "," (records input175))
