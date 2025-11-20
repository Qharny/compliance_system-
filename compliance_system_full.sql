
-- Compliance Management System Schema and Queries
-- Schema: comp_gk
SET search_path = public;
CREATE SCHEMA IF NOT EXISTS comp_gk;
SET search_path = comp_gk;

-- Departments
CREATE TABLE IF NOT EXISTS departments (
    department_id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE
);

-- Frameworks
CREATE TABLE IF NOT EXISTS frameworks (
    framework_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    description TEXT
);

-- Employees
CREATE TABLE IF NOT EXISTS employees (
    employee_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(300) NOT NULL,
    department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    email VARCHAR(255) UNIQUE
);

-- Policies
CREATE TABLE IF NOT EXISTS policies (
    policy_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    framework_id BIGINT REFERENCES frameworks(framework_id) ON DELETE SET NULL,
    domain VARCHAR(200) NOT NULL,
    owner_department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    effective_date DATE,
    status VARCHAR(20) NOT NULL,
    CHECK (status IN ('Active','Draft','Retired','Superseded'))
);

-- Controls
CREATE TABLE IF NOT EXISTS controls (
    control_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    policy_id BIGINT NOT NULL REFERENCES policies(policy_id) ON DELETE RESTRICT,
    framework_id BIGINT REFERENCES frameworks(framework_id) ON DELETE SET NULL,
    domain VARCHAR(200) NOT NULL,
    owner_department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    status VARCHAR(20) NOT NULL,
    CHECK (status IN ('Implemented','Planned','Retired','Deprecated'))
);

-- Risks
CREATE TABLE IF NOT EXISTS risks (
    risk_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    category VARCHAR(100),
    inherent_rating VARCHAR(20),
    residual_rating VARCHAR(20),
    owner_department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    status VARCHAR(20) NOT NULL,
    CHECK (status IN ('Open','Mitigated','Closed'))
);

-- risk_controls mapping
CREATE TABLE IF NOT EXISTS risk_controls (
    risk_control_id BIGSERIAL PRIMARY KEY,
    risk_id BIGINT NOT NULL REFERENCES risks(risk_id) ON DELETE CASCADE,
    control_id BIGINT NOT NULL REFERENCES controls(control_id) ON DELETE RESTRICT,
    UNIQUE (risk_id, control_id)
);

-- Audits
CREATE TABLE IF NOT EXISTS audits (
    audit_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    audit_type VARCHAR(50),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20),
    CHECK (status IN ('Planned','InProgress','Completed','Cancelled'))
);

-- Findings
CREATE TABLE IF NOT EXISTS findings (
    finding_id BIGSERIAL PRIMARY KEY,
    audit_id BIGINT NOT NULL REFERENCES audits(audit_id) ON DELETE CASCADE,
    control_id BIGINT REFERENCES controls(control_id) ON DELETE RESTRICT,
    code VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    severity VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    found_date DATE NOT NULL,
    closed_date DATE,
    CHECK (severity IN ('Low','Medium','High','Critical')),
    CHECK (status IN ('Open','InProgress','Closed'))
);

-- Actions
CREATE TABLE IF NOT EXISTS actions (
    action_id BIGSERIAL PRIMARY KEY,
    finding_id BIGINT NOT NULL REFERENCES findings(finding_id) ON DELETE CASCADE,
    code VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    due_date DATE,
    assigned_department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    status VARCHAR(20) NOT NULL,
    completed_date DATE,
    CHECK (status IN ('Pending','InProgress','Completed','Cancelled'))
);

-- Control tests
CREATE TABLE IF NOT EXISTS control_tests (
    test_id BIGSERIAL PRIMARY KEY,
    control_id BIGINT NOT NULL REFERENCES controls(control_id) ON DELETE RESTRICT,
    test_date DATE NOT NULL,
    tester_id BIGINT REFERENCES employees(employee_id) ON DELETE SET NULL,
    result VARCHAR(10) NOT NULL,
    notes TEXT,
    CHECK (result IN ('Pass','Fail'))
);

-- Training courses
CREATE TABLE IF NOT EXISTS training_courses (
    course_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    mandatory BOOLEAN DEFAULT FALSE,
    category VARCHAR(100),
    description TEXT
);

-- Training targets
CREATE TABLE IF NOT EXISTS training_targets (
    target_id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES training_courses(course_id) ON DELETE CASCADE,
    department_id BIGINT NOT NULL REFERENCES departments(department_id) ON DELETE CASCADE,
    required_headcount INTEGER NOT NULL CHECK (required_headcount >= 0),
    UNIQUE (course_id, department_id)
);

-- Training attendance
CREATE TABLE IF NOT EXISTS training_attendance (
    attendance_id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES training_courses(course_id) ON DELETE CASCADE,
    attendee_id BIGINT REFERENCES employees(employee_id) ON DELETE SET NULL,
    department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    attended_date DATE,
    completed BOOLEAN DEFAULT FALSE,
    completion_date DATE
);

-- Incidents
CREATE TABLE IF NOT EXISTS incidents (
    incident_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300),
    discovered_date DATE,
    severity VARCHAR(20),
    records_affected INTEGER,
    reported_by VARCHAR(200),
    status VARCHAR(20),
    CHECK (status IN ('Open','Investigating','Closed')),
    CHECK (severity IN ('Low','Medium','High','Critical'))
);

-- Obligations
CREATE TABLE IF NOT EXISTS obligations (
    obligation_id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    description TEXT,
    recurrence VARCHAR(100)
);

-- Obligation tasks
CREATE TABLE IF NOT EXISTS obligation_tasks (
    task_id BIGSERIAL PRIMARY KEY,
    obligation_id BIGINT NOT NULL REFERENCES obligations(obligation_id) ON DELETE CASCADE,
    code VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    due_date DATE,
    submitted_date DATE,
    status VARCHAR(20),
    assigned_department_id BIGINT REFERENCES departments(department_id) ON DELETE SET NULL,
    CHECK (status IN ('Pending','Submitted','Late','Completed'))
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_controls_policy ON controls(policy_id);
CREATE INDEX IF NOT EXISTS idx_findings_audit ON findings(audit_id);
CREATE INDEX IF NOT EXISTS idx_tests_control_date ON control_tests(control_id, test_date);
CREATE INDEX IF NOT EXISTS idx_risk_controls_risk ON risk_controls(risk_id);
CREATE INDEX IF NOT EXISTS idx_obligation_tasks_due ON obligation_tasks(due_date);
CREATE INDEX IF NOT EXISTS idx_training_attendance_course_dept ON training_attendance(course_id, department_id);

-- Views
CREATE OR REPLACE VIEW comp_gk.v_control_pass_rate AS
SELECT
  c.control_id,
  c.code AS control_code,
  c.title AS control_title,
  SUM(CASE WHEN t.result = 'Pass' THEN 1 ELSE 0 END) AS pass_count,
  SUM(CASE WHEN t.result = 'Fail' THEN 1 ELSE 0 END) AS fail_count,
  COUNT(t.*) AS total_tests,
  CASE WHEN COUNT(t.*)=0 THEN NULL
       ELSE ROUND(100.0 * SUM(CASE WHEN t.result='Pass' THEN 1 ELSE 0 END) / COUNT(t.*), 2)
  END AS pass_pct
FROM comp_gk.controls c
LEFT JOIN comp_gk.control_tests t ON t.control_id = c.control_id
GROUP BY c.control_id, c.code, c.title;

CREATE OR REPLACE VIEW comp_gk.v_open_findings AS
SELECT f.* FROM comp_gk.findings f WHERE f.status <> 'Closed';

CREATE OR REPLACE VIEW comp_gk.v_training_compliance AS
SELECT
  tc.course_id,
  tc.code AS course_code,
  tc.title AS course_title,
  tt.department_id,
  d.name AS department_name,
  tt.required_headcount,
  COALESCE(SUM(CASE WHEN ta.completed THEN 1 ELSE 0 END),0) AS completed_count,
  CASE WHEN tt.required_headcount = 0 THEN NULL
       ELSE ROUND(100.0 * COALESCE(SUM(CASE WHEN ta.completed THEN 1 ELSE 0 END),0) / tt.required_headcount,2)
  END AS completion_pct
FROM comp_gk.training_courses tc
JOIN comp_gk.training_targets tt ON tt.course_id = tc.course_id
JOIN comp_gk.departments d ON d.department_id = tt.department_id
LEFT JOIN comp_gk.training_attendance ta ON ta.course_id = tc.course_id AND ta.department_id = tt.department_id
WHERE tc.mandatory = TRUE
GROUP BY tc.course_id, tc.code, tc.title, tt.department_id, d.name, tt.required_headcount;

-- Management queries (Q1 - Q5)
-- Q1: Pass rate per framework and domain (2025-09-01 to 2025-10-31)
-- (Query text omitted here to keep file length reasonable; see documentation.md for full text)
