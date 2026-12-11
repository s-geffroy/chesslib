import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input192 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,2), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,2,7⟩), true⟩
#eval IO.println ("CASE 192 " ++ toString (inCheck input192) ++ " " ++ String.intercalate "," (records input192))
def input193 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,2), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,2,7⟩), true⟩
#eval IO.println ("CASE 193 " ++ toString (inCheck input193) ++ " " ++ String.intercalate "," (records input193))
def input194 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,3,7⟩), true⟩
#eval IO.println ("CASE 194 " ++ toString (inCheck input194) ++ " " ++ String.intercalate "," (records input194))
def input195 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,4), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,4,7⟩), true⟩
#eval IO.println ("CASE 195 " ++ toString (inCheck input195) ++ " " ++ String.intercalate "," (records input195))
def input196 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,5), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,5,7⟩), true⟩
#eval IO.println ("CASE 196 " ++ toString (inCheck input196) ++ " " ++ String.intercalate "," (records input196))
def input197 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,5), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,5,7⟩), true⟩
#eval IO.println ("CASE 197 " ++ toString (inCheck input197) ++ " " ++ String.intercalate "," (records input197))
