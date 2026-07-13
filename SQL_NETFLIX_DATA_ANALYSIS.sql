-- CREATING DATABASE
CREATE DATABASE movie_data_analysis;
use movie_data_analysis;
DROP TABLE if exists netflix;
create table netflix(
show_id VARCHAR(10) PRIMARY KEY,
type VARCHAR(10),
title VARCHAR(250),
director VARCHAR(550),
cast VARCHAR(1050),	
country	VARCHAR(550),
date_added VARCHAR(55),
release_year INT,	
rating VARCHAR(15),	
duration VARCHAR(15),
listed_in VARCHAR(250),
description VARCHAR(550)
);

SELECT *
FROM netflix
ORDER BY CONVERT(SUBSTRING(show_id, 2), UNSIGNED);

SELECT COUNT(*) FROM netflix;
SHOW CREATE TABLE netflix;


-- 15 Business Problems & Solutions

-- 1. Count the number of Movies vs TV Shows
select count(type) from netflix 
where type='TV Show';
select count(type) from netflix 
where type='Movie';

-- or 
select type , count(*) as total_count
from netflix 
Group By type;


-- 2. Find the most common rating for movies and TV shows
select type, rating, count(rating)
from netflix 
group by type, rating ;
-- or
select type, max(rating)
from netflix 
group by type;


-- 3. List all movies released in a specific year (e.g., 2020)
SELECT * FROM netflix
where release_year='2020';


-- 4. Find the top 5 countries with the most content on Netflix
SELECT
    TRIM(j.country) AS new_country,
    COUNT(n.show_id) AS total_count
FROM netflix as n,
JSON_TABLE(
    CONCAT('["', REPLACE(n.country, ',', '","'), '"]'),
    '$[*]' COLUMNS (
        country VARCHAR(100) PATH '$'
    )
) AS j
GROUP BY TRIM(j.country)
ORDER BY total_count DESC
LIMIT 5;


-- 5. Identify the longest movie
SELECT
    title,
    duration
FROM netflix
WHERE type = 'Movie'
AND CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) = (
    SELECT MAX(CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED))
    FROM netflix
    WHERE type = 'Movie'
);


-- 6. Find content added in the last 5 years
select * ,STR_TO_DATE(date_added, '%M %d, %Y') as added_date from netflix 
where STR_TO_DATE(date_added, '%M %d, %Y')>= CurDate() - INTERVAL 5 YEAR;


-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!
select *,director from netflix 
where director = 'Rajiv Chilaka';


-- 8. List all TV shows with more than 5 seasons
SELECT
    title,
    duration
FROM netflix
WHERE type = 'TV Show'
AND CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) > 5;


-- 9. Count the number of content items in each genre
SELECT
    TRIM(j.genre) AS genre,
    COUNT(*) AS total_count
FROM netflix AS n,
JSON_TABLE(
    CONCAT('["', REPLACE(n.listed_in, ',', '","'), '"]'),
    '$[*]' COLUMNS (
        genre VARCHAR(100) PATH '$'
    )
) AS j
GROUP BY TRIM(j.genre)
ORDER BY total_count DESC;

-- 10.Find each year and the average numbers of content release in India on netflix. 
-- return top 5 year with highest avg content release!

SELECT
    release_year,
    COUNT(*) AS total_content
FROM netflix
WHERE country LIKE '%India%'
GROUP BY release_year
ORDER BY total_content DESC
LIMIT 5;

-- 11. List all movies that are documentaries
select title ,listed_in from netflix 
WHERE listed_in= 'Documentaries';

-- 12. Find all content without a director
select * , director from netflix 
WHERE director IS NULL ;


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT *
FROM netflix
WHERE `cast` LIKE '%Salman Khan%'
  AND release_year > YEAR(CURDATE()) - 10;
  
  
-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.

SELECT
    TRIM(j.actor) AS actor,
    COUNT(*) AS total_movies
FROM netflix AS n,
JSON_TABLE(
    CONCAT('["', REPLACE(n.`cast`, ',', '","'), '"]'),
    '$[*]' COLUMNS (
        actor VARCHAR(100) PATH '$'
    )
) AS j
WHERE n.type = 'Movie'
  AND n.country LIKE '%India%'
GROUP BY TRIM(j.actor)
ORDER BY total_movies DESC
LIMIT 10;

-- 15. Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
-- the description field. Label content containing these keywords as 'Bad' and all other 
-- content as 'Good'. Count how many items fall into each category.


SELECT
    CASE
        WHEN LOWER(description) LIKE '%kill%'
          OR LOWER(description) LIKE '%violence%'
        THEN 'Bad'
        ELSE 'Good'
    END AS category,
    COUNT(*) AS total_content
FROM netflix
GROUP BY category;