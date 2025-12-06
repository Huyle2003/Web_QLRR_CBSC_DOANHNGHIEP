--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-12-07 00:54:24

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 5165 (class 1262 OID 16395)
-- Name: webcanhbao; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE webcanhbao WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'English_United States.1252';


ALTER DATABASE webcanhbao OWNER TO postgres;

\connect webcanhbao

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 5 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: pg_database_owner
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO pg_database_owner;

--
-- TOC entry 5166 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: pg_database_owner
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- TOC entry 285 (class 1255 OID 18636)
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at := NOW();
  RETURN NEW;
END$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 236 (class 1259 OID 18658)
-- Name: assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.assignments (
    id integer NOT NULL,
    incident_id integer NOT NULL,
    department_id integer,
    assignee_id integer,
    assigned_by_id integer NOT NULL,
    note text,
    acknowledged_at timestamp without time zone,
    due_at timestamp without time zone,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.assignments OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 18657)
-- Name: assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.assignments_id_seq OWNER TO postgres;

--
-- TOC entry 5167 (class 0 OID 0)
-- Dependencies: 235
-- Name: assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.assignments_id_seq OWNED BY public.assignments.id;


--
-- TOC entry 244 (class 1259 OID 18759)
-- Name: department_assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.department_assignments (
    id integer NOT NULL,
    incident_id integer NOT NULL,
    department_id integer NOT NULL,
    assigned_by_id integer NOT NULL,
    note text,
    assigned_at timestamp without time zone DEFAULT now() NOT NULL,
    status character varying(20) DEFAULT 'ASSIGNED'::character varying,
    CONSTRAINT department_assignments_status_check CHECK (((status)::text = ANY ((ARRAY['ASSIGNED'::character varying, 'ACCEPTED'::character varying, 'REJECTED'::character varying, 'COMPLETED'::character varying])::text[])))
);


ALTER TABLE public.department_assignments OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 18758)
-- Name: department_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.department_assignments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.department_assignments_id_seq OWNER TO postgres;

--
-- TOC entry 5168 (class 0 OID 0)
-- Dependencies: 243
-- Name: department_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.department_assignments_id_seq OWNED BY public.department_assignments.id;


--
-- TOC entry 224 (class 1259 OID 18553)
-- Name: departments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.departments (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    manager_id integer
);


ALTER TABLE public.departments OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 18552)
-- Name: departments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.departments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.departments_id_seq OWNER TO postgres;

--
-- TOC entry 5169 (class 0 OID 0)
-- Dependencies: 223
-- Name: departments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.departments_id_seq OWNED BY public.departments.id;


--
-- TOC entry 218 (class 1259 OID 17072)
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 18794)
-- Name: incident_alerts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incident_alerts (
    id bigint NOT NULL,
    incident_id bigint NOT NULL,
    department_id bigint NOT NULL,
    type character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    cleared_at timestamp without time zone
);


ALTER TABLE public.incident_alerts OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 18793)
-- Name: incident_alerts_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.incident_alerts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.incident_alerts_id_seq OWNER TO postgres;

--
-- TOC entry 5170 (class 0 OID 0)
-- Dependencies: 245
-- Name: incident_alerts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.incident_alerts_id_seq OWNED BY public.incident_alerts.id;


--
-- TOC entry 238 (class 1259 OID 18693)
-- Name: incident_comments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incident_comments (
    id integer NOT NULL,
    incident_id integer NOT NULL,
    author_id integer NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    file_url character varying(255)
);


ALTER TABLE public.incident_comments OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 18692)
-- Name: incident_comments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.incident_comments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.incident_comments_id_seq OWNER TO postgres;

--
-- TOC entry 5171 (class 0 OID 0)
-- Dependencies: 237
-- Name: incident_comments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.incident_comments_id_seq OWNED BY public.incident_comments.id;


--
-- TOC entry 240 (class 1259 OID 18714)
-- Name: incident_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incident_logs (
    id integer NOT NULL,
    incident_id integer NOT NULL,
    actor_id integer,
    action character varying(40) NOT NULL,
    old_status character varying(30),
    new_status character varying(30),
    note text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.incident_logs OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 18713)
-- Name: incident_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.incident_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.incident_logs_id_seq OWNER TO postgres;

--
-- TOC entry 5172 (class 0 OID 0)
-- Dependencies: 239
-- Name: incident_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.incident_logs_id_seq OWNED BY public.incident_logs.id;


--
-- TOC entry 234 (class 1259 OID 18641)
-- Name: incident_media; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incident_media (
    id integer NOT NULL,
    incident_id integer NOT NULL,
    file_url character varying(500) NOT NULL,
    file_type character varying(10) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT incident_media_file_type_check CHECK (((file_type)::text = ANY ((ARRAY['IMAGE'::character varying, 'VIDEO'::character varying])::text[])))
);


ALTER TABLE public.incident_media OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 18640)
-- Name: incident_media_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.incident_media_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.incident_media_id_seq OWNER TO postgres;

--
-- TOC entry 5173 (class 0 OID 0)
-- Dependencies: 233
-- Name: incident_media_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.incident_media_id_seq OWNED BY public.incident_media.id;


--
-- TOC entry 232 (class 1259 OID 18605)
-- Name: incidents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.incidents (
    id integer NOT NULL,
    incident_code character varying(30) NOT NULL,
    title character varying(200) NOT NULL,
    description text,
    severity character varying(10) DEFAULT 'MEDIUM'::character varying NOT NULL,
    status character varying(30) DEFAULT 'NEW'::character varying NOT NULL,
    reporter_id integer NOT NULL,
    category_id integer,
    location_id integer,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT incidents_severity_check CHECK (((severity)::text = ANY ((ARRAY['LOW'::character varying, 'MEDIUM'::character varying, 'HIGH'::character varying])::text[]))),
    CONSTRAINT incidents_status_check CHECK (((status)::text = ANY (ARRAY[('NEW'::character varying)::text, ('ASSIGNED_TO_DEPT'::character varying)::text, ('AWAITING_ACCEPTANCE'::character varying)::text, ('IN_PROGRESS'::character varying)::text, ('RESOLVED'::character varying)::text, ('CLOSED'::character varying)::text, ('REJECTED'::character varying)::text])))
);


ALTER TABLE public.incidents OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 18604)
-- Name: incidents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.incidents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.incidents_id_seq OWNER TO postgres;

--
-- TOC entry 5174 (class 0 OID 0)
-- Dependencies: 231
-- Name: incidents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.incidents_id_seq OWNED BY public.incidents.id;


--
-- TOC entry 228 (class 1259 OID 18585)
-- Name: locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.locations (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    description text
);


ALTER TABLE public.locations OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 18584)
-- Name: locations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.locations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.locations_id_seq OWNER TO postgres;

--
-- TOC entry 5175 (class 0 OID 0)
-- Dependencies: 227
-- Name: locations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.locations_id_seq OWNED BY public.locations.id;


--
-- TOC entry 242 (class 1259 OID 18736)
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    user_id integer NOT NULL,
    ref_incident_id integer,
    type character varying(40) NOT NULL,
    channel character varying(20) DEFAULT 'web'::character varying,
    payload jsonb,
    read boolean DEFAULT false NOT NULL,
    read_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 18735)
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notifications_id_seq OWNER TO postgres;

--
-- TOC entry 5176 (class 0 OID 0)
-- Dependencies: 241
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- TOC entry 226 (class 1259 OID 18576)
-- Name: risk_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.risk_categories (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    description text
);


ALTER TABLE public.risk_categories OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 18575)
-- Name: risk_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.risk_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.risk_categories_id_seq OWNER TO postgres;

--
-- TOC entry 5177 (class 0 OID 0)
-- Dependencies: 225
-- Name: risk_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.risk_categories_id_seq OWNED BY public.risk_categories.id;


--
-- TOC entry 220 (class 1259 OID 18520)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(100) NOT NULL,
    description text
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 18519)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 5178 (class 0 OID 0)
-- Dependencies: 219
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 230 (class 1259 OID 18594)
-- Name: sla_config; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sla_config (
    id integer NOT NULL,
    severity character varying(10) NOT NULL,
    max_response_minutes integer NOT NULL,
    max_resolution_minutes integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT sla_config_severity_check CHECK (((severity)::text = ANY ((ARRAY['LOW'::character varying, 'MEDIUM'::character varying, 'HIGH'::character varying])::text[])))
);


ALTER TABLE public.sla_config OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 18593)
-- Name: sla_config_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.sla_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sla_config_id_seq OWNER TO postgres;

--
-- TOC entry 5179 (class 0 OID 0)
-- Dependencies: 229
-- Name: sla_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.sla_config_id_seq OWNED BY public.sla_config.id;


--
-- TOC entry 248 (class 1259 OID 19144)
-- Name: support_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.support_requests (
    id integer NOT NULL,
    incident_id bigint NOT NULL,
    requested_by bigint NOT NULL,
    department_id bigint NOT NULL,
    message text,
    status character varying(20) DEFAULT 'PENDING'::character varying,
    created_at timestamp without time zone DEFAULT now(),
    approved_by_id bigint,
    approved_at timestamp without time zone,
    rejected_by_id bigint,
    rejected_at timestamp without time zone,
    reject_reason text
);


ALTER TABLE public.support_requests OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 19143)
-- Name: support_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.support_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.support_requests_id_seq OWNER TO postgres;

--
-- TOC entry 5180 (class 0 OID 0)
-- Dependencies: 247
-- Name: support_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.support_requests_id_seq OWNED BY public.support_requests.id;


--
-- TOC entry 222 (class 1259 OID 18531)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username character varying(80) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(150),
    email character varying(150),
    role_id integer NOT NULL,
    department_id integer,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 18530)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 5181 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 4871 (class 2604 OID 18661)
-- Name: assignments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments ALTER COLUMN id SET DEFAULT nextval('public.assignments_id_seq'::regclass);


--
-- TOC entry 4882 (class 2604 OID 18762)
-- Name: department_assignments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.department_assignments ALTER COLUMN id SET DEFAULT nextval('public.department_assignments_id_seq'::regclass);


--
-- TOC entry 4859 (class 2604 OID 18556)
-- Name: departments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments ALTER COLUMN id SET DEFAULT nextval('public.departments_id_seq'::regclass);


--
-- TOC entry 4885 (class 2604 OID 18797)
-- Name: incident_alerts id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_alerts ALTER COLUMN id SET DEFAULT nextval('public.incident_alerts_id_seq'::regclass);


--
-- TOC entry 4874 (class 2604 OID 18696)
-- Name: incident_comments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_comments ALTER COLUMN id SET DEFAULT nextval('public.incident_comments_id_seq'::regclass);


--
-- TOC entry 4876 (class 2604 OID 18717)
-- Name: incident_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_logs ALTER COLUMN id SET DEFAULT nextval('public.incident_logs_id_seq'::regclass);


--
-- TOC entry 4869 (class 2604 OID 18644)
-- Name: incident_media id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_media ALTER COLUMN id SET DEFAULT nextval('public.incident_media_id_seq'::regclass);


--
-- TOC entry 4864 (class 2604 OID 18608)
-- Name: incidents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents ALTER COLUMN id SET DEFAULT nextval('public.incidents_id_seq'::regclass);


--
-- TOC entry 4861 (class 2604 OID 18588)
-- Name: locations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.locations ALTER COLUMN id SET DEFAULT nextval('public.locations_id_seq'::regclass);


--
-- TOC entry 4878 (class 2604 OID 18739)
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- TOC entry 4860 (class 2604 OID 18579)
-- Name: risk_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risk_categories ALTER COLUMN id SET DEFAULT nextval('public.risk_categories_id_seq'::regclass);


--
-- TOC entry 4855 (class 2604 OID 18523)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 4862 (class 2604 OID 18597)
-- Name: sla_config id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sla_config ALTER COLUMN id SET DEFAULT nextval('public.sla_config_id_seq'::regclass);


--
-- TOC entry 4887 (class 2604 OID 19147)
-- Name: support_requests id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests ALTER COLUMN id SET DEFAULT nextval('public.support_requests_id_seq'::regclass);


--
-- TOC entry 4856 (class 2604 OID 18534)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 5147 (class 0 OID 18658)
-- Dependencies: 236
-- Data for Name: assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.assignments (id, incident_id, department_id, assignee_id, assigned_by_id, note, acknowledged_at, due_at, active, created_at) VALUES (109, 145, 1, 4, 3, 'xử lý ngay', '2025-12-06 03:44:06.196507', '2025-12-07 02:35:00', true, '2025-12-06 02:35:49.431399');
INSERT INTO public.assignments (id, incident_id, department_id, assignee_id, assigned_by_id, note, acknowledged_at, due_at, active, created_at) VALUES (110, 146, 1, 4, 3, 'Hoàn thành ngay', NULL, '2025-12-07 03:47:00', true, '2025-12-06 03:47:59.904106');


--
-- TOC entry 5155 (class 0 OID 18759)
-- Dependencies: 244
-- Data for Name: department_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.department_assignments (id, incident_id, department_id, assigned_by_id, note, assigned_at, status) VALUES (98, 145, 1, 2, '', '2025-12-06 02:34:56.751079', 'ASSIGNED');
INSERT INTO public.department_assignments (id, incident_id, department_id, assigned_by_id, note, assigned_at, status) VALUES (99, 146, 1, 2, '', '2025-12-06 03:36:59.108846', 'ASSIGNED');
INSERT INTO public.department_assignments (id, incident_id, department_id, assigned_by_id, note, assigned_at, status) VALUES (100, 143, 1, 2, '', '2025-12-06 03:37:38.547616', 'ASSIGNED');


--
-- TOC entry 5135 (class 0 OID 18553)
-- Dependencies: 224
-- Data for Name: departments; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.departments (id, name, description, manager_id) VALUES (1, 'Bộ phận máy móc', 'Xử lý sự cố thiết bị, máy móc', 3);
INSERT INTO public.departments (id, name, description, manager_id) VALUES (2, 'Bộ phận y tế', 'Xử lý sự cố về tai nạn hoặc sức khỏe', 10);
INSERT INTO public.departments (id, name, description, manager_id) VALUES (3, 'Bộ phận PCCC', 'Xử lý sự cố cháy nổ', 11);


--
-- TOC entry 5129 (class 0 OID 17072)
-- Dependencies: 218
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) VALUES (1, '1', '<< Flyway Baseline >>', 'BASELINE', '<< Flyway Baseline >>', NULL, 'postgres', '2025-10-03 20:57:19.965788', 0, true);


--
-- TOC entry 5157 (class 0 OID 18794)
-- Dependencies: 246
-- Data for Name: incident_alerts; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.incident_alerts (id, incident_id, department_id, type, created_at, cleared_at) VALUES (41, 145, 1, 'UNACKNOWLEDGED_TIMEOUT', '2025-12-06 02:36:51.076927', '2025-12-06 03:44:06.209507');
INSERT INTO public.incident_alerts (id, incident_id, department_id, type, created_at, cleared_at) VALUES (42, 146, 1, 'UNACKNOWLEDGED_TIMEOUT', '2025-12-06 23:24:45.88998', NULL);


--
-- TOC entry 5149 (class 0 OID 18693)
-- Dependencies: 238
-- Data for Name: incident_comments; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5151 (class 0 OID 18714)
-- Dependencies: 240
-- Data for Name: incident_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (346, 143, 5, 'CREATED', NULL, 'NEW', 'Sự cố được tạo với mức độ HIGH', '2025-12-06 02:29:38.595969');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (347, 144, 5, 'CREATED', NULL, 'NEW', 'Sự cố được tạo với mức độ HIGH', '2025-12-06 02:31:13.394024');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (348, 145, 5, 'CREATED', NULL, 'NEW', 'Sự cố được tạo với mức độ HIGH', '2025-12-06 02:34:39.573335');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (349, 145, 2, 'ASSIGN_TO_MULTI_DEPARTMENT', 'NEW', 'ASSIGNED_TO_DEPT', 'Giao cho 1 bộ phận xử lý', '2025-12-06 02:34:56.781303');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (350, 145, 3, 'ASSIGNED_MULTI', 'ASSIGNED_TO_DEPT', 'AWAITING_ACCEPTANCE', 'Phân công cho 1 người', '2025-12-06 02:35:49.459401');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (351, 145, 4, 'SUPPORT_REQUEST', 'IN_PROGRESS', 'AWAITING_ACCEPTANCE', 'Yêu cầu hỗ trợ: cần 2 thêm người giúp', '2025-12-06 02:36:06.126703');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (352, 146, 5, 'CREATED', NULL, 'NEW', 'Sự cố được tạo với mức độ MEDIUM', '2025-12-06 03:27:11.902832');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (353, 146, 2, 'ASSIGN_TO_MULTI_DEPARTMENT', 'NEW', 'ASSIGNED_TO_DEPT', 'Giao cho 1 bộ phận xử lý', '2025-12-06 03:36:59.133828');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (354, 143, 2, 'ASSIGN_TO_MULTI_DEPARTMENT', 'NEW', 'ASSIGNED_TO_DEPT', 'Giao cho 1 bộ phận xử lý', '2025-12-06 03:37:38.564621');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (355, 145, 4, 'ACCEPT_ASSIGNMENT', 'AWAITING_ACCEPTANCE', 'IN_PROGRESS', 'Người xử lý đã nhận việc', '2025-12-06 03:44:06.198507');
INSERT INTO public.incident_logs (id, incident_id, actor_id, action, old_status, new_status, note, created_at) VALUES (356, 146, 3, 'ASSIGNED_MULTI', 'ASSIGNED_TO_DEPT', 'AWAITING_ACCEPTANCE', 'Phân công cho 1 người', '2025-12-06 03:47:59.921118');


--
-- TOC entry 5145 (class 0 OID 18641)
-- Dependencies: 234
-- Data for Name: incident_media; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.incident_media (id, incident_id, file_url, file_type, created_at) VALUES (85, 143, '/uploads/1764962978557_chay-dien-1024x1024.png', 'IMAGE', '2025-12-06 02:29:38.585458');
INSERT INTO public.incident_media (id, incident_id, file_url, file_type, created_at) VALUES (86, 144, '/uploads/1764963073377_thumb_470_342a9f76-255e-42bf-9cb5-ab565207b653.jpg', 'IMAGE', '2025-12-06 02:31:13.390492');
INSERT INTO public.incident_media (id, incident_id, file_url, file_type, created_at) VALUES (87, 145, '/uploads/1764963279560_kkcjip70.jpg', 'IMAGE', '2025-12-06 02:34:39.569784');
INSERT INTO public.incident_media (id, incident_id, file_url, file_type, created_at) VALUES (88, 146, '/uploads/1764966431854_NUOC-SACH-QUANG-NGAI-04.jpg', 'IMAGE', '2025-12-06 03:27:11.888355');


--
-- TOC entry 5143 (class 0 OID 18605)
-- Dependencies: 232
-- Data for Name: incidents; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.incidents (id, incident_code, title, description, severity, status, reporter_id, category_id, location_id, created_at, updated_at) VALUES (144, 'SC-20251206-002', 'Tai nạn lao động', 'có người ở bị ngã sập dàn giáo bất tỉnh', 'HIGH', 'NEW', 5, 3, 2, '2025-12-06 02:31:13.36473', '2025-12-06 02:31:13.36473');
INSERT INTO public.incidents (id, incident_code, title, description, severity, status, reporter_id, category_id, location_id, created_at, updated_at) VALUES (143, 'SC-20251206-001', 'Cháy ổ điện', 'Ở khu A ổ điện bị cháy', 'HIGH', 'ASSIGNED_TO_DEPT', 5, 1, 1, '2025-12-06 02:29:38.432061', '2025-12-06 03:37:38.543821');
INSERT INTO public.incidents (id, incident_code, title, description, severity, status, reporter_id, category_id, location_id, created_at, updated_at) VALUES (145, 'SC-20251206-003', 'Mất điện', 'toàn bộ máy móc không hoạt động', 'HIGH', 'IN_PROGRESS', 5, 2, 2, '2025-12-06 02:34:39.547474', '2025-12-06 03:44:06.187542');
INSERT INTO public.incidents (id, incident_code, title, description, severity, status, reporter_id, category_id, location_id, created_at, updated_at) VALUES (146, 'SC-20251206-004', 'hư máy', 'đang làm thì máy không hoạt dộng nữa', 'MEDIUM', 'AWAITING_ACCEPTANCE', 5, 2, 2, '2025-12-06 03:27:11.727861', '2025-12-06 03:47:59.898101');


--
-- TOC entry 5139 (class 0 OID 18585)
-- Dependencies: 228
-- Data for Name: locations; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.locations (id, name, description) VALUES (1, 'Kho A', 'Khu vực lưu trữ A');
INSERT INTO public.locations (id, name, description) VALUES (2, 'Xưởng B', 'Khu vực sản xuất B');
INSERT INTO public.locations (id, name, description) VALUES (3, 'Văn phòng', 'Khu vực hành chính');


--
-- TOC entry 5153 (class 0 OID 18736)
-- Dependencies: 242
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (497, 2, 143, 'INCIDENT_CREATED', 'system', '{"title": "Cháy ổ điện", "status": "NEW", "severity": "HIGH", "incidentId": 143, "reporterId": 5, "incidentCode": "SC-20251206-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 19:29:38.527203');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (498, 2, 144, 'INCIDENT_CREATED', 'system', '{"title": "Tai nạn lao động", "status": "NEW", "severity": "HIGH", "incidentId": 144, "reporterId": 5, "incidentCode": "SC-20251206-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 19:31:13.3705');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (500, 3, 145, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "Mất điện", "status": "NEW", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 19:34:56.767264');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (392, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "cháy 2", "status": "NEW", "severity": "MEDIUM", "incidentId": 129, "reporterId": 5, "incidentCode": "SC-20251202-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:57:57.459459');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (394, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 2", "status": "NEW", "severity": "MEDIUM", "incidentId": 129, "reporterId": 5, "incidentCode": "SC-20251202-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:58:30.104234');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (499, 2, 145, 'INCIDENT_CREATED', 'system', '{"title": "Mất điện", "status": "NEW", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 19:34:39.554156');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (501, 4, 145, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "Mất điện", "status": "ASSIGNED_TO_DEPT", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 19:35:49.449878');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (476, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "nổ ga 1", "status": "NEW", "severity": "MEDIUM", "incidentId": 141, "reporterId": 5, "incidentCode": "SC-20251205-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:20:14.758928');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (477, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "nổ ga 1", "status": "NEW", "severity": "MEDIUM", "incidentId": 141, "reporterId": 5, "incidentCode": "SC-20251205-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:20:25.552248');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (475, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "nổ ga", "status": "NEW", "severity": "LOW", "incidentId": 140, "reporterId": 5, "incidentCode": "SC-20251205-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:19:59.210034');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (483, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "lũ quét 1", "status": "NEW", "severity": "HIGH", "incidentId": 142, "reporterId": 5, "incidentCode": "SC-20251205-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:24:33.683006');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (502, 2, 146, 'INCIDENT_CREATED', 'system', '{"title": "hư máy", "status": "NEW", "severity": "MEDIUM", "incidentId": 146, "reporterId": 5, "incidentCode": "SC-20251206-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:27:11.811605');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (503, 3, 146, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "hư máy", "status": "NEW", "severity": "MEDIUM", "incidentId": 146, "reporterId": 5, "incidentCode": "SC-20251206-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:36:59.120847');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (504, 3, 143, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "Cháy ổ điện", "status": "NEW", "severity": "HIGH", "incidentId": 143, "reporterId": 5, "incidentCode": "SC-20251206-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:37:38.555617');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (505, 3, 145, 'INCIDENT_UPDATED', 'system', '{"title": "Mất điện", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:44:06.246391');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (506, 5, 145, 'INCIDENT_UPDATED', 'system', '{"title": "Mất điện", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:44:06.255664');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (507, 2, 145, 'INCIDENT_UPDATED', 'system', '{"title": "Mất điện", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 145, "reporterId": 5, "incidentCode": "SC-20251206-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:44:06.262674');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (508, 4, 146, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "hư máy", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 146, "reporterId": 5, "incidentCode": "SC-20251206-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 20:47:59.914116');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (399, 12, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 2", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 129, "reporterId": 5, "incidentCode": "SC-20251202-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:09:39.465903');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (409, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 2", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 129, "reporterId": 5, "incidentCode": "SC-20251202-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:20:19.58255');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (391, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "cháy 1", "status": "NEW", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:57:02.274353');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (395, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 1", "status": "NEW", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:58:44.609755');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (396, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 1", "status": "NEW", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:58:44.618271');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (397, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 1", "status": "ASSIGNED_TO_DEPT", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:59:11.159722');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (410, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 1", "status": "AWAITING_ACCEPTANCE", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:20:59.176639');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (411, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 1", "status": "AWAITING_ACCEPTANCE", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:20:59.18719');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (412, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 1", "status": "AWAITING_ACCEPTANCE", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:21:21.862428');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (413, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 1", "status": "AWAITING_ACCEPTANCE", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:21:21.870963');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (426, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy 1", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:00:09.008556');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (427, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy 1", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:00:09.014532');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (428, 11, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy 1", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:00:09.019091');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (429, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy 1", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 128, "reporterId": 5, "incidentCode": "SC-20251202-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:00:09.0241');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (414, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "sđsd", "status": "NEW", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:44:11.635488');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (416, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "sđsd", "status": "NEW", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:44:36.173607');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (417, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "sđsd", "status": "NEW", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:44:36.183703');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (422, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "sđsd", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:51:53.688912');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (445, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "sđsd", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:10:01.04939');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (446, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "sđsd", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:10:01.060961');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (447, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "sđsd", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 133, "reporterId": 5, "incidentCode": "SC-20251202-006", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:10:01.066434');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (393, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "cháy 3", "status": "NEW", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 19:58:12.516501');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (400, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 3", "status": "NEW", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:10:10.455153');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (401, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 3", "status": "NEW", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:10:10.46374');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (402, 11, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy 3", "status": "NEW", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:10:10.472548');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (459, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 3", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:13.613335');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (460, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 3", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:13.627133');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (461, 12, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy 3", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 130, "reporterId": 5, "incidentCode": "SC-20251202-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:13.639775');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (405, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "cháy nhà 2", "status": "NEW", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:19:40.632133');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (406, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy nhà 2", "status": "NEW", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:19:51.253753');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (407, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy nhà 2", "status": "NEW", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:19:51.262285');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (423, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy nhà 2", "status": "ASSIGNED_TO_DEPT", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:57:53.841477');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (462, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy nhà 2", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:28.759449');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (463, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy nhà 2", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:28.763447');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (464, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "cháy nhà 2", "status": "IN_PROGRESS", "severity": "HIGH", "incidentId": 132, "reporterId": 5, "incidentCode": "SC-20251202-005", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:22:28.768676');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (451, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "2", "status": "NEW", "severity": "MEDIUM", "incidentId": 138, "reporterId": 5, "incidentCode": "SC-20251202-011", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:16.155364');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (455, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "2", "status": "NEW", "severity": "MEDIUM", "incidentId": 138, "reporterId": 5, "incidentCode": "SC-20251202-011", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:45.645281');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (465, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "2", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 138, "reporterId": 5, "incidentCode": "SC-20251202-011", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:07:21.048498');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (466, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "2", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 138, "reporterId": 5, "incidentCode": "SC-20251202-011", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:07:21.078883');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (450, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "1", "status": "NEW", "severity": "LOW", "incidentId": 137, "reporterId": 5, "incidentCode": "SC-20251202-010", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:04.528812');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (456, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "1", "status": "NEW", "severity": "LOW", "incidentId": 137, "reporterId": 5, "incidentCode": "SC-20251202-010", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:50.542967');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (470, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "1", "status": "ASSIGNED_TO_DEPT", "severity": "LOW", "incidentId": 137, "reporterId": 5, "incidentCode": "SC-20251202-010", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:08:50.261178');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (471, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "1", "status": "ASSIGNED_TO_DEPT", "severity": "LOW", "incidentId": 137, "reporterId": 5, "incidentCode": "SC-20251202-010", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:08:50.272714');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (404, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "cháy nhà 1", "status": "NEW", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:19:24.530316');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (408, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy nhà 1", "status": "NEW", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:19:57.538712');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (424, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy nhà 1", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:58:13.916151');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (425, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "cháy nhà 1", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:58:13.933272');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (430, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy nhà 1", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:01:02.785995');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (431, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "cháy nhà 1", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:01:23.880197');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (473, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "cháy nhà 1", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:18:27.825836');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (474, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "cháy nhà 1", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 131, "reporterId": 5, "incidentCode": "SC-20251202-004", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:18:27.838371');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (478, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "nổ ga 1", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 141, "reporterId": 5, "incidentCode": "SC-20251205-002", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:20:45.190752');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (479, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "nổ ga", "status": "NEW", "severity": "LOW", "incidentId": 140, "reporterId": 5, "incidentCode": "SC-20251205-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:21:09.683102');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (480, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "nổ ga", "status": "ASSIGNED_TO_DEPT", "severity": "LOW", "incidentId": 140, "reporterId": 5, "incidentCode": "SC-20251205-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:21:21.864722');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (481, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "nổ ga", "status": "ASSIGNED_TO_DEPT", "severity": "LOW", "incidentId": 140, "reporterId": 5, "incidentCode": "SC-20251205-001", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:21:21.885293');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (482, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "lũ quét 1", "status": "NEW", "severity": "HIGH", "incidentId": 142, "reporterId": 5, "incidentCode": "SC-20251205-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:24:23.87518');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (484, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "lũ quét 1", "status": "ASSIGNED_TO_DEPT", "severity": "HIGH", "incidentId": 142, "reporterId": 5, "incidentCode": "SC-20251205-003", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:24:57.265663');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (415, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "ác", "status": "NEW", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:44:25.107954');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (418, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "ác", "status": "NEW", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:44:44.072723');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (419, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "ác", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:47:10.015391');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (420, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "ác", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:48:33.277919');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (421, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "ác", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 20:48:33.289495');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (441, 3, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ác", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:44.746105');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (442, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ác", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:44.752113');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (443, 11, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ác", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:44.757656');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (444, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ác", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:44.761668');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (485, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "ác", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 16:50:23.6596');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (486, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "ác", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 134, "reporterId": 5, "incidentCode": "SC-20251202-007", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 16:50:23.693629');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (436, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "fffff", "status": "NEW", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:03:41.918431');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (437, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "fffff", "status": "NEW", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:03:50.211541');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (438, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "fffff", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:08:51.73819');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (439, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "fffff", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:09.3972');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (440, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "fffff", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:09:09.412717');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (448, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "fffff", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:12:00.061251');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (449, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "fffff", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:12:07.113559');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (467, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "fffff", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:08:33.829271');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (468, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "fffff", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:08:33.834399');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (469, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "fffff", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:08:33.838886');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (487, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "fffff", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:06.69822');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (488, 5, NULL, 'INCIDENT_RESOLVED', 'system', '{"title": "fffff", "status": "RESOLVED", "severity": "MEDIUM", "incidentId": 136, "reporterId": 5, "incidentCode": "SC-20251202-009", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:06.729682');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (432, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "ádcx", "status": "NEW", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:01:57.02872');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (433, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "ádcx", "status": "NEW", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:02:03.5145');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (434, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "ádcx", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:02:15.560331');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (435, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "ádcx", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:02:15.571985');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (472, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "ádcx", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 02:16:34.714662');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (489, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ádcx", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:24.719141');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (490, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ádcx", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:24.726141');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (491, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "ádcx", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 135, "reporterId": 5, "incidentCode": "SC-20251202-008", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:24.732152');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (452, 2, NULL, 'INCIDENT_CREATED', 'system', '{"title": "3", "status": "NEW", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:28.367883');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (453, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "3", "status": "NEW", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:39.110778');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (454, 10, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "3", "status": "NEW", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:20:39.120304');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (457, 4, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "3", "status": "ASSIGNED_TO_DEPT", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:21:15.308387');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (458, 11, NULL, 'INCIDENT_ASSIGNED_OPERATOR', 'system', '{"title": "3", "status": "AWAITING_ACCEPTANCE", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-01 21:21:44.125332');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (492, 5, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "3", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:42.668023');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (493, 10, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "3", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:42.67201');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (494, 11, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "3", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:42.676022');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (495, 2, NULL, 'INCIDENT_UPDATED', 'system', '{"title": "3", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 17:28:42.680007');
INSERT INTO public.notifications (id, user_id, ref_incident_id, type, channel, payload, read, read_at, created_at) VALUES (496, 3, NULL, 'INCIDENT_ASSIGNED_DEPT', 'system', '{"title": "3", "status": "IN_PROGRESS", "severity": "MEDIUM", "incidentId": 139, "reporterId": 5, "incidentCode": "SC-20251202-012", "reporterName": "Nhân viên A"}', false, NULL, '2025-12-05 18:09:41.426754');


--
-- TOC entry 5137 (class 0 OID 18576)
-- Dependencies: 226
-- Data for Name: risk_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.risk_categories (id, name, description) VALUES (1, 'Cháy nổ', 'Sự cố cháy nổ');
INSERT INTO public.risk_categories (id, name, description) VALUES (2, 'Thiết bị', 'Hỏng hóc máy móc');
INSERT INTO public.risk_categories (id, name, description) VALUES (3, 'An toàn', 'Tai nạn lao động');


--
-- TOC entry 5131 (class 0 OID 18520)
-- Dependencies: 220
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.roles (id, code, name, description) VALUES (1, 'ADMIN', 'Quản trị hệ thống', 'Toàn quyền quản trị');
INSERT INTO public.roles (id, code, name, description) VALUES (2, 'MANAGER', 'Quản lý tổng', 'Tiếp nhận & giao bộ phận xử lý');
INSERT INTO public.roles (id, code, name, description) VALUES (3, 'DEPT_MANAGER', 'Quản lý bộ phận', 'Phân công người xử lý trong bộ phận');
INSERT INTO public.roles (id, code, name, description) VALUES (4, 'TECH', 'Kỹ thuật viên', 'Nhận nhiệm vụ & xử lý sự cố');
INSERT INTO public.roles (id, code, name, description) VALUES (5, 'STAFF', 'Nhân viên', 'Báo cáo sự cố');


--
-- TOC entry 5141 (class 0 OID 18594)
-- Dependencies: 230
-- Data for Name: sla_config; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.sla_config (id, severity, max_response_minutes, max_resolution_minutes, created_at) VALUES (1, 'HIGH', 15, 120, '2025-10-19 07:31:31.421042');
INSERT INTO public.sla_config (id, severity, max_response_minutes, max_resolution_minutes, created_at) VALUES (2, 'MEDIUM', 30, 360, '2025-10-19 07:31:31.421042');
INSERT INTO public.sla_config (id, severity, max_response_minutes, max_resolution_minutes, created_at) VALUES (3, 'LOW', 60, 1440, '2025-10-19 07:31:31.421042');


--
-- TOC entry 5159 (class 0 OID 19144)
-- Dependencies: 248
-- Data for Name: support_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.support_requests (id, incident_id, requested_by, department_id, message, status, created_at, approved_by_id, approved_at, rejected_by_id, rejected_at, reject_reason) VALUES (13, 145, 4, 1, 'cần 2 thêm người giúp', 'PENDING', '2025-12-06 02:36:06.115619', NULL, NULL, NULL, NULL, NULL);


--
-- TOC entry 5133 (class 0 OID 18531)
-- Dependencies: 222
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (1, 'admin', '{noop}123456', 'System Admin', 'admin@example.com', 1, NULL, true, '2025-10-19 07:31:31.421042');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (2, 'manager01', '{noop}123456', 'Manager Tổng', 'manager01@example.com', 2, NULL, true, '2025-10-19 07:31:31.421042');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (5, 'staff01', '{noop}123456', 'Nhân viên A', 'staff01@example.com', 5, NULL, true, '2025-10-19 07:31:31.421042');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (4, 'tech01', '{noop}123456', 'Kỹ thuật viên A', 'tech01@example.com', 4, 1, true, '2025-10-19 07:31:31.421042');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (11, 'tech02', '{noop}123456', 'Kỹ thuật viên B', 'tech02@example.com', 4, 1, true, '2025-11-09 02:48:02.74954');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (12, 'tech03', '{noop}123456', 'Kỹ thuật viên C', 'tech03@example.com', 4, 1, true, '2025-11-09 02:48:02.74954');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (10, 'deptmgr02', '{noop}123456', 'Quản lý bộ phận y tế', 'deptmgr02@example.com', 3, 2, true, '2025-11-09 02:48:02.74954');
INSERT INTO public.users (id, username, password_hash, full_name, email, role_id, department_id, is_active, created_at) VALUES (3, 'deptmgr01', '{noop}123456', 'Quản lý bộ phận máy móc', 'deptmgr01@example.com', 3, 1, true, '2025-10-19 07:31:31.421042');


--
-- TOC entry 5182 (class 0 OID 0)
-- Dependencies: 235
-- Name: assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.assignments_id_seq', 110, true);


--
-- TOC entry 5183 (class 0 OID 0)
-- Dependencies: 243
-- Name: department_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.department_assignments_id_seq', 100, true);


--
-- TOC entry 5184 (class 0 OID 0)
-- Dependencies: 223
-- Name: departments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.departments_id_seq', 3, true);


--
-- TOC entry 5185 (class 0 OID 0)
-- Dependencies: 245
-- Name: incident_alerts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.incident_alerts_id_seq', 42, true);


--
-- TOC entry 5186 (class 0 OID 0)
-- Dependencies: 237
-- Name: incident_comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.incident_comments_id_seq', 19, true);


--
-- TOC entry 5187 (class 0 OID 0)
-- Dependencies: 239
-- Name: incident_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.incident_logs_id_seq', 356, true);


--
-- TOC entry 5188 (class 0 OID 0)
-- Dependencies: 233
-- Name: incident_media_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.incident_media_id_seq', 88, true);


--
-- TOC entry 5189 (class 0 OID 0)
-- Dependencies: 231
-- Name: incidents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.incidents_id_seq', 146, true);


--
-- TOC entry 5190 (class 0 OID 0)
-- Dependencies: 227
-- Name: locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.locations_id_seq', 3, true);


--
-- TOC entry 5191 (class 0 OID 0)
-- Dependencies: 241
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_id_seq', 508, true);


--
-- TOC entry 5192 (class 0 OID 0)
-- Dependencies: 225
-- Name: risk_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.risk_categories_id_seq', 3, true);


--
-- TOC entry 5193 (class 0 OID 0)
-- Dependencies: 219
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 5, true);


--
-- TOC entry 5194 (class 0 OID 0)
-- Dependencies: 229
-- Name: sla_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sla_config_id_seq', 3, true);


--
-- TOC entry 5195 (class 0 OID 0)
-- Dependencies: 247
-- Name: support_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.support_requests_id_seq', 13, true);


--
-- TOC entry 5196 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 12, true);


--
-- TOC entry 4933 (class 2606 OID 18667)
-- Name: assignments assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 4948 (class 2606 OID 18769)
-- Name: department_assignments department_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.department_assignments
    ADD CONSTRAINT department_assignments_pkey PRIMARY KEY (id);


--
-- TOC entry 4912 (class 2606 OID 18562)
-- Name: departments departments_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_name_key UNIQUE (name);


--
-- TOC entry 4914 (class 2606 OID 18560)
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- TOC entry 4896 (class 2606 OID 17079)
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- TOC entry 4953 (class 2606 OID 18800)
-- Name: incident_alerts incident_alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_alerts
    ADD CONSTRAINT incident_alerts_pkey PRIMARY KEY (id);


--
-- TOC entry 4939 (class 2606 OID 18701)
-- Name: incident_comments incident_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_comments
    ADD CONSTRAINT incident_comments_pkey PRIMARY KEY (id);


--
-- TOC entry 4943 (class 2606 OID 18722)
-- Name: incident_logs incident_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_logs
    ADD CONSTRAINT incident_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 4931 (class 2606 OID 18650)
-- Name: incident_media incident_media_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_media
    ADD CONSTRAINT incident_media_pkey PRIMARY KEY (id);


--
-- TOC entry 4926 (class 2606 OID 18620)
-- Name: incidents incidents_incident_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_incident_code_key UNIQUE (incident_code);


--
-- TOC entry 4928 (class 2606 OID 18618)
-- Name: incidents incidents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_pkey PRIMARY KEY (id);


--
-- TOC entry 4918 (class 2606 OID 18592)
-- Name: locations locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.locations
    ADD CONSTRAINT locations_pkey PRIMARY KEY (id);


--
-- TOC entry 4946 (class 2606 OID 18746)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 4916 (class 2606 OID 18583)
-- Name: risk_categories risk_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.risk_categories
    ADD CONSTRAINT risk_categories_pkey PRIMARY KEY (id);


--
-- TOC entry 4899 (class 2606 OID 18529)
-- Name: roles roles_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_code_key UNIQUE (code);


--
-- TOC entry 4901 (class 2606 OID 18527)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4920 (class 2606 OID 18601)
-- Name: sla_config sla_config_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sla_config
    ADD CONSTRAINT sla_config_pkey PRIMARY KEY (id);


--
-- TOC entry 4955 (class 2606 OID 19153)
-- Name: support_requests support_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 4922 (class 2606 OID 18603)
-- Name: sla_config uq_sla_severity; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sla_config
    ADD CONSTRAINT uq_sla_severity UNIQUE (severity);


--
-- TOC entry 4906 (class 2606 OID 18544)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4908 (class 2606 OID 18540)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4910 (class 2606 OID 18542)
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- TOC entry 4897 (class 1259 OID 17080)
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- TOC entry 4934 (class 1259 OID 18690)
-- Name: idx_assignments_assignee; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_assignments_assignee ON public.assignments USING btree (assignee_id);


--
-- TOC entry 4935 (class 1259 OID 18689)
-- Name: idx_assignments_department; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_assignments_department ON public.assignments USING btree (department_id);


--
-- TOC entry 4936 (class 1259 OID 18688)
-- Name: idx_assignments_incident; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_assignments_incident ON public.assignments USING btree (incident_id, active);


--
-- TOC entry 4937 (class 1259 OID 18712)
-- Name: idx_comments_incident; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_comments_incident ON public.incident_comments USING btree (incident_id, created_at);


--
-- TOC entry 4949 (class 1259 OID 18786)
-- Name: idx_dept_assign_department; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dept_assign_department ON public.department_assignments USING btree (department_id);


--
-- TOC entry 4950 (class 1259 OID 18785)
-- Name: idx_dept_assign_incident; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dept_assign_incident ON public.department_assignments USING btree (incident_id);


--
-- TOC entry 4951 (class 1259 OID 18811)
-- Name: idx_incident_alerts_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_incident_alerts_active ON public.incident_alerts USING btree (incident_id, type) WHERE (cleared_at IS NULL);


--
-- TOC entry 4923 (class 1259 OID 18639)
-- Name: idx_incidents_reporter; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_incidents_reporter ON public.incidents USING btree (reporter_id);


--
-- TOC entry 4924 (class 1259 OID 18790)
-- Name: idx_incidents_status_sev_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_incidents_status_sev_created ON public.incidents USING btree (status, severity, created_at DESC);


--
-- TOC entry 4940 (class 1259 OID 18734)
-- Name: idx_logs_action; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_logs_action ON public.incident_logs USING btree (action);


--
-- TOC entry 4941 (class 1259 OID 18813)
-- Name: idx_logs_incident; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_logs_incident ON public.incident_logs USING btree (incident_id, created_at);


--
-- TOC entry 4929 (class 1259 OID 18656)
-- Name: idx_media_incident; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_media_incident ON public.incident_media USING btree (incident_id);


--
-- TOC entry 4944 (class 1259 OID 18757)
-- Name: idx_noti_user_read_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_noti_user_read_created ON public.notifications USING btree (user_id, read, created_at DESC);


--
-- TOC entry 4902 (class 1259 OID 18550)
-- Name: idx_users_active_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_active_created ON public.users USING btree (is_active, created_at);


--
-- TOC entry 4903 (class 1259 OID 18573)
-- Name: idx_users_department; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_department ON public.users USING btree (department_id);


--
-- TOC entry 4904 (class 1259 OID 18551)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_role ON public.users USING btree (role_id);


--
-- TOC entry 4983 (class 2620 OID 18637)
-- Name: incidents trg_incidents_updated; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_incidents_updated BEFORE UPDATE ON public.incidents FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 4963 (class 2606 OID 18683)
-- Name: assignments assignments_assigned_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_assigned_by_id_fkey FOREIGN KEY (assigned_by_id) REFERENCES public.users(id);


--
-- TOC entry 4964 (class 2606 OID 18678)
-- Name: assignments assignments_assignee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_assignee_id_fkey FOREIGN KEY (assignee_id) REFERENCES public.users(id);


--
-- TOC entry 4965 (class 2606 OID 18673)
-- Name: assignments assignments_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4966 (class 2606 OID 18668)
-- Name: assignments assignments_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id);


--
-- TOC entry 4973 (class 2606 OID 18780)
-- Name: department_assignments department_assignments_assigned_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.department_assignments
    ADD CONSTRAINT department_assignments_assigned_by_id_fkey FOREIGN KEY (assigned_by_id) REFERENCES public.users(id);


--
-- TOC entry 4974 (class 2606 OID 18775)
-- Name: department_assignments department_assignments_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.department_assignments
    ADD CONSTRAINT department_assignments_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4975 (class 2606 OID 18770)
-- Name: department_assignments department_assignments_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.department_assignments
    ADD CONSTRAINT department_assignments_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id) ON DELETE CASCADE;


--
-- TOC entry 4958 (class 2606 OID 18563)
-- Name: departments departments_manager_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_manager_id_fkey FOREIGN KEY (manager_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4978 (class 2606 OID 19169)
-- Name: support_requests fk_support_approved_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT fk_support_approved_by FOREIGN KEY (approved_by_id) REFERENCES public.users(id);


--
-- TOC entry 4979 (class 2606 OID 19174)
-- Name: support_requests fk_support_rejected_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT fk_support_rejected_by FOREIGN KEY (rejected_by_id) REFERENCES public.users(id);


--
-- TOC entry 4956 (class 2606 OID 18568)
-- Name: users fk_user_department; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_user_department FOREIGN KEY (department_id) REFERENCES public.departments(id) ON DELETE SET NULL;


--
-- TOC entry 4976 (class 2606 OID 18806)
-- Name: incident_alerts incident_alerts_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_alerts
    ADD CONSTRAINT incident_alerts_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4977 (class 2606 OID 18801)
-- Name: incident_alerts incident_alerts_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_alerts
    ADD CONSTRAINT incident_alerts_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id);


--
-- TOC entry 4967 (class 2606 OID 18707)
-- Name: incident_comments incident_comments_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_comments
    ADD CONSTRAINT incident_comments_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id);


--
-- TOC entry 4968 (class 2606 OID 18702)
-- Name: incident_comments incident_comments_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_comments
    ADD CONSTRAINT incident_comments_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id) ON DELETE CASCADE;


--
-- TOC entry 4969 (class 2606 OID 18728)
-- Name: incident_logs incident_logs_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_logs
    ADD CONSTRAINT incident_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id);


--
-- TOC entry 4970 (class 2606 OID 18723)
-- Name: incident_logs incident_logs_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_logs
    ADD CONSTRAINT incident_logs_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id) ON DELETE CASCADE;


--
-- TOC entry 4962 (class 2606 OID 18651)
-- Name: incident_media incident_media_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incident_media
    ADD CONSTRAINT incident_media_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id) ON DELETE CASCADE;


--
-- TOC entry 4959 (class 2606 OID 18626)
-- Name: incidents incidents_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.risk_categories(id);


--
-- TOC entry 4960 (class 2606 OID 18631)
-- Name: incidents incidents_location_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_location_id_fkey FOREIGN KEY (location_id) REFERENCES public.locations(id);


--
-- TOC entry 4961 (class 2606 OID 18621)
-- Name: incidents incidents_reporter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_reporter_id_fkey FOREIGN KEY (reporter_id) REFERENCES public.users(id);


--
-- TOC entry 4971 (class 2606 OID 18752)
-- Name: notifications notifications_ref_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_ref_incident_id_fkey FOREIGN KEY (ref_incident_id) REFERENCES public.incidents(id) ON DELETE SET NULL;


--
-- TOC entry 4972 (class 2606 OID 18747)
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 4980 (class 2606 OID 19164)
-- Name: support_requests support_requests_department_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id);


--
-- TOC entry 4981 (class 2606 OID 19154)
-- Name: support_requests support_requests_incident_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES public.incidents(id);


--
-- TOC entry 4982 (class 2606 OID 19159)
-- Name: support_requests support_requests_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.users(id);


--
-- TOC entry 4957 (class 2606 OID 18545)
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


-- Completed on 2025-12-07 00:54:24

--
-- PostgreSQL database dump complete
--

