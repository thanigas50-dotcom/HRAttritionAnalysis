-- ================================================
-- SQL-Based HR Attrition Analysis
-- Dataset: IBM HR Analytics (1,470 records)
-- Tool: Oracle SQL 10g
-- ================================================

-- Query 1: Overall Attrition Rate
SELECT 
    COUNT(*) AS total_employees,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS total_attrition,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM system.hr_attrition;

-- Query 2: Attrition by Department
SELECT 
    department,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY department
ORDER BY attrition_pct DESC;

-- Query 3 — Attrition by Age Group:
SELECT 
    CASE 
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        ELSE '55+'
    END AS age_group,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY 
    CASE 
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        ELSE '55+'
    END
ORDER BY attrition_pct DESC;

-- Query 4 — Attrition by Salary Band:
SELECT 
    CASE 
        WHEN monthlyincome < 3000 THEN 'Low (<3K)'
        WHEN monthlyincome BETWEEN 3000 AND 6000 THEN 'Medium (3K-6K)'
        WHEN monthlyincome BETWEEN 6001 AND 10000 THEN 'High (6K-10K)'
        ELSE 'Very High (>10K)'
    END AS salary_band,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY 
    CASE 
        WHEN monthlyincome < 3000 THEN 'Low (<3K)'
        WHEN monthlyincome BETWEEN 3000 AND 6000 THEN 'Medium (3K-6K)'
        WHEN monthlyincome BETWEEN 6001 AND 10000 THEN 'High (6K-10K)'
        ELSE 'Very High (>10K)'
    END
ORDER BY attrition_pct DESC;
-- Query 5 — Attrition by Job Role:
SELECT jobrole,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY jobrole
ORDER BY attrition_pct DESC;

-- Query 6 — Overtime vs Attrition:
SELECT overtime,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY overtime
ORDER BY attrition_pct DESC;

-- Query 7 — Business Travel:

SELECT businesstravel,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY businesstravel
ORDER BY attrition_pct DESC;

-- Query 8 — Avg Income by Department:

SELECT department,
    ROUND(AVG(monthlyincome), 2) AS avg_income,
    ROUND(AVG(yearsatcompany), 2) AS avg_tenure,
    COUNT(*) AS headcount
FROM system.hr_attrition
GROUP BY department
ORDER BY avg_income DESC;

-- Query 9 — CTE: High Risk Employees:

WITH high_risk AS (
    SELECT jobrole, department, age, monthlyincome,
        yearsatcompany, jobsatisfaction, attrition
    FROM system.hr_attrition
    WHERE jobsatisfaction <= 2
        AND environmentsatisfaction <= 2
        AND overtime = 'Yes'
)
SELECT department,
    COUNT(*) AS high_risk_count,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS actually_left
FROM high_risk
GROUP BY department
ORDER BY high_risk_count DESC;

-- Query 10 — CTE: Department KPI:

WITH dept_summary AS (
    SELECT department,
        COUNT(*) AS total_emp,
        ROUND(AVG(monthlyincome), 2) AS avg_salary,
        ROUND(AVG(age), 1) AS avg_age,
        ROUND(AVG(yearsatcompany), 1) AS avg_tenure,
        SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS left_count
    FROM system.hr_attrition
    GROUP BY department
)
SELECT department, total_emp, avg_salary, avg_age,
    avg_tenure, left_count,
    ROUND(left_count * 100.0 / total_emp, 2) AS attrition_pct
FROM dept_summary
ORDER BY attrition_pct DESC;

-- Query 11 — Window: Salary Rank:

SELECT jobrole, department, monthlyincome,
    RANK() OVER (PARTITION BY department ORDER BY monthlyincome DESC) AS salary_rank,
    ROUND(AVG(monthlyincome) OVER (PARTITION BY department), 2) AS dept_avg_salary
FROM system.hr_attrition
ORDER BY department, salary_rank;

-- Query 12 — Window: Running Attrition:
SELECT age,
    COUNT(*) AS left_count,
    SUM(COUNT(*)) OVER (ORDER BY age) AS running_total_attrition
FROM system.hr_attrition
WHERE attrition = 'Yes'
GROUP BY age
ORDER BY age;

-- Query 13 — Job Satisfaction:
SELECT jobsatisfaction,
    CASE jobsatisfaction
        WHEN 1 THEN 'Low'
        WHEN 2 THEN 'Medium'
        WHEN 3 THEN 'High'
        WHEN 4 THEN 'Very High'
    END AS satisfaction_label,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY jobsatisfaction
ORDER BY jobsatisfaction;
-- Query 14 — Work Life Balance:
SELECT worklifebalance,
    CASE worklifebalance
        WHEN 1 THEN 'Bad'
        WHEN 2 THEN 'Good'
        WHEN 3 THEN 'Better'
        WHEN 4 THEN 'Best'
    END AS balance_label,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY worklifebalance
ORDER BY worklifebalance;

-- Query 15 — Gender:
SELECT gender,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY gender;

-- Query 16 — Tenure Groups:
SELECT 
    CASE 
        WHEN yearsatcompany <= 2  THEN '0-2 Years'
        WHEN yearsatcompany <= 5  THEN '3-5 Years'
        WHEN yearsatcompany <= 10 THEN '6-10 Years'
        ELSE '10+ Years'
    END AS tenure_group,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY 
    CASE 
        WHEN yearsatcompany <= 2  THEN '0-2 Years'
        WHEN yearsatcompany <= 5  THEN '3-5 Years'
        WHEN yearsatcompany <= 10 THEN '6-10 Years'
        ELSE '10+ Years'
    END
ORDER BY attrition_pct DESC;

-- Query 17 — CTE + Window: Role Breakdown:
WITH role_data AS (
    SELECT department, jobrole,
        COUNT(*) AS total,
        SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited
    FROM system.hr_attrition
    GROUP BY department, jobrole
)
SELECT department, jobrole, total, attrited,
    ROUND(attrited * 100.0 / total, 2) AS attrition_pct,
    RANK() OVER (PARTITION BY department ORDER BY attrited DESC) AS rank_in_dept
FROM role_data
ORDER BY department, rank_in_dept;

-- Query 18 — Promotion History:
SELECT 
    CASE 
        WHEN yearssincelastpromotion = 0 THEN 'Just Promoted'
        WHEN yearssincelastpromotion <= 2 THEN '1-2 Years'
        WHEN yearssincelastpromotion <= 5 THEN '3-5 Years'
        ELSE '5+ Years'
    END AS promotion_group,
    COUNT(*) AS total,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_pct
FROM system.hr_attrition
GROUP BY 
    CASE 
        WHEN yearssincelastpromotion = 0 THEN 'Just Promoted'
        WHEN yearssincelastpromotion <= 2 THEN '1-2 Years'
        WHEN yearssincelastpromotion <= 5 THEN '3-5 Years'
        ELSE '5+ Years'
    END
ORDER BY attrition_pct DESC;
-- Query 19 — Master KPI Report:
SELECT 'Total Employees' AS kpi, COUNT(*) AS value FROM system.hr_attrition
UNION ALL
SELECT 'Total Attrition', SUM(CASE WHEN attrition='Yes' THEN 1 ELSE 0 END) FROM system.hr_attrition
UNION ALL
SELECT 'Attrition Rate %', ROUND(SUM(CASE WHEN attrition='Yes' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) FROM system.hr_attrition
UNION ALL
SELECT 'Avg Monthly Income', ROUND(AVG(monthlyincome),2) FROM system.hr_attrition
UNION ALL
SELECT 'Avg Age', ROUND(AVG(age),1) FROM system.hr_attrition
UNION ALL
SELECT 'Avg Years at Company', ROUND(AVG(yearsatcompany),1) FROM system.hr_attrition;
-- Query 20 — Income Percentile:
SELECT jobrole, department, monthlyincome,
    ROUND(PERCENT_RANK() OVER (ORDER BY monthlyincome) * 100, 2) AS income_percentile,
    NTILE(4) OVER (ORDER BY monthlyincome) AS income_quartile
FROM system.hr_attrition
ORDER BY income_percentile DESC;
