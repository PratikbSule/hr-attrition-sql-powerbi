Alter table hr_attrition
rename column ï»¿Age to Age;

-- ============================================================================
-- HR ATTRITION EXPLORATORY ANALYSIS (MYSQL)
-- Creates a working staging table and breaks down attrition rates across
-- departments, roles, education, overtime, tenure buckets, and risk tiers.
-- ============================================================================

-- Create staging table with selected demographic, role, compensation, and tenure columns
CREATE TABLE hr_staging AS
SELECT
    EmployeeNumber,
    Attrition,
    Age,
    Gender,
    MaritalStatus,
    Education,
    EducationField,
    DistanceFromHome,
    Department,
    JobRole,
    JobLevel,
    PercentSalaryHike,
    PerformanceRating,
    OverTime,
    StockOptionLevel,
    YearsSinceLastPromotion,
    JobSatisfaction,
    EnvironmentSatisfaction,
    MonthlyIncome,
    YearsAtCompany
FROM hr_attrition;

-- Verify total row count in staging table
SELECT COUNT(*) FROM hr_staging;

-- Inspect distinct values across key categorical dimensions
SELECT DISTINCT Attrition FROM hr_staging;
SELECT DISTINCT Department FROM hr_staging;
SELECT DISTINCT JobRole FROM hr_staging;

-- Baseline headcount for employees who left vs. stayed
SELECT COUNT(*) FROM hr_staging
WHERE Attrition = 'yes';

SELECT COUNT(*) FROM hr_staging
WHERE Attrition = 'no';

-- Attrition rate by department (highest attrition first)
SELECT
    Department,
    COUNT(*) AS Total_Employess,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY Department
ORDER BY Attrition_rate_percentage DESC;

-- Attrition rate by job role
SELECT
    JobRole,
    COUNT(*) AS Total_Employess,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY JobRole
ORDER BY Attrition_rate_percentage DESC;

-- Attrition rate by education field
SELECT
    EducationField,
    COUNT(*) AS Total_Employess,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY EducationField
ORDER BY Attrition_rate_percentage DESC;

-- Impact of overtime on attrition rate
SELECT
    OverTime,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY OverTime
ORDER BY Attrition_rate_percentage DESC;

-- Compare role-level pay and attrition against department pay benchmarks and rank roles by attrition
WITH Role_Summary AS (
    SELECT
        JobRole,
        Department,
        COUNT(*) AS Total_Employees,
        ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income,
        ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
    FROM hr_staging
    GROUP BY JobRole, Department
)
SELECT
    Department,
    JobRole,
    Average_Monthly_Income,
    Attrition_rate_percentage,
    ROUND(AVG(Average_Monthly_Income) OVER (PARTITION BY Department), 2) AS Dept_avg_of_roles,
    RANK() OVER (ORDER BY Attrition_rate_percentage DESC) AS Attrition_rate
FROM Role_Summary
ORDER BY Attrition_rate;

-- Breakdown by job role and overtime status
SELECT
    JobRole,
    OverTime,
    COUNT(*) AS Total_Employees,
    ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY JobRole, OverTime;

-- Attrition breakdown across gender and marital status
SELECT
    Gender,
    MaritalStatus,
    COUNT(*) AS Total_Employess,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY Gender, MaritalStatus
ORDER BY Attrition_rate_percentage DESC;

-- Group company tenure into four career stages and compare attrition + promotion recency
SELECT
    CASE
        WHEN YearsAtCompany <= 2 THEN '0-2 Years (New Hire)'
        WHEN YearsAtCompany BETWEEN 3 AND 5 THEN '3-5 Years (Mid-Tenuare)'
        WHEN YearsAtCompany BETWEEN 6 AND 10 THEN '6-10 Years (Experienced)'
        ELSE '10+ years (Veteran)'
    END AS Tenture_groups,
    COUNT(*) AS Total_Employees,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*), 2) AS Attrition_rate_percentage,
    ROUND(AVG(YearsSinceLastPromotion), 2) AS Avg_years_since_promotion
FROM hr_staging
GROUP BY Tenture_groups
ORDER BY Attrition_rate_percentage DESC;

-- Segment employees into custom risk tiers based on tenure, overtime, and monthly pay (<= 5000)
WITH Risk_Profiles AS (
    SELECT
        EmployeeNumber,
        Attrition,
        CASE
            WHEN YearsAtCompany <= 2 AND OverTime = 'yes' AND MonthlyIncome <= 5000 THEN 'High Risk (New + Overtime + Less Pay)'
            WHEN YearsAtCompany <= 2 OR OverTime = 'yes' THEN 'Moderate'
            ELSE 'Low Risk (Stable Tenuare & No Overtime'
        END AS Risk_tiers
    FROM hr_staging
)
SELECT
    Risk_tiers,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100.0 / COUNT(*), 2) AS Attrition_rate_percentage
FROM Risk_Profiles
GROUP BY Risk_tiers
ORDER BY Attrition_rate_percentage DESC;
