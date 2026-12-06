import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves Chesslib.Chess960
set_option maxRecDepth 10000
set_option maxHeartbeats 0
def input184 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,3,6⟩), true⟩
#eval IO.println ("CASE 184 " ++ toString (inCheck input184) ++ " " ++ String.intercalate "," (records input184))
def input185 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,3), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,3,7⟩), true⟩
#eval IO.println ("CASE 185 " ++ toString (inCheck input185) ++ " " ++ String.intercalate "," (records input185))
def input186 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,3), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,3,7⟩), true⟩
#eval IO.println ("CASE 186 " ++ toString (inCheck input186) ++ " " ++ String.intercalate "," (records input186))
def input187 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,4), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,4,6⟩), true⟩
#eval IO.println ("CASE 187 " ++ toString (inCheck input187) ++ " " ++ String.intercalate "," (records input187))
def input188 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((4,5), ⟨.white, .rook⟩), ((0,4), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,6), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,4,6⟩), true⟩
#eval IO.println ("CASE 188 " ++ toString (inCheck input188) ++ " " ++ String.intercalate "," (records input188))
def input189 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,4), ⟨.black, .rook⟩), ((0,5), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨5,4,7⟩), true⟩
#eval IO.println ("CASE 189 " ++ toString (inCheck input189) ++ " " ++ String.intercalate "," (records input189))
def input190 : Input := ⟨ofPieces [((7,1), ⟨.white, .king⟩), ((0,0), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,0,7⟩), true⟩
#eval IO.println ("CASE 190 " ++ toString (inCheck input190) ++ " " ++ String.intercalate "," (records input190))
def input191 : Input := ⟨ofPieces [((7,0), ⟨.white, .king⟩), ((0,1), ⟨.black, .rook⟩), ((0,6), ⟨.black, .king⟩), ((0,7), ⟨.black, .rook⟩)], .black, (fun c w => match c, w with | .white, .short => false | .white, .long => false | .black, .short => true | .black, .long => true), none, (fun c => match c with | .white => ⟨4,0,7⟩ | .black => ⟨6,1,7⟩), true⟩
#eval IO.println ("CASE 191 " ++ toString (inCheck input191) ++ " " ++ String.intercalate "," (records input191))
