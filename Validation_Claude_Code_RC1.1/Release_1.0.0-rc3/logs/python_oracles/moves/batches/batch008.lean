import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input64 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 64 " ++ toString (inCheck input64) ++ " " ++ String.intercalate "," (records input64))
def input65 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 65 " ++ toString (inCheck input65) ++ " " ++ String.intercalate "," (records input65))
def input66 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 66 " ++ toString (inCheck input66) ++ " " ++ String.intercalate "," (records input66))
def input67 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,2), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨2,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 67 " ++ toString (inCheck input67) ++ " " ++ String.intercalate "," (records input67))
def input68 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,4), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,4⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 68 " ++ toString (inCheck input68) ++ " " ++ String.intercalate "," (records input68))
def input69 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 69 " ++ toString (inCheck input69) ++ " " ++ String.intercalate "," (records input69))
def input70 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 70 " ++ toString (inCheck input70) ++ " " ++ String.intercalate "," (records input70))
def input71 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 71 " ++ toString (inCheck input71) ++ " " ++ String.intercalate "," (records input71))
