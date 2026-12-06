import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input104 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 104 " ++ toString (inCheck input104) ++ " " ++ String.intercalate "," (records input104))
def input105 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 105 " ++ toString (inCheck input105) ++ " " ++ String.intercalate "," (records input105))
def input106 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,2,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 106 " ++ toString (inCheck input106) ++ " " ++ String.intercalate "," (records input106))
def input107 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 107 " ++ toString (inCheck input107) ++ " " ++ String.intercalate "," (records input107))
def input108 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,3,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 108 " ++ toString (inCheck input108) ++ " " ++ String.intercalate "," (records input108))
def input109 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,3,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 109 " ++ toString (inCheck input109) ++ " " ++ String.intercalate "," (records input109))
def input110 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,3,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 110 " ++ toString (inCheck input110) ++ " " ++ String.intercalate "," (records input110))
def input111 : Input := ⟨ofPieces [((7,4), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,4,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 111 " ++ toString (inCheck input111) ++ " " ++ String.intercalate "," (records input111))
