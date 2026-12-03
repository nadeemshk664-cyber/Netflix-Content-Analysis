SELECT COUNT(*) AS total_titles
FROM public.netflix_titles;

SELECT COUNT(DISTINCT show_id) AS unique_show_ids,
       COUNT(*) - COUNT(DISTINCT show_id) AS duplicate_show_ids
FROM public.netflix_titles;

SELECT type,
       COUNT(*) AS title_count,
       ROUND(100.0 * COUNT(*) / NULLIF((SELECT COUNT(*) FROM public.netflix_titles), 0), 2) AS share_pct
FROM public.netflix_titles
GROUP BY type
ORDER BY title_count DESC;

SELECT year_added,
       COUNT(*) AS titles_added
FROM public.netflix_titles
WHERE year_added IS NOT NULL
GROUP BY year_added
ORDER BY year_added;

SELECT release_year,
       COUNT(*) AS title_count
FROM public.netflix_titles
WHERE release_year IS NOT NULL
GROUP BY release_year
ORDER BY release_year;

SELECT release_year,
       type,
       COUNT(*) AS title_count
FROM public.netflix_titles
WHERE release_year IS NOT NULL
GROUP BY release_year, type
ORDER BY release_year, type;

SELECT COALESCE(NULLIF(BTRIM(country), ''), 'Unknown') AS country_group,
       COUNT(*) AS title_count
FROM public.netflix_titles
GROUP BY COALESCE(NULLIF(BTRIM(country), ''), 'Unknown')
ORDER BY title_count DESC
LIMIT 10;

SELECT BTRIM(SPLIT_PART(country, ',', 1)) AS first_country,
       COUNT(*) AS title_count
FROM public.netflix_titles
WHERE country IS NOT NULL AND BTRIM(country) <> ''
GROUP BY BTRIM(SPLIT_PART(country, ',', 1))
ORDER BY title_count DESC
LIMIT 10;

SELECT BTRIM(SPLIT_PART(listed_in, ',', 1)) AS primary_genre,
       COUNT(*) AS title_count
FROM public.netflix_titles
WHERE listed_in IS NOT NULL AND BTRIM(listed_in) <> ''
GROUP BY BTRIM(SPLIT_PART(listed_in, ',', 1))
ORDER BY title_count DESC;

SELECT BTRIM(genre_item) AS genre,
       COUNT(*) AS title_count
FROM public.netflix_titles
CROSS JOIN LATERAL REGEXP_SPLIT_TO_TABLE(listed_in, '\\s*,\\s*') AS genre_item
WHERE listed_in IS NOT NULL AND BTRIM(listed_in) <> ''
GROUP BY BTRIM(genre_item)
ORDER BY title_count DESC
LIMIT 15;

SELECT COALESCE(NULLIF(BTRIM(rating), ''), 'Unknown') AS rating,
       COUNT(*) AS title_count
FROM public.netflix_titles
GROUP BY COALESCE(NULLIF(BTRIM(rating), ''), 'Unknown')
ORDER BY title_count DESC;

SELECT type,
       COUNT(*) FILTER (WHERE rating IN ('TV-MA', 'R', 'NC-17')) AS mature_rated_titles,
       COUNT(*) AS total_titles
FROM public.netflix_titles
GROUP BY type
ORDER BY type;

SELECT COUNT(*) AS movie_count,
       ROUND(AVG(duration_value)::NUMERIC, 1) AS average_runtime_minutes,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY duration_value) AS median_runtime_minutes,
       MIN(duration_value) AS shortest_runtime_minutes,
       MAX(duration_value) AS longest_runtime_minutes
FROM public.netflix_titles
WHERE type = 'Movie'
  AND duration_value IS NOT NULL
  AND duration_unit = 'min';

SELECT duration_value AS season_count,
       COUNT(*) AS show_count
FROM public.netflix_titles
WHERE type = 'TV Show'
  AND duration_value IS NOT NULL
  AND duration_unit IN ('Season', 'Seasons')
GROUP BY duration_value
ORDER BY duration_value;

SELECT COUNT(*) FILTER (WHERE director IS NULL OR BTRIM(director) = '' OR LOWER(BTRIM(director)) = 'unknown') AS missing_director,
       COUNT(*) FILTER (WHERE cast_members IS NULL OR BTRIM(cast_members) = '' OR LOWER(BTRIM(cast_members)) = 'unknown') AS missing_cast,
       COUNT(*) FILTER (WHERE country IS NULL OR BTRIM(country) = '' OR LOWER(BTRIM(country)) = 'unknown') AS missing_country,
       COUNT(*) FILTER (WHERE rating IS NULL OR BTRIM(rating) = '' OR LOWER(BTRIM(rating)) = 'unknown') AS missing_rating
FROM public.netflix_titles;

SELECT director,
       COUNT(*) AS title_count
FROM public.netflix_titles
WHERE director IS NOT NULL
  AND BTRIM(director) <> ''
  AND LOWER(BTRIM(director)) <> 'unknown'
  AND POSITION(',' IN director) = 0
GROUP BY director
ORDER BY title_count DESC
LIMIT 10;

SELECT title,
       release_year,
       duration_value AS runtime_minutes
FROM public.netflix_titles
WHERE type = 'Movie'
  AND duration_unit = 'min'
  AND duration_value IS NOT NULL
ORDER BY duration_value DESC
LIMIT 10;

SELECT title,
       release_year,
       duration_value AS season_count
FROM public.netflix_titles
WHERE type = 'TV Show'
  AND duration_value IS NOT NULL
ORDER BY duration_value DESC
LIMIT 10;

SELECT year_added,
       COUNT(*) FILTER (WHERE type = 'Movie') AS movies_added,
       COUNT(*) FILTER (WHERE type = 'TV Show') AS tv_shows_added,
       COUNT(*) AS total_titles_added
FROM public.netflix_titles
WHERE year_added IS NOT NULL
GROUP BY year_added
ORDER BY year_added;

SELECT COUNT(*) AS total_titles,
       COUNT(*) FILTER (WHERE type = 'Movie') AS total_movies,
       COUNT(*) FILTER (WHERE type = 'TV Show') AS total_tv_shows,
       COUNT(DISTINCT release_year) AS distinct_release_years,
       ROUND(AVG(duration_value) FILTER (
           WHERE type = 'Movie' AND duration_unit = 'min'
       )::NUMERIC, 1) AS average_movie_runtime_minutes
FROM public.netflix_titles;
