DROP DATABASE IF EXISTS github_demo;
CREATE DATABASE github_demo;
USE github_demo;
SET SQL_SAFE_UPDATES = 0;

CREATE TABLE owners (
    owner_id    INT AUTO_INCREMENT PRIMARY KEY,
    owner_login VARCHAR(255) NOT NULL UNIQUE,
    owner_type  VARCHAR(50)
);

CREATE TABLE languages (
    language_id   INT AUTO_INCREMENT PRIMARY KEY,
    language_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE licenses (
    license_id   INT AUTO_INCREMENT PRIMARY KEY,
    license_name VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_type VARCHAR(20) NOT NULL
);

CREATE TABLE repositories (
    repo_id      BIGINT UNSIGNED PRIMARY KEY,
    repo_name    VARCHAR(255),
    full_name    VARCHAR(500),
    owner_id     INT,
    language_id  INT,
    license_id   INT,
    stars        INT UNSIGNED DEFAULT 0,
    watchers     INT UNSIGNED DEFAULT 0,
    forks        INT UNSIGNED DEFAULT 0,
    open_issues  INT UNSIGNED DEFAULT 0,
    size_kb      INT UNSIGNED DEFAULT 0,
    is_fork      TINYINT(1) DEFAULT 0,
    is_archived  TINYINT(1) DEFAULT 0,
    created_at   DATETIME,
    pushed_at    DATETIME,
    topics       TEXT,
    description  TEXT,
    CONSTRAINT fk_repo_owner    FOREIGN KEY (owner_id)    REFERENCES owners(owner_id)       ON DELETE SET NULL,
    CONSTRAINT fk_repo_language FOREIGN KEY (language_id) REFERENCES languages(language_id) ON DELETE SET NULL,
    CONSTRAINT fk_repo_license  FOREIGN KEY (license_id)  REFERENCES licenses(license_id)   ON DELETE SET NULL
);

CREATE TABLE repo_categories (
    repo_id     BIGINT UNSIGNED NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (repo_id, category_id),
    CONSTRAINT fk_rc_repo     FOREIGN KEY (repo_id)     REFERENCES repositories(repo_id) ON DELETE CASCADE,
    CONSTRAINT fk_rc_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);

CREATE TABLE contributors (
    contributor_id INT AUTO_INCREMENT PRIMARY KEY,
    username       VARCHAR(100) NOT NULL UNIQUE,
    country        VARCHAR(50),
    joined_year    INT
);

CREATE TABLE commits (
    commit_id      INT AUTO_INCREMENT PRIMARY KEY,
    repo_id        BIGINT UNSIGNED NOT NULL,
    contributor_id INT NOT NULL,
    commit_date    DATETIME,
    lines_added    INT UNSIGNED,
    lines_deleted  INT UNSIGNED,
    commit_type    VARCHAR(20),
    CONSTRAINT fk_commit_repo    FOREIGN KEY (repo_id)        REFERENCES repositories(repo_id)       ON DELETE CASCADE,
    CONSTRAINT fk_commit_contrib FOREIGN KEY (contributor_id) REFERENCES contributors(contributor_id) ON DELETE CASCADE
);

CREATE TABLE issues (
    issue_id   INT AUTO_INCREMENT PRIMARY KEY,
    repo_id    BIGINT UNSIGNED NOT NULL,
    opened_by  INT NOT NULL,
    issue_type VARCHAR(20),
    opened_at  DATETIME,
    closed_at  DATETIME NULL,
    status     VARCHAR(10),
    CONSTRAINT fk_issue_repo    FOREIGN KEY (repo_id)   REFERENCES repositories(repo_id)       ON DELETE CASCADE,
    CONSTRAINT fk_issue_contrib FOREIGN KEY (opened_by) REFERENCES contributors(contributor_id) ON DELETE CASCADE
);

SHOW TABLES;

USE github_demo;

INSERT INTO languages (language_name) VALUES
('Python'),('JavaScript'),('Java'),('Go'),('Rust'),('PHP'),('TypeScript'),('C++');

INSERT INTO licenses (license_name) VALUES
('MIT'),('Apache-2.0'),('GPL-3.0'),('BSD-3-Clause'),('MPL-2.0'),('Unlicense');

INSERT INTO categories (category_name, category_type) VALUES
('go','Language'),('java','Language'),('javascript','Language'),('php','Language'),
('python','Language'),('rust','Language'),
('angular','Framework'),('django','Framework'),('flask','Framework'),('nextjs','Framework'),
('nodejs','Framework'),('pytorch','Framework'),('react_native','Framework'),('react','Framework'),
('spring_boot','Framework'),('tensorflow','Framework'),('vuejs','Framework');

SELECT (SELECT COUNT(*) FROM languages) AS languages,
       (SELECT COUNT(*) FROM licenses)  AS licenses,
       (SELECT COUNT(*) FROM categories) AS categories;
       
       USE github_demo;
SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO owners (owner_login, owner_type)
WITH RECURSIVE nums AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM nums WHERE i < 40)
SELECT CONCAT(ELT(MOD(i - 1, 10) + 1, 'nova','byte','pixel','cloud','quantum','alpha','blue','iron','solar','zen'),
              '-', ELT(((i - 1) DIV 10) + 1, 'labs','works','forge','hub')),
       IF(MOD(i, 3) = 0, 'User', 'Organization')
FROM nums;

INSERT INTO contributors (username, country, joined_year)
WITH RECURSIVE nums AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM nums WHERE i < 150)
SELECT CONCAT(ELT(MOD(i, 15) + 1, 'aarav','diya','kabir','meera','rohan','sneha','arjun','isha',
                  'liam','emma','noah','mia','yuki','omar','elena'), '_', i),
       ELT(MOD(CRC32(CONCAT('c', i)), 8) + 1, 'India','USA','Germany','Brazil','Japan','UK','Canada','Nigeria'),
       2012 + MOD(CRC32(CONCAT('y', i)), 13)
FROM nums;

SELECT (SELECT COUNT(*) FROM owners) AS owners, (SELECT COUNT(*) FROM contributors) AS contributors;

USE github_demo;
SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO repositories
    (repo_id, repo_name, full_name, owner_id, language_id, license_id, stars, watchers, forks,
     open_issues, size_kb, is_fork, is_archived, created_at, pushed_at, topics, description)
WITH RECURSIVE nums AS (
    SELECT 1 AS n UNION ALL SELECT n + 1 FROM nums WHERE n < 400
),
hh AS (
    SELECT n, MD5(CONCAT('A', n)) AS h1, MD5(CONCAT('B', n)) AS h2,
              MD5(CONCAT('C', n)) AS h3, MD5(CONCAT('D', n)) AS h4
    FROM nums
),
rv AS (
    SELECT n,
        CONV(SUBSTR(h1,  1, 6), 16, 10) / 16777216 AS u1,
        CONV(SUBSTR(h1,  7, 6), 16, 10) / 16777216 AS u2,
        CONV(SUBSTR(h1, 13, 6), 16, 10) / 16777216 AS u3,
        CONV(SUBSTR(h1, 19, 6), 16, 10) / 16777216 AS u4,
        CONV(SUBSTR(h1, 25, 6), 16, 10) / 16777216 AS u5,
        CONV(SUBSTR(h2,  1, 6), 16, 10) / 16777216 AS u6,
        CONV(SUBSTR(h2,  7, 6), 16, 10) / 16777216 AS u7,
        CONV(SUBSTR(h2, 13, 6), 16, 10) / 16777216 AS u8,
        CONV(SUBSTR(h2, 19, 6), 16, 10) / 16777216 AS u9,
        CONV(SUBSTR(h2, 25, 6), 16, 10) / 16777216 AS u10,
        CONV(SUBSTR(h3,  1, 6), 16, 10) / 16777216 AS u11,
        CONV(SUBSTR(h3,  7, 6), 16, 10) / 16777216 AS u12,
        CONV(SUBSTR(h3, 13, 6), 16, 10) / 16777216 AS u13,
        CONV(SUBSTR(h3, 19, 6), 16, 10) / 16777216 AS u14,
        CONV(SUBSTR(h3, 25, 6), 16, 10) / 16777216 AS u15,
        CONV(SUBSTR(h4,  1, 6), 16, 10) / 16777216 AS u16,
        CONV(SUBSTR(h4,  7, 6), 16, 10) / 16777216 AS u17,
        CONV(SUBSTR(h4, 13, 6), 16, 10) / 16777216 AS u18,
        CONV(SUBSTR(h4, 19, 6), 16, 10) / 16777216 AS u19,
        CONV(SUBSTR(h4, 25, 6), 16, 10) / 16777216 AS u20
    FROM hh
),
base AS (
    SELECT rv.*, 2010 + FLOOR(16 * SQRT(u3)) AS yr FROM rv
),
calc AS (
    SELECT base.*,
        1 + FLOOR(40 * POW(u2, 2)) AS own_id,
        CASE WHEN yr >= 2018 AND u10 < 0.22 THEN 7
             WHEN yr >= 2018 AND u10 < 0.32 THEN 5
             WHEN yr <  2015 AND u10 < 0.20 THEN 6
             ELSE 1 + FLOOR(8 * POW(u1, 1.6)) END AS lang_id,
        DATE_ADD(DATE_ADD(MAKEDATE(yr, 1), INTERVAL FLOOR(u4 * 364) DAY),
                 INTERVAL FLOOR(u5 * 86399) SECOND) AS created,
        FLOOR(EXP(3 + 8 * POW(u6, 1.3)) * (1 + (2026 - yr) * 0.08)) AS star_cnt,
        CONCAT(ELT(MOD(n, 10) + 1, 'fast','tiny','smart','open','simple','async','modern','secure','light','super'),
               '-',
               ELT(MOD(n DIV 10, 10) + 1, 'parser','router','cache','logger','client','server','toolkit','engine','tracker','gateway'),
               '-', n) AS rname
    FROM base
)
SELECT 1000000 + c.n * 7,
       c.rname,
       CONCAT(o.owner_login, '/', c.rname),
       c.own_id,
       c.lang_id,
       CASE WHEN c.u11 < 0.15 THEN NULL ELSE 1 + FLOOR(6 * POW(c.u12, 1.8)) END,
       c.star_cnt,
       FLOOR(c.star_cnt * (0.85 + 0.15 * c.u13)),
       FLOOR(c.star_cnt * (0.05 + 0.40 * c.u14)),
       FLOOR(c.star_cnt * 0.04 * c.u15) + FLOOR(c.u16 * 6),
       FLOOR(EXP(4 + 7 * c.u17)),
       IF(c.u18 < 0.10, 1, 0),
       IF(c.u19 < 0.08, 1, 0),
       c.created,
       CASE WHEN c.u20 < 0.5
            THEN DATE_SUB('2026-11-20', INTERVAL FLOOR(c.u7 * 200) DAY)
            ELSE DATE_ADD(c.created, INTERVAL FLOOR(c.u8 * DATEDIFF('2026-11-20', c.created)) DAY) END,
       CONCAT(ELT(1 + FLOOR(c.u9 * 6), 'api','cli','web','tools','cloud','automation'), ',',
              ELT(1 + FLOOR(c.u1 * 6), 'opensource','backend','frontend','devops','data','ai')),
       CONCAT('Sample repository #', c.n)
FROM calc c
JOIN owners o ON o.owner_id = c.own_id;

SELECT COUNT(*) AS repositories FROM repositories;
SELECT * FROM repositories LIMIT 5;

USE github_demo;

-- Language category (python, go, java...)
INSERT INTO repo_categories (repo_id, category_id)
SELECT r.repo_id, c.category_id
FROM repositories r
JOIN languages l  ON l.language_id = r.language_id
JOIN categories c ON c.category_name = LOWER(l.language_name);

-- Framework category (django, react, spring_boot...)
INSERT INTO repo_categories (repo_id, category_id)
SELECT r.repo_id, c.category_id
FROM repositories r
JOIN languages l  ON l.language_id = r.language_id
JOIN categories c ON c.category_name = CASE l.language_name
        WHEN 'Python'     THEN ELT(MOD(CRC32(r.repo_id), 4) + 1, 'django','flask','pytorch','tensorflow')
        WHEN 'JavaScript' THEN ELT(MOD(CRC32(r.repo_id), 4) + 1, 'react','react_native','vuejs','nodejs')
        WHEN 'TypeScript' THEN ELT(MOD(CRC32(r.repo_id), 4) + 1, 'angular','nextjs','react','nodejs')
        WHEN 'Java'       THEN 'spring_boot'
        WHEN 'C++'        THEN ELT(MOD(CRC32(r.repo_id), 2) + 1, 'tensorflow','pytorch')
    END
WHERE MOD(CRC32(CONCAT('x', r.repo_id)), 100) < 45
   OR l.language_name IN ('TypeScript', 'C++');

SELECT COUNT(*) AS repo_categories FROM repo_categories;

USE github_demo;
SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO commits (repo_id, contributor_id, commit_date, lines_added, lines_deleted, commit_type)
WITH RECURSIVE nums AS (SELECT 1 AS n UNION ALL SELECT n + 1 FROM nums WHERE n < 3000),
rv AS (
    SELECT n,
        CONV(SUBSTR(MD5(CONCAT('K', n)),  1, 6), 16, 10) / 16777216 AS u1,
        CONV(SUBSTR(MD5(CONCAT('K', n)),  7, 6), 16, 10) / 16777216 AS u2,
        CONV(SUBSTR(MD5(CONCAT('K', n)), 13, 6), 16, 10) / 16777216 AS u3,
        CONV(SUBSTR(MD5(CONCAT('K', n)), 19, 6), 16, 10) / 16777216 AS u4,
        CONV(SUBSTR(MD5(CONCAT('K', n)), 25, 6), 16, 10) / 16777216 AS u5
    FROM nums
)
SELECT r.repo_id,
       1 + FLOOR(150 * POW(rv.u3, 1.4)),
       DATE_ADD(r.created_at, INTERVAL FLOOR(rv.u2 * DATEDIFF('2026-11-20', r.created_at)) DAY),
       FLOOR(EXP(1 + 6 * rv.u4)),
       FLOOR(EXP(0.5 + 5 * rv.u5)),
       ELT(1 + MOD(CRC32(CONCAT('t', rv.n)), 5), 'feature','bugfix','refactor','docs','test')
FROM rv
JOIN repositories r ON r.repo_id = CAST(1000000 + (1 + FLOOR(400 * POW(rv.u1, 1.5))) * 7 AS UNSIGNED);

SELECT COUNT(*) AS commits FROM commits;

USE github_demo;
SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO issues (repo_id, opened_by, issue_type, opened_at, closed_at, status)
WITH RECURSIVE nums AS (SELECT 1 AS n UNION ALL SELECT n + 1 FROM nums WHERE n < 1500),
rv AS (
    SELECT n,
        CONV(SUBSTR(MD5(CONCAT('I', n)),  1, 6), 16, 10) / 16777216 AS u1,
        CONV(SUBSTR(MD5(CONCAT('I', n)),  7, 6), 16, 10) / 16777216 AS u2,
        CONV(SUBSTR(MD5(CONCAT('I', n)), 13, 6), 16, 10) / 16777216 AS u3,
        CONV(SUBSTR(MD5(CONCAT('I', n)), 19, 6), 16, 10) / 16777216 AS u4,
        CONV(SUBSTR(MD5(CONCAT('I', n)), 25, 6), 16, 10) / 16777216 AS u5
    FROM nums
),
calc AS (
    SELECT rv.n, rv.u3, rv.u4, rv.u5, r.repo_id,
           DATE_ADD(r.created_at, INTERVAL FLOOR(rv.u2 * DATEDIFF('2026-11-20', r.created_at)) DAY) AS opened
    FROM rv
    JOIN repositories r ON r.repo_id = CAST(1000000 + (1 + FLOOR(400 * POW(rv.u1, 1.5))) * 7 AS UNSIGNED)
)
SELECT repo_id,
       1 + FLOOR(150 * POW(u3, 1.4)),
       ELT(1 + MOD(CRC32(CONCAT('i', n)), 4), 'bug','feature','question','docs'),
       opened,
       CASE WHEN u5 < 0.7
            THEN LEAST(DATE_ADD(opened, INTERVAL FLOOR(EXP(5 * u4)) DAY), CAST('2026-11-20 12:00:00' AS DATETIME))
       END,
       IF(u5 < 0.7, 'Closed', 'Open')
FROM calc;

SELECT COUNT(*) AS issues FROM issues;

USE github_demo;

SELECT 'owners' AS tbl, COUNT(*) AS total FROM owners
UNION ALL SELECT 'languages',       COUNT(*) FROM languages
UNION ALL SELECT 'licenses',        COUNT(*) FROM licenses
UNION ALL SELECT 'categories',      COUNT(*) FROM categories
UNION ALL SELECT 'repositories',    COUNT(*) FROM repositories
UNION ALL SELECT 'repo_categories', COUNT(*) FROM repo_categories
UNION ALL SELECT 'contributors',    COUNT(*) FROM contributors
UNION ALL SELECT 'commits',         COUNT(*) FROM commits
UNION ALL SELECT 'issues',          COUNT(*) FROM issues;

USE github_demo;

-- 9.1 Total repositories
SELECT COUNT(*) AS total_repos FROM repositories;

-- 9.2 Top 10 most starred
SELECT full_name, stars, forks FROM repositories ORDER BY stars DESC LIMIT 10;

-- 9.3 More than 10,000 stars
SELECT full_name, stars FROM repositories WHERE stars > 10000 ORDER BY stars DESC;

-- 9.4 LIKE search
SELECT full_name, stars FROM repositories WHERE repo_name LIKE '%engine%' ORDER BY stars DESC LIMIT 10;

-- 9.5 BETWEEN and IN
SELECT r.full_name, l.language_name, r.stars
FROM repositories r JOIN languages l ON l.language_id = r.language_id
WHERE r.stars BETWEEN 1000 AND 5000 AND l.language_name IN ('Python','Java','Go')
ORDER BY r.stars DESC LIMIT 20;

-- 9.6 NULL check
SELECT COUNT(*) AS repos_without_license FROM repositories WHERE license_id IS NULL;

-- 9.7 String functions
SELECT full_name, UPPER(repo_name) AS name_upper, LENGTH(repo_name) AS name_len,
       SUBSTRING_INDEX(full_name, '/', 1) AS owner_part,
       CONCAT(repo_name, ' (', stars, ' stars)') AS label
FROM repositories ORDER BY stars DESC LIMIT 10;

USE github_demo;

-- 10.1 Repos per language
SELECT l.language_name, COUNT(*) AS total_repos
FROM repositories r JOIN languages l ON l.language_id = r.language_id
GROUP BY l.language_name ORDER BY total_repos DESC;

-- 10.2 Stats per language
SELECT l.language_name, COUNT(*) AS repos, ROUND(AVG(r.stars)) AS avg_stars,
       SUM(r.stars) AS total_stars, MAX(r.stars) AS max_stars, MIN(r.stars) AS min_stars
FROM repositories r JOIN languages l ON l.language_id = r.language_id
GROUP BY l.language_name ORDER BY avg_stars DESC;

-- 10.3 HAVING
SELECT l.language_name, COUNT(*) AS repos, ROUND(AVG(r.stars)) AS avg_stars
FROM repositories r JOIN languages l ON l.language_id = r.language_id
GROUP BY l.language_name
HAVING COUNT(*) > 20 AND AVG(r.stars) > 500
ORDER BY avg_stars DESC;

-- 10.4 Repos created per year
SELECT YEAR(created_at) AS created_year, COUNT(*) AS repos_created
FROM repositories GROUP BY YEAR(created_at) ORDER BY created_year;

-- 10.5 Licenses
SELECT lic.license_name, COUNT(*) AS repos
FROM repositories r JOIN licenses lic ON lic.license_id = r.license_id
GROUP BY lic.license_name ORDER BY repos DESC;

-- 10.6 Per category (language or framework)
SELECT c.category_name, c.category_type, COUNT(*) AS repos,
       ROUND(AVG(r.stars)) AS avg_stars, ROUND(AVG(r.forks)) AS avg_forks,
       ROUND(SUM(r.forks) / NULLIF(SUM(r.stars), 0), 3) AS fork_to_star_ratio
FROM repositories r
JOIN repo_categories rc ON rc.repo_id = r.repo_id
JOIN categories c       ON c.category_id = rc.category_id
GROUP BY c.category_name, c.category_type ORDER BY avg_stars DESC;

-- 10.7 Archived vs active
SELECT IF(is_archived = 1, 'Archived', 'Active') AS status, COUNT(*) AS repos
FROM repositories GROUP BY is_archived;

USE github_demo;

-- 11.1 INNER + LEFT JOIN: four tables together
SELECT r.full_name, o.owner_login, o.owner_type, l.language_name, lic.license_name, r.stars
FROM repositories r
INNER JOIN owners o     ON o.owner_id = r.owner_id
INNER JOIN languages l  ON l.language_id = r.language_id
LEFT JOIN  licenses lic ON lic.license_id = r.license_id
ORDER BY r.stars DESC LIMIT 15;

-- 11.2 LEFT JOIN: repos with NO license
SELECT r.full_name, r.stars
FROM repositories r LEFT JOIN licenses lic ON lic.license_id = r.license_id
WHERE lic.license_id IS NULL ORDER BY r.stars DESC LIMIT 15;

-- 11.3 Repos in more than one category
SELECT r.full_name, COUNT(*) AS categories_count,
       GROUP_CONCAT(c.category_name ORDER BY c.category_name) AS categories
FROM repositories r
JOIN repo_categories rc ON rc.repo_id = r.repo_id
JOIN categories c       ON c.category_id = rc.category_id
GROUP BY r.repo_id, r.full_name HAVING COUNT(*) > 1
ORDER BY r.full_name LIMIT 20;

-- 11.4 SELF JOIN: pairs of repos from the same owner and language
SELECT o.owner_login, a.full_name AS repo_1, b.full_name AS repo_2, (a.stars + b.stars) AS combined_stars
FROM repositories a
JOIN repositories b ON a.owner_id = b.owner_id AND a.language_id = b.language_id AND a.repo_id < b.repo_id
JOIN owners o ON o.owner_id = a.owner_id
ORDER BY combined_stars DESC LIMIT 10;

-- 11.5 CROSS JOIN: every language x status combination
SELECT l.language_name, t.type_label, COUNT(r.repo_id) AS repos
FROM languages l
CROSS JOIN (SELECT 0 AS arch, 'Active' AS type_label UNION ALL SELECT 1, 'Archived') t
LEFT JOIN repositories r ON r.language_id = l.language_id AND r.is_archived = t.arch
GROUP BY l.language_name, t.type_label ORDER BY l.language_name, t.type_label;

-- 11.6 UNION: top 3 languages and top 3 frameworks together
(SELECT c.category_name, c.category_type, SUM(r.stars) AS total_stars
 FROM repositories r JOIN repo_categories rc ON rc.repo_id = r.repo_id
 JOIN categories c ON c.category_id = rc.category_id
 WHERE c.category_type = 'Language' GROUP BY c.category_name, c.category_type
 ORDER BY total_stars DESC LIMIT 3)
UNION ALL
(SELECT c.category_name, c.category_type, SUM(r.stars)
 FROM repositories r JOIN repo_categories rc ON rc.repo_id = r.repo_id
 JOIN categories c ON c.category_id = rc.category_id
 WHERE c.category_type = 'Framework' GROUP BY c.category_name, c.category_type
 ORDER BY SUM(r.stars) DESC LIMIT 3);
 USE github_demo;

-- 12.1 Above the overall average
SELECT full_name, stars FROM repositories
WHERE stars > (SELECT AVG(stars) FROM repositories)
ORDER BY stars DESC LIMIT 15;

-- 12.2 Correlated subquery: above the average of their own language
SELECT r.full_name, r.stars FROM repositories r
WHERE r.stars > (SELECT AVG(r2.stars) FROM repositories r2 WHERE r2.language_id = r.language_id)
ORDER BY r.stars DESC LIMIT 15;

-- 12.3 IN subquery
SELECT owner_login, owner_type FROM owners
WHERE owner_id IN (SELECT owner_id FROM repositories WHERE stars >= 5000);

-- 12.4 EXISTS
SELECT o.owner_login FROM owners o
WHERE EXISTS (SELECT 1 FROM repositories r WHERE r.owner_id = o.owner_id AND r.is_archived = 1);

-- 12.5 CTE: owner statistics
WITH owner_stats AS (
    SELECT o.owner_login, COUNT(*) AS repos, SUM(r.stars) AS total_stars
    FROM repositories r JOIN owners o ON o.owner_id = r.owner_id
    GROUP BY o.owner_login
)
SELECT *, ROUND(total_stars / repos) AS stars_per_repo
FROM owner_stats WHERE repos >= 3 ORDER BY total_stars DESC LIMIT 10;

-- 12.6 Two CTEs: each language vs the overall average
WITH lang_avg AS (
    SELECT l.language_name, AVG(r.stars) AS avg_stars
    FROM repositories r JOIN languages l ON l.language_id = r.language_id
    GROUP BY l.language_name
),
overall AS (SELECT AVG(stars) AS overall_avg FROM repositories)
SELECT la.language_name, ROUND(la.avg_stars) AS avg_stars, ROUND(o.overall_avg) AS overall_avg,
       ROUND(la.avg_stars - o.overall_avg) AS difference
FROM lang_avg la CROSS JOIN overall o ORDER BY difference DESC;

-- 12.7 Recursive CTE: list of years, including years with zero repos
WITH RECURSIVE years AS (
    SELECT 2010 AS yr UNION ALL SELECT yr + 1 FROM years WHERE yr < 2026
)
SELECT y.yr, COUNT(r.repo_id) AS repos_created
FROM years y LEFT JOIN repositories r ON YEAR(r.created_at) = y.yr
GROUP BY y.yr ORDER BY y.yr;

USE github_demo;

-- 13.1 ROW_NUMBER: top 3 repos in each language
SELECT * FROM (
    SELECT l.language_name, r.full_name, r.stars,
           ROW_NUMBER() OVER (PARTITION BY l.language_id ORDER BY r.stars DESC) AS rn
    FROM repositories r JOIN languages l ON l.language_id = r.language_id
) t WHERE rn <= 3 ORDER BY language_name, rn;

-- 13.2 RANK vs DENSE_RANK
SELECT full_name, stars,
       ROW_NUMBER() OVER (ORDER BY stars DESC) AS row_num,
       RANK()       OVER (ORDER BY stars DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY stars DESC) AS dense_rnk
FROM repositories LIMIT 20;

-- 13.3 LAG + running total: year-over-year growth
WITH yearly AS (
    SELECT YEAR(created_at) AS yr, COUNT(*) AS repos
    FROM repositories GROUP BY YEAR(created_at)
)
SELECT yr, repos, LAG(repos) OVER (ORDER BY yr) AS previous_year,
       ROUND((repos - LAG(repos) OVER (ORDER BY yr)) * 100 / LAG(repos) OVER (ORDER BY yr), 1) AS growth_pct,
       SUM(repos) OVER (ORDER BY yr) AS running_total
FROM yearly ORDER BY yr;

-- 13.4 NTILE: 4 popularity quartiles
SELECT full_name, stars, NTILE(4) OVER (ORDER BY stars DESC) AS quartile
FROM repositories LIMIT 20;

-- 13.5 PERCENT_RANK and share of language total
SELECT l.language_name, r.full_name, r.stars,
       ROUND(PERCENT_RANK() OVER (PARTITION BY l.language_id ORDER BY r.stars) * 100, 1) AS percentile,
       ROUND(r.stars * 100 / SUM(r.stars) OVER (PARTITION BY l.language_id), 2) AS pct_of_language
FROM repositories r JOIN languages l ON l.language_id = r.language_id
ORDER BY r.stars DESC LIMIT 20;

USE github_demo;

-- 14.1 Popularity tiers
SELECT CASE WHEN stars >= 50000 THEN 'Legendary (50k+)'
            WHEN stars >= 10000 THEN 'Very Popular (10k-50k)'
            WHEN stars >= 1000  THEN 'Popular (1k-10k)'
            WHEN stars >= 100   THEN 'Growing (100-1k)'
            ELSE 'Small (<100)' END AS popularity_tier,
       COUNT(*) AS repos
FROM repositories GROUP BY popularity_tier ORDER BY MIN(stars) DESC;

-- 14.2 Activity status from last push date
SELECT CASE WHEN DATEDIFF(ref.max_push, r.pushed_at) <= 30  THEN 'Very Active (<1 month)'
            WHEN DATEDIFF(ref.max_push, r.pushed_at) <= 180 THEN 'Active (<6 months)'
            WHEN DATEDIFF(ref.max_push, r.pushed_at) <= 365 THEN 'Slowing (<1 year)'
            ELSE 'Inactive (1 year+)' END AS activity_status,
       COUNT(*) AS repos
FROM repositories r CROSS JOIN (SELECT MAX(pushed_at) AS max_push FROM repositories) ref
GROUP BY activity_status ORDER BY repos DESC;

-- 14.3 Pivot with SUM(CASE)
SELECT l.language_name,
       SUM(CASE WHEN YEAR(r.created_at) < 2015 THEN 1 ELSE 0 END) AS before_2015,
       SUM(CASE WHEN YEAR(r.created_at) BETWEEN 2015 AND 2019 THEN 1 ELSE 0 END) AS y2015_2019,
       SUM(CASE WHEN YEAR(r.created_at) >= 2020 THEN 1 ELSE 0 END) AS y2020_onwards
FROM repositories r JOIN languages l ON l.language_id = r.language_id
GROUP BY l.language_name ORDER BY y2020_onwards DESC;

-- 14.4 Date functions
SELECT full_name, created_at, TIMESTAMPDIFF(YEAR, created_at, NOW()) AS age_years,
       MONTHNAME(created_at) AS created_month, DAYNAME(created_at) AS created_weekday,
       DATE_FORMAT(created_at, '%d %b %Y') AS created_pretty
FROM repositories ORDER BY stars DESC LIMIT 10;


USE github_demo;

-- 15.1 Top 10 contributors by commits
SELECT ct.username, ct.country, COUNT(*) AS total_commits,
       SUM(c.lines_added) AS lines_added, SUM(c.lines_deleted) AS lines_deleted
FROM commits c
JOIN contributors ct ON ct.contributor_id = c.contributor_id
GROUP BY ct.contributor_id, ct.username, ct.country
ORDER BY total_commits DESC LIMIT 10;

-- 15.2 Commits per country (LEFT JOIN)
SELECT ct.country, COUNT(DISTINCT ct.contributor_id) AS contributors, COUNT(c.commit_id) AS commits,
       ROUND(COUNT(c.commit_id) / COUNT(DISTINCT ct.contributor_id), 1) AS commits_per_person
FROM contributors ct LEFT JOIN commits c ON c.contributor_id = ct.contributor_id
GROUP BY ct.country ORDER BY commits DESC;

-- 15.3 Do popular repos get more commits?
SELECT CASE WHEN r.stars >= 10000 THEN 'Very Popular (10k+)'
            WHEN r.stars >= 1000  THEN 'Popular (1k-10k)'
            WHEN r.stars >= 100   THEN 'Growing (100-1k)'
            ELSE 'Small (<100)' END AS popularity_tier,
       COUNT(DISTINCT r.repo_id) AS repos, COUNT(c.commit_id) AS total_commits,
       ROUND(COUNT(c.commit_id) / COUNT(DISTINCT r.repo_id), 1) AS commits_per_repo
FROM repositories r LEFT JOIN commits c ON c.repo_id = r.repo_id
GROUP BY popularity_tier ORDER BY MIN(r.stars) DESC;

-- 15.4 Lines added vs deleted per language
SELECT l.language_name, COUNT(*) AS commits, SUM(c.lines_added) AS lines_added,
       SUM(c.lines_deleted) AS lines_deleted,
       ROUND(SUM(c.lines_deleted) * 100 / SUM(c.lines_added), 1) AS deleted_pct
FROM commits c
JOIN repositories r ON r.repo_id = c.repo_id
JOIN languages l    ON l.language_id = r.language_id
GROUP BY l.language_name ORDER BY commits DESC;

-- 15.5 Commit activity by year with growth
WITH yearly AS (
    SELECT YEAR(commit_date) AS yr, COUNT(*) AS commits FROM commits GROUP BY YEAR(commit_date)
)
SELECT yr, commits, LAG(commits) OVER (ORDER BY yr) AS previous_year,
       ROUND((commits - LAG(commits) OVER (ORDER BY yr)) * 100 / LAG(commits) OVER (ORDER BY yr), 1) AS growth_pct
FROM yearly ORDER BY yr;

-- 15.6 Issue resolution speed per language
SELECT l.language_name, COUNT(*) AS total_issues, SUM(i.status = 'Closed') AS closed_issues,
       ROUND(SUM(i.status = 'Closed') * 100 / COUNT(*), 1) AS closed_pct,
       ROUND(AVG(CASE WHEN i.status = 'Closed' THEN DATEDIFF(i.closed_at, i.opened_at) END), 1) AS avg_days_to_close
FROM issues i
JOIN repositories r ON r.repo_id = i.repo_id
JOIN languages l    ON l.language_id = r.language_id
GROUP BY l.language_name ORDER BY avg_days_to_close;

-- 15.7 Issue types
SELECT issue_type, COUNT(*) AS total,
       ROUND(AVG(CASE WHEN status = 'Closed' THEN DATEDIFF(closed_at, opened_at) END), 1) AS avg_days_to_close
FROM issues GROUP BY issue_type ORDER BY total DESC;

-- 15.8 Repos with no commits and no issues
SELECT r.full_name, r.stars
FROM repositories r
LEFT JOIN commits c ON c.repo_id = r.repo_id
LEFT JOIN issues  i ON i.repo_id = r.repo_id
WHERE c.commit_id IS NULL AND i.issue_id IS NULL
ORDER BY r.stars DESC LIMIT 10;

-- 15.9 Top contributor of each repo (CTE + ROW_NUMBER)
WITH counts AS (
    SELECT repo_id, contributor_id, COUNT(*) AS commits FROM commits GROUP BY repo_id, contributor_id
),
ranked AS (
    SELECT counts.*, ROW_NUMBER() OVER (PARTITION BY repo_id ORDER BY commits DESC) AS rn FROM counts
)
SELECT r.full_name, ct.username AS top_contributor, k.commits
FROM ranked k
JOIN repositories r  ON r.repo_id = k.repo_id
JOIN contributors ct ON ct.contributor_id = k.contributor_id
WHERE k.rn = 1 ORDER BY k.commits DESC LIMIT 10;

-- 15.10 People who both committed and reported issues
SELECT ct.username, ct.country FROM contributors ct
WHERE ct.contributor_id IN (SELECT opened_by FROM issues)
  AND ct.contributor_id IN (SELECT contributor_id FROM commits)
LIMIT 15;


USE github_demo;

CREATE OR REPLACE VIEW vw_repo_details AS
SELECT r.repo_id, r.full_name, o.owner_login, o.owner_type, l.language_name, lic.license_name,
       r.stars, r.forks, r.watchers, r.open_issues,
       YEAR(r.created_at) AS created_year, r.created_at, r.pushed_at, r.is_archived,
       ROUND(r.forks / NULLIF(r.stars, 0), 3) AS fork_to_star_ratio
FROM repositories r
LEFT JOIN owners o     ON o.owner_id = r.owner_id
LEFT JOIN languages l  ON l.language_id = r.language_id
LEFT JOIN licenses lic ON lic.license_id = r.license_id;

CREATE OR REPLACE VIEW vw_language_summary AS
SELECT language_name, COUNT(*) AS repos, SUM(stars) AS total_stars,
       ROUND(AVG(stars)) AS avg_stars, SUM(forks) AS total_forks, MAX(stars) AS max_stars
FROM vw_repo_details GROUP BY language_name;

CREATE OR REPLACE VIEW vw_yearly_trend AS
SELECT created_year, language_name, COUNT(*) AS repos_created
FROM vw_repo_details WHERE created_year IS NOT NULL
GROUP BY created_year, language_name;

CREATE OR REPLACE VIEW vw_top_owners AS
SELECT owner_login, owner_type, COUNT(*) AS repos, SUM(stars) AS total_stars, SUM(forks) AS total_forks
FROM vw_repo_details WHERE owner_login IS NOT NULL
GROUP BY owner_login, owner_type;

CREATE OR REPLACE VIEW vw_category_summary AS
SELECT c.category_name, c.category_type, COUNT(*) AS repos,
       SUM(r.stars) AS total_stars, ROUND(AVG(r.stars)) AS avg_stars
FROM repositories r
JOIN repo_categories rc ON rc.repo_id = r.repo_id
JOIN categories c       ON c.category_id = rc.category_id
GROUP BY c.category_name, c.category_type;

CREATE OR REPLACE VIEW vw_repo_health AS
SELECT r.repo_id, r.full_name, r.stars,
       (SELECT COUNT(*) FROM commits c WHERE c.repo_id = r.repo_id) AS total_commits,
       (SELECT COUNT(*) FROM issues i  WHERE i.repo_id = r.repo_id) AS total_issues,
       (SELECT COUNT(*) FROM issues i  WHERE i.repo_id = r.repo_id AND i.status = 'Open') AS open_issues_now
FROM repositories r;

-- Use the views like normal tables
SELECT * FROM vw_language_summary ORDER BY total_stars DESC;
SELECT * FROM vw_top_owners ORDER BY total_stars DESC LIMIT 10;
SELECT * FROM vw_yearly_trend WHERE language_name = 'Python' ORDER BY created_year;
SELECT * FROM vw_category_summary ORDER BY avg_stars DESC;
SELECT * FROM vw_repo_health ORDER BY total_commits DESC LIMIT 10;

-- Window function on a view
SELECT created_year, language_name, repos_created,
       RANK() OVER (PARTITION BY created_year ORDER BY repos_created DESC) AS rank_in_year
FROM vw_yearly_trend ORDER BY created_year, rank_in_year;

SHOW FULL TABLES WHERE Table_type = 'VIEW';

USE github_demo;

CREATE INDEX idx_repo_stars    ON repositories (stars);
CREATE INDEX idx_repo_language ON repositories (language_id);
CREATE INDEX idx_repo_created  ON repositories (created_at);

SHOW INDEX FROM repositories;

EXPLAIN SELECT full_name, stars FROM repositories WHERE stars > 10000 ORDER BY stars DESC;

USE github_demo;

DROP PROCEDURE IF EXISTS sp_top_repos_by_language;
DROP FUNCTION IF EXISTS fn_popularity_tier;
DROP TRIGGER IF EXISTS trg_repo_before_delete;

DELIMITER $$

CREATE PROCEDURE sp_top_repos_by_language(IN p_language VARCHAR(100), IN p_limit INT)
BEGIN
    SELECT r.full_name, r.stars, r.forks, r.created_at
    FROM repositories r JOIN languages l ON l.language_id = r.language_id
    WHERE l.language_name = p_language
    ORDER BY r.stars DESC LIMIT p_limit;
END$$

CREATE FUNCTION fn_popularity_tier(p_stars INT)
RETURNS VARCHAR(30)
DETERMINISTIC
BEGIN
    RETURN CASE WHEN p_stars >= 50000 THEN 'Legendary'
                WHEN p_stars >= 10000 THEN 'Very Popular'
                WHEN p_stars >= 1000  THEN 'Popular'
                WHEN p_stars >= 100   THEN 'Growing'
                ELSE 'Small' END;
END$$

CREATE TABLE IF NOT EXISTS repo_audit_log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    repo_id     BIGINT UNSIGNED,
    full_name   VARCHAR(500),
    action_type VARCHAR(20),
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)$$

CREATE TRIGGER trg_repo_before_delete
BEFORE DELETE ON repositories
FOR EACH ROW
BEGIN
    INSERT INTO repo_audit_log (repo_id, full_name, action_type)
    VALUES (OLD.repo_id, OLD.full_name, 'DELETED');
END$$

DELIMITER ;
USE github_demo;

-- Test the procedure
CALL sp_top_repos_by_language('Python', 5);

-- Test the function
SELECT full_name, stars, fn_popularity_tier(stars) AS tier FROM repositories ORDER BY stars DESC LIMIT 10;

-- Test the trigger: add a dummy repo, delete it, then check the log
INSERT INTO repositories (repo_id, repo_name, full_name, stars) VALUES (999999999, 'test-repo', 'demo/test-repo', 1);
DELETE FROM repositories WHERE repo_id = 999999999;
SELECT * FROM repo_audit_log;



USE github_demo;
SET SQL_SAFE_UPDATES = 0;

-- Transaction: try a change, check it, then undo it
START TRANSACTION;
UPDATE repositories SET stars = 0 WHERE language_id = 1;
SELECT COUNT(*) AS repos_with_zero_stars FROM repositories WHERE stars = 0;
ROLLBACK;
SELECT COUNT(*) AS after_rollback FROM repositories WHERE stars = 0;

USE github_demo;

-- Insight 1: language with the most total stars
SELECT language_name, total_stars FROM vw_language_summary ORDER BY total_stars DESC LIMIT 5;

-- Insight 2: years with the most new repos
SELECT created_year, SUM(repos_created) AS repos FROM vw_yearly_trend
GROUP BY created_year ORDER BY repos DESC LIMIT 3;

-- Insight 3: do more stars mean more forks?
SELECT quartile, ROUND(AVG(stars)) AS avg_stars, ROUND(AVG(forks)) AS avg_forks
FROM (SELECT stars, forks, NTILE(4) OVER (ORDER BY stars) AS quartile FROM repositories) t
GROUP BY quartile ORDER BY quartile;

-- Insight 4: language vs framework
SELECT category_type, SUM(repos) AS repos, SUM(total_stars) AS total_stars
FROM vw_category_summary GROUP BY category_type;