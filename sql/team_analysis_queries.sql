-- Q1: Cost-per-win by team and season
SELECT team_name, season, wins, payroll_usd, cost_per_win
FROM v_team_efficiency
ORDER BY season, cost_per_win ASC;

-- Q2: Most efficient teams overall (2021 - 2025)
SELECT
    team_name,
    AVG(cost_per_win)   AS avg_cost_per_win,
    AVG(cost_per_war)   AS avg_cost_per_war,
    SUM(wins)           AS total_wins
FROM v_team_efficiency
GROUP BY team_name
ORDER BY avg_cost_per_war ASC;

-- Q3: Year-over-year payroll change vs win change
SELECT 
    curr.team_name,
    curr.season,
    curr.wins AS wins_curr,
    prev.wins AS wins_prev,
    curr.wins - prev.wins AS win_delta,
    curr.payroll_usd - prev.payroll_usd AS payroll_delta
FROM v_team_efficiency AS curr
JOIN v_team_efficiency AS prev
    ON curr.team_name = prev.team_name
    AND curr.season = (prev.season + 1)
ORDER BY curr.season, win_delta DESC;

-- Q4: Flag high-spend, low-performance teams ("Bad Value")
SELECT team_name, season, payroll_usd, wins, cost_per_win
FROM v_team_efficiency
WHERE
    payroll_usd > (SELECT AVG(payroll_usd) FROM v_team_efficiency)
    AND wins < (SELECT AVG(wins) FROM v_team_efficiency)
ORDER BY cost_per_win DESC;