import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input176 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,0,6⟩), true⟩
#eval IO.println ("CASE 176 " ++ toString (inCheck input176) ++ " " ++ String.intercalate "," (records input176))
def input177 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,0,7⟩), true⟩
#eval IO.println ("CASE 177 " ++ toString (inCheck input177) ++ " " ++ String.intercalate "," (records input177))
def input178 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,0,7⟩), true⟩
#eval IO.println ("CASE 178 " ++ toString (inCheck input178) ++ " " ++ String.intercalate "," (records input178))
def input179 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,1,6⟩), true⟩
#eval IO.println ("CASE 179 " ++ toString (inCheck input179) ++ " " ++ String.intercalate "," (records input179))
def input180 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,1,6⟩), true⟩
#eval IO.println ("CASE 180 " ++ toString (inCheck input180) ++ " " ++ String.intercalate "," (records input180))
def input181 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,1,7⟩), true⟩
#eval IO.println ("CASE 181 " ++ toString (inCheck input181) ++ " " ++ String.intercalate "," (records input181))
def input182 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,2,6⟩), true⟩
#eval IO.println ("CASE 182 " ++ toString (inCheck input182) ++ " " ++ String.intercalate "," (records input182))
def input183 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,2,7⟩), true⟩
#eval IO.println ("CASE 183 " ++ toString (inCheck input183) ++ " " ++ String.intercalate "," (records input183))
