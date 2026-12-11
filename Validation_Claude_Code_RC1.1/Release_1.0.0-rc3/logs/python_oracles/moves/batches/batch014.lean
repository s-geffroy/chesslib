import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input112 : Input := ⟨ofPieces [((7,4), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,4,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 112 " ++ toString (inCheck input112) ++ " " ++ String.intercalate "," (records input112))
def input113 : Input := ⟨ofPieces [((7,4), ⟨.white, .rook⟩), ((7,5), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨5,4,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 113 " ++ toString (inCheck input113) ++ " " ++ String.intercalate "," (records input113))
def input114 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 114 " ++ toString (inCheck input114) ++ " " ++ String.intercalate "," (records input114))
def input115 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 115 " ++ toString (inCheck input115) ++ " " ++ String.intercalate "," (records input115))
def input116 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 116 " ++ toString (inCheck input116) ++ " " ++ String.intercalate "," (records input116))
def input117 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 117 " ++ toString (inCheck input117) ++ " " ++ String.intercalate "," (records input117))
def input118 : Input := ⟨ofPieces [((7,3), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,3,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 118 " ++ toString (inCheck input118) ++ " " ++ String.intercalate "," (records input118))
def input119 : Input := ⟨ofPieces [((7,4), ⟨.white, .rook⟩), ((7,6), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨6,4,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 119 " ++ toString (inCheck input119) ++ " " ++ String.intercalate "," (records input119))
