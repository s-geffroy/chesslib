import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input144 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,0,4⟩), true⟩
#eval IO.println ("CASE 144 " ++ toString (inCheck input144) ++ " " ++ String.intercalate "," (records input144))
def input145 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,0,5⟩), true⟩
#eval IO.println ("CASE 145 " ++ toString (inCheck input145) ++ " " ++ String.intercalate "," (records input145))
def input146 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,0,6⟩), true⟩
#eval IO.println ("CASE 146 " ++ toString (inCheck input146) ++ " " ++ String.intercalate "," (records input146))
def input147 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,0,6⟩), true⟩
#eval IO.println ("CASE 147 " ++ toString (inCheck input147) ++ " " ++ String.intercalate "," (records input147))
def input148 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,0,7⟩), true⟩
#eval IO.println ("CASE 148 " ++ toString (inCheck input148) ++ " " ++ String.intercalate "," (records input148))
def input149 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,4), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,1,4⟩), true⟩
#eval IO.println ("CASE 149 " ++ toString (inCheck input149) ++ " " ++ String.intercalate "," (records input149))
def input150 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,1,5⟩), true⟩
#eval IO.println ("CASE 150 " ++ toString (inCheck input150) ++ " " ++ String.intercalate "," (records input150))
def input151 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .rook⟩), ((0,3), ⟨.black, .king⟩), ((0,5), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨3,1,5⟩), true⟩
#eval IO.println ("CASE 151 " ++ toString (inCheck input151) ++ " " ++ String.intercalate "," (records input151))
