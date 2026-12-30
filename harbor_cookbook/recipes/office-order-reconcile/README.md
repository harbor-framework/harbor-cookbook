# office-order-reconcile

A three-way reconciliation task (orders / payments / refunds CSVs) with partial credit and distractors, written for the office-automation category.

The agent must reconcile orders against payments and refunds under a set of numbered business rules: case-insensitive email matching, time-priority when one payment could match two orders, an exception taxonomy (unmatched / partial / over-paid), and amounts rounded to two decimals with explicit intermediate precision. Nine independent checkpoints; `reward = passed / 9`.

## Why this recipe exists

Most reconciliation tasks are pass/fail on a single answer. This one is built so that a wrong-but-plausible solution scores *partially*, which is what you want for RL: the reward signal distinguishes "got the easy 6 rules right and missed the hard 3" from "got nothing."

## Distractors

The input data contains five things that look right but are wrong:

- a payment off by one cent (0.01) — fails if intermediate rounding is sloppy
- a payment from an email not present in orders — must land in the exception bucket, not be dropped
- a duplicate payment candidate — the time-priority rule decides which order it belongs to
- a malformed row (wrong column count) — must be skipped without crashing
- an already-consumed payment — must not be matched twice

A solution that ignores any of these will pass the other checkpoints and fail exactly one, which is the intended reward shape.

## Structure

```
office-order-reconcile/
├── README.md
├── task.toml              # Timeouts, resource limits, no network
├── instruction.md         # Numbered rules; each rule maps to a checkpoint
├── environment/
│   └── Dockerfile         # python:3.12-slim, stdlib only
├── tests/
│   └── test.sh            # Per-checkpoint PASS/FAIL, writes reward
└── solution/
    └── solve.sh           # Reference solution → reward 1.0
```

## Verification

- Oracle: `solve.sh` → reward **1.0**
- NOP: no solve → reward **0.0**
- Mutants: two deliberately wrong solutions each score < 1.0 (one ignores the one-cent distractor, one ignores time-priority)
- Independent LLM rubric (11 points): 11/11

## Run

```bash
harbor run -p harbor_cookbook/recipes/office-order-reconcile --agent claude-code --model anthropic/claude-sonnet-4-6
```

Python 3.12 standard library only; no network required at build or run time.
