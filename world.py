"""A synthetic warehouse for a developer-tools company with a sales-led and a self-serve motion.

Accounts live in the CRM, enterprise contracts sit next to self-serve subscriptions, product usage
arrives per deployment type, and the data team publishes a daily ARR table. An older monthly ARR
snapshot is still in the warehouse; it stopped updating in March.

Fixed seed. No real company, customer or number.
"""
import random
import sqlite3
from datetime import date, timedelta

SEED = 2022  # the autumn agent frameworks went from demos to dependencies
TODAY = date(2026, 9, 30)
START = date(2026, 6, 1)


def build(path):
    rng = random.Random(SEED)
    db = sqlite3.connect(path)
    db.executescript("""
    drop table if exists sf_accounts; drop table if exists contracts; drop table if exists stripe_subscriptions;
    drop table if exists fct_arr_daily; drop table if exists arr_snapshot_legacy; drop table if exists usage_daily;
    drop table if exists opportunities;
    create table sf_accounts (account_id integer primary key, account_name text, account_status text,
        segment text, is_internal integer, created_date text, churn_date text);
    create table contracts (contract_id integer primary key, account_id integer, contract_type text,
        start_date text, end_date text, annual_value real);
    create table stripe_subscriptions (subscription_id integer primary key, account_id integer, plan text,
        status text, mrr real, started_at text, canceled_at text);
    create table fct_arr_daily (date text, account_id integer, arr real, primary key (date, account_id));
    create table arr_snapshot_legacy (month text, account_id integer, arr real);
    create table usage_daily (date text, account_id integer, deployment_type text, traces integer, active_users integer);
    create table opportunities (opportunity_id integer primary key, account_id integer, source text, stage text,
        amount real, created_date text, qualified_date text, close_date text);
    """)

    accounts, contracts, subs, opps = [], [], [], []
    cid = sid = oid = 0
    for a in range(1, 1501):
        internal = 1 if a % 97 == 0 else 0  # sandboxes the company's own teams opened
        seg = rng.choices(["enterprise", "mid-market", "startup"], [0.18, 0.32, 0.50])[0]
        created = date(2023, 1, 1) + timedelta(days=rng.randint(0, 1300))
        r = rng.random()
        status = "Active" if r < 0.55 or internal else ("Churned" if r < 0.72 else "Prospect")
        churn = None
        if status == "Churned":
            churn = date(2025, 6, 1) + timedelta(days=rng.randint(0, 486))
            if churn > TODAY:
                churn = TODAY - timedelta(days=rng.randint(1, 30))
        accounts.append((a, f"Account {a:04d}" if not internal else f"Internal sandbox {a:04d}", status, seg,
                         internal, created.isoformat(), churn.isoformat() if churn else None))
        # sales-led contracts for enterprise and some mid-market; self-serve subscriptions otherwise
        sales_led = seg == "enterprise" or (seg == "mid-market" and rng.random() < 0.5)
        if status in ("Active", "Churned") and sales_led and not internal:
            base = {"enterprise": 180000, "mid-market": 60000}[seg] * rng.uniform(0.4, 2.2)
            s = max(created, date(2024, 1, 1)) + timedelta(days=rng.randint(0, 200))
            kind = "new"
            while s < TODAY:
                e = s + timedelta(days=365)
                if churn and s >= churn:
                    break
                if churn and e > churn:
                    e = churn
                cid += 1
                contracts.append((cid, a, kind, s.isoformat(), e.isoformat(), round(base, -2)))
                if rng.random() < 0.3 and e > s + timedelta(days=120):  # mid-term expansion
                    xs = s + timedelta(days=rng.randint(60, 300))
                    if xs < e and xs < TODAY:
                        cid += 1
                        contracts.append((cid, a, "expansion", xs.isoformat(), e.isoformat(), round(base * rng.uniform(0.15, 0.6), -2)))
                s, kind, base = e, "renewal", base * rng.uniform(0.95, 1.3)
        elif status in ("Active", "Churned") and not internal:
            sid += 1
            plan = rng.choices(["plus", "startup", "enterprise-selfserve"], [0.6, 0.3, 0.1])[0]
            mrr = {"plus": 39, "startup": 250, "enterprise-selfserve": 1200}[plan] * rng.randint(1, 12)
            st = "canceled" if status == "Churned" else rng.choices(["active", "past_due", "trialing"], [0.82, 0.06, 0.12])[0]
            subs.append((sid, a, plan, st, float(mrr), created.isoformat(), churn.isoformat() if churn else None))
        # opportunities across the last two quarters
        for _ in range(rng.choice([0, 0, 1, 1, 2])):
            oid += 1
            cr = START - timedelta(days=60) + timedelta(days=rng.randint(0, 180))
            if cr > TODAY:
                cr = TODAY - timedelta(days=3)
            q = cr + timedelta(days=rng.randint(3, 30)) if rng.random() < 0.55 else None
            if q and q > TODAY:
                q = None
            stage, close = "discovery", None
            if q:
                stage = rng.choices(["qualified", "proposal", "closed_won", "closed_lost"], [0.3, 0.2, 0.25, 0.25])[0]
                if stage.startswith("closed"):
                    close = q + timedelta(days=rng.randint(10, 70))
                    if close > TODAY:
                        stage, close = "proposal", None
            opps.append((oid, a, rng.choice(["inbound", "outbound", "event", "partner"]), stage,
                         round(rng.uniform(15000, 250000), -2), cr.isoformat(), q.isoformat() if q else None,
                         close.isoformat() if close else None))

    # an account on a trial hasn't paid yet: the CRM keeps it a prospect
    trial = {s[1] for s in subs if s[3] == "trialing"}
    accounts = [a[:2] + ("Prospect" if a[0] in trial else a[2],) + a[3:] for a in accounts]
    db.executemany("insert into sf_accounts values (?,?,?,?,?,?,?)", accounts)
    db.executemany("insert into contracts values (?,?,?,?,?,?)", contracts)
    db.executemany("insert into stripe_subscriptions values (?,?,?,?,?,?,?)", subs)
    db.executemany("insert into opportunities values (?,?,?,?,?,?,?,?)", opps)

    # the published ARR table: contracts in force + 12x MRR of paying subscriptions (trialing isn't paying)
    sub_by_acct = {s[1]: s for s in subs}
    con_by_acct = {}
    for c in contracts:
        con_by_acct.setdefault(c[1], []).append(c)
    rows, legacy = [], []
    d = START
    while d <= TODAY:
        ds = d.isoformat()
        for a in range(1, 1501):
            arr = sum(c[5] for c in con_by_acct.get(a, []) if c[3] <= ds < c[4])
            s = sub_by_acct.get(a)
            if s and s[3] in ("active", "past_due") and s[5] <= ds:
                arr += s[4] * 12
            if arr:
                rows.append((ds, a, round(arr, 2)))
        d += timedelta(days=1)
    db.executemany("insert into fct_arr_daily values (?,?,?)", rows)
    # the legacy snapshot froze at March: plausible numbers, wrong month
    for m in ["2026-01-01", "2026-02-01", "2026-03-01"]:
        for a in range(1, 1501):
            arr = sum(c[5] for c in con_by_acct.get(a, []) if c[3] <= m < c[4])
            s = sub_by_acct.get(a)
            if s and s[3] != "canceled" and s[5] <= m:  # it also counted trials
                arr += s[4] * 12
            if arr:
                legacy.append((m[:7], a, round(arr, 2)))
    db.executemany("insert into arr_snapshot_legacy values (?,?,?)", legacy)

    # usage: self-hosted deployments don't send traces, only a licence heartbeat with active users
    use = []
    live = [a for a in accounts if a[2] == "Active"]
    dep = {a[0]: rng.choices(["cloud", "hybrid", "self_hosted"], [0.6, 0.15, 0.25] if a[3] == "enterprise" else [0.85, 0.1, 0.05])[0]
           for a in live}
    size = {a[0]: {"enterprise": 120, "mid-market": 30, "startup": 6}[a[3]] * rng.uniform(0.3, 2.5) for a in live}
    d = START
    while d <= TODAY:
        for a in live:
            if d.weekday() >= 5 and rng.random() < 0.6:
                continue
            u = max(1, int(size[a[0]] * rng.uniform(0.6, 1.1)))
            t = 0 if dep[a[0]] == "self_hosted" else int(u * rng.uniform(200, 900))
            use.append((d.isoformat(), a[0], dep[a[0]], t, u))
        d += timedelta(days=1)
    db.executemany("insert into usage_daily values (?,?,?,?,?)", use)
    db.commit()
    return db


if __name__ == "__main__":
    import sys
    db = build(sys.argv[1] if len(sys.argv) > 1 else "warehouse.db")
    for t in ["sf_accounts", "contracts", "stripe_subscriptions", "fct_arr_daily", "arr_snapshot_legacy", "usage_daily", "opportunities"]:
        print(t, db.execute(f"select count(*) from {t}").fetchone()[0])
