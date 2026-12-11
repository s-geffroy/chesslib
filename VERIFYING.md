# Verifying Chesslib yourself

*[Version française](VERIFYING.fr.md)*

This guide is for a mathematician, a chess player or any curious reader who does not want
to take Chesslib on trust. No prior knowledge of Lean is assumed.

Checking Chesslib means answering two different questions:

1. **Are the proofs correct?** Lean answers this one mechanically. Every theorem is checked
   by the Lean *kernel*, a small program whose only job is to check proofs. You do not need
   to read the proofs; you only need to run the checker and confirm that nothing was
   skipped (Part 2).
2. **Do the definitions say what the FIDE Laws say?** Lean **cannot** answer this one. If
   `Checkmate` were defined wrongly, Lean would happily prove wrong things about it. This is
   where a human reader is irreplaceable (Part 3). No independent review of this question
   has been completed yet; this is why Chesslib is a release candidate, *not certified
   against the FIDE Laws*.

Part 4 lets you try things yourself: have a real game proved legal, then break it and watch
the proof fail.

Reference: [FIDE Laws of Chess, taking effect from 1 January 2023](https://handbook.fide.com/chapter/E012023).

---

## 1. Get a working environment

Pick one of three options.

### A. Nothing to install: read the public CI results

Every push to the repository is checked from scratch on a clean GitHub machine.

1. Open the [Actions tab](https://github.com/s-geffroy/chesslib/actions).
2. Open the latest run of **Lean proofs** (or **Oracles and tools**) on `main`.
3. Scroll to **Artifacts** and download `revalidation-lean` (or `revalidation-tools`).
   GitHub keeps artifacts for a limited time; older runs may no longer have them.
4. The files are numbered like the controls of `validation/revalidate.sh`. The most useful
   ones are `00_summary.txt`, `01_lake_build.txt` (build),
   `03_environment_axiom_audit.txt` (axioms), `04_source_scan.txt` (forbidden words) and
   `22_games.txt` (example games).

This option trusts GitHub's machines. To run the checks under your own account, *fork* the
repository, open the **Actions** tab of your fork, enable workflows, then choose
**Lean proofs** → **Run workflow**.

### B. In the browser: GitHub Codespaces

The repository contains a configuration (`.devcontainer/`) that prepares everything.

> **Not yet tested.** This configuration has not yet been tried in a real Codespace; it
> will be validated later. Until then, prefer option A or C, and please report any
> problem in an issue.

1. On the [repository page](https://github.com/s-geffroy/chesslib), click **Code** →
   **Codespaces** → **Create codespace on main**. You need a GitHub account; Codespaces is
   free within a monthly quota (see GitHub's documentation for the current limits).
2. Wait for the setup to finish. It installs Lean, downloads the precompiled Mathlib
   library (several GB), compiles Chesslib and installs python-chess. Expect 10 to 20
   minutes the first time.
3. You get VS Code in your browser, with a terminal at the bottom. All commands below are
   typed in that terminal.

Lean files opened in this editor are checked live: hovering over a name shows its
definition, and *Ctrl-click* (*Cmd-click* on macOS) jumps to it.

### C. On your own computer

You need `git`, about 10 GB of free disk space, and an internet connection.

1. Install `elan`, the Lean version manager, following the
   [official instructions](https://lean-lang.org/install/). The project pins its Lean
   version (4.35.0, in the file `lean-toolchain`); `elan` downloads it automatically.
2. Then:

   ```bash
   git clone https://github.com/s-geffroy/chesslib.git
   cd chesslib
   lake exe cache get      # download precompiled Mathlib (several GB)
   lake build Chesslib     # compile and check every proof of the library
   ```

3. Optional, for Part 4 (your own games) and the `tools` controls: Python 3 and
   python-chess 1.11.2 (`pip install --require-hashes -r validation/ci/requirements-tools.txt`).

For reading the code comfortably, use VS Code with the `lean4` extension.

---

## 2. Check that the proofs are complete

### 2.1 The build

```bash
lake build Chesslib
```

The last line must say that the build completed successfully, and the command must exit
without error. Lean then has checked **every proof of the library**. Two warnings
suggesting to add `module` to `Chesslib/Mechanics/Foundations.lean` are expected and
harmless: they concern how Mathlib files are imported, not the proofs.

### 2.2 Which axioms are used

A proof can only be as trustworthy as the axioms it rests on. Lean prints them with
`#print axioms`. Create a file `Check.lean` at the root of the repository:

```lean
import Chesslib.MechanicsQualified

#print axioms Chesslib.Article2.initial_e2e4_legal
#print axioms Chesslib.TransitionProofs.enumerate_orthodox
#print axioms Chesslib.GameCheck.game_mate
```

and run `lake env lean Check.lean`. Each line of output must list only some of:

- `propext` (two equivalent propositions are equal),
- `Classical.choice` (the axiom of choice),
- `Quot.sound` (quotients behave as expected).

These three are Lean's standard axioms, used throughout Mathlib. If you ever see
**`sorryAx`**, the proof is incomplete; any other axiom name means an extra assumption.

To audit the whole library rather than a few theorems:

```bash
lake env lean validation/EnvironmentAxiomAudit.lean
```

It walks through every declaration of every Chesslib module. The last line should read
`ENVIRONMENT_AUDIT_OK modules=35 declarations=2120 theorems=1104 excluded_unsafe_partial=13`.
The 13 excluded constants are auxiliary copies that Lean generates automatically to run
recursive functions as compiled code (for example `Chesslib.GameCheck.play._unsafe_rec`);
the functions themselves are included in the audit.

### 2.3 No forbidden shortcuts in the source

```bash
lake env lean validation/SourceScan.lean
```

This searches all sources for `sorry`, `admit`, `native_decide`, `axiom`, `unsafe`,
`implemented_by` and similar escape hatches. It reports `SCAN files=77 hits=15`. All 15
hits are in the two audit scripts themselves (`validation/SourceScan.lean` and
`validation/EnvironmentAxiomAudit.lean`), which must contain the forbidden words in order
to search for them. You can check this by reading the output.

You can also search yourself, for example `grep -rn "sorry" Chesslib/`, which finds
nothing.

### 2.4 Why the computations are trustworthy

Many theorems, such as "this game is legal", are proved by *computation*: an executable
move generator replays the game. Chesslib does not ask you to trust that generator. It is
proved equivalent to the rule definitions:

- `Chesslib.TransitionProofs.legalMove_orthodox`: the generator accepts a move **if and
  only if** the move is legal in the sense of `Chesslib.Article3.LegalMove`;
- `Chesslib.TransitionProofs.enumerate_orthodox`: the list of moves it enumerates contains
  **exactly** the legal moves. So when it finds no legal move, there really is none.

The computations are run by the kernel itself (`decide +kernel`). Chesslib never uses
`native_decide`, which would trust compiled code instead of the kernel.

### 2.5 The full check (optional)

```bash
bash validation/revalidate.sh "$PWD/my-check" lean    # about 30 minutes
```

This runs the 14 controls of the `lean` group (the project has 24 numbered controls):
build, axiom audit, source scan, comparison with the RC1.1 sources, replay of the RC1.1
tests, declaration fingerprints, every example game, the downstream example and the fixed
outputs of the `chesslib` executable. It ends with `REVALIDATION_OK`, or with
`REVALIDATION_FAILED` and a non-zero exit code. The `tools` group (`... tools`)
additionally needs python-chess 1.11.2 and Stockfish 19.

---

## 3. Check that the definitions say what the Laws say

This is the part no machine can do for you. You read a definition, you read the article of
the Laws, and you ask: *does the one say the same thing as the other, in every case?*

### 3.1 Just enough Lean to read the definitions

| Lean | Read as |
|---|---|
| `def X : Prop := …` | "X is defined as the statement …" |
| `A ∧ B`, `A ∨ B`, `¬ A` | A and B; A or B (or both); not A |
| `A → B`, `A ↔ B` | if A then B; A if and only if B |
| `∀ x, …`, `∃ x, …`, `∃! x, …` | for every x; there is an x; there is exactly one x |
| `s ≠ t` | s is different from t |
| `b s = none`, `b s = some p` | square s is empty; square s holds piece p |
| `⟨.white, .king⟩` | the piece "white king" |
| `.natAbs` | absolute value |
| `inductive … where \| a … \| b …` | a definition by cases: the only ways to obtain the thing are the listed constructors |
| `structure State where …` | a record with named fields |
| `-- …`, `/-- … -/` | comments (the second kind documents the next definition) |

**Squares.** A square is a pair `(row, column)` of numbers from 0 to 7:

- `column` 0 to 7 is file **a** to **h**;
- `row` 0 is rank **8** (Black's back rank) and `row` 7 is rank **1** (White's back rank),
  like a diagram read from the top.

So e2 is `(6,4)`, e4 is `(4,4)`, e1 is `(7,4)` and h4 is `(4,7)`. White pawns move towards
row 0, so `forward .white = -1`.

**States.** A `State` (`Chesslib/Mechanics/Article3.lean`) records the board, the side to
move, the castling rights, and the last pawn double step (needed for en passant). Castling
rights are *historical tokens*: once lost, they never come back, even if the king and rook
return to their squares.

**Moves.** A `Move` is an ordinary move from a square to a square (with a promotion choice
when a pawn reaches the last rank), an en passant capture, or a castling (short or long).

### 3.2 The central definition: `LegalStep`

```lean
def LegalStep (st : State) (m : Move) (next : State) : Prop :=
  UniqueKings st.board ∧ MaterialStep st m next.board ∧
  UniqueKings next.board ∧ Safe next.board st.turn ∧
  next.turn = other st.turn ∧
  (∀ c w, next.rights c w ↔ st.rights c w ∧ ¬ LeavesHome st m c w) ∧
  NextDouble st m next.previousDouble
```

Read: playing `m` in `st` legally leads to `next` when

1. there is exactly one king of each colour, before and after;
2. the pieces move as the rules of movement allow (`MaterialStep`);
3. after the move, the player's own king is not attacked (`Safe`, Article 3.9 and 3.10);
4. the turn passes to the other side;
5. a castling right survives exactly when it existed and the move did not remove it
   (`LeavesHome`: king or rook moved, or that rook's square was captured on);
6. the double-step record is updated (`NextDouble`).

A move is *legal* (`LegalMove`) when such a `next` exists.

### 3.3 Reading guide, article by article

For each row: open the file, find the definition (search for its name), read it next to
the article, and ask the suggested question. Article numbers refer to the FIDE Laws 2023
and to the Chess960 Guidelines (Appendix "Guidelines II").

**Board and initial position** — `Chesslib/Mechanics/Foundations.lean`, `Article2.lean`, `Article3.lean`

| Laws | Lean | Questions to ask |
|---|---|---|
| 2.1, 2.4 | `Square`, `Article2.LightSquare`, `Article2.File`, `Article2.Rank` | Is h1 a light square? (`Article2.h1_light`) Are there 64 squares? (`square_card`) |
| 2.2–2.3 | `Article3.backRankKind`, `Article3.initialMaterial`, `Article3.initialState` | Are all 32 pieces where they should be? Queen on her own colour? White to move, all four castling rights, no en passant? |

**How pieces move and attack** — `Foundations.lean`, `Article3.lean`

| Laws | Lean | Questions to ask |
|---|---|---|
| 3.1 | `Available`, `EnemyNonKing`, `Relocate` | May a piece move to a square held by its own side? May a king be captured? |
| 3.1.2–3.1.3, 3.9.1 | `Control`, `AttackedBy` | Does a pinned piece still attack (`Article2.pinned_rook_controls`)? Does a pawn attack the square in front of it? |
| 3.2–3.5 | `BishopGeometry`, `RookGeometry`, `Between`, `Clear`, `Control` | Can a bishop, rook or queen jump over a piece? |
| 3.6 | `KnightGeometry` | Can a knight jump? (It must.) |
| 3.7.1–3.7.2 | `PawnForward`, `NextDouble` | Two squares only from the starting rank, only if both squares are empty? |
| 3.7.3 | `OrdinaryShape` (pawn branch), `PawnControl` | Does a pawn capture diagonally forward only, and never move diagonally without capturing? |
| 3.7.3.1–3.7.3.2 | `EpWitness`, `MaterialStep.enPassant` | En passant only **immediately** after the double step (`Article2.ep_without_double`)? Which pawn disappears? |
| 3.7.3.3–3.7.3.5 | `Promotion`, `PromotionResult` | Is promotion compulsory (`Article2.promotion_required`), to queen, rook, bishop or knight only, same colour? |
| 3.8.1 | `KingGeometry`, `Safe` | Can the king move into check? |
| 3.8.2 | `MaterialStep.castle`, `kingHome`, `rookHome`, `kingTransit`, `kingTarget` | Squares between king and rook empty? King not in check, not crossing an attacked square, not landing in check (`Article2.castle_attacked_transit_illegal`)? |
| 3.8.2.1 | `LeavesHome`, `rights_monotone` | Is the right lost when the king or that rook moves, or when that rook is captured? Can it ever come back? |
| 3.9, 3.10.1–3.10.2 | `LegalStep`, `LegalMove`, `Safe` | Is a move leaving one's own king attacked illegal (`Article2.pinned_rook_illegal`, `Article2.ep_pinned_illegal`)? |
| 3.10.3 | `Article3.Reachable`, `OrthodoxReachable`, `Chesslib/Mechanics/Reachability.lean` | A "legal position" is one reachable from the initial position by legal moves. |

**End of the game** — `Chesslib/Mechanics/Article5.lean`

| Laws | Lean | Questions to ask |
|---|---|---|
| 1.4, 5.1.1 | `InCheck`, `NoLegalMove`, `Checkmate` | In check and no legal move at all? |
| 5.2.1 | `Stalemate` | Not in check and no legal move? |
| 1.5, 5.2.2 | `MatePossible`, `DeadPosition` | "Neither player can checkmate by any series of legal moves": is that exactly `DeadPosition`? |

**Repetition and move counters** — `Chesslib/Mechanics/Article9.lean`

| Laws | Lean | Questions to ask |
|---|---|---|
| 9.2.3 | `RepetitionEquivalent`, `SameRights`, `SameEP` | "Same position" = same pieces on the same squares, same side to move, same castling rights, same en passant possibilities? |
| 9.2.1–9.2.2 | `occurrences`, `Threefold`, `ProspectiveThreefold` | Is the current position counted? |
| 9.3 | `Zeroing`, `nextQuiet`, `FiftyMoveGround`, `ProspectiveFifty` | Is the counter reset exactly by pawn moves and captures (en passant included, castling not)? 50 moves by each player = 100 half-moves? |
| 9.6.1–9.6.2 | `Fivefold`, `SeventyFiveMoveGround`, `AutomaticDrawGround`, `mate_excludes_automatic_draw` | 75 moves = 150 half-moves? Does checkmate on the last move take precedence? |
| 5.1.1, 5.2, 9.6 | `MechanicalStop`, `GameHistory` | Does a game history stop at checkmate, stalemate, dead position, fivefold repetition and the 75-move rule, and nowhere else? |

**Chess960** — `Chesslib/Mechanics/Chess960.lean` (Guidelines II)

| Guidelines | Lean | Questions to ask |
|---|---|---|
| II.1–II.2 | `ValidBackRank`, `InitialPosition`, `Chess960Closure.validRankSet_card` | King between the rooks, bishops on opposite colours? Exactly 960 positions? |
| II.3 | `Origin`, `castleMode`, `CastleBoard`, `PathsClear`, `KingPathSafe`, `CastleAllowed`, `CastleStep` | After castling, are king and rook on the same squares as in orthodox chess? Are all squares the king and rook travel over empty (except their own)? Which squares must not be attacked? |
| — | `LegalStep960`, `CastleAudit.orthodox_castle_iff_960` | On the orthodox starting arrangement, does Chess960 castling coincide with orthodox castling? (This one is proved.) |

### 3.4 Sanity theorems

The module `Chesslib/Mechanics/Article2.lean` proves small concrete facts that you can read
as test cases of the definitions, for example:

- `initial_e2e4_legal`: 1.e4 is legal from the initial position;
- `initial_matches_chesslean`: the initial position agrees square by square with the
  independent Chess.lean library;
- `pinned_rook_illegal`: a pinned rook may not leave the pin line;
- `ep_pinned_illegal`: an en passant capture that exposes one's own king is illegal;
- `castle_attacked_transit_illegal`: castling through an attacked square is illegal;
- `promotion_required`: a pawn may not stay a pawn on the last rank.

They do not prove the definitions faithful in general. They do show that the definitions
behave as expected in the situations they test.

### 3.5 Points that need judgement

These are the modelling choices and open points of the current release. They are the most
useful places to look:

- **Dead position (5.2.2).** `DeadPosition` quantifies over *every* sequence of legal moves
  from a state, without regard to how the state was reached. Machine-checked certificates
  exist only for some cases (bare kings, insufficient material); there is no general
  decision procedure.
- **Repetition (9.2.3).** `RepetitionEquivalent` compares castling *rights* (historical
  tokens) and en passant moves that are *actually legal*. Whether this coincides with the
  Laws on every reachable position is not proved.
- **Chess960 castling.** Squares crossed by the king are tested for attack with the king
  removed and the castling rook still in place, and the destination is tested on the final
  board. This convention agrees with python-chess on 742 test positions and with orthodox
  castling on the standard arrangement, but it was not derived from the text of the
  Guidelines.
- **Scope.** Article 4 (touching pieces), clocks, claims, draw offers, resignation and
  arbiters are not modelled. Positions use bounded coordinates.

### 3.6 Reporting what you find

If a definition seems to disagree with the Laws, please open an issue on
[GitHub](https://github.com/s-geffroy/chesslib/issues) with the article number, the Lean
name, and, if possible, a concrete position where they disagree. A concrete
counterexample is the most valuable contribution of all.

---

## 4. Try it yourself

### 4.1 A famous game, proved legal and ending in checkmate

```bash
lake env lean validation/games/Opera.lean
```

This is Morphy's "Opera game" (Paris, 1858). Open the file to see:

- the moves, as `.ordinary (row, column) (row, column) promotion` or `.castle .long`;
- `opera_names`: the moves translated back into the usual notation (`"e2e4"`, `"O-O-O"`,
  …), so you can compare them with the score of the game;
- `opera_mate`, the main theorem:

  ```lean
  theorem opera_mate : ∃ j, GameCheck.play startInput opera = some j ∧
      Reachable initialState j.state ∧ Checkmate j.state
  ```

  Read: replaying the listed moves from the initial position succeeds, the resulting
  position is reachable by legal moves (`Reachable`), and it is checkmate (`Checkmate`).
  `play` applies the moves one by one, and `GameCheck.step_sound` proves that each move it
  accepts is a `LegalStep`.

The output is the list of axioms used, which must be the standard three.

### 4.2 Make the proof fail

Create a file `FoolsMate.lean` at the root of the repository:

```lean
import Chesslib.MechanicsQualified
open Chesslib Article3 Article5 GameCheck

-- 1. f3 e5 2. g4 Qh4#
def foolsMate : List Move :=
  [.ordinary (6,5) (5,5) none,   -- f2-f3
   .ordinary (1,4) (3,4) none,   -- e7-e5
   .ordinary (6,6) (4,6) none,   -- g2-g4
   .ordinary (0,3) (4,7) none]   -- Qd8-h4#

theorem foolsMate_is_mate :
    ∃ j, play startInput foolsMate = some j ∧
      Reachable initialState j.state ∧ Checkmate j.state :=
  game_mate foolsMate (by decide +kernel)

#print axioms foolsMate_is_mate
```

Run `lake env lean FoolsMate.lean`. It prints
`'foolsMate_is_mate' depends on axioms: [propext, Classical.choice, Quot.sound]`.

Now change the last move:

- to `(0,3) (3,7)` (Qd8-h5: legal, but not checkmate), or
- to `(0,3) (5,7)` (Qd8-h3: not a queen move at all).

Run the file again. Both times Lean reports an error at `decide +kernel`:
`(kernel) application type mismatch … decide (Option.any mateBool (play startInput foolsMate) = true) = true`.
This means the kernel evaluated the claim "this game is legal and ends in checkmate" and
found it **false**. The axiom list then contains `sorryAx`: the theorem was not proved.

To see which part fails, add these lines (plain computations, not proofs):

```lean
#eval (play startInput foolsMate).isSome          -- were all moves legal?
#eval (play startInput foolsMate).any mateBool    -- is the final position checkmate?
```

### 4.3 Ask a question directly

You can state a fact about the rules and let the kernel decide it. For example, from the
initial position the king may not jump from e1 to e3:

```lean
example : ¬ LegalMove initialState (.ordinary (7,4) (5,4) none) :=
  startInput_state ▸ step_none rfl (by decide +kernel)
```

(Put it in a file with the same two first lines as `FoolsMate.lean`.)
`validation/games/GameCheckNegative.lean` contains more examples of rejected moves and
false claims.

### 4.4 Your own game

With python-chess installed (Codespaces does it for you):

```bash
python3 -I -B validation/games/pgn2lean.py --name myGame game.pgn > MyGame.lean
lake env lean MyGame.lean
```

python-chess only reads the PGN file. Lean re-checks every move, and the generated
`myGame_names` theorem lets you compare the moves with your score sheet. With `--history`,
the game is also checked against the Article 9 rules (repetitions, 50/75 moves). See the
[README](README.md) for FEN positions and Chess960.

---

## 5. What a successful check establishes

If the build passes, the axioms are the standard three and the source scan is clean, then:

- **established:** every theorem of Chesslib follows logically from its definitions, as
  checked by the Lean kernel; in particular the example games are legal *according to
  these definitions* and end as stated;
- **not established by Lean:** that the definitions are a faithful reading of the FIDE
  Laws. That is the purpose of Part 3, and it is still open for this release.

You still trust the Lean kernel, your Lean installation (downloaded by `elan` from the
official Lean releases), and your computer.
