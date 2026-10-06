# Context evals

```
python3 score.py     # stdlib only, about 2 seconds: scores the cached agent answers
python3 agent.py     # optional: asks the agent again (needs an agent CLI, see below)
```

Can you tell whether a context change made a data agent better before you ship it? This repo tries
it on a small synthetic warehouse for a developer-tools company (CRM accounts, sales-led contracts,
self-serve subscriptions, a daily ARR table, a stale legacy ARR snapshot, product usage by
deployment type, opportunities). Fixed seed, no real company or number.

The context is built in the layers LangChain's data team describes in
[How we built LangChain's agent-first data stack](https://www.langchain.com/blog/agent-data-stack):
dbt column descriptions, then endorsements, then workspace guides. Each layer is a version:

| version | context the agent sees |
|---|---|
| v0 | schema only |
| v1 | + weak descriptions ("The status of the account.") |
| v2 | + strong descriptions (grain, allowed values, default filters) instead of weak |
| v3 | + endorsements (what to trust, what not to) |
| v4 | + workspace guides (weekly pipeline, usage across deployment types, churned ARR, win rate) |
| v5 | + the two fixes the eval itself asked for |

14 questions, the kinds the post says marketing, product, sales and customer engineering ask, each
with a golden query. A real LLM agent (Claude Haiku through the Claude Code CLI) answers every
question under every version, three times. 252 answers, each run against the warehouse and compared
with the golden result.

## Results

| context version | correct | share |
|---|---|---|
| schema only | 16/42 | 38% |
| + weak descriptions | 18/42 | 43% |
| + strong descriptions | 34/42 | 81% |
| + endorsements | 35/42 | 83% |
| + workspace guides | 38/42 | 90% |
| + 2 fixes the eval found | 41/42 | 98% |

### 1. Weak descriptions barely move the agent; strong ones double it

The post's `account_status` example, measured. "The status of the account" took the agent from 38%
to 43%. Descriptions with grain, allowed values and a default filter took it to 81%. Five of the six
questions they fixed needed a rule, not a column name: exclude internal sandboxes, trialing isn't
paying, expansion is its own row, stage values are `closed_won` and `closed_lost`. The sixth,
partner wins, passed by luck, as the next layer showed.

### 2. Four of the five layers broke something

| change | fixed | broke |
|---|---|---|
| + weak descriptions | arr_enterprise_avg | win_rate_q3 |
| + strong descriptions | 6 questions | net_new_arr_sep |
| + endorsements | net_new_arr_sep, pipeline_week, top_usage_deployment | partner_wins_q3 |
| + workspace guides | none | net_new_arr_sep |
| + 2 fixes the eval found | net_new_arr_sep, partner_wins_q3 | none |

The total went up every time, and the total would have hidden every one of these. A question-level
diff is the thing to review on a context PR.

### 3. Every wrong answer ran cleanly

0 SQL errors in 252 answers. 70 were wrong, and 29 of those returned a confident 0 or null: the
agent filtered on a value that doesn't exist (`stage = 'Won'`, `source = 'partners'`) and got an
empty set back. Nothing in the result says it's wrong, so only a golden answer catches it.

### 4. One sample per question isn't enough

In 14 of 84 question-versions, the three samples disagreed. Two of the four "broke" lines above are
net new ARR flipping from 2/3 to 1/3. Scoring one sample per question would have reported
regressions that are noise and missed some that aren't.

## The part I got wrong

I wrote the strong descriptions and considered them done. The eval disagreed twice. I documented
the allowed values for `stage` but not for `source`, so with endorsements added the agent wrote
`source = 'partners'` three times out of three and returned 0. And no layer said where a month's
net new ARR starts: samples split between measuring from August 31 and from September 1. Both fixes
are two lines in `context/5_fixes_from_eval.yml`; v5 fixed both and broke nothing. That's the loop:
eval, read the failures, change the context, eval again.

## Files

| | |
|---|---|
| `world.py` | the warehouse: accounts, contracts, subscriptions, daily ARR, legacy snapshot, usage, opportunities |
| `context/` | the five layers: weak and strong descriptions, endorsements, workspace guides, fixes from the eval |
| `questions.py` | 14 questions with golden SQL and how each answer is compared |
| `agent.py` | asks the agent every question under every version; `AGENT_CMD` swaps in any CLI that reads stdin |
| `responses/` | the 252 SQL answers the agent wrote, cached so scoring needs no agent |
| `score.py` | runs every answer, scores it, prints the per-version table and the fixed/broke diff |

Syed Ahmed Basharat Ali · sabasharat.ali@gmail.com · basharat.net
