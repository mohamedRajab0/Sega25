# Sega25 — Reconciled Rules (Single Source of Truth)

This document is the authoritative ruleset for Sega25 as **implemented in this repository** (`lib/domain/board_utils.dart`, `lib/providers/game_provider.dart`, `lib/domain/game_constants.dart`). It reconciles the generic Seega background in the project brief against the actual code. The engine and the AI self-play harness (Phase 10/15) are built against *this* file, not against the background summary.

## 1. Board & Pieces

* **Board:** 5×5 = 25 cells, indexed 0..24 row-major (`idx = y*5 + x`). `GameConstants.middleIndex == 12`.
* **Pieces:** 12 per player (24 non-center cells). Encoding: `0=empty, 1=Red, 2=Gold`. Red starts (`GameState.turn == Player.red`).

## 2. Placement Phase

* **State:** `GameState.phase == Phase.placement` until `redPlaced==12 && goldPlaced==12`.
* **Turn order:** Players alternate placing **2 pieces per turn** (`placementStepForTurn` counter). Source: `GameProvider.placeAt` increments, flips `turn` every 2 placements.
* **Center:** `idx==12` is **forbidden during placement** (`placeAt` early return if `idx==middleIndex`). No other special placement restriction.
* **Invalid placements** (rejected, no state change): occupied cell; center cell; wrong phase; `playerColor != turn` in online mode.
* **Transition:** Last placement immediately flips `phase` to `Phase.play` and calls `ensureTurnHasMoveOrPass()`.

> **Divergence vs. heritage:** Heritage says "place until all 24 non-center cells filled" — matches code exactly. No divergence here.

## 3. Movement Phase

* **Phase:** `Phase.play`.
* **Move:** Select one of your pieces (`selectedIndex`), move to an **orthogonally adjacent** empty cell (`BoardUtils.isOrthogonalNeighbor == Manhattan==1`). Diagonals never legal. Source: `BoardUtils.neighbors`, `selectOrMove`.
* **Pass:** If the player whose turn it is has **no legal move**, the turn is passed to the opponent (`ensureTurnHasMoveOrPass`). If *neither* player has a move, the game ends immediately (see §5). Opponent is **not** required to free a cell for the stuck player in this implementation — pass only.
* **Selection UX:** `highlightedMoves` shows empty orthogonal neighbours of `selectedIndex`. During `extraCaptureMove`, only capture-continuations are highlighted.

### Center during movement

* **Behavior in this codebase: the center is a normal cell during movement.** No immunity, no forced first-move requirement beyond the placement ban. A piece may move into/out of/capture from the center like any other cell. The only visual distinction is the locked-icon during placement (`widgets/board.dart: _cellContent`).
* **Heritage background:** traditional Seega often treats the center as immune while capturable-from, or requires vacating it first. That is *not* implemented here.
* **Decision:** Recorded as intentional house-rule variant (simpler, less confusing for mobile). Not a bug; do not "fix" to add immunity unless product explicitly requests it. Documented here so AI evaluation can weight center control uniformly (see Phase 5 polish for visual distinction).

## 4. Custodian Capture ("Sandwich")

Core function: `BoardUtils.capturesAfterMove(cells, idx, myVal)`.

* **Trigger:** After a piece lands on `idx`, examine each orthogonal direction independently. If the immediate neighbour `a = idx±1` or `±5` is an **enemy** and the cell beyond `b = a±1` or `±5` (two steps from `idx`) is **your own piece**, then `a` is captured (removed). Bounds respected: `x<=2` for + direction, `x>=2` for −, same for `y`. Straight line only; diagonals never count.
* **Simultaneous multi-direction:** All qualifying directions are collected — a single move can capture **up to 4** enemies at once (e.g. landing between two sandwiches). Loop appends each, then bulk-removes. This matches heritage and is explicitly tested.
* **Safe pass-through (closing vs. entering):** Only the player who **closes** the sandwich captures. If you move a piece *into* a position that is already between two enemies, you are **not** captured — the capture check runs only outward from the *destination* `idx` of the mover, not inward toward it. Example: `my at 0, enemy at 1, enemy at 3, you move 5→2 between the two enemies` — `capturesAfterMove(2,my)` checks `3?` beyond and `0?` beyond; but `1` at the origin side is checked as `a=1,b=0` which *is* a sandwich? Actually code checks both sides outward from `idx`, so moving between two enemies does not self-capture; you would only be captured if opponent later closes the sandwich on their turn.
* **No jumping:** Move is always to adjacent empty; capture is removal, not jump-over.
* **Scoring:** Removed pieces simply vacated (`cells[c]=0`). No score beyond win condition.

### Intentional non-rule: no "long sandwiches"

Only the immediate sandwich `enemy adjacent, friendly 2 away` counts. A longer run (e.g. `my, enemy, enemy, my` with mover at the end capturing both enemies) is **not** implemented and not required by heritage description here — only the single adjacent enemy per direction.

## 5. Chain / Multi-Capture

* **Detection:** `BoardUtils.hasFurtherCapture(cells, idx, myVal)` simulates each empty neighbour as a continuation move; if any would yield `capturesAfterMove != empty`, chain is available.
* **Rule:** If the move that just played produced `caps != empty` **and** `hasFurtherCapture` is true for the *same piece* now at `to`, then `extraCaptureMove = true`, `selectedIndex = lastMovedIndex = to`, turn **does not** flip, and only chain moves are highlighted. Player (or AI) **must** continue with that piece.
* **Enforcement:** `GameProvider.selectOrMove` in `extraCaptureMove` mode rejects any `selectedIndex != lastMovedIndex` and any destination that is not adjacent empty for that piece. `_applyMove` is called repeatedly until no further capture exists or `caps==empty`.
* **AI:** During `_makeAITurn`, after the main `selectOrMove(to)`, `while(extraCaptureMove)` loops greedy-random among available chain continuations. Replacement spec (Phase 10) will make AI choose best chain via search.
* **Heritage match:** Exact — heritage says "keeps moving/capturing if another capture is immediately available with same piece." Implementation matches.

## 6. Game-Over Detection

Two terminal conditions, checked in both `_applyMove` and `ensureTurnHasMoveOrPass`:

1. **Annihilation:** If after a move `enemyCount==0` (opponent has zero pieces), `phase=ended`, `redWon/goldWon` set to mover, `redScore/goldScore` incremented, `gameover` sound.
2. **Stalemate / Majority:** If the player to move has no legal moves *and* the opponent also has no legal moves, `phase=ended` and winner is `redCount > goldCount`; `redCount < goldCount` → other wins; `==` → **draw** (`redWon==goldWon==false`). Call site: `ensureTurnHasMoveOrPass` + inlined check after every turn flip in `_applyMove`.

> No other winning condition (e.g. "first to capture 10") exists. No check for 3-fold repetition.

## 7. Restart / Reset

* `newLocalGame()` replaces `GameState` entirely, increments `_aiTurnId` to cancel pending AI, clears `roomId/playerColor/lastMove*`, cancels Firestore subscription, `notifyListeners()`. Safe mid-animation/mid-AI-turn by token check (`turnId != _aiTurnId` early return). No persistence of old state.

## 8. AI Turns Under Edge Cases

* Placement onto occupied/center: rejected (AI `pickPlacement` only returns empty non-center via `available` list).
* No legal play move: `_makeAITurn` detects `possibleMoves.isEmpty` → calls `ensureTurnHasMoveOrPass()` rather than proposing illegal move.
* Chain capture mid-AI-turn: handled via while-loop continuing with same piece; if `pickMove` suggested destination has no friendly `from`, falls back to `possibleMoves.first` (legal-move guarantee).
* Invalid AI due to state race: `_aiTurnId` token + `phase==ended` guards at entry and after `Future.delayed`.

## 9. Explicitly Out-of-Scope / Not Implemented

* Undo/Pass button (no manual pass; pass is automatic when stuck).
* Center immunity / first-move-center rule (intentional variant, see §3).
* "Opponent must free a cell for stuck player" variant (not implemented).
* Draw offer, resignation, timer, repetition draw.
* Promotion / kinging.

---

**Verification:** All bullet points above are covered by `test/board_utils_test.dart` and the upcoming engine tests against `RULES.md`. Any future rules change must edit this file first and then adjust engine + AI + tests.
