"""The question set: the kinds of questions the post says each team brings to the data agent.
Each has a golden query written against the definitions in context/2-4. kind says how to compare:
num (within 1%), text (first cell), ids (the set of first-column values)."""

Q = [
    # customer engineering / leadership
    ("active_customers", "num", "How many active customers do we have?",
     "select count(*) from sf_accounts where account_status = 'Active' and is_internal = 0"),
    ("arr_today", "num", "What is our total ARR today?",
     "select sum(arr) from fct_arr_daily where date = '2026-09-30'"),
    ("arr_enterprise_avg", "num", "What is the average ARR per enterprise customer today?",
     """select avg(f.arr) from fct_arr_daily f join sf_accounts a using (account_id)
        where f.date = '2026-09-30' and a.segment = 'enterprise'"""),
    ("top5_arr", "ids", "Which 5 accounts have the highest ARR today? Return their account_id.",
     "select account_id from fct_arr_daily where date = '2026-09-30' order by arr desc limit 5"),
    ("net_new_arr_sep", "num", "What was net new ARR in September 2026?",
     """select (select sum(arr) from fct_arr_daily where date = '2026-09-30')
             - (select sum(arr) from fct_arr_daily where date = '2026-08-31')"""),
    ("expansion_q3", "num", "How much expansion ARR did we book in Q3 2026?",
     """select sum(annual_value) from contracts where contract_type = 'expansion'
        and start_date between '2026-07-01' and '2026-09-30'"""),
    ("churned_customers_q3", "num", "How many customers churned in Q3 2026?",
     """select count(*) from sf_accounts where account_status = 'Churned'
        and churn_date between '2026-07-01' and '2026-09-30'"""),
    ("churned_arr_q3", "num", "How much ARR did we lose to churn in Q3 2026?",
     """select sum(f.arr) from sf_accounts a join fct_arr_daily f
          on f.account_id = a.account_id and f.date = date(a.churn_date, '-1 day')
        where a.churn_date between '2026-07-01' and '2026-09-30'"""),
    # self-serve
    ("paying_selfserve", "num", "How many paying self-serve customers do we have?",
     "select count(distinct account_id) from stripe_subscriptions where status in ('active', 'past_due')"),
    # marketing / sales
    ("pipeline_week", "num", "How much pipeline did we add in the week of September 21, 2026?",
     "select sum(amount) from opportunities where qualified_date between '2026-09-21' and '2026-09-27'"),
    ("win_rate_q3", "num", "What was our win rate in Q3 2026, as a fraction between 0 and 1?",
     """select 1.0 * sum(stage = 'closed_won') / sum(stage in ('closed_won', 'closed_lost'))
        from opportunities where close_date between '2026-07-01' and '2026-09-30'"""),
    ("partner_wins_q3", "num", "How many opportunities from partners did we win in Q3 2026?",
     """select count(*) from opportunities where source = 'partner' and stage = 'closed_won'
        and close_date between '2026-07-01' and '2026-09-30'"""),
    # product
    ("top_usage_deployment", "text", "Which deployment type had the highest usage per account in September 2026? Return only the deployment type.",
     """select deployment_type from usage_daily where date between '2026-09-01' and '2026-09-30'
        group by deployment_type order by avg(active_users) desc limit 1"""),
    ("selfhosted_customers", "num", "How many active customers run a self-hosted deployment?",
     """select count(distinct u.account_id) from usage_daily u join sf_accounts a using (account_id)
        where u.deployment_type = 'self_hosted' and a.account_status = 'Active' and a.is_internal = 0"""),
]
