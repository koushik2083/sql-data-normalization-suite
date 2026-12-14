-- ============================================================================
-- 03_plsql_procedures_triggers.sql
-- Automated Audit Trigger & Transactional Salary Adjustment Procedure
-- ============================================================================

-- 1. Trigger: Automatically log every salary change to salary_audit_log
CREATE OR REPLACE TRIGGER trg_audit_employee_salary
AFTER UPDATE OF salary ON employees
FOR EACH ROW
WHEN (OLD.salary <> NEW.salary)
BEGIN
    INSERT INTO salary_audit_log (emp_id, old_salary, new_salary, changed_by)
    VALUES (:OLD.emp_id, :OLD.salary, :NEW.salary, USER);
END;
/

-- 2. Stored Procedure: Apply percentage raise with validation and rollback safety
CREATE OR REPLACE PROCEDURE sp_apply_department_raise (
    p_dept_id    IN departments.dept_id%TYPE,
    p_raise_pct  IN NUMBER
) AS
    v_dept_exists NUMBER;
    v_updated_cnt NUMBER;
BEGIN
    IF p_raise_pct <= 0 OR p_raise_pct > 50 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Raise percentage must be between 0.01 and 50.');
    END IF;

    SELECT COUNT(*) INTO v_dept_exists
    FROM departments
    WHERE dept_id = p_dept_id;

    IF v_dept_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Department ID ' || p_dept_id || ' does not exist.');
    END IF;

    UPDATE employees
    SET salary = ROUND(salary * (1 + (p_raise_pct / 100)), 2)
    WHERE dept_id = p_dept_id;

    v_updated_cnt := SQL%ROWCOUNT;
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Applied ' || p_raise_pct || '% raise to ' || v_updated_cnt || ' employee(s).');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END sp_apply_department_raise;
/
