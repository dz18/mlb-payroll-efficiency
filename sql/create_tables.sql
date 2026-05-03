CREATE TABLE team_batting_performance (
    season      INTEGER,
    team_name   TEXT,
    team_id     TEXT,
    wins        INTEGER,
    losses      INTEGER,
    runs        INTEGER,
    wrc_plus    REAL,
    woba        REAL,
    obp         REAL,
    slg         REAL,
    sb          INTEGER,
    bb_pct      REAL,
    k_pct       REAL,
    war         REAL
);

CREATE TABLE team_pitching_performance (
    season      INTEGER,
    team_name   TEXT,
    team_id     TEXT,
    era         REAL,
    fip         REAL,
    xfip        REAL,
    xera        REAL,
    k_per_9     REAL,
    hr_per_fb   REAL,
    war         REAL
);

CREATE TABLE team_season (
    season      INTEGER,
    team_name   TEXT,
    team_id     TEXT,
    wins        INTEGER,
    losses      INTEGER,
    win_pct     REAL
);

CREATE TABLE team_payroll (
    season              INTEGER,
    team_id             TEXT,
    team_name           TEXT,
    payroll_usd         INTEGER
);

CREATE TABLE season_cutoffs (
    season   INTEGER,
    win_q33  REAL,
    win_q66  REAL,
    pay_q33  INTEGER,
    pay_q66  INTEGER
);

CREATE VIEW v_team_efficiency AS
    SELECT
        ts.team_name,
        ts.team_id,
        ts.season,

        -- Record
        ts.wins,
        ts.losses,
        ts.win_pct,

        -- Batting
        b.war                           AS batting_war,
        b.runs,
        b.wrc_plus,
        b.woba,
        b.obp,
        b.slg,
        b.sb,
        b.bb_pct,
        b.k_pct,

        -- Pitching
        pi.war                          AS pitching_war,
        pi.era,
        pi.fip,
        pi.xfip,
        pi.xera,
        pi.k_per_9,
        pi.hr_per_fb,

        -- Combined WAR
        ROUND(b.war + pi.war, 2)        AS total_war,

        -- Payroll
        pa.payroll_usd,

        -- Efficiency metrics
        ROUND(pa.payroll_usd / NULLIF(ts.wins, 0),            2) AS cost_per_win,

        ROUND(
            pa.payroll_usd / NULLIF(
                CASE 
                    WHEN (b.war + pi.war) <= 0 THEN NULL 
                    ELSE (b.war + pi.war) 
                END,
            0), 
        2) AS cost_per_war

    FROM team_season AS ts
    JOIN team_batting_performance AS b
        ON ts.team_id = b.team_id
        AND ts.season = b.season
    JOIN team_pitching_performance AS pi
        ON  ts.team_id = pi.team_id
        AND ts.season  = pi.season
    JOIN team_payroll AS pa
        ON  ts.team_id = pa.team_id
        AND ts.season  = pa.season;