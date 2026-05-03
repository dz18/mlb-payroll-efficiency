# MLB Payroll Efficiency Analysis (2021–2025)

An end-to-end data analysis project measuring how effectively MLB teams convert payroll spending into on-field performance. The analysis spans five seasons (2021–2025), covering all 30 teams.

#### Tools used

---

## Objective

Determine which MLB teams get the most value out of their payroll by building a **Payroll Efficiency Score (PES)** that blends win percentage, cost-per-win, and cost-per-WAR — then segment every team-season into a labeled performance quadrant.

---

## Key Questions

- Which teams consistently win cheaply (Moneyball Elite)?
- Which high-spend teams underperform relative to payroll (Payroll Disasters)?
- Does higher payroll actually correlate with more wins? (Spoiler: r = 0.393)
- How do year-over-year payroll changes relate to win changes?

---

## Data Sources

| Dataset | Source | Coverage |
|---|---|---|
| Team batting stats | FanGraphs | 2021–2025 |
| Team pitching stats | FanGraphs | 2021–2025 |
| Win/loss records | Baseball Reference (scraped) | 2021–2025 |
| Team payrolls | Spotrac (scraped) | 2021–2025 |

Raw batting and pitching CSVs live in [data/raw/](data/raw/). Payroll and record data were collected via the notebooks in [data/gather/](data/gather/).

---

## Project Structure

```
mlb-payroll-efficiency/
├── data/
│   ├── raw/                   # Per-season batting & pitching CSVs from FanGraphs
│   ├── gather/                # Scraping notebooks for payroll and W/L records
│   ├── processed/             # Cleaned CSVs and final efficiency scores
│   └── databases/
│       └── mlb_efficiency.db  # SQLite database with all tables and views
├── python/
│   ├── 01_clean_data.ipynb    # Merge raw sources, normalize team names, export CSVs
│   ├── 02_load_csv_in_sql.ipynb  # Load processed CSVs into SQLite
│   ├── 03_team_efficiency_score.ipynb # Compute PES, tiers, and quadrant labels
│   ├── 04_plots_and_graphs.ipynb # 
│   └── 05_analysis_scores.ipynb  # SQL-driven analysis and visualizations
├── sql/
│   ├── create_tables.sql   # Schema: 4 tables + v_team_efficiency view
│   ├── team_analysis_queries.sql   # 4 analytical SQL queries
│   ├── create_team_quadrants.sql   # Classify team's performance based on quadrant
│   ├── team_PES_scores.sql   # PES score analysis queries
├── visuals/                   # Saved chart outputs
├── excel/                     # Excel exports for stakeholder sharing
└── powerbi/                   # Power BI report files
```

---

## Methodology

### 1. Data Cleaning (`01_clean_data.ipynb`)

- Load per-season batting and pitching CSVs, standardize team abbreviations (e.g. `WSN → WSH`, `OAK → ATH`)
- Merge with payroll and W/L records using a `team_id` lookup map
- Select relevant metrics for batting (wRC+, wOBA, OBP, SLG, WAR, etc.) and pitching (ERA, FIP, xERA, K/9, WAR, etc.)
    - These metrics will be used to determine what what statistics teams should invest in to win more games

### 2. SQL Database (`02_load_csv_in_sql.ipynb` + `sql/create_tables.sql`)

Four normalized tables loaded into SQLite (saved into ```data/databases/mlb_efficiency.db```):

| Table | Description |
|---|---|
| `team_batting_performance` | Offensive metrics per team-season |
| `team_pitching_performance` | Pitching metrics per team-season |
| `team_season` | Wins, losses, win% per team-season |
| `team_payroll` | Total payroll per team-season |

A single view, `v_team_efficiency`, joins all four tables and pre-computes:
- `cost_per_win` = payroll / wins
- `cost_per_war` = payroll / total WAR (handles negative WAR via `NULLIF`)
- `total_war` = batting WAR + pitching WAR

### 3. Efficiency Score (`03_efficiency_score.ipynb`)

Each metric is z-scored within season so teams are compared only to their peers that year:

| Component | Direction | Weight |
|---|---|---|
| `win_pct_z` | Higher = better | 0.500 |
| `cost_per_war_z` | Lower cost = better (inverted) | 0.457 |
| `cost_per_win_z` | Lower cost = better (inverted) | 0.043 |

**PES** = weighted average of the three z-scores (range roughly −2 to +2).

#### Weight Justification

Weights are derived from Pearson correlation with win percentage so that more predictive metrics carry more influence.

```03_efficiency_score.ipynb```
```
metrics = ['cost_per_war', 'cost_per_win']

correlations = {}
for col in metrics:
    # Drop NaNs for that pair
    temp = df[['win_pct', col]].dropna()
    r, p = stats.pearsonr(
        temp['win_pct'], 
        temp[col]
    )

    correlations[col] = {'r': round(r, 2), 'p': round(p, 4)}

print(pd.DataFrame(correlations).T)
```

|Metric|correlation (r)| p-value|
|---|---|---|
|cost_per_war|-0.53|0.0000|
|cost_per_win |-0.05|0.5396|

##### Key Findings:
- Teams that spend less per unit of player value (WAR) tend to win more games. This relationship holds consistent over 5 seasons and justifies ```cost_per_war_z``` holding majority of the efficiency weight in the PES model.
- ```cost_per_win``` shows no significant relationship with win percentage.
- ```win_pct_z``` is anchored at 0.50 as the primary outcome signal

### 4. Quadrant Classification

Teams are bucketed into a 3×3 matrix using season-level 33rd/66th percentile cutoffs on payroll and win percentage:

| Quadrant | Label |
|---|---|
| High wins / Low payroll | Hidden Gem |
| High wins / Mid payroll | Efficient |
| High wins / High payroll | Premium |
| Mid wins / Low payroll | Decent Value |
| Mid wins / Mid payroll | Average |
| Mid wins / High payroll | Overpaying |
| Low wins / Low payroll | Rebuilding |
| Low wins / Mid payroll | Bad Value |
| Low wins / High payroll | Payroll Disaster |

### 5. Analysis (`python/04_analysis_scores.ipynb + sql/analysis_queries.sql`)

Four SQL queries answer the core business questions:

1. **Cost-per-win by team and season** — ranked cheapest to most expensive
2. **Most efficient teams 2021–2025** — TBR, CLE, MIL lead in avg cost-per-WAR
3. **YoY payroll vs win delta** — does spending more actually buy wins?
4. **Bad value flag** — above-average payroll + below-average wins

---

## Notable Findings

- **Payroll vs Wins correlation: r = 0.393** — payroll explains less than 16% of win variance; roster construction matters far more than spending.
- **Tampa Bay Rays** rank #1 in avg cost-per-WAR and cost-per-win across all five seasons despite never cracking the top-5 in payroll.
- **Colorado Rockies** are the most consistent Payroll Disaster quadrant occupant — high spend relative to market, worst WAR efficiency (avg cost-per-WAR ~$14.8M).
- **Los Angeles Dodgers** dominate in total wins (508 over 5 seasons) while maintaining below-median cost-per-win, qualifying as Big Market Dominators rather than inefficient spenders.
- The **Chicago White Sox 2024** season (41 wins, $165M payroll) is the single worst cost-per-WAR outlier in the dataset.

---

## How to Reproduce

```bash
# 1. Create and activate virtual environment
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate

# 2. Install dependencies
pip install pandas scipy matplotlib jupyter

# 3. Run notebooks in order
jupyter notebook python/01_clean_data.ipynb
jupyter notebook python/02_load_csv_in_sql.ipynb
jupyter notebook python/03_efficiency_score.ipynb
jupyter notebook python/04_analysis_scores.ipynb
```

Raw data files must be present in `data/raw/` before running notebook 01. Payroll and records CSVs in `data/processed/` are included in the repo.

---

## Tools & Stack

- **Python 3.10** — pandas, scipy, matplotlib
- **SQLite** — via Python's `sqlite3` module
- **Jupyter Notebooks**
- **Power BI** — dashboard reporting
- **Excel** — stakeholder-facing exports
