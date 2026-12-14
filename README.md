# 🗄️ Enterprise SQL Data Normalization & Reporting Suite

A relational database design, analytical reporting, and PL/SQL automation suite built for **Oracle Database (21c XE / 19c+)**. Demonstrates 3NF schema normalization, strict constraint enforcement, analytical SQL reporting, and trigger-driven audit logging.

## 📂 Repository Structure
- **`01_schema_and_constraints.sql`**: Creates normalized tables (`departments`, `employees`, `projects`, `project_assignments`, `salary_audit_log`) with primary/foreign keys, composite keys, `CHECK` constraints, and seed data.
- **`02_analytical_queries.sql`**: Business reporting queries covering payroll aggregation, window function salary rankings (`DENSE_RANK`), active project resource allocation, and correlated subqueries.
- **`03_plsql_procedures_triggers.sql`**: Implements `trg_audit_employee_salary` for automatic compliance logging and `sp_apply_department_raise` for validated, transactional batch updates.

## ▶️ How to Run (Oracle SQL*Plus / SQL Developer)

```sql
@01_schema_and_constraints.sql
@02_analytical_queries.sql
@03_plsql_procedures_triggers.sql

-- Test the stored procedure & trigger:
SET SERVEROUTPUT ON;
EXEC sp_apply_department_raise(20, 8.5);
SELECT * FROM salary_audit_log;
