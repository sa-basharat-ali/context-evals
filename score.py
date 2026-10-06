"""python3 score.py  -- stdlib only, under a second. Runs every cached agent answer against the
warehouse, compares it with the golden answer, and prints each context version's score and a
PR-style diff of what each context change fixed and broke."""
import pathlib
import sqlite3
from collections import defaultdict

import world
from questions import Q

ROOT = pathlib.Path(__file__).parent
VERSIONS = ["v0_schema", "v1_weak", "v2_strong", "v3_endorsed", "v4_guides", "v5_fixed"]
LABEL = {"v0_schema": "schema only", "v1_weak": "+ weak descriptions", "v2_strong": "+ strong descriptions",
         "v3_endorsed": "+ endorsements", "v4_guides": "+ workspace guides", "v5_fixed": "+ 2 fixes the eval found"}
db = world.build(":memory:")


def answer(sql):
    try:
        return db.execute(sql).fetchall(), None
    except sqlite3.Error as e:
        return None, str(e).split("\n")[0][:60]


def correct(kind, got, gold):
    if not got:
        return False
    if kind == "ids":
        return {str(r[0]) for r in got} == {str(r[0]) for r in gold}
    if kind == "text":
        return str(got[0][0]).strip().lower() == str(gold[0][0]).lower()
    nums = [v for v in got[0] if isinstance(v, (int, float))]
    if not nums or len(got) != 1:
        return False
    g = gold[0][0]
    return abs(nums[-1] - g) <= max(abs(g) * 0.01, 1e-9)


res = defaultdict(dict)  # res[version][qid] = list of (ok, error)
for v in VERSIONS:
    for qid, kind, _, gold_sql in Q:
        gold, _ = answer(gold_sql)
        runs = []
        for f in sorted((ROOT / "responses" / v).glob(f"{qid}__*.sql")):
            got, err = answer(f.read_text())
            runs.append((correct(kind, got, gold), err))
        res[v][qid] = runs

n_samples = len(next(iter(res["v0_schema"].values())))
print("=" * 86)
print(f"Context evals: {len(Q)} questions x {len(VERSIONS)} context versions x {n_samples} samples, scored against golden SQL")
print("=" * 86)
print(f"\n{'context version':<26}{'correct':>10}{'share':>8}   {'SQL errors':>10}")
for v in VERSIONS:
    ok = sum(r[0] for runs in res[v].values() for r in runs)
    tot = sum(len(runs) for runs in res[v].values())
    errs = sum(r[1] is not None for runs in res[v].values() for r in runs)
    print(f"{LABEL[v]:<26}{ok:>6}/{tot:<3}{ok / tot * 100:>7.0f}%   {errs:>10}")

print("\nper question (correct out of 3), each column adds one context layer")
print(f"{'question':<24}" + "".join(f"{v.split('_')[0]:>6}" for v in VERSIONS))
for qid, *_ in Q:
    print(f"{qid:<24}" + "".join(f"{sum(r[0] for r in res[v][qid]):>6}" for v in VERSIONS))

print("\nwhat each context change did (a question counts as passing when the majority of samples pass)")
passing = {v: {qid for qid, runs in res[v].items() if sum(r[0] for r in runs) * 2 > len(runs)} for v in VERSIONS}
for a, b in zip(VERSIONS, VERSIONS[1:]):
    fixed, broke = sorted(passing[b] - passing[a]), sorted(passing[a] - passing[b])
    print(f"  {LABEL[b]:<24} fixed {len(fixed)}: {', '.join(fixed) or '-'}")
    print(f"  {'':<24} broke {len(broke)}: {', '.join(broke) or '-'}")
flaky = [(v, qid) for v in VERSIONS for qid, runs in res[v].items() if 0 < sum(r[0] for r in runs) < len(runs)]
print(f"\nflaky (samples disagree): {len(flaky)} of {len(VERSIONS) * len(Q)} question-versions")
