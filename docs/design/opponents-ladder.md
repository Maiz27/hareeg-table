# Opponents tier ladder — full behavior contract

Status: Shipped (Skilled/Expert planners implemented in
`lib/cpu/classic_hareeg/skilled_cpu_move_planner.dart` and
`expert_cpu_move_planner.dart`; Beginner/Casual columns in
`priority_cpu_move_planner.dart`). This is the complete contract for what each `CpuDifficulty`
tier (Beginner / Casual / Skilled / Expert) means at runtime. Rows 1-9 are from
the Hareeg CPU research pass; rows 10-11 (Fifty offensive posture, Score-aware
risk) were added after the user flagged the missing Fifty-as-offense dimension.

All behaviors are implementable against the `CpuObservation` interface
(`docs/design/cpu-observation.md`), with discard memory coming from
`DiscardHistoryView` and meld choices from `MeldPartitionView`.

## Tier behaviors

| Decision | Beginner | Casual | Skilled | Expert |
|---|---|---|---|---|
| **1. Meld composition** | First legal partition | First legal partition; prefer 3-4 card melds on ties | Enumerate up to N partitions via `MeldPartitionEnumerator`; split runs of 5+ into 3+3 / 3+4 / 4+3 | All partitions; score by cover-surface count + future-replace-immunity − pips left in hand |
| **2. Opening fatness** | Open at first legal value | Open at first legal value; never push past `requirement + 5` | Min-open unless already benchmark owner; otherwise +0-10 over requirement | Push benchmark to 70-80 when first opener with fresh stock; min-open when 2nd/3rd opener |
| **3. Joker identity choice** | `options.first` (sorted, deterministic) | `options.first` | Pick identity whose real twin is already discarded (`DiscardHistoryView.cardSeenAt`) if available | Plus interior-slot preference in sequences; lowest cover-surface count where ambiguous |
| **4. Cover timing** | Cover whenever legal | Cover whenever legal | Hold cover if it's a sequence-end card AND own hand has 2+ adjacent ranks | Plus refuse to cover own meld if doing so opens an opposite-end cover for opponents |
| **5. Discard pick** | First legal discard | Highest-pip first | Track last 5 discards by (rank, suit) via `DiscardHistoryView`; avoid any rank an opponent took from discard in their last 3 turns | Track full pile attribution; per-opponent rank/suit "hot lists"; never discard adjacent to visible opponent run end |
| **6. Take discard vs draw stock** | Always draw stock | Take if directly forms a meld now | Plus take if it forms a 4th-card set extension or shortens hand below 8 | Plus take when stock thinning to deny pickup to next seat (anti-Fifty defence) |
| **7. Joker replacement** | Never | Replace when frees joker into a new immediate meld | Plus replace when opponent is opening-locked (denies them cover surface) | Plus delay replacement until before own finish turn to keep joker as discard-blocker |
| **8. Fifty reaction (timing)** | 45% miss chance, ~2.5s reaction | 25% miss, ~1.8s | 10% miss, ~1.1s; declines marginal Fifty in first-dealt round | 3% miss, ~0.65s; weights claim by own pip count + opponents' proximity to 31 |
| **9. Endgame mode** | None | None | When `stockCount ≤ 8`, switch to highest-pip-first discard mode | Plus stop expanding melds; greedily dump pips into existing partitions even at value loss |
| **10. Fifty offensive posture** | Reactive only; finishes round at first legal opportunity | Reactive only; will finish normally if available | Weighs the endgame bet (`FiftyHoldBet`, see below) with the risk of being caught counted 25% heavier than Expert. Outside the bet's window (unopened, or more than six cards) it goes out when it can. | Weighs the endgame bet at its temperament's own risk weight; among the bet's options it never lays a joker unless the turn goes out. Outside the bet's window it goes out when it can, and its jokers go into melds as usual (row 4's joker guard still keeps one off a cover that does not finish). |
| **11. Score-aware risk** | Plays the same regardless of any score | Plays the same regardless of any score | When `ownScore ≥ 25`: avoids high-pip discards that could land in opponent finishes; avoids meld plays leaving hand vulnerable to draw. The Fifty bet counts its own points double within six of elimination and the cost of an elimination when being caught would eliminate it. | All of Skilled, plus: when opponents are at `score ≥ 25`: refuses to discard cards that could enable Fifty against a third party (denies the bonus). The Fifty bet values a +3 that knocks out the seat before (whose discard the claim takes) as an elimination. |
| **12. Mistake permission** | Governed by `TableStrictness`, not by tier (see `table-strictness.md §7`) | — | — | — |
| **13. Material signal** (card death + development liveness) | Ignored | Applied on a stable 40% of decision positions | Always applied | Always applied |
| **14. Next-seat feed risk** | Ignored | **Not applied** | **Not applied** — Skilled keeps its own all-opponent hot-rank read (row 5) instead | Always applied |
| **15. Pickup memory depth** (ages feed-risk pickup evidence only) | none | 1 | 3 | 6 |

## Notes on rows 13-15

Rows 13-15 are the shared table-reading signals from PRD-05. The facts are
computed identically for every tier in
`lib/domain/classic_hareeg/analysis/table_reading_analysis.dart`; what the
ladder changes is **attention**, expressed as one pure value per tier in
`lib/cpu/classic_hareeg/cpu_table_reading.dart`. Planners read that policy and
never the analysis directly, so no tier can route around its own gating.

**The material signal** is card death (every physical copy of an identity
accounted for in the perspective hand, the current pile, or visible melds) plus
development liveness (whether a partial group still has a live one-card
completion). A card sitting in a group whose every completion is dead is shed
before a live card of the same pip value.

**Next-seat feed risk** asks one question per candidate discard: would giving
this card to the next active anti-clockwise seat help it. Evidence is a recent
pile pickup within the tier's memory depth, a **legal** cover extension decided
by `ClassicHareegCoverRules`, or a represented-joker replacement decided by
`ClassicHareegJokerRules`. It is Expert's edge. Skilled deliberately does not
consume it and keeps the blunter all-opponent read it has always had.

### Casual's 40% is deterministic, not random

Casual's attention is decided by an explicit **FNV-1a hash** of a serialized
key built from `seat`, `roundNumber`, `turnPhase`, `stockCount`,
`discardCount`, `tableMeldCount`, and hand size. Two properties matter, and
both are load-bearing:

- **It samples positions, not cards.** The candidate card is deliberately not
  in the key, so every candidate weighed inside one decision gets the same
  answer. A per-card gate would split a single comparison into attended and
  ignored halves, which is not a mistake a human makes.
- **It is stable across processes.** `String.hashCode`, `Object.hash`, and
  `Object.hashAll` are banned as the decision source because none of them is
  contracted to return the same value in another process or under another SDK,
  and a sampling rule that drifts between runs breaks replay and tests.

Do not "fix" this into a `Random`. The whole point is that the same position
always produces the same lapse.

## Notes on rows 10-11

**Fifty offensive posture** is the endgame bet
(`lib/cpu/classic_hareeg/fifty_hold_bet.dart`). It runs for an opened seat in
its action phase with at most six cards and no pending discard, and weighs
every way to end the turn: go out, keep cards to wait for a Fifty, or shed
down to fewer cards. It decides what to lay and whether to go out; the tier's
own discard ranking still picks the card thrown.

- Each option is weighed over one rotation, until the seat's next turn,
  because it is weighed again then: a hand still shaped to go out can go out
  next turn, so holding it costs only the chance someone else goes out first.
- Odds come from outs: the unseen cards (stock plus other hands) that would
  make a Fifty if the seat before throws them, or a normal finish if drawn.
  A card that covers a table meld is never thrown, so it is never a Fifty
  out. A Fifty needs three kept cards, or two with a chain starter (a joker
  or a kept cover).
- The chance of being caught comes from each other seat's card count (a
  rough per-turn go-out rate, near zero for an unopened seat). If the stock
  runs out before the seat's next turn the round is drawn, so nothing is
  worth waiting for.
- A Fifty pays −3 (−1 in the first dealt round, so there is never a reason to
  hold there) and +3 on the seat before. Being caught costs a point per kept
  card, plus the cost of an elimination when that pushes the seat out.

**Temperament.** Each CPU seat plays the whole match as cautious, balanced or
daring, picked from the match seed (`CpuTemperament.forSeat`), so the same
seed replays the same way. The temperament multiplies the cost of being
caught (1.5, 1, 0.5), and a cautious seat that could go out never keeps cards
it could be eliminated holding. A match restored past its first round from a
save that predates match seeds plays every seat balanced. The coach weighs
the player's hand at balanced.

**Score-aware risk** depends on:
- `CpuObservation.ownScore` and `CpuObservation.eliminationThreshold`
- `CpuObservation.scoreFor(opponent)` for each opponent
- `CpuObservation.discardHistory` joined with `tableMeldsFor(seat)` to detect "live" cards in opponents' hands

Both behaviors are testable in isolation against `FakeCpuObservation` per the
CpuObservation test surface design.

## Round reset votes

A CPU agrees to a round reset, or asks for one, when it would rather have a new
hand (`CpuRoundReset`). It reads only its own hand and public facts, and table
strictness plays no part.

- **Beginner** compares the melds it could lay now with the opening requirement
  and keeps only an outstanding hand (125% of it), so it nearly always agrees.
- **Casual** makes the same comparison but keeps a hand from 80%.
- **Skilled** weighs that opening progress equally with how many cards are
  working toward a finish, and keeps about two deals in five.
- **Expert** weighs the hand the same way with a slightly lower line, and reads
  the scores. A seat within one full hand (14 points) of elimination drops a
  doubtful hand sooner, and refuses more often when the seat asking is the one
  in danger.

Temperament moves the line a little for close calls: cautious seats take the
new hand, daring seats play on.

## Implementation slotting

Rows 1-9: split across `PriorityCpuMovePlanner` (Beginner/Casual columns) and
`SkilledCpuMovePlanner` / `ExpertCpuMovePlanner` (right two columns).

Row 1's split reaches the table only because a CPU meld action names its
melds (`play-meld:a,b,c|d,e,f`): the rules engine reads a plain selection as
one meld whenever it makes one, which once joined a planned 6–9 + 10–K back
into a single run with two open ends instead of four. Beginner takes the
engine's offered melds, so it can still open with a long run whole.

Rows 10-11: implemented in the Skilled and Expert planners. No new
infrastructure was needed beyond what `CpuObservation` already exposes.

Row 12: enforced through `TableStrictness` (`cpuMistakesAllowed` on
`StrictnessRuleProfile`), not the difficulty tier.
