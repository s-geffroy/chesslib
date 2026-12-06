/-
Vendored from https://github.com/dwrensha/Chess.lean
(file `Chess/Basic.lean`, revision 4f0c2887128b6c669509df8647fd8c98012e28af),
licensed under the Apache License 2.0 (see `LICENSE` in this directory).

Modifications for Chesslib (Lean 4.35.0 port) are listed in `NOTICE.md`
in this directory. Declarations keep their upstream short names, placed in the namespace
`Chesslib.Vendor.Chess` (Chesslib modification, see `NOTICE.md`).
This is a reduced extract: only the declarations used by Chesslib are kept,
verbatim (see `NOTICE.md`, "Réduction").
-/
import Lean
import Lean.Data.Json.FromToJson

namespace Chesslib.Vendor.Chess

declare_syntax_cat chess_square
declare_syntax_cat horizontal_border
declare_syntax_cat game_top_row
declare_syntax_cat game_bottom_row
declare_syntax_cat game_row

syntax "═" : horizontal_border

syntax "\n╔" horizontal_border* "╗\n" : game_top_row

syntax "╚" horizontal_border* "╝\n" : game_bottom_row

syntax "║" chess_square* "║\n" : game_row

syntax "♙]" : chess_square -- white pawn
syntax "♘]" : chess_square -- white knight
syntax "♗]" : chess_square -- white bishop
syntax "♖]" : chess_square -- white rook
syntax "♕]" : chess_square -- white queen
syntax "♔]" : chess_square -- white king
syntax "♟]" : chess_square -- black pawn
syntax "♞]" : chess_square -- black knight
syntax "♝]" : chess_square -- black bishop
syntax "♜]" : chess_square -- black bishop
syntax "♛]" : chess_square -- black queen
syntax "♚]" : chess_square -- black king

syntax "░░" : chess_square -- light square
syntax "▒▒" : chess_square -- en passant target square
syntax "▓▓" : chess_square -- dark square
syntax "♔}" : chess_square -- white king and it's white's move
syntax "♚}" : chess_square -- black king and it's black's move

syntax:max game_top_row game_row* game_bottom_row : term

structure Coords where
  row : Nat
  col : Nat
deriving DecidableEq, Repr, Inhabited, Lean.ToJson, Lean.FromJson

inductive Piece where
| pawn : Piece
| knight : Piece
| bishop : Piece
| rook : Piece
| queen : Piece
| king : Piece
deriving DecidableEq, Repr, Lean.ToJson, Lean.FromJson

inductive Side where
| white : Side
| black : Side
deriving DecidableEq, Repr, Inhabited, Lean.ToJson, Lean.FromJson

def Side.other : Side -> Side
| white => black
| black => white

-- We store the board as a List of Lists.
-- You might think that Array would be more efficient than List.
-- However, as far as kernel evaluation is concerned, Array is
-- just a wrapper of List, and additionally requires well-founded
-- recursion in some situations:
-- See https://leanprover.zulipchat.com/#narrow/stream/270676-lean4/topic/.60decide.60.20fails.20after.20leanprover.2Flean4.3Anightly-2024-05-11/near/449757859

-- row, column.
-- (0,0) is the upper left corner (a8)
abbrev Squares := List (List (Option (Piece × Side)))

structure Position where
  squares : Squares
  turn : Side
  -- en passant target square, i.e. this is some coordinate when the last move was a pawn
  -- advance of two squares, going over this coordinate, otherwise it should be none.
  en_passant : Option Coords
deriving DecidableEq, Repr, Inhabited,  Lean.ToJson, Lean.FromJson

-- Port: `List.get!` was removed from Lean core; `l[i]!` has the same semantics
-- (default value out of bounds).
def Position.get (p : Position) (c : Coords) : Option (Piece × Side) :=
  (p.squares[c.row]!)[c.col]!

def termOfSquare : Lean.TSyntax `chess_square → Lean.MacroM (Lean.TSyntax `term)
| `(chess_square| ░░) => `(none)
| `(chess_square| ▓▓) => `(none)
| `(chess_square| ▒▒) => `(none)
| `(chess_square| ♙]) => `(some (Piece.pawn, Side.white))
| `(chess_square| ♘]) => `(some (Piece.knight, Side.white))
| `(chess_square| ♗]) => `(some (Piece.bishop, Side.white))
| `(chess_square| ♖]) => `(some (Piece.rook, Side.white))
| `(chess_square| ♕]) => `(some (Piece.queen, Side.white))
| `(chess_square| ♔]) => `(some (Piece.king, Side.white))
| `(chess_square| ♔}) => `(some (Piece.king, Side.white))
| `(chess_square| ♟]) => `(some (Piece.pawn, Side.black))
| `(chess_square| ♞]) => `(some (Piece.knight, Side.black))
| `(chess_square| ♝]) => `(some (Piece.bishop, Side.black))
| `(chess_square| ♜]) => `(some (Piece.rook, Side.black))
| `(chess_square| ♛]) => `(some (Piece.queen, Side.black))
| `(chess_square| ♚]) => `(some (Piece.king, Side.black))
| `(chess_square| ♚}) => `(some (Piece.king, Side.black))
| _ => Lean.Macro.throwError "unknown chess square"

def termOfGameRow : Lean.TSyntax `game_row → Lean.MacroM (Lean.TSyntax `term)
| `(game_row| ║$squares:chess_square*║) =>
      do if squares.size != 8
         then Lean.Macro.throwError "row has wrong size"
         let squares' ← Array.mapM termOfSquare squares
         `([$squares',*])
| _ => Lean.Macro.throwError "unknown game row"

def turnOfSquare : Lean.TSyntax `chess_square → Option Side
| `(chess_square| ♔}) => some (Side.white)
| `(chess_square| ♚}) => some (Side.black)
| _ => none

def isEnPassantSquare : Lean.TSyntax `chess_square → Bool
| `(chess_square| ▒▒) => true
| _ => false

def turnsOfRow : Lean.TSyntax `game_row → List (Option Side)
| `(game_row| ║$squares:chess_square*║) =>
      squares.toList.map turnOfSquare
| _ => []


macro_rules
| `(╔ $tb:horizontal_border* ╗
    $rows:game_row*
    ╚ $bb:horizontal_border* ╝) =>
      do if rows.size != 8 then Lean.Macro.throwError "chess board must have 8 rows"
         if tb.size != 8 * 2 || bb.size != 8 * 2 then
           Lean.Macro.throwError "chess board must have 8 columns"
         let rows' ← Array.mapM termOfGameRow rows
         let turns := (Array.map turnsOfRow rows).toList.flatten
         let whiteTurn := turns.contains (.some Side.white)
         let blackTurn := turns.contains (.some Side.black)
         if whiteTurn ∧ blackTurn then
           Lean.Macro.throwError "cannot be both white's turn and black's turn"
         if ¬ whiteTurn ∧ ¬ blackTurn then
           Lean.Macro.throwError "it must be either white's turn or black's turn"

         let mut enPassantSquare : Option Coords := none
         for r in [0:8] do
           let `(game_row| ║$squares:chess_square*║) := rows[r]! | unreachable!
           for c in [0:8] do
             if isEnPassantSquare squares[c]! then
               if enPassantSquare.isSome then
                 Lean.Macro.throwError "cannot have more than one en passant square"
               enPassantSquare := some { row := r, col := c }

         let enPassantTerm ← match enPassantSquare with
           | some coords => `(some { row := $(Lean.Syntax.mkNumLit (toString coords.row)), col := $(Lean.Syntax.mkNumLit (toString coords.col)) })
           | none => `(none)

         if whiteTurn
         then
           `(Position.mk [$rows',*] .white $enPassantTerm)
         else
           `(Position.mk [$rows',*] .black $enPassantTerm)

def game_start :=
  ╔════════════════╗
  ║♜]♞]♝]♛]♚]♝]♞]♜]║
  ║♟]♟]♟]♟]♟]♟]♟]♟]║
  ║░░▓▓░░▓▓░░▓▓░░▓▓║
  ║▓▓░░▓▓░░▓▓░░▓▓░░║
  ║░░▓▓░░▓▓░░▓▓░░▓▓║
  ║▓▓░░▓▓░░▓▓░░▓▓░░║
  ║♙]♙]♙]♙]♙]♙]♙]♙]║
  ║♖]♘]♗]♕]♔}♗]♘]♖]║
  ╚════════════════╝

end Chesslib.Vendor.Chess
