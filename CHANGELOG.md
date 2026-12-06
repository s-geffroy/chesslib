# Changelog

## 1.0.0-rc2 — release candidate (unreleased)

Not certified against the FIDE Laws: the independent normative review (A2) is still open.
The detailed reports, in French, are in `Validation_Claude_Code_RC1.1/`.

### Breaking changes

- **Renaming (C2).** Every declaration moves from `Chesslib.M00.*` to `Chesslib.*`.
  Module and declaration renames:
  - `FoundationsCandidate` → `Foundations`;
  - `ArticleOneTwoCandidate` → `Article2`;
  - `Article3/5/9Candidate` → `Article3/5/9`;
  - `ArticleOneThreeAudit_v026` → `Reachability`;
  - `Chess960Candidate` → `Chess960`;
  - `Decidable(960)` → `Instances(960)`, enabled with `open Chesslib.Instances`;
  - `OracleBridgeCandidate` → `OracleBridge`;
  - `DeadCandidate` → `MateImpossible`.

  Declarations that moved to another namespace:
  - the declarations of `Chess960Closure.lean` are now under `Chesslib.Chess960Closure`;
  - `nextDouble_iff` is now `Chesslib.OracleMoves.nextDouble_iff`;
  - the vendored Chess.lean extract is now under `Chesslib.Vendor.Chess`.

  The full map is [`validation/c2/rename_map.json`](validation/c2/rename_map.json).
  - **Statements are unchanged.** Comparing declaration fingerprints with names mapped
    back gives 1289 of 1331 declarations identical. The other 42 differ only in literals
    that embed names: derived `Repr` strings, a `panic!` message, the syntax kinds of the
    vendored macros, and hygienic universe names. With literals erased on both sides,
    there are 0 differences.
  - **Visible change:** `repr` and `#eval` now print the new qualified names.

### Port to Lean 4.35.0

- The RC1.1 sources are ported from Lean 4.15.0 to Lean 4.35.0 and the project's Mathlib,
  with no statement changed.
- Five proofs were adapted to changes in Lean and Mathlib, and deprecated names were
  replaced.
- `validation/CompareSources.lean` checks that no original declaration line is missing.
  See `PORTAGE_RC1.1.md`.

### Maintenance

- **C1:** the shared `Decidable` instances are centralized as `scoped` instances.
- **C3:** `#print axioms` and `#eval` commands moved out of the library modules; the
  heartbeat budget is now finite (400000).
- **C4:** the vendored Chess.lean file is reduced to the declarations actually used
  (from 929 to 184 lines), each copied verbatim.
- **C5:** the RC1.1 tests are replayed through the public `lean --json` CLI instead of an
  internal Lean API.
- **B4:** the equivalence between `List.get!` and `l[i]!` in `Position.get` is proved
  (`Chesslib.VendorPort.position_get_eq_legacy`).

### Added: formal validation of games (`Chesslib.Validation.*`)

- **`GameCheck`:** PGN games proved legal from the initial position, ending in checkmate
  or stalemate, by kernel computation. The proofs go through proved equivalences between
  the executable generators and the rule relations; `native_decide` is never used.
- **Article 9 and `GameHistory`:**
  - repetitions and the 50/75-move rules, checked over the full history;
  - dead positions, certified for insufficient material only;
  - long games split into segments.
- **FEN:** games from a FEN position, and games reaching a FEN position.
- **Chess960:** the same features under `GameHistory960`, with X-FEN and Shredder-FEN
  castling notation.
- **Stockfish chain:** Stockfish proposes mating lines and forced-mate strategies, and
  Lean verifies them.
  - `ForcedMateIn` is a new definition and an extension beyond the RC1.1 scope.
  - `ForcedMateIn` is defined for orthodox chess only.
- **Negative controls:** illegal moves, wrong claims, false mates and missing defences
  are all rejected.
- In `OracleMoves`, three instances were redefined with `decidable_of_iff` so that the
  kernel can reduce them. Their values change; their types do not.

### Validation and tooling

- `validation/revalidate.sh` gains groups `lean`, `tools` and `all`, and now exits with
  code 1 if any control fails.
- GitHub Actions workflows:
  - Lean proofs, on every push and pull request;
  - oracles and tools, on `main`, weekly and on demand, with python-chess 1.11.2 and
    Stockfish `sf_19` pinned.
- The package version in `lakefile.toml` is now `1.0.0-rc2`.

### Licensing

- Original code: Apache-2.0. Original documentation: CC BY 4.0. Third-party notices are
  listed in `NOTICE`.

## 1.0.0-rc1.1 — release candidate

- Chesslib Mechanics RC1.1 (Lean 4.15.0).
- Archive `Chesslib_Mechanics_RC1.1_COMPLETE.zip`, SHA-256
  `c43b7f1b45ac7ec3cb80910b3763b77f06b471b3480aee9be13b69626610769e`.
- A read-only copy is kept in `import_RC1.1/`.
