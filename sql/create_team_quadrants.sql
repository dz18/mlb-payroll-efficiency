CREATE VIEW v_team_quadrants AS
SELECT
    e.season,
    e.team_name,
    e.team_id,

    -- Win Tier
    CASE
        WHEN e.win_pct >= c.win_q66 THEN 'High'
        WHEN e.win_pct >= c.win_q33 THEN 'Mid'
        ELSE 'Low'
    END AS win_tier,

    -- Pay Tier
    CASE
        WHEN e.payroll_usd >= c.pay_q66 THEN 'High'
        WHEN e.payroll_usd >= c.pay_q33 THEN 'Mid'
        ELSE 'Low'
    END AS pay_tier,

        -- Quadrant label
    CASE
        WHEN e.win_pct >= c.win_q66 AND e.payroll_usd <  c.pay_q33 THEN 'Hidden Gem'
        WHEN e.win_pct >= c.win_q66 AND e.payroll_usd <  c.pay_q66 THEN 'Efficient'
        WHEN e.win_pct >= c.win_q66 AND e.payroll_usd >= c.pay_q66 THEN 'Premium'
        WHEN e.win_pct >= c.win_q33 AND e.payroll_usd <  c.pay_q33 THEN 'Decent Value'
        WHEN e.win_pct >= c.win_q33 AND e.payroll_usd <  c.pay_q66 THEN 'Average'
        WHEN e.win_pct >= c.win_q33 AND e.payroll_usd >= c.pay_q66 THEN 'Overpaying'
        WHEN e.win_pct <  c.win_q33 AND e.payroll_usd <  c.pay_q33 THEN 'Rebuilding'
        WHEN e.win_pct <  c.win_q33 AND e.payroll_usd <  c.pay_q66 THEN 'Bad Value'
        WHEN e.win_pct <  c.win_q33 AND e.payroll_usd >= c.pay_q66 THEN 'Payroll Disaster'
        ELSE 'Unknown'
    END AS quadrant

FROM v_team_efficiency AS e
JOIN season_cutoffs AS c ON e.season = c.season;


