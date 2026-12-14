-- ============================================================================
-- 02_analytical_queries.sql
-- Business Reporting & Data Validation Queries (Oracle SQL)
-- ============================================================================

-- 1. Department Headcount, Total Payroll & Budget Utilization
SELECT
    d.dept_id,
    d.dept_name,
    d.location,
    COUNT(e.emp_id)                          AS headcount,
    NVL(SUM(e.salary), 0)                    AS monthly_payroll,
    ROUND(NVL(AVG(e.salary), 0), 2)          AS avg_salary,
    ROUND((NVL(SUM(e.salary), 0) * 12 / NULLIF(d.budget, 0)) * 100, 2) AS annual_budget_pct
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name, d.location, d.budget
HAVING COUNT(e.emp_id) >= 1
ORDER BY monthly_payroll DESC;

-- 2. Employee Salary Ranking Within Each Department (Window Function)
SELECT
    d.dept_name,
    e.emp_id,
    e.full_name,
    e.job_role,
    e.salary,
    DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_salary_rank,
    e.salary - ROUND(AVG(e.salary) OVER (PARTITION BY e.dept_id), 2)   AS diff_from_dept_avg
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

-- 3. Active Project Workload & Resource Allocation Summary
SELECT
    p.project_id,
    p.project_name,
    d.dept_name                           AS owning_department,
    COUNT(pa.emp_id)                      AS assigned_staff,
    NVL(SUM(pa.allocated_hours), 0)       AS total_weekly_hours
FROM projects p
JOIN departments d ON p.dept_id = d.dept_id
LEFT JOIN project_assignments pa ON p.project_id = pa.project_id
WHERE p.status = 'ACTIVE'
GROUP BY p.project_id, p.project_name, d.dept_name
ORDER BY total_weekly_hours DESC;

-- 4. Data Integrity Check: Employees Earning Above Their Department Average
SELECT
    e.emp_id,
    e.full_name,
    e.dept_id,
    e.salary
FROM employees e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.dept_id = e.dept_id
);
