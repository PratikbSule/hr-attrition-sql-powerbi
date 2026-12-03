# HR Employee Attrition Analysis | SQL & Power BI

An end-to-end data analytics project examining employee turnover across **1,470 employee records** to identify high-risk segments, key attrition drivers, and actionable retention strategies.

---

## Project Overview
* **Dataset:** 1,470 employee records covering demographics, job roles, compensation, tenure, and work-life factors (received pre-cleaned).
* **Overall Attrition Rate:** **16.12%** (237 employees left vs. 1,233 retained).
* **Objective:** Query the HR dataset in SQL to uncover turnover patterns, then build an interactive Power BI dashboard for executive decision-making.

---

## Tech Stack & Workflow
* **SQL:** KPI aggregations (`CASE WHEN`, `GROUP BY`, CTEs, window functions) and segment-level attrition analysis.
* **Power BI:** Data modeling, DAX measures (Attrition Rate %, Total Attrition, Active Headcount), and multi-page interactive visual reporting.

---

## Key Insights & High-Risk Segments
* **Overall Turnover:** **16.12%** of the workforce left the organization (237 out of 1,470 employees).
* **High-Risk Segment:** **57.53%** attrition among the highest-risk employee profile (e.g., junior/overtime-heavy roles).
* **Overtime Impact:** Employees working overtime experienced a **30.53%** attrition rate, significantly outpacing non-overtime staff.
* **Department Trends:** **Sales** recorded the highest department attrition rate (**20.63%**), followed closely by **Human Resources** at **19.05%**—both exceeding the company-wide benchmark.
* **Role-Level Vulnerability:** **Sales Representatives** had the highest job-role turnover (**39.76%**), indicating acute early-career or quota-driven churn.
*

---

## Business Recommendations
1. **Audit Overtime & Workload:** Monitor teams with sustained overtime and redistribute workloads to reduce burnout.
2. **Early-Tenure Onboarding Support:** Strengthen 90-day check-ins and mentorship for new hires in high-turnover roles.
3. **Compensation & Career Path Reviews:** Benchmark pay bands and clarify promotion timelines for mid-tenure employees.

---

## Dashboard Preview

### 1. Executive Overview
![Executive Overview](Screenshots/Overview_page.png)

### 2. Attrition Drivers & Deep Dive
![Attrition Drivers](Screenshots/Attrition_drivers.png)

---

## Repository Structure
```text
hr-attrition-sql-powerbi/
├── README.md
├── Data/
│   └── HR_attrition.csv
├── SQL/
│   └── Attrition_Analysis.sql
├── PowerBI/
│   └── HR_Attrition_Analysis.pbix
└── Screenshots/
    ├── overview_page.png
    └── attrition_drivers.png