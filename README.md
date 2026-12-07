# Chesslib

*[Version française](README.fr.md)*

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24920025.svg)](https://doi.org/10.5281/zenodo.24920025)

A Lean 4 formalization of the mechanical rules of chess, orthodox and Chess960,
following the FIDE Laws of Chess 2023: board geometry, legal moves, castling, en passant,
promotion, game histories, repetitions, the 50/75-move counters, and intrinsic game
endings (checkmate, stalemate, dead position). Version `1.0.0-rc2`, for Lean 4.35.0 and
Mathlib. It succeeds Chesslib Mechanics `1.0.0-rc1.1`.

**Status: release candidate, not certified against the FIDE Laws.** The formal proofs are
checked by the Lean kernel, but whether the definitions faithfully capture the Laws has
not been reviewed by an independent third party. See [Limitations](#limitations).

**Check it yourself:** [VERIFYING.md](VERIFYING.md) explains, for mathematicians and chess
players new to Lean, how to check the proofs, how to read the definitions against the
Laws, and how to have your own games proved legal.

## What is proved, and what is trusted

- The rules are stated as relations: `Chesslib.Article3.LegalStep`,
  `Chesslib.Article5.Checkmate`, `Chesslib.Article9.GameHistory`, and the Chess960
  counterparts. Executable move generators are *proved equivalent* to these relations.
  Kernel computations then rely on those equivalence proofs; `native_decide` is never
  used.
- Trusted base: the Lean 4.35.0 kernel and the axioms `propext`, `Classical.choice` and
  `Quot.sound`. The library contains no `sorry`, no `admit` and no other axiom. This is
  audited by `validation/EnvironmentAxiomAudit.lean` and `validation/SourceScan.lean`.
- Not trusted: python-chess and Stockfish. They only *propose*: they parse PGN or FEN
  input and suggest mating lines. Lean re-checks everything, so a wrong proposal makes the
  proof fail.

## Build

```bash
lake exe cache get      # download prebuilt Mathlib
lake build Chesslib     # check all proofs
lake env lean validation/Quickstart.lean   # first computations (#eval)
```

## Formally validate a game

```bash
python3 -I -B validation/games/pgn2lean.py --name myGame game.pgn > MyGame.lean
lake env lean MyGame.lean
```

The generated file contains theorems checked by the Lean kernel: the game is legal from
the initial position, and it ends in checkmate or stalemate when it does. python-chess is
used only to read the PGN; Lean re-checks the translation of every move. Examples are in
`validation/games/`.

Options:
- `--history`: the full history in the sense of Article 9. No move is played after
  checkmate, stalemate, a dead position, a fivefold repetition or the 75-move rule, and the
  ending is qualified. Long games are split into kernel-checked segments.
- PGN header `[FEN "…"]`: the game starts from a FEN position.
- `--history --reach`: the game reaches the final FEN position.
- Chess960: PGN headers `[Variant "Chess960"]` and `[FEN "…"]`; the same options apply.

## Stockfish: mating lines and forced mates

```bash
python3 -I -B validation/games/stockfish_mates.py --fen "<FEN>" --lines --forced 2 > Mate.lean
lake env lean Mate.lean
```

Stockfish proposes a mating line or a strategy tree. Lean proves either that the line is
legal and ends in checkmate, or that the mate is forced (`Chesslib.ForcedMate.ForcedMateIn`).
For a forced mate, Lean checks every legal defence, using a move enumeration that is proved
complete.

## Where the rules are

| FIDE Laws 2023 | Module |
|---|---|
| 2.1, 3.2–3.8 (squares, piece geometry) | `Chesslib/Mechanics/Foundations.lean` |
| 1–3 (pieces, moves, castling, en passant, promotion, check) | `Chesslib/Mechanics/Article3.lean` |
| 2.1–2.3 (board, initial position) | `Chesslib/Mechanics/Article2.lean` |
| 3.10.3 (consistent and reachable positions) | `Chesslib/Mechanics/Reachability.lean` |
| 1.4–1.5, 5.1.1, 5.2.1–2 (checkmate, stalemate, dead position) | `Chesslib/Mechanics/Article5.lean` |
| 9.2, 9.3, 9.6 (repetitions, 50/75 moves) | `Chesslib/Mechanics/Article9.lean` |
| Guidelines II (Chess960) | `Chesslib/Mechanics/Chess960.lean` |

Executable adapters, equivalence proofs and game validation live in `Chesslib/Validation/`.
The vendored extract of [Chess.lean](https://github.com/dwrensha/Chess.lean) is in the
namespace `Chesslib.Vendor.Chess`. Shared decidability instances are enabled with
`open Chesslib.Instances`.

## Validation

```bash
bash validation/revalidate.sh "$PWD/<log-dir>" [all|lean|tools]
```

The script runs 21 numbered controls and exits with code 1 if any of them fails.
- The `lean` group needs only Lean. It covers:
  - build, axiom audit and source scan;
  - comparison with the RC1.1 sources;
  - replay of the RC1.1 tests;
  - public API, declaration fingerprints, and every game in `validation/games/`.
- The `tools` group needs python-chess 1.11.2 and Stockfish 19. It covers:
  - the python-chess oracles, whose outputs must be byte-identical to the RC1.1 references;
  - the differential tests;
  - regeneration of the game files, which must reproduce them exactly.

Validation reports are written in French and kept in `Validation_Claude_Code_RC1.1/`
(index and English summary in its `README.md`).

## Limitations

- **FIDE fidelity is not certified.** No independent normative review has been done yet.
  The open points include 5.2.2 and 9.6, and the Chess960 castling-transit convention.
- **Modelling assumptions:**
  - coordinates are bounded;
  - castling rights are treated as historical tokens;
  - dead positions are defined over abstract trajectories;
  - Chess960 castling uses a transit convention. It is validated by oracle and by
    equivalence on orthodox origins, but not derived from the text of the Laws.
- **Dead positions are certified only for insufficient material.** No universal decider
  is claimed.
- **Forced mate** (`ForcedMateIn`) is an extension beyond the RC1.1 scope. It is defined
  for orthodox chess only. Large strategy trees are not split, so they may exceed the
  memory available for a single proof.
- **Games from a FEN** (without `--reach`) are checked in a single declaration, which is
  practical up to about 200 plies.
- **Out of scope:** human and institutional procedures such as claims, clocks, arbiters,
  draw offers and resignation.

## Names and RC1.1 correspondence

Since `1.0.0-rc2`, all declarations live under `Chesslib.*`. The RC1.1 names
(`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`, …) were replaced
without changing any statement. The full old-name → new-name map is in
[`validation/c2/rename_map.json`](validation/c2/rename_map.json). See `CHANGELOG.md` for
details.

## Citing

The software is archived on Zenodo:
[doi:10.5281/zenodo.24920025](https://doi.org/10.5281/zenodo.24920025) (all versions;
version `1.0.0-rc2`: [doi:10.5281/zenodo.24920026](https://doi.org/10.5281/zenodo.24920026)).
Citation metadata: [`CITATION.cff`](CITATION.cff).

## License

- Original code: [Apache-2.0](LICENSE).
- Original documentation (`.md` files): [CC BY 4.0](LICENSE-CC-BY-4.0.txt).
- Third-party files keep their original licenses; see [NOTICE](NOTICE). This applies in
  particular to `Chesslib/Vendor/Chess/` (Chess.lean, Apache-2.0).
- python-chess (GPL-3.0-or-later) and Stockfish (GPL-3.0) are not included. They are
  used only as external tools by the validation scripts.

Independent project, not affiliated with or endorsed by FIDE.
