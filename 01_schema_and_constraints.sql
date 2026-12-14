-- ============================================================================
-- 01_schema_and_constraints.sql
-- Normalized Relational Schema with Integrity Constraints (Oracle SQL)
-- ============================================================================

-- Drop existing tables in dependency order
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE salary_audit_log CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE project_assignments CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE projects CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE employees CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE departments CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- 1. Departments Table
CREATE TABLE departments (
    dept_id      NUMBER(4)     CONSTRAINT pk_departments PRIMARY KEY,
    dept_name    VARCHAR2(50)  CONSTRAINT nn_dept_name NOT NULL
                               CONSTRAINT uq_dept_name UNIQUE,
    location     VARCHAR2(50)  DEFAULT 'Bengaluru' NOT NULL,
    budget       NUMBER(12, 2) CONSTRAINT chk_dept_budget CHECK (budget >= 0)
);

-- 2. Employees Table
CREATE TABLE employees (
    emp_id       NUMBER(6)     CONSTRAINT pk_employees PRIMARY KEY,
    full_name    VARCHAR2(80)  CONSTRAINT nn_emp_name NOT NULL,
    email        VARCHAR2(100) CONSTRAINT nn_emp_email NOT NULL
                               CONSTRAINT uq_emp_email UNIQUE,
    job_role     VARCHAR2(50)  NOT NULL,
    salary       NUMBER(10, 2) CONSTRAINT chk_emp_salary CHECK (salary > 0),
    hire_date    DATE          DEFAULT SYSDATE NOT NULL,
    dept_id      NUMBER(4)     CONSTRAINT fk_emp_dept REFERENCES departments(dept_id)
);

-- 3. Projects Table
CREATE TABLE projects (
    project_id   NUMBER(5)     CONSTRAINT pk_projects PRIMARY KEY,
    project_name VARCHAR2(100) CONSTRAINT nn_proj_name NOT NULL,
    start_date   DATE          NOT NULL,
    end_date     DATE,
    status       VARCHAR2(20)  DEFAULT 'ACTIVE'
                               CONSTRAINT chk_proj_status CHECK (status IN ('ACTIVE', 'COMPLETED', 'ON_HOLD')),
    dept_id      NUMBER(4)     CONSTRAINT fk_proj_dept REFERENCES departments(dept_id),
    CONSTRAINT chk_proj_dates  CHECK (end_date IS NULL OR end_date >= start_date)
);

-- 4. Project Assignments (Composite Primary Key)
CREATE TABLE project_assignments (
    emp_id          NUMBER(6)    CONSTRAINT fk_assign_emp REFERENCES employees(emp_id) ON DELETE CASCADE,
    project_id      NUMBER(5)    CONSTRAINT fk_assign_proj REFERENCES projects(project_id) ON DELETE CASCADE,
    allocated_hours NUMBER(4, 1) CONSTRAINT chk_alloc_hours CHECK (allocated_hours BETWEEN 1 AND 60),
    assigned_role   VARCHAR2(40) NOT NULL,
    CONSTRAINT pk_project_assignments PRIMARY KEY (emp_id, project_id)
);

-- 5. Audit Log Table (Populated via Trigger)
CREATE TABLE salary_audit_log (
    audit_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    emp_id       NUMBER(6)     NOT NULL,
    old_salary   NUMBER(10, 2),
    new_salary   NUMBER(10, 2),
    changed_by   VARCHAR2(50),
    changed_at   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- Seed Sample Data
INSERT INTO departments VALUES (10, 'Data Engineering', 'Bengaluru', 2500000);
INSERT INTO departments VALUES (20, 'QA Automation', 'Hyderabad', 1800000);
INSERT INTO departments VALUES (30, 'Product Operations', 'Chennai', 1500000);

INSERT INTO employees VALUES (1001, 'Aarav Sharma', 'aarav.sharma@corp.example', 'Lead Data Engineer', 145000, DATE '2024-03-15', 10);
INSERT INTO employees VALUES (1002, 'Meera Nair', 'meera.nair@corp.example', 'SQL Analyst', 92000, DATE '2024-07-01', 10);
INSERT INTO employees VALUES (1003, 'Rohan Verma', 'rohan.verma@corp.example', 'SDET Automation', 110000, DATE '2024-05-10', 20);
INSERT INTO employees VALUES (1004, 'Ananya Rao', 'ananya.rao@corp.example', 'QA Engineer', 78000, DATE '2025-01-20', 20);
INSERT INTO employees VALUES (1005, 'Vikram Patel', 'vikram.patel@corp.example', 'Operations Lead', 120000, DATE '2023-11-12', 30);

INSERT INTO projects VALUES (501, 'ETL Warehouse Migration', DATE '2026-01-10', NULL, 'ACTIVE', 10);
INSERT INTO projects VALUES (502, 'Playwright Regression Suite', DATE '2026-02-01', NULL, 'ACTIVE', 20);
INSERT INTO projects VALUES (503, 'Vendor SLA Reconciliation', DATE '2025-09-01', DATE '2025-12-20', 'COMPLETED', 30);

INSERT INTO project_assignments VALUES (1001, 501, 30.0, 'Architect');
INSERT INTO project_assignments VALUES (1002, 501, 35.0, 'ETL Developer');
INSERT INTO project_assignments VALUES (1003, 502, 40.0, 'Automation Lead');
INSERT INTO project_assignments VALUES (1004, 502, 25.0, 'Test Engineer');
INSERT INTO project_assignments VALUES (1005, 503, 20.0, 'Project Owner');

COMMIT;
