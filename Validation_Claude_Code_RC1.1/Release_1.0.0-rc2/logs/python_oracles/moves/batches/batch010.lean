import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input80 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 80 " ++ toString (inCheck input80) ++ " " ++ String.intercalate "," (records input80))
def input81 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 81 " ++ toString (inCheck input81) ++ " " ++ String.intercalate "," (records input81))
def input82 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 82 " ++ toString (inCheck input82) ++ " " ++ String.intercalate "," (records input82))
def input83 : Input := ⟨ofPieces [((7,2), ⟨.white, .rook⟩), ((7,3), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,0), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨3,2,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 83 " ++ toString (inCheck input83) ++ " " ++ String.intercalate "," (records input83))
def input84 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 84 " ++ toString (inCheck input84) ++ " " ++ String.intercalate "," (records input84))
def input85 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,5), ⟨.white, .rook⟩), ((4,5), ⟨.black, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,0,5⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 85 " ++ toString (inCheck input85) ++ " " ++ String.intercalate "," (records input85))
def input86 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,6), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,0,6⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 86 " ++ toString (inCheck input86) ++ " " ++ String.intercalate "," (records input86))
def input87 : Input := ⟨ofPieces [((7,0), ⟨.white, .rook⟩), ((7,4), ⟨.white, .king⟩), ((7,7), ⟨.white, .rook⟩), ((0,1), ⟨.black, .king⟩)], .white, (fun c w => match c, w with | .white, .short => true | .white, .long => true | .black, .short => false | .black, .long => false), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨4,0,7⟩), true⟩
#eval IO.println ("CASE 87 " ++ toString (inCheck input87) ++ " " ++ String.intercalate "," (records input87))
