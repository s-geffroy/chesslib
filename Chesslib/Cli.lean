import Chesslib.MechanicsQualified
import Lean.Data.Json

/-!
# `chesslib`: command-line tool for applications written in other languages

```
chesslib legal  [--960] FEN            # JSON array of the legal moves
chesslib status [--960] FEN            # JSON object describing the position
chesslib play   [--960] FEN MOVE ...   # plays the moves, then as `status`
```

The FEN is one argument (quote it). Moves use the names of `OracleMoves.moveName`:
`e2e4`, `e7e8q` (promotion), `O-O` and `O-O-O` (castling, also in Chess960). UCI
castling (`e1g1`, or king-takes-rook in Chess960) is not accepted. `--960` reads
the castling field as Shredder-FEN or X-FEN (`Fen960Check.parseFEN960`).

This module adds no definition about chess and no theorem: it calls the executable
functions of the library, which are proved to match the relations of the model:
* `legalMoves`: complete and sound for `LegalMove` / `LegalMove960`
  (`TransitionProofs.enumerate_orthodox`, `enumerate_960`);
* `GameCheck.step`: one `LegalStep` / `LegalStep960` (`GameCheck.step_sound`,
  `Game960Check.step960_sound`);
* `mateBool`, `stalemateBool`, `deadBool`: `Checkmate`, `Stalemate`, `DeadPosition`
  and their Chess960 counterparts (`mateBool_sound`, `stalemateBool_sound`,
  `GameHistoryCheck.dead_final`, `Game960Check.mate960_sound`, …). `deadBool` is a
  sufficient condition only (insufficient material); `false` does not mean "not dead";
* `OracleHistoryCounter.quietBool`: the 50/75-move counter of Article 9
  (`quietBool_eq`).

Trust: unlike the theorems, the output of this program relies on the Lean compiler and
runtime, not on the kernel. The FEN reader, the move-name lookup and the JSON printer
are not proved. `play` checks Article 3 only: without the game history it does not
stop at a repetition, the 75-move rule or a dead position.
-/
namespace Chesslib.Cli
open Lean (Json toJson)
open Chesslib Article3 OracleMoves TransitionProofs GameCheck GameHistoryCheck FenCheck
  Fen960Check GameSegments OracleHistoryCounter

/-- A position read from a FEN, with its move counters. -/
structure Pos where
  input : Input
  half : Nat
  full : Nat

/-- Reads a FEN. Accepted positions have exactly one king per side and the side not to
move is not in check (`safeFinal_iff`); otherwise `check` would not be meaningful. -/
def parse (chess960 : Bool) (fen : String) : Except String Pos :=
  let r := if chess960 then parseFEN960 fen
    else (parseFEN fen).map fun (s, h, f) => (s.toInput, h, f)
  match r with
  | none => .error "invalid FEN"
  | some (i, h, f) =>
    if safeFinal i.board (other i.turn) then .ok ⟨i, h, f⟩
    else .error "illegal position: each side needs exactly one king, and the side not to move must not be in check"

def colorName : Color → String
  | .white => "white"
  | .black => "black"

def movesJson (ms : List Move) : Json := Json.arr (ms.toArray.map fun m => Json.str (moveName m))

/-- Plays one move given by name: it must be the name of exactly one legal move. -/
def playOne (p : Pos) (name : String) : Except String Pos :=
  match (legalMoves p.input).filter (moveName · == name) with
  | [m] =>
    match step p.input m with
    | some j =>
      let full := match p.input.turn with
        | .white => p.full
        | .black => p.full + 1
      .ok ⟨j, quietBool p.input.state m p.half, full⟩
    | none => .error s!"internal error: legal move {name} has no effect"
  | [] => .error s!"illegal move: {name}"
  | _ => .error s!"ambiguous move name: {name}"

/-- Description of a position. `fen` is written for standard chess only (`toFEN`); its
en passant field records the last double step, as in the FEN standard. -/
def report (chess960 : Bool) (p : Pos) : Json :=
  let j := p.input
  Json.mkObj [
    ("variant", Json.str (if chess960 then "chess960" else "standard")),
    ("fen", if chess960 then Json.null else Json.str (toFEN (snap j) p.half p.full)),
    ("turn", Json.str (colorName j.turn)),
    ("check", Json.bool (!safeFinal j.board j.turn)),
    ("checkmate", Json.bool (mateBool j)),
    ("stalemate", Json.bool (stalemateBool j)),
    ("deadInsufficientMaterial", Json.bool (deadBool j)),
    ("halfmoveClock", toJson p.half),
    ("fullmoveNumber", toJson p.full),
    ("legalMoves", movesJson (legalMoves j))]

def usage : String :=
  "usage: chesslib legal  [--960] FEN\n" ++
  "       chesslib status [--960] FEN\n" ++
  "       chesslib play   [--960] FEN MOVE...\n" ++
  "Moves: e2e4, e7e8q, O-O, O-O-O. Output: JSON on stdout."

/-- Prints the result: JSON on stdout (exit code 0), or `{"error": …}` (exit code 1). -/
def emit (r : Except String Json) : IO UInt32 :=
  match r with
  | .ok j => do IO.println j.compress; return 0
  | .error e => do IO.println (Json.mkObj [("error", Json.str e)]).compress; return 1

def run (args : List String) : IO UInt32 := do
  let chess960 := args.contains "--960"
  match args.filter (· != "--960") with
  | ["legal", fen] => emit ((parse chess960 fen).map fun p => movesJson (legalMoves p.input))
  | ["status", fen] => emit ((parse chess960 fen).map (report chess960))
  | "play" :: fen :: moves =>
    emit ((parse chess960 fen >>= fun p => moves.foldlM playOne p).map (report chess960))
  | _ => do IO.eprintln usage; return 2

end Chesslib.Cli

def main (args : List String) : IO UInt32 := Chesslib.Cli.run args
