-- Netflix catalogue analysis: business queries (MySQL 8)
-- Run one query at a time: click inside it and press Ctrl + Enter.
USE netflix_db;

-- ========== A. BASIC (SELECT, WHERE, GROUP BY) ==========

-- Q01. How large is the catalogue, by type?
SELECT COUNT(*) AS total_titles,
       SUM(type = 'Movie') AS movies,
       SUM(type = 'TV Show') AS tv_shows
FROM titles;

-- Q02. What share of the catalogue is each type?
SELECT type, COUNT(*) AS total,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM titles), 1) AS pct
FROM titles
GROUP BY type;

-- Q03. What is the range of release years?
SELECT MIN(release_year) AS oldest, MAX(release_year) AS latest FROM titles;

-- Q04. Which are the 10 oldest titles?
SELECT title, type, release_year FROM titles ORDER BY release_year, title LIMIT 10;

-- Q05. How many titles were added each year? (2021 is partial)
SELECT year_added, COUNT(*) AS titles_added
FROM titles
WHERE year_added IS NOT NULL
GROUP BY year_added
ORDER BY year_added;

-- Q06. Which months see the most additions?
SELECT month_added, COUNT(*) AS titles_added
FROM titles
WHERE month_added IS NOT NULL
GROUP BY month_added
ORDER BY titles_added DESC;

-- Q07. How are titles spread across age ratings?
SELECT rating, COUNT(*) AS total FROM titles GROUP BY rating ORDER BY total DESC;

-- Q08. How long are movies?
SELECT ROUND(AVG(duration_minutes), 2) AS avg_minutes,
       MIN(duration_minutes) AS shortest,
       MAX(duration_minutes) AS longest
FROM titles
WHERE type = 'Movie';

-- Q09. Which are the 10 longest movies?
SELECT title, duration_minutes, release_year
FROM titles
WHERE type = 'Movie'
ORDER BY duration_minutes DESC, title
LIMIT 10;

-- Q10. Which TV shows have 8 or more seasons?
SELECT title, season_count
FROM titles
WHERE type = 'TV Show' AND season_count >= 8
ORDER BY season_count DESC, title;

-- ========== B. INTERMEDIATE (JOIN, HAVING, CASE) ==========

-- Q11. Top 10 countries by number of titles
SELECT country, COUNT(*) AS total
FROM title_country
GROUP BY country
ORDER BY total DESC
LIMIT 10;

-- Q12. Movie and TV mix for countries with at least 100 titles
SELECT c.country,
       COUNT(*) AS total,
       ROUND(100 * AVG(t.type = 'Movie'), 1) AS movie_pct,
       ROUND(100 * AVG(t.type = 'TV Show'), 1) AS tv_pct
FROM title_country c
JOIN titles t ON t.show_id = c.show_id
GROUP BY c.country
HAVING COUNT(*) >= 100
ORDER BY total DESC;

-- Q13. Top 10 genres
SELECT genre, COUNT(*) AS total
FROM title_genre
GROUP BY genre
ORDER BY total DESC
LIMIT 10;

-- Q14. Top 10 directors
SELECT director, COUNT(*) AS total
FROM title_director
GROUP BY director
ORDER BY total DESC, director
LIMIT 10;

-- Q15. Top 10 actors by number of titles
SELECT actor, COUNT(*) AS total
FROM title_cast
GROUP BY actor
ORDER BY total DESC, actor
LIMIT 10;

-- Q16. Top 10 genres in India
SELECT g.genre, COUNT(*) AS total
FROM title_genre g
JOIN title_country c ON c.show_id = g.show_id
WHERE c.country = 'India'
GROUP BY g.genre
ORDER BY total DESC
LIMIT 10;

-- Q17. Audience groups by type
SELECT CASE
         WHEN rating IN ('TV-MA', 'R', 'NC-17') THEN 'Adults'
         WHEN rating IN ('TV-14', 'PG-13') THEN 'Teens'
         WHEN rating IN ('TV-PG', 'PG') THEN 'Parental guidance'
         WHEN rating IN ('TV-Y', 'TV-Y7', 'TV-Y7-FV', 'TV-G', 'G') THEN 'Kids and general'
         ELSE 'Not rated or unknown'
       END AS audience,
       SUM(type = 'Movie') AS movies,
       SUM(type = 'TV Show') AS tv_shows
FROM titles
GROUP BY audience
ORDER BY movies DESC;

-- Q18. How soon after release are titles added?
SELECT CASE
         WHEN years_to_add < 0 THEN '0. Check: added before release year'
         WHEN years_to_add = 0 THEN '1. Same year'
         WHEN years_to_add = 1 THEN '2. One year later'
         WHEN years_to_add <= 5 THEN '3. 2 to 5 years'
         ELSE '4. More than 5 years'
       END AS time_to_add,
       COUNT(*) AS total
FROM titles
WHERE years_to_add IS NOT NULL
GROUP BY time_to_add
ORDER BY time_to_add;

-- Q19. Which directors made both Movies and TV Shows?
SELECT d.director,
       SUM(t.type = 'Movie') AS movies,
       SUM(t.type = 'TV Show') AS tv_shows
FROM title_director d
JOIN titles t ON t.show_id = d.show_id
GROUP BY d.director
HAVING SUM(t.type = 'Movie') > 0 AND SUM(t.type = 'TV Show') > 0
ORDER BY COUNT(*) DESC, d.director
LIMIT 10;

-- Q20. Which country pairs co-produce most often?
SELECT a.country AS country_1, b.country AS country_2, COUNT(*) AS shared_titles
FROM title_country a
JOIN title_country b ON a.show_id = b.show_id AND a.country < b.country
GROUP BY a.country, b.country
ORDER BY shared_titles DESC
LIMIT 10;

-- ========== C. ADVANCED (subqueries, CTEs, window functions) ==========

-- Q21. Movies longer than the average movie
SELECT COUNT(*) AS above_average_movies
FROM titles
WHERE type = 'Movie'
  AND duration_minutes > (SELECT AVG(duration_minutes) FROM titles WHERE type = 'Movie');

-- Q22. Year-over-year change in additions (full years only)
WITH yearly AS (
    SELECT year_added, COUNT(*) AS total
    FROM titles
    WHERE year_added BETWEEN 2015 AND 2020
    GROUP BY year_added
)
SELECT year_added, total,
       total - LAG(total) OVER (ORDER BY year_added) AS change_in_titles,
       ROUND(100 * (total - LAG(total) OVER (ORDER BY year_added))
             / LAG(total) OVER (ORDER BY year_added), 1) AS growth_pct
FROM yearly
ORDER BY year_added;

-- Q23. Running total of titles added
SELECT year_added,
       COUNT(*) AS added,
       SUM(COUNT(*)) OVER (ORDER BY year_added) AS running_total
FROM titles
WHERE year_added IS NOT NULL
GROUP BY year_added
ORDER BY year_added;

-- Q24. Top 3 genres in each of the top 5 countries
WITH top_countries AS (
    SELECT country FROM title_country GROUP BY country ORDER BY COUNT(*) DESC LIMIT 5
),
ranked AS (
    SELECT c.country, g.genre, COUNT(*) AS total,
           DENSE_RANK() OVER (PARTITION BY c.country ORDER BY COUNT(*) DESC) AS genre_rank
    FROM title_country c
    JOIN top_countries tc ON tc.country = c.country
    JOIN title_genre g ON g.show_id = c.show_id
    GROUP BY c.country, g.genre
)
SELECT country, genre_rank, genre, total
FROM ranked
WHERE genre_rank <= 3
ORDER BY country, genre_rank, genre;

-- Q25. Most common rating for each type
WITH counts AS (
    SELECT type, rating, COUNT(*) AS total,
           RANK() OVER (PARTITION BY type ORDER BY COUNT(*) DESC) AS rating_rank
    FROM titles
    GROUP BY type, rating
)
SELECT type, rating, total FROM counts WHERE rating_rank = 1;

-- Q26. Longest movie in each release year since 2015
WITH ranked AS (
    SELECT release_year, title, duration_minutes,
           ROW_NUMBER() OVER (PARTITION BY release_year
                              ORDER BY duration_minutes DESC, title) AS row_num
    FROM titles
    WHERE type = 'Movie' AND release_year >= 2015
)
SELECT release_year, title, duration_minutes
FROM ranked
WHERE row_num = 1
ORDER BY release_year;

-- Q27. Each leading country's share of all titles that list a country
SELECT country, COUNT(*) AS total,
       ROUND(100 * COUNT(*) /
             (SELECT COUNT(DISTINCT show_id) FROM title_country), 1) AS pct_of_titles
FROM title_country
GROUP BY country
ORDER BY total DESC
LIMIT 10;

-- Q28. Actor and director pairs who work together most
SELECT d.director, a.actor, COUNT(*) AS titles_together
FROM title_director d
JOIN title_cast a ON a.show_id = d.show_id
WHERE d.director <> a.actor
GROUP BY d.director, a.actor
ORDER BY titles_together DESC, d.director, a.actor
LIMIT 10;
