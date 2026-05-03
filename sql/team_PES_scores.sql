-- Top 10 most efficient team-seasons ever
SELECT
    team_name,
    season,
    ROUND(win_pct, 3)       AS win_pct,
    ROUND(cost_per_war, 0)  AS cost_per_war,
    PES,
    quadrant
FROM team_pes_scores
ORDER BY PES DESC
LIMIT 10;


-- Average PES by team across all seasons (franchise efficiency ranking)
SELECT
    team_name,
    ROUND(AVG(PES), 3)          AS avg_pes,
    ROUND(AVG(win_pct), 3)      AS avg_win_pct,
    ROUND(AVG(cost_per_war), 0) AS avg_cost_per_war,
    COUNT(*)                    AS seasons_scored
FROM team_pes_scores
WHERE PES IS NOT NULL
GROUP BY team_name
ORDER BY avg_pes DESC;


-- Quadrant breakdown by season
SELECT
    season,
    quadrant,
    COUNT(*) AS team_count
FROM team_pes_scores
GROUP BY season, quadrant
ORDER BY season, quadrant;


-- Check your weights table
SELECT * FROM pes_weights;


-- Teams that improved PES the most year over year
SELECT
    curr.team_name,
    curr.season,
    ROUND(curr.PES - prev.PES, 3)  AS pes_improvement,
    prev.quadrant                   AS prev_quadrant,
    curr.quadrant                   AS curr_quadrant
FROM team_pes_scores curr
JOIN team_pes_scores prev
    ON  curr.team_name = prev.team_name
    AND curr.season    = prev.season + 1
WHERE curr.PES IS NOT NULL
  AND prev.PES IS NOT NULL
ORDER BY pes_improvement DESC
LIMIT 10;