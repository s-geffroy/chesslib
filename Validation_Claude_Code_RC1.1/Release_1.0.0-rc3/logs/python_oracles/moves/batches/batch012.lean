import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input96 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,3,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 96 " ++ toString (inCheck input96) ++ " " ++ String.intercalate "," (records input96))
def input97 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,3,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 97 " ++ toString (inCheck input97) ++ " " ++ String.intercalate "," (records input97))
def input98 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,3,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 98 " ++ toString (inCheck input98) ++ " " ++ String.intercalate "," (records input98))
def input99 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,3,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 99 " ++ toString (inCheck input99) ++ " " ++ String.intercalate "," (records input99))
def input100 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 100 " ++ toString (inCheck input100) ++ " " ++ String.intercalate "," (records input100))
def input101 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 101 " ++ toString (inCheck input101) ++ " " ++ String.intercalate "," (records input101))
def input102 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 102 " ++ toString (inCheck input102) ++ " " ++ String.intercalate "," (records input102))
def input103 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 103 " ++ toString (inCheck input103) ++ " " ++ String.intercalate "," (records input103))
