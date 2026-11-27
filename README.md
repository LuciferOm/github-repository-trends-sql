# GitHub Repository Trends: A SQL Data Analysis Project

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue)
![SQL](https://img.shields.io/badge/Language-SQL-orange)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

Which programming languages and frameworks do developers love most, and how has that changed over the years? I used SQL to explore GitHub repository data and find out.

This project takes 17 CSV files of GitHub repositories, cleans them, organises them into a 9-table relational database, and answers business questions using joins, CTEs, window functions, views, stored procedures and triggers.

---

## Table of Contents
- [Project Overview](#project-overview)
- [Dataset](#dataset)
- [Tools Used](#tools-used)
- [Repository Structure](#repository-structure)
- [Database Design](#database-design)
- [How to Run This Project](#how-to-run-this-project)
- [SQL Skills Demonstrated](#sql-skills-demonstrated)
- [Sample Queries](#sample-queries)
- [Questions the Analysis Answers](#questions-the-analysis-answers)
- [Challenges and Solutions](#challenges-and-solutions)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Project Overview

GitHub is where developers store and share code. Each project is called a **repository**, and it can earn **stars** (like a "like") and **forks** (copies made by other developers). These numbers show what the developer community finds useful.

**Goals**
- Find which languages and frameworks are the most popular
- See how repository creation changed year by year
- Check whether more stars mean more forks
- Compare languages with frameworks
- Practise writing clean, advanced SQL on a realistic dataset

---

## Dataset

**Source:** Kaggle, *GitHub Tech Stack: Languages & Frameworks*

| Item | Details |
|---|---|
| Files | 17 CSV files |
| Language files (6) | Go, Java, JavaScript, PHP, Python, Rust |
| Framework files (11) | Angular, Django, Flask, Next.js, Node.js, PyTorch, React, React Native, Spring Boot, TensorFlow, Vue.js |
| Columns per file | 25 |
| Key columns | `repo_id`, `name`, `full_name`, `owner`, `stars`, `forks`, `open_issues`, `language`, `license`, `topics`, `created_at`, `pushed_at`, `is_fork`, `is_archived` |

> The CSV files are not stored in this repository. Download them from Kaggle and place them in the `data/` folder.

### Note on the sample database

To make the project easy to run without downloading anything, I also wrote SQL that **generates a sample database** (`github_demo`). This data is **synthetic**: owner names, repository names, stars and dates are computer-generated and shaped like real GitHub data. Any results from the sample database are for demonstration only and are **not real GitHub statistics**.

---

## Tools Used

- **MySQL 8.0** (window functions and CTEs need version 8.0 or higher)
- **MySQL Workbench** (running queries and creating the EER diagram)
- **Kaggle** (dataset)
- **Git and GitHub** (version control and portfolio)

---

## Repository Structure

```
github-repository-trends-sql/
├── README.md
├── data/                     <- place the downloaded Kaggle CSV files here
├── sql/
│   ├── 01_real_data_import_and_analysis.sql
│   └── 02_sample_database_and_analysis.sql
├── screenshots/
│   └── eer_diagram.png
└── presentation/
    └── GitHub_Trends_SQL_Project.pptx
```

---

## Database Design

The sample database has **9 tables** connected by foreign keys.

| Table | Purpose | Sample rows |
|---|---|---|
| `owners` | People and organisations that own repositories | 40 |
| `languages` | Programming languages | 8 |
| `licenses` | Open-source licenses | 6 |
| `categories` | The 17 language and framework categories | 17 |
| `repositories` | Main table: stars, forks, dates, topics | 400 |
| `repo_categories` | Bridge table linking repositories to categories | generated |
| `contributors` | Developers who commit and report issues | 150 |
| `commits` | Commit history for each repository | 3,000 |
| `issues` | Issues opened on repositories, open or closed | 1,500 |

**Relationships**
- `owners`, `languages` and `licenses` each have many `repositories`
- `repositories` and `categories` have a many-to-many relationship through `repo_categories`. One repo can be in a language category and a framework category.
- `commits` and `issues` link `repositories` to `contributors`

![EER Diagram](screenshots/eer_diagram.png)

---

## How to Run This Project

### Option A: Quick start with the sample database (no downloads)

1. Install MySQL Server 8.0+ and MySQL Workbench.
2. Open Workbench and connect to your local server.
3. Open `sql/02_sample_database_and_analysis.sql`.
4. Run the steps in order. Select a step and press `Ctrl + Enter`:
   - **Steps 1 to 8** create the `github_demo` database and fill all 9 tables
   - **Steps 9 to 19** run the analysis queries
5. Check the row counts in Step 8. You should see 400 rows in `repositories`, 3,000 in `commits` and 1,500 in `issues`.

### Option B: Use the real Kaggle data

1. Download the dataset from Kaggle and unzip it into `data/`.
2. Open `sql/01_real_data_import_and_analysis.sql` in Workbench.
3. Run **Step 1** to create the `github_trends` database and the `repos_raw` staging table.
4. Import each CSV: right-click `repos_raw`, choose **Table Data Import Wizard**, select the file, choose **Use existing table**, and finish.
5. Right after each import, run the matching `UPDATE ... SET source_file = '...'` line from Step 2, so every row remembers which file it came from. Do this once per file.
6. Run Steps 3 to 5 to check, clean and load the final tables.
7. Run the analysis queries (Parts A to K).

### Create the EER diagram

1. In Workbench, click **Database > Reverse Engineer** (`Ctrl + R`).
2. Choose your connection and select the database (`github_demo` or `github_trends`).
3. Keep **Import MySQL Table Objects** ticked, then click **Execute** and **Finish**.
4. Arrange the tables, then use **Model > Relationship Notation > Crow's Foot**.
5. Export with **File > Export > Export as PNG**.

---

## SQL Skills Demonstrated

| Topic | What I used |
|---|---|
| Basics | `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT`, `LIKE`, `BETWEEN`, `IN`, `IS NULL` |
| Aggregations | `GROUP BY`, `HAVING`, `COUNT`, `SUM`, `AVG`, `MIN`, `MAX` |
| Joins | `INNER`, `LEFT`, `SELF`, `CROSS` and `UNION` across multiple tables |
| Subqueries | Correlated subqueries, `IN`, `EXISTS`, derived tables |
| CTEs | Single, multiple and recursive CTEs |
| Window functions | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `NTILE`, `PERCENT_RANK`, running totals |
| `CASE` and dates | Popularity tiers, pivots, `TIMESTAMPDIFF`, `DATE_FORMAT`, `STR_TO_DATE` |
| Data cleaning | Removing duplicates and blank rows, trimming, type conversion |
| Database objects | Views, indexes, stored procedure, user-defined function, trigger, transaction |

In total the project contains **46 numbered analysis queries**, **6 views**, **1 stored procedure**, **1 function** and **1 trigger**.

---

## Sample Queries

**Top 3 repositories in each language (window function)**

```sql
SELECT * FROM (
    SELECT l.language_name, r.full_name, r.stars,
           ROW_NUMBER() OVER (
               PARTITION BY l.language_id
               ORDER BY r.stars DESC) AS rn
    FROM repositories r
    JOIN languages l ON l.language_id = r.language_id
) t
WHERE rn <= 3
ORDER BY language_name, rn;
```

**Year-over-year growth in new repositories (CTE and LAG)**

```sql
WITH yearly AS (
    SELECT YEAR(created_at) AS yr, COUNT(*) AS repos
    FROM repositories
    GROUP BY YEAR(created_at)
)
SELECT yr, repos,
       LAG(repos) OVER (ORDER BY yr) AS previous_year,
       ROUND((repos - LAG(repos) OVER (ORDER BY yr)) * 100
             / LAG(repos) OVER (ORDER BY yr), 1) AS growth_pct
FROM yearly
ORDER BY yr;
```

**Popularity tiers (CASE)**

```sql
SELECT CASE WHEN stars >= 50000 THEN 'Legendary (50k+)'
            WHEN stars >= 10000 THEN 'Very Popular (10k-50k)'
            WHEN stars >= 1000  THEN 'Popular (1k-10k)'
            WHEN stars >= 100   THEN 'Growing (100-1k)'
            ELSE 'Small (<100)' END AS popularity_tier,
       COUNT(*) AS repos
FROM repositories
GROUP BY popularity_tier
ORDER BY MIN(stars) DESC;
```

**Reusable view and stored procedure**

```sql
SELECT * FROM vw_language_summary ORDER BY total_stars DESC;

CALL sp_top_repos_by_language('Python', 5);
```

---

## Questions the Analysis Answers

| Question | Answered with |
|---|---|
| Which language has the most total stars? | `vw_language_summary` |
| Which years had the most new repositories? | `vw_yearly_trend` |
| Do more stars mean more forks? | `NTILE` quartile comparison |
| Are languages or frameworks more popular? | `vw_category_summary` |
| Which owners dominate? | `vw_top_owners` |
| How quickly are issues closed in each language? | `issues` joined to `languages` |

<!-- ADD YOUR RESULTS HERE: after running the insight queries on the real Kaggle data,
     write 4 to 6 findings with real numbers, for example:
     "Python repositories have the highest total stars (X stars across Y repositories)." -->

---

## Challenges and Solutions

| Challenge | Solution |
|---|---|
| The same repository appears in several files (a Django repo is also a Python repo) | A bridge table, `repo_categories`, links one repo to many categories without repeating rows |
| Dates stored as text | Converted with `STR_TO_DATE` so results can be grouped by year |
| Mixed data types in the raw files | Imported everything as text first, then cast numbers safely |
| MySQL Workbench errors when re-running scripts | Used `DROP TABLE IF EXISTS` and turned off safe update mode for clean-up queries |

---

## Future Improvements

- Build a Power BI or Tableau dashboard on top of the database
- Collect more data from the GitHub API
- Add more years and more frameworks
- Add a repository-level activity score

---

## Author

IT student and aspiring data analyst. Feel free to connect with me on LinkedIn and share your feedback on this project.

If you found this project useful, please give it a star on GitHub.
