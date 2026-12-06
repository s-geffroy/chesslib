import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input88 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,1,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 88 " ++ toString (inCheck input88) ++ " " ++ String.intercalate "," (records input88))
def input89 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,1,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 89 " ++ toString (inCheck input89) ++ " " ++ String.intercalate "," (records input89))
def input90 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 90 " ++ toString (inCheck input90) ++ " " ++ String.intercalate "," (records input90))
def input91 : Input := ⟨ofPieces [((7,1), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,1,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 91 " ++ toString (inCheck input91) ++ " " ++ String.intercalate "," (records input91))
def input92 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,2,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 92 " ++ toString (inCheck input92) ++ " " ++ String.intercalate "," (records input92))
def input93 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,2,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 93 " ++ toString (inCheck input93) ++ " " ++ String.intercalate "," (records input93))
def input94 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,2,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 94 " ++ toString (inCheck input94) ++ " " ++ String.intercalate "," (records input94))
def input95 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 95 " ++ toString (inCheck input95) ++ " " ++ String.intercalate "," (records input95))
