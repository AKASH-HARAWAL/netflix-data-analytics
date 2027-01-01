# Netflix Catalogue Analysis: Project Report

**Author:** Akash Harawal

## 1. Summary
The catalogue is mostly movies, concentrated in a few countries and aimed largely at adults and teens. Yearly additions fell in 2020 after rising up to 2019.

## 2. Business understanding
**Scenario:** a hypothetical content strategy team wants to understand what the catalogue contains.

**Objectives**
1. Measure the size and mix of the catalogue.
2. Show how titles were added and when they were released.
3. Identify leading countries, genres, directors and actors.
4. Profile age ratings, movie durations and season counts.
5. Recommend next steps the data can support.

**Out of scope:** viewership, revenue, subscribers and audience reviews.

## 3. Data and quality
8,807 rows and 12 columns.

| Issue | Count | Action |
| --- | --- | --- |
| Missing director | 2,634 (29.9%) | Labelled Unknown |
| Missing country | 831 (9.4%) | Labelled Unknown |
| Missing cast | 825 (9.4%) | Labelled Unknown |
| Missing date added | 10 | Left blank |
| Missing rating | 4 | Labelled Unknown |
| Duration typed into rating | 3 | Moved to duration |
| Same title listed twice | 4 | Kept the earliest listing |
| Release year later than year added | 14 | Kept and reported |

## 4. Method
1. **Excel:** checked row counts. Two line breaks inside text first split rows on import, fixed with CSV quote handling.
2. **Python:** cleaned the data and created linked tables for multi-value columns.
3. **Exploratory analysis:** eight charts with Matplotlib and Seaborn.
4. **MySQL:** 28 queries using joins, subqueries, CTEs and window functions.
5. **Power BI:** a star-style model, DAX measures and interactive pages.

## 5. Results
![Overview](../images/dashboard_overview.png)

- 6,128 Movies and 2,675 TV Shows.
- 122 countries. United States 3,689, India 1,046, United Kingdom 806.
- TV-MA (3,203) and TV-14 (2,160) are the most common ratings.
- Median movie length is 98 minutes.
- 1,793 TV Shows have one season.
- July (827) and December (813) have the most additions across all years.

![Deep dive](../images/dashboard_deep_dive.png)

## 6. Recommendations
| Finding | Recommendation | Check before acting |
| --- | --- | --- |
| 69.6% Movies | Set a target mix and review yearly | Viewing hours by type |
| Additions down 6.7% in 2020 | Compare against the acquisition plan | Cause of the fall |
| Titles concentrated in few countries | Review coverage in thinner regions | Regional demand |
| India 92.0% Movies | Test more Indian series | Audience interest |
| 45.5% adult ratings | Check family choice meets the goal | Household profiles |
| 67.0% of shows have one season | Review renewal and completion | Whether shows are new or ended |

## 7. Limitations
- A snapshot to 25 September 2021, so 2021 is a partial year.
- Titles show availability, not popularity.
- Country totals overlap because co-productions count once per country.
- Genre labels such as "International Movies" describe origin as well as type.

## 8. Future work
Add viewing or rating data, and refresh the analysis with a newer catalogue.
