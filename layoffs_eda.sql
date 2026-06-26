
-- LAYOFFS DATASET - EXPLORATORY DATA ANALYSIS (EDA)

-- Project Objective:
-- Explore the cleaned layoffs dataset to identify trends,
-- patterns, and insights across companies, industries,
-- countries, and time.




-- 1. DATA OVERVIEW


-- Preview the cleaned dataset
SELECT *
FROM layoffs_staging2;

-- Find the date range of the dataset
SELECT
    MIN(`date`) AS first_layoff_date,
    MAX(`date`) AS last_layoff_date
FROM layoffs_staging2;



-- 2. MAXIMUM LAYOFFS


-- Find the largest layoff event and highest layoff percentage
SELECT
    MAX(total_laid_off) AS max_total_laid_off,
    MAX(percentage_laid_off) AS max_percentage_laid_off
FROM layoffs_staging2;



-- 3. COMPANIES THAT LAID OFF 100% OF EMPLOYEES


-- Companies that completely shut down
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- Same companies ordered by funding raised
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;



-- 4. COMPANY ANALYSIS


-- Companies with the highest total layoffs
SELECT
    company,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY total_laid_off DESC;



-- 5. MONTHLY LAYOFF TREND


SELECT
    DATE_FORMAT(`date`, '%Y-%m') AS month,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY month
ORDER BY month;



-- 6. ROLLING TOTAL OF LAYOFFS


WITH rolling_total AS
(
    SELECT
        DATE_FORMAT(`date`, '%Y-%m') AS month,
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY month
)

SELECT
    month,
    total_laid_off,
    SUM(total_laid_off) OVER(ORDER BY month) AS rolling_total
FROM rolling_total;



-- 7. COMPANY LAYOFFS BY YEAR


SELECT
    company,
    YEAR(`date`) AS year,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY company;


-- Companies with the highest layoffs by year

SELECT
    company,
    YEAR(`date`) AS year,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY total_laid_off DESC;



-- 8. RANK COMPANIES BY LAYOFFS EACH YEAR


WITH company_year (company, year, total_laid_off) AS
(
    SELECT
        company,
        YEAR(`date`),
        SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
)

SELECT *,
       DENSE_RANK() OVER(
           PARTITION BY year
           ORDER BY total_laid_off DESC
       ) AS ranking
FROM company_year
WHERE year IS NOT NULL
ORDER BY year, ranking;



-- 9. TOP 5 COMPANIES WITH THE MOST LAYOFFS EACH YEAR


WITH company_year (company, year, total_laid_off) AS
(
    SELECT
        company,
        YEAR(`date`),
        SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
),
company_year_rank AS
(
    SELECT *,
           DENSE_RANK() OVER(
               PARTITION BY year
               ORDER BY total_laid_off DESC
           ) AS ranking
    FROM company_year
    WHERE year IS NOT NULL
)
SELECT *
FROM company_year_rank
WHERE ranking <= 5
ORDER BY year, ranking;
