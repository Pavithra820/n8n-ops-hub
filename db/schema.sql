--
-- PostgreSQL database dump
--

\restrict Lc9uvdbQNKgjMfrjRtYK9bZJAZKAlrhqKdDHo1r9bTb6qvKWozI723yzY0RNca3

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: error_log; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.error_log (
    id integer NOT NULL,
    workflow_name text,
    failed_node text,
    error_message text,
    execution_id text,
    execution_url text,
    occurred_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.error_log OWNER TO n8n;

--
-- Name: error_log_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.error_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.error_log_id_seq OWNER TO n8n;

--
-- Name: error_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.error_log_id_seq OWNED BY public.error_log.id;


--
-- Name: intake_requests; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.intake_requests (
    id integer NOT NULL,
    dedupe_key text NOT NULL,
    type text NOT NULL,
    name text,
    email text NOT NULL,
    message text,
    received_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.intake_requests OWNER TO n8n;

--
-- Name: intake_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.intake_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.intake_requests_id_seq OWNER TO n8n;

--
-- Name: intake_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.intake_requests_id_seq OWNED BY public.intake_requests.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.invoices (
    id integer NOT NULL,
    vendor text,
    invoice_number text,
    invoice_date date,
    due_date date,
    currency text,
    net_total numeric(12,2),
    gross_total numeric(12,2),
    is_valid boolean,
    status text,
    approval_reason text,
    decided_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.invoices OWNER TO n8n;

--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.invoices_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.invoices_id_seq OWNER TO n8n;

--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: leads; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.leads (
    id integer NOT NULL,
    dedupe_key text NOT NULL,
    name text,
    email text NOT NULL,
    domain text,
    message text,
    score integer,
    priority text,
    domain_age_years integer,
    enriched boolean,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.leads OWNER TO n8n;

--
-- Name: leads_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.leads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.leads_id_seq OWNER TO n8n;

--
-- Name: leads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.leads_id_seq OWNED BY public.leads.id;


--
-- Name: reports; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.reports (
    id integer NOT NULL,
    report_text text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.reports OWNER TO n8n;

--
-- Name: reports_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.reports_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reports_id_seq OWNER TO n8n;

--
-- Name: reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.reports_id_seq OWNED BY public.reports.id;


--
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: n8n
--

CREATE TABLE public.support_tickets (
    id integer NOT NULL,
    dedupe_key text,
    name text,
    email text,
    message text,
    category text,
    urgency text,
    wants_refund boolean,
    summary text,
    draft_reply text,
    final_reply text,
    review_label text,
    review_url text,
    status text DEFAULT 'pending_review'::text,
    reviewed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.support_tickets OWNER TO n8n;

--
-- Name: support_tickets_id_seq; Type: SEQUENCE; Schema: public; Owner: n8n
--

CREATE SEQUENCE public.support_tickets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.support_tickets_id_seq OWNER TO n8n;

--
-- Name: support_tickets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: n8n
--

ALTER SEQUENCE public.support_tickets_id_seq OWNED BY public.support_tickets.id;


--
-- Name: error_log id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.error_log ALTER COLUMN id SET DEFAULT nextval('public.error_log_id_seq'::regclass);


--
-- Name: intake_requests id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.intake_requests ALTER COLUMN id SET DEFAULT nextval('public.intake_requests_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: leads id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.leads ALTER COLUMN id SET DEFAULT nextval('public.leads_id_seq'::regclass);


--
-- Name: reports id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.reports ALTER COLUMN id SET DEFAULT nextval('public.reports_id_seq'::regclass);


--
-- Name: support_tickets id; Type: DEFAULT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.support_tickets ALTER COLUMN id SET DEFAULT nextval('public.support_tickets_id_seq'::regclass);


--
-- Name: error_log error_log_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.error_log
    ADD CONSTRAINT error_log_pkey PRIMARY KEY (id);


--
-- Name: intake_requests intake_requests_dedupe_key_key; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.intake_requests
    ADD CONSTRAINT intake_requests_dedupe_key_key UNIQUE (dedupe_key);


--
-- Name: intake_requests intake_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.intake_requests
    ADD CONSTRAINT intake_requests_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_vendor_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_vendor_invoice_number_key UNIQUE (vendor, invoice_number);


--
-- Name: leads leads_dedupe_key_key; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_dedupe_key_key UNIQUE (dedupe_key);


--
-- Name: leads leads_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.leads
    ADD CONSTRAINT leads_pkey PRIMARY KEY (id);


--
-- Name: reports reports_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.reports
    ADD CONSTRAINT reports_pkey PRIMARY KEY (id);


--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: n8n
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict Lc9uvdbQNKgjMfrjRtYK9bZJAZKAlrhqKdDHo1r9bTb6qvKWozI723yzY0RNca3

