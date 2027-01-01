# Netflix Movies and TV Shows Analytics

An end-to-end data analytics project on the Netflix catalogue using Excel, Python, MySQL and Power BI.

![Content Overview dashboard](images/dashboard_overview.png)

## Problem statement
A (hypothetical) content strategy team needs a clear view of the catalogue: its mix, origins, genres, audience ratings and growth.

## Key findings
| Finding | Evidence |
| --- | --- |
| Movies dominate | 69.6% Movies, 30.4% TV Shows |
| Yearly additions stopped rising | 2,015 in 2019 and 1,879 in 2020 (down 6.7%) |
| Supply is concentrated | United States appears on 46.3% of titles that list a country, India on 13.1% |
| Country mix differs | India is 92.0% Movies; South Korea is 73.6% TV Shows |
| Adult content leads | 45.5% of titles are rated TV-MA, R or NC-17 |
| Most shows are short | 67.0% of TV Shows have one season |

Figures use the cleaned data (8,803 titles). Additions run to 25 September 2021.

## Demo

https://github.com/user-attachments/assets/05068d0f-674e-4a3b-93ec-308f0674c911

## Dashboard
- **Content Overview:** six KPIs, type mix, additions and releases by year, top countries, genres and ratings.
- **Content Deep Dive:** country mix, directors, actors, movie duration, TV seasons, audience ratings and genre trend.
- **Interactivity:** four synced slicers, cross-filtering, a custom tooltip and drill-through to country details.

![Content Deep Dive dashboard](images/dashboard_deep_dive.png)
![Country drill-through](images/dashboard_drillthrough.png)

## Tools
| Stage | Tool |
| --- | --- |
| Initial inspection | Excel (Power Query) |
| Cleaning | Python, Pandas |
| Exploratory analysis | Matplotlib, Seaborn |
| Business queries (28) | MySQL |
| Dashboard | Power BI, DAX |

## Data
Source: [Netflix Movies and TV Shows on Kaggle](https://www.kaggle.com/datasets/shivamb/netflix-shows) (8,807 rows, 12 columns).

Main cleaning steps:
- Moved 3 durations that were entered in the `rating` column.
- Removed 4 second listings of the same title, type and release year.
- Labelled missing director, cast, country and rating as `Unknown`.
- Left 10 missing `date_added` values blank.
- Split countries, genres, directors and actors into separate tables.

## Project structure
```
data/raw          original CSV
data/cleaned      cleaned table and four linked tables
excel             inspection workbook
notebooks         01 understanding, 02 cleaning, 03 analysis, 04 MySQL load
sql               schema setup and business queries
powerbi           dashboard and theme
images            screenshots and charts
docs              project report
```

## How to run
1. Put `netflix_titles.csv` in `data/raw`.
2. Run `pip install -r requirements.txt`.
3. Run notebooks 01 to 03 from the `notebooks` folder.
4. In MySQL, run `CREATE DATABASE netflix_db CHARACTER SET utf8mb4;`
5. Run notebook 04, then the `ALTER TABLE` lines in `sql/01_schema_setup.sql`.
6. Run `sql/02_business_queries.sql`.
7. Open `powerbi/netflix_dashboard.pbix` in Power BI Desktop. To refresh, update the file paths under **Transform data > Data source settings**.

## Limitations
The data lists titles only. It has no viewing, revenue or subscriber figures, so it cannot show popularity.

## Disclaimer
Educational portfolio project. Not affiliated with or endorsed by Netflix.

## Author
Akash Harawal
