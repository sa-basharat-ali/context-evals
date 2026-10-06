# Churned ARR and win rate
Churned ARR for a period is, for each account whose churn_date falls in the period, its arr in
fct_arr_daily on the day before churn_date. Do not use contract annual_value; an account can hold
several contracts and subscriptions.
Win rate for a period = closed_won / (closed_won + closed_lost), counting opportunities by close_date
in the period.
