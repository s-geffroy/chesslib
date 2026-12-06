import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input160 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,5⟩), true⟩
#eval IO.println ("CASE 160 " ++ toString (inCheck input160) ++ " " ++ String.intercalate "," (records input160))
def input161 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,5⟩), true⟩
#eval IO.println ("CASE 161 " ++ toString (inCheck input161) ++ " " ++ String.intercalate "," (records input161))
def input162 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,6⟩), true⟩
#eval IO.println ("CASE 162 " ++ toString (inCheck input162) ++ " " ++ String.intercalate "," (records input162))
def input163 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 163 " ++ toString (inCheck input163) ++ " " ++ String.intercalate "," (records input163))
def input164 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,1,5⟩), true⟩
#eval IO.println ("CASE 164 " ++ toString (inCheck input164) ++ " " ++ String.intercalate "," (records input164))
def input165 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,1,6⟩), true⟩
#eval IO.println ("CASE 165 " ++ toString (inCheck input165) ++ " " ++ String.intercalate "," (records input165))
def input166 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,1,7⟩), true⟩
#eval IO.println ("CASE 166 " ++ toString (inCheck input166) ++ " " ++ String.intercalate "," (records input166))
def input167 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .rook⟩), ((0,4), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,1,7⟩), true⟩
#eval IO.println ("CASE 167 " ++ toString (inCheck input167) ++ " " ++ String.intercalate "," (records input167))
