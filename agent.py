"""python3 agent.py  -- asks a real LLM agent every question under every context version and caches
the SQL it writes in responses/. Needs an agent command; the default is Claude Code's CLI on Haiku:
    AGENT_CMD="claude -p --model haiku"   (any command that reads a prompt on stdin and prints text)
Re-running only fills what's missing. score.py needs no agent and no network."""
import concurrent.futures as cf
import os
import pathlib
import re
import shlex
import sqlite3
import subprocess

import world
from questions import Q

ROOT = pathlib.Path(__file__).parent
CMD = shlex.split(os.environ.get("AGENT_CMD", "claude -p --model haiku --strict-mcp-config "
                                 "--disallowedTools Bash,Edit,Write,Read,WebFetch,WebSearch,Glob,Grep,Task"))
SAMPLES = int(os.environ.get("SAMPLES", "3"))


def schema():
    db = world.build(":memory:")
    return "\n".join(r[0] + ";" for r in db.execute("select sql from sqlite_master where type = 'table'"))


def versions():
    c = ROOT / "context"
    guides = "\n\n".join(p.read_text() for p in sorted((c / "4_guides").glob("*.md")))
    s = "## Schema\n" + schema()
    weak = "\n\n## Column descriptions\n" + (c / "1_descriptions_weak.yml").read_text()
    strong = "\n\n## Column descriptions\n" + (c / "2_descriptions_strong.yml").read_text()
    endo = "\n\n## Endorsements\n" + (c / "3_endorsements.yml").read_text()
    guide = "\n\n## Workspace guides\n" + guides
    fixes = "\n\n## Additions after the first eval run\n" + (c / "5_fixes_from_eval.yml").read_text()
    return {"v0_schema": s, "v1_weak": s + weak, "v2_strong": s + strong,
            "v3_endorsed": s + strong + endo, "v4_guides": s + strong + endo + guide,
            "v5_fixed": s + strong + endo + guide + fixes}


PROMPT = """You are the data agent for a developer-tools company. Answer the question by writing ONE SQLite
query against the warehouse described below. Today is 2026-09-30. Reply with the SQL only: no prose,
no markdown fences.

{context}

Question: {question}
"""


def ask(version, ctx, qid, question, k):
    out = ROOT / "responses" / version / f"{qid}__{k}.sql"
    if out.exists():
        return
    out.parent.mkdir(parents=True, exist_ok=True)
    r = subprocess.run(CMD, input=PROMPT.format(context=ctx, question=question), capture_output=True,
                       text=True, timeout=180, cwd="/tmp")
    sql = re.sub(r"^```(?:sql)?|```$", "", r.stdout.strip(), flags=re.M).strip()
    out.write_text(sql + "\n")


if __name__ == "__main__":
    jobs = [(v, ctx, qid, q, k) for v, ctx in versions().items() for qid, _, q, _ in Q for k in range(SAMPLES)]
    with cf.ThreadPoolExecutor(int(os.environ.get("PARALLEL", "6"))) as ex:
        futs = {ex.submit(ask, *j): j for j in jobs}
        for i, f in enumerate(cf.as_completed(futs), 1):
            if f.exception():
                print("failed:", futs[f][0], futs[f][2], type(f.exception()).__name__)
            if i % 25 == 0:
                print(f"{i}/{len(jobs)}")
    print("done")
