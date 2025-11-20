--
-- PostgreSQL database dump
--

-- Dumped from database version 16.3 (PGlite 0.2.0)
-- Dumped by pg_dump version 16.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'SQL_ASCII';
SET standard_conforming_strings = off;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET escape_string_warning = off;
SET row_security = off;

--
-- Name: meta; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA meta;


ALTER SCHEMA meta OWNER TO postgres;

--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


--
-- Name: action_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.action_status_enum AS ENUM (
    'pending',
    'completed',
    'overdue'
);


ALTER TYPE public.action_status_enum OWNER TO postgres;

--
-- Name: completion_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.completion_status_enum AS ENUM (
    'completed',
    'pending'
);


ALTER TYPE public.completion_status_enum OWNER TO postgres;

--
-- Name: course_category_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.course_category_enum AS ENUM (
    'policy',
    'risk',
    'cybersecurity'
);


ALTER TYPE public.course_category_enum OWNER TO postgres;

--
-- Name: finding_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.finding_status_enum AS ENUM (
    'open',
    'closed',
    'in_progress'
);


ALTER TYPE public.finding_status_enum OWNER TO postgres;

--
-- Name: frequency_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.frequency_enum AS ENUM (
    'daily',
    'weekly',
    'monthly',
    'quarterly'
);


ALTER TYPE public.frequency_enum OWNER TO postgres;

--
-- Name: result_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.result_enum AS ENUM (
    'PASS',
    'FAIL'
);


ALTER TYPE public.result_enum OWNER TO postgres;

--
-- Name: risk_category_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.risk_category_enum AS ENUM (
    'operational',
    'financial',
    'compliance',
    'strategic'
);


ALTER TYPE public.risk_category_enum OWNER TO postgres;

--
-- Name: risk_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.risk_status_enum AS ENUM (
    'open',
    'closed',
    'monitoring'
);


ALTER TYPE public.risk_status_enum OWNER TO postgres;

--
-- Name: severity_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.severity_enum AS ENUM (
    'low',
    'medium',
    'high',
    'critical'
);


ALTER TYPE public.severity_enum OWNER TO postgres;

--
-- Name: task_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.task_status_enum AS ENUM (
    'pending',
    'submitted',
    'overdue'
);


ALTER TYPE public.task_status_enum OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: embeddings; Type: TABLE; Schema: meta; Owner: postgres
--

CREATE TABLE meta.embeddings (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    content text NOT NULL,
    embedding public.vector(384) NOT NULL
);


ALTER TABLE meta.embeddings OWNER TO postgres;

--
-- Name: embeddings_id_seq; Type: SEQUENCE; Schema: meta; Owner: postgres
--

ALTER TABLE meta.embeddings ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME meta.embeddings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: migrations; Type: TABLE; Schema: meta; Owner: postgres
--

CREATE TABLE meta.migrations (
    version text NOT NULL,
    name text,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE meta.migrations OWNER TO postgres;

--
-- Name: audit_findings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_findings (
    finding_id bigint NOT NULL,
    risk_id bigint,
    severity public.severity_enum NOT NULL,
    status public.finding_status_enum NOT NULL,
    description text NOT NULL,
    date_raised date NOT NULL,
    date_closed date
);


ALTER TABLE public.audit_findings OWNER TO postgres;

--
-- Name: audit_findings_finding_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.audit_findings ALTER COLUMN finding_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.audit_findings_finding_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: control_tests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.control_tests (
    test_id bigint NOT NULL,
    control_id bigint,
    test_date date NOT NULL,
    tester_id bigint,
    result public.result_enum NOT NULL,
    comments text
);


ALTER TABLE public.control_tests OWNER TO postgres;

--
-- Name: control_tests_test_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.control_tests ALTER COLUMN test_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.control_tests_test_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: controls; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.controls (
    control_id bigint NOT NULL,
    control_code text NOT NULL,
    control_name text NOT NULL,
    framework_id bigint,
    domain text NOT NULL,
    objective text NOT NULL,
    frequency public.frequency_enum NOT NULL,
    owner_department_id bigint
);


ALTER TABLE public.controls OWNER TO postgres;

--
-- Name: controls_control_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.controls ALTER COLUMN control_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.controls_control_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: corrective_actions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.corrective_actions (
    action_id bigint NOT NULL,
    finding_id bigint,
    action_description text NOT NULL,
    due_date date NOT NULL,
    status public.action_status_enum NOT NULL,
    responsible_employee_id bigint
);


ALTER TABLE public.corrective_actions OWNER TO postgres;

--
-- Name: corrective_actions_action_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.corrective_actions ALTER COLUMN action_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.corrective_actions_action_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.departments (
    department_id bigint NOT NULL,
    department_name text NOT NULL
);


ALTER TABLE public.departments OWNER TO postgres;

--
-- Name: departments_department_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.departments ALTER COLUMN department_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.departments_department_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id bigint NOT NULL,
    full_name text NOT NULL,
    department_id bigint,
    email text NOT NULL
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.employees ALTER COLUMN employee_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.employees_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: frameworks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.frameworks (
    framework_id bigint NOT NULL,
    framework_name text NOT NULL,
    version text NOT NULL,
    description text
);


ALTER TABLE public.frameworks OWNER TO postgres;

--
-- Name: frameworks_framework_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.frameworks ALTER COLUMN framework_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.frameworks_framework_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: policies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.policies (
    policy_id bigint NOT NULL,
    policy_name text NOT NULL,
    description text,
    effective_date date NOT NULL,
    owner_department_id bigint
);


ALTER TABLE public.policies OWNER TO postgres;

--
-- Name: policies_policy_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.policies ALTER COLUMN policy_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.policies_policy_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: regulatory_tasks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.regulatory_tasks (
    task_id bigint NOT NULL,
    task_name text NOT NULL,
    due_date date NOT NULL,
    regulator_name text NOT NULL,
    status public.task_status_enum NOT NULL,
    submitted_date date,
    owner_department_id bigint
);


ALTER TABLE public.regulatory_tasks OWNER TO postgres;

--
-- Name: regulatory_tasks_task_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.regulatory_tasks ALTER COLUMN task_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.regulatory_tasks_task_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: risk_controls_mapping; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.risk_controls_mapping (
    risk_id bigint NOT NULL,
    control_id bigint NOT NULL
);


ALTER TABLE public.risk_controls_mapping OWNER TO postgres;

--
-- Name: risks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.risks (
    risk_id bigint NOT NULL,
    risk_name text NOT NULL,
    risk_category public.risk_category_enum NOT NULL,
    inherent_score integer,
    residual_score integer,
    owner_department_id bigint,
    status public.risk_status_enum NOT NULL,
    date_identified date NOT NULL,
    CONSTRAINT risks_inherent_score_check CHECK (((inherent_score >= 1) AND (inherent_score <= 25))),
    CONSTRAINT risks_residual_score_check CHECK (((residual_score >= 1) AND (residual_score <= 25)))
);


ALTER TABLE public.risks OWNER TO postgres;

--
-- Name: risks_risk_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.risks ALTER COLUMN risk_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.risks_risk_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: training_courses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.training_courses (
    course_id bigint NOT NULL,
    course_name text NOT NULL,
    category public.course_category_enum NOT NULL,
    mandatory boolean NOT NULL
);


ALTER TABLE public.training_courses OWNER TO postgres;

--
-- Name: training_courses_course_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.training_courses ALTER COLUMN course_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.training_courses_course_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: training_enrollment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.training_enrollment (
    enrollment_id bigint NOT NULL,
    employee_id bigint,
    course_id bigint,
    completion_status public.completion_status_enum NOT NULL,
    completion_date date
);


ALTER TABLE public.training_enrollment OWNER TO postgres;

--
-- Name: training_enrollment_enrollment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.training_enrollment ALTER COLUMN enrollment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.training_enrollment_enrollment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: v_control_pass_rate; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_control_pass_rate AS
 SELECT c.control_id,
    c.control_name,
    date_trunc('month'::text, (ct.test_date)::timestamp with time zone) AS month,
    ((sum(
        CASE
            WHEN (ct.result = 'PASS'::public.result_enum) THEN 1
            ELSE 0
        END))::double precision / (count(ct.test_id))::double precision) AS pass_rate
   FROM (public.controls c
     JOIN public.control_tests ct ON ((c.control_id = ct.control_id)))
  GROUP BY c.control_id, c.control_name, (date_trunc('month'::text, (ct.test_date)::timestamp with time zone));


ALTER VIEW public.v_control_pass_rate OWNER TO postgres;

--
-- Name: v_open_findings; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_open_findings AS
 SELECT af.finding_id,
    af.description,
    af.date_raised,
    r.risk_name
   FROM (public.audit_findings af
     JOIN public.risks r ON ((af.risk_id = r.risk_id)))
  WHERE (af.status = 'open'::public.finding_status_enum);


ALTER VIEW public.v_open_findings OWNER TO postgres;

--
-- Name: v_training_compliance; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.v_training_compliance AS
 SELECT d.department_name,
    ((count(te.enrollment_id) FILTER (WHERE (te.completion_status = 'completed'::public.completion_status_enum)))::double precision / (count(te.enrollment_id))::double precision) AS completion_rate
   FROM ((public.departments d
     JOIN public.employees e ON ((d.department_id = e.department_id)))
     JOIN public.training_enrollment te ON ((e.employee_id = te.employee_id)))
  GROUP BY d.department_name;


ALTER VIEW public.v_training_compliance OWNER TO postgres;

--
-- Data for Name: embeddings; Type: TABLE DATA; Schema: meta; Owner: postgres
--



--
-- Data for Name: migrations; Type: TABLE DATA; Schema: meta; Owner: postgres
--

INSERT INTO meta.migrations VALUES ('202407160001', 'embeddings', '2025-11-20 16:33:36.485+00');


--
-- Data for Name: audit_findings; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: control_tests; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: controls; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: corrective_actions; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: departments; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: frameworks; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: policies; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: regulatory_tasks; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: risk_controls_mapping; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: risks; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: training_courses; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: training_enrollment; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Name: embeddings_id_seq; Type: SEQUENCE SET; Schema: meta; Owner: postgres
--

SELECT pg_catalog.setval('meta.embeddings_id_seq', 1, false);


--
-- Name: audit_findings_finding_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_findings_finding_id_seq', 1, false);


--
-- Name: control_tests_test_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.control_tests_test_id_seq', 1, false);


--
-- Name: controls_control_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.controls_control_id_seq', 1, false);


--
-- Name: corrective_actions_action_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.corrective_actions_action_id_seq', 1, false);


--
-- Name: departments_department_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.departments_department_id_seq', 1, false);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_employee_id_seq', 1, false);


--
-- Name: frameworks_framework_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.frameworks_framework_id_seq', 1, false);


--
-- Name: policies_policy_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.policies_policy_id_seq', 1, false);


--
-- Name: regulatory_tasks_task_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.regulatory_tasks_task_id_seq', 1, false);


--
-- Name: risks_risk_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.risks_risk_id_seq', 1, false);


--
-- Name: training_courses_course_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.training_courses_course_id_seq', 1, false);


--
-- Name: training_enrollment_enrollment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.training_enrollment_enrollment_id_seq', 1, false);


--
-- Name: embeddings embeddings_pkey; Type: CONSTRAINT; Schema: meta; Owner: postgres
--

ALTER TABLE ONLY meta.embeddings
    ADD CONSTRAINT embeddings_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: meta; Owner: postgres
--

ALTER TABLE ONLY meta.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (version);


--
-- Name: audit_findings audit_findings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_findings
    ADD CONSTRAINT audit_findings_pkey PRIMARY KEY (finding_id);


--
-- Name: control_tests control_tests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.control_tests
    ADD CONSTRAINT control_tests_pkey PRIMARY KEY (test_id);


--
-- Name: controls controls_control_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.controls
    ADD CONSTRAINT controls_control_code_key UNIQUE (control_code);


--
-- Name: controls controls_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.controls
    ADD CONSTRAINT controls_pkey PRIMARY KEY (control_id);


--
-- Name: corrective_actions corrective_actions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.corrective_actions
    ADD CONSTRAINT corrective_actions_pkey PRIMARY KEY (action_id);


--
-- Name: departments departments_department_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_department_name_key UNIQUE (department_name);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (department_id);


--
-- Name: employees employees_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_email_key UNIQUE (email);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: frameworks frameworks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.frameworks
    ADD CONSTRAINT frameworks_pkey PRIMARY KEY (framework_id);


--
-- Name: policies policies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policies
    ADD CONSTRAINT policies_pkey PRIMARY KEY (policy_id);


--
-- Name: regulatory_tasks regulatory_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regulatory_tasks
    ADD CONSTRAINT regulatory_tasks_pkey PRIMARY KEY (task_id);


--
-- Name: risk_controls_mapping risk_controls_mapping_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risk_controls_mapping
    ADD CONSTRAINT risk_controls_mapping_pkey PRIMARY KEY (risk_id, control_id);


--
-- Name: risks risks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risks
    ADD CONSTRAINT risks_pkey PRIMARY KEY (risk_id);


--
-- Name: training_courses training_courses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.training_courses
    ADD CONSTRAINT training_courses_pkey PRIMARY KEY (course_id);


--
-- Name: training_enrollment training_enrollment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.training_enrollment
    ADD CONSTRAINT training_enrollment_pkey PRIMARY KEY (enrollment_id);


--
-- Name: audit_findings audit_findings_risk_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_findings
    ADD CONSTRAINT audit_findings_risk_id_fkey FOREIGN KEY (risk_id) REFERENCES public.risks(risk_id) ON DELETE CASCADE;


--
-- Name: control_tests control_tests_control_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.control_tests
    ADD CONSTRAINT control_tests_control_id_fkey FOREIGN KEY (control_id) REFERENCES public.controls(control_id) ON DELETE CASCADE;


--
-- Name: control_tests control_tests_tester_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.control_tests
    ADD CONSTRAINT control_tests_tester_id_fkey FOREIGN KEY (tester_id) REFERENCES public.employees(employee_id) ON DELETE CASCADE;


--
-- Name: controls controls_framework_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.controls
    ADD CONSTRAINT controls_framework_id_fkey FOREIGN KEY (framework_id) REFERENCES public.frameworks(framework_id) ON DELETE CASCADE;


--
-- Name: controls controls_owner_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.controls
    ADD CONSTRAINT controls_owner_department_id_fkey FOREIGN KEY (owner_department_id) REFERENCES public.departments(department_id) ON DELETE CASCADE;


--
-- Name: corrective_actions corrective_actions_finding_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.corrective_actions
    ADD CONSTRAINT corrective_actions_finding_id_fkey FOREIGN KEY (finding_id) REFERENCES public.audit_findings(finding_id) ON DELETE CASCADE;


--
-- Name: corrective_actions corrective_actions_responsible_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.corrective_actions
    ADD CONSTRAINT corrective_actions_responsible_employee_id_fkey FOREIGN KEY (responsible_employee_id) REFERENCES public.employees(employee_id) ON DELETE CASCADE;


--
-- Name: employees employees_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(department_id) ON DELETE CASCADE;


--
-- Name: policies policies_owner_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.policies
    ADD CONSTRAINT policies_owner_department_id_fkey FOREIGN KEY (owner_department_id) REFERENCES public.departments(department_id) ON DELETE CASCADE;


--
-- Name: regulatory_tasks regulatory_tasks_owner_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.regulatory_tasks
    ADD CONSTRAINT regulatory_tasks_owner_department_id_fkey FOREIGN KEY (owner_department_id) REFERENCES public.departments(department_id) ON DELETE CASCADE;


--
-- Name: risk_controls_mapping risk_controls_mapping_control_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risk_controls_mapping
    ADD CONSTRAINT risk_controls_mapping_control_id_fkey FOREIGN KEY (control_id) REFERENCES public.controls(control_id) ON DELETE CASCADE;


--
-- Name: risk_controls_mapping risk_controls_mapping_risk_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risk_controls_mapping
    ADD CONSTRAINT risk_controls_mapping_risk_id_fkey FOREIGN KEY (risk_id) REFERENCES public.risks(risk_id) ON DELETE CASCADE;


--
-- Name: risks risks_owner_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risks
    ADD CONSTRAINT risks_owner_department_id_fkey FOREIGN KEY (owner_department_id) REFERENCES public.departments(department_id) ON DELETE CASCADE;


--
-- Name: training_enrollment training_enrollment_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.training_enrollment
    ADD CONSTRAINT training_enrollment_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.training_courses(course_id) ON DELETE CASCADE;


--
-- Name: training_enrollment training_enrollment_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.training_enrollment
    ADD CONSTRAINT training_enrollment_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

