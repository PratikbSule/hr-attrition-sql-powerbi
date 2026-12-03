CREATE TABLE hr_staging AS
SELECT EmployeeNumber,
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
from hr_employee_attrition_raw;

SELECT COUNT(*) FROM hr_staging;

SELECT DISTINCT Attrition FROM hr_staging;
SELECT DISTINCT Department FROM hr_staging;
SELECT DISTINCT JobRole FROM hr_staging;

SELECT count(*) FROM hr_staging
WHERE Attrition = 'yes';

SELECT count(*) FROM hr_staging
WHERE Attrition = 'no';

SELECT Department, COUNT(*) AS Total_Employess,
	SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
	SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage
FROM hr_staging
GROUP BY Department
ORDER BY Attrition_rate_percentage DESC;

SELECT JobRole, COUNT(*) AS Total_Employess,
	SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
	SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
GROUP BY JobRole
ORDER BY Attrition_rate_percentage DESC;

SELECT EducationField, COUNT(*) AS Total_Employess,
	SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
	SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
GROUP BY EducationField
ORDER BY Attrition_rate_percentage DESC;

SELECT OverTime, COUNT(*) AS Total_Employees,
	SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
	SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
GROUP BY OverTime
ORDER BY Attrition_rate_percentage DESC;

WITH Role_Summary AS (
		SELECT JobRole, Department, COUNT(*) AS Total_Employees, 
		ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income,
		ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
Group by JobRole, Department
)
SELECT Department,
		JobRole,
        Average_Monthly_Income,
        Attrition_rate_percentage,
        ROUND(AVG(Average_Monthly_Income) OVER (PARTITION BY Department),2) AS Dept_avg_of_roles,
        RANK() OVER (ORDER BY Attrition_rate_percentage DESC) AS Attrition_rate
fROM Role_Summary
ORDER BY Attrition_rate;

SELECT JobRole, OverTime, COUNT(*) AS Total_Employees, 
		ROUND(AVG(MonthlyIncome), 2) AS Average_Monthly_Income,
		ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
Group by JobRole, OverTime;

SELECT Gender, MaritalStatus, COUNT(*) AS Total_Employess,
	SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
	SUM(CASE WHEN Attrition = 'no' THEN 1 OR 0 END) AS Active_Employess,
    ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage 
FROM hr_staging
GROUP BY Gender, MaritalStatus
ORDER BY Attrition_rate_percentage DESC;

SELECT 
	CASE
		WHEN YearsAtCompany <= 2 THEN '0-2 Years (New Hire)'
        WHEN YearsAtCompany BETWEEN 3 AND 5 THEN '3-5 Years (Mid-Tenuare)'
        WHEN YearsAtCompany BETWEEN 6 AND 10 THEN '6-10 Years (Experienced)'
        ELSE '10+ years (Veteran)'
END AS Tenture_groups,
	COUNT(*) AS Total_Employees,
	ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100 / COUNT(*),2) AS Attrition_rate_percentage, 
	ROUND(AVG(YearsSinceLastPromotion), 2) AS Avg_years_since_promotion
FROM hr_staging
GROUP BY Tenture_groups
ORDER BY Attrition_rate_percentage DESC;

WITH Risk_Profiles AS
(
	SELECT EmployeeNumber,
			Attrition,
            CASE 
				WHEN YearsAtCompany <=2 AND OverTime = 'yes' AND MonthlyIncome <= 5000 Then 'High Risk (New + Overtime + Less Pay)'
                When YearsAtCompany <=2 OR OverTime = 'yes' THEN 'Moderate'
                ELSE 'Low Risk (Stable Tenuare & No Overtime'
			END AS Risk_tiers
	FROM hr_staging
    )
    SELECT 
		Risk_tiers,
        Count(*) AS Total_Employees,
        SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) AS Attrition_Count,
        ROUND(SUM(CASE WHEN Attrition = 'yes' THEN 1 OR 0 END) * 100.0 / COUNT(*),2) AS Attrition_rate_percentage
FROM Risk_Profiles
GROUP BY Risk_tiers
ORDER BY  Attrition_rate_percentage DESC;

        
