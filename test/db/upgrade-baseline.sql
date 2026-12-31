-- The database of CriteriaIQ v0.12.0, the first public release: Drizzle push,
-- every migration up to 135, the boot seeders and a small Demo Mode seed.
-- server/__tests__/upgrade-path-db.test.ts upgrades it to the current version.
-- Generated with pg_dump 16 (--no-owner --no-privileges --inserts). Don't edit
-- it, and don't refresh it when the schema changes: it stands for an install
-- that is already out there.
--
-- PostgreSQL database dump
--

\restrict aCXWWf5PdViGDPQcgKXTcFETD5HdDXUcHnpBu68pyKokuziIbH99RE1j8w5WAz6

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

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
-- Name: access_code_audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_code_audit_log (
    id integer NOT NULL,
    access_code_id integer,
    code character varying(50) NOT NULL,
    action character varying(20) NOT NULL,
    performed_by character varying,
    performed_at timestamp without time zone DEFAULT now(),
    details text
);


--
-- Name: access_code_audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.access_code_audit_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: access_code_audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.access_code_audit_log_id_seq OWNED BY public.access_code_audit_log.id;


--
-- Name: access_code_usage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_code_usage (
    id integer NOT NULL,
    access_code_id integer NOT NULL,
    user_id character varying NOT NULL,
    user_email character varying(255) NOT NULL,
    used_at timestamp without time zone DEFAULT now()
);


--
-- Name: access_code_usage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.access_code_usage_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: access_code_usage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.access_code_usage_id_seq OWNED BY public.access_code_usage.id;


--
-- Name: access_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.access_codes (
    id integer NOT NULL,
    code character varying(50) NOT NULL,
    associated_account_id integer,
    associated_account_name character varying(255),
    assigned_role character varying(100),
    description text,
    max_uses integer DEFAULT 1 NOT NULL,
    uses_count integer DEFAULT 0 NOT NULL,
    expires_at timestamp without time zone,
    bypass_limits boolean DEFAULT false NOT NULL,
    domains text[],
    is_active boolean DEFAULT true NOT NULL,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: access_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.access_codes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: access_codes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.access_codes_id_seq OWNED BY public.access_codes.id;


--
-- Name: account_crm_dismissals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_crm_dismissals (
    id integer NOT NULL,
    customer_id integer NOT NULL,
    crm_provider character varying(32) NOT NULL,
    crm_account_id character varying(64) NOT NULL,
    dismissed_by character varying,
    dismissed_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: account_crm_dismissals_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.account_crm_dismissals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: account_crm_dismissals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.account_crm_dismissals_id_seq OWNED BY public.account_crm_dismissals.id;


--
-- Name: account_holiday_calendars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account_holiday_calendars (
    account_id integer NOT NULL,
    calendar_id integer NOT NULL
);


--
-- Name: action_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.action_items (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    is_all_solutions boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: action_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.action_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: action_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.action_items_id_seq OWNED BY public.action_items.id;


--
-- Name: activity_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activity_logs (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    action character varying NOT NULL,
    details text,
    target_type character varying,
    target_id integer,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: activity_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.activity_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: activity_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.activity_logs_id_seq OWNED BY public.activity_logs.id;


--
-- Name: ai_provider_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_provider_configs (
    id integer NOT NULL,
    provider character varying NOT NULL,
    display_name character varying NOT NULL,
    api_key text NOT NULL,
    api_endpoint character varying,
    organization_id character varying,
    default_model character varying,
    available_models jsonb DEFAULT '[]'::jsonb,
    max_tokens integer DEFAULT 4096,
    temperature numeric(3,2) DEFAULT 0.7,
    is_active boolean DEFAULT true,
    is_default boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    last_tested_at timestamp without time zone,
    last_test_result character varying,
    last_test_error text,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: ai_provider_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ai_provider_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ai_provider_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ai_provider_configs_id_seq OWNED BY public.ai_provider_configs.id;


--
-- Name: allowed_domains; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.allowed_domains (
    id integer NOT NULL,
    domain character varying(255) NOT NULL,
    account_id integer,
    auto_approve boolean DEFAULT true NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    added_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: allowed_domains_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.allowed_domains_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: allowed_domains_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.allowed_domains_id_seq OWNED BY public.allowed_domains.id;


--
-- Name: announcement_reads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.announcement_reads (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    announcement_id integer NOT NULL,
    read_at timestamp without time zone DEFAULT now()
);


--
-- Name: announcement_reads_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.announcement_reads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: announcement_reads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.announcement_reads_id_seq OWNED BY public.announcement_reads.id;


--
-- Name: api_keys; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.api_keys (
    id integer NOT NULL,
    key_hash character varying(255) NOT NULL,
    key_prefix character varying(12) NOT NULL,
    label character varying(255) NOT NULL,
    created_by character varying NOT NULL,
    scopes jsonb DEFAULT '["admin"]'::jsonb NOT NULL,
    last_used_at timestamp without time zone,
    expires_at timestamp without time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: api_keys_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.api_keys_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: api_keys_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.api_keys_id_seq OWNED BY public.api_keys.id;


--
-- Name: app_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_state (
    id integer DEFAULT 1 NOT NULL,
    setup_completed_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: app_themes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_themes (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    colors jsonb NOT NULL,
    logo_variant_light character varying(20),
    logo_variant_dark character varying(20),
    is_active boolean DEFAULT false NOT NULL,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: app_themes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.app_themes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: app_themes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.app_themes_id_seq OWNED BY public.app_themes.id;


--
-- Name: archive_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archive_log (
    id integer NOT NULL,
    entity_type character varying NOT NULL,
    entity_id character varying NOT NULL,
    entity_name character varying NOT NULL,
    archived_by character varying NOT NULL,
    user_email character varying,
    archived_at timestamp without time zone DEFAULT now(),
    reason text
);


--
-- Name: archive_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.archive_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: archive_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.archive_log_id_seq OWNED BY public.archive_log.id;


--
-- Name: archived_activity_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_activity_logs (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    action character varying NOT NULL,
    details text,
    target_type character varying,
    target_id integer,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now()
);


--
-- Name: archived_customer_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_customer_access (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_email character varying NOT NULL,
    permission character varying(10) NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now()
);


--
-- Name: archived_customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_customers (
    id integer NOT NULL,
    account_name character varying(255) NOT NULL,
    abbreviation character varying(20),
    industry_id integer,
    region character varying(100),
    product_interests text[],
    contact_users jsonb,
    salesforce_account_url character varying(500),
    crm_provider character varying(32),
    crm_account_id character varying(64),
    crm_synced_at timestamp without time zone,
    website text,
    crm_managed_fields text[],
    crm_linked_by character varying,
    crm_record_missing_at timestamp without time zone,
    crm_link_exception_reason text,
    crm_link_exception_by character varying,
    crm_link_exception_at timestamp without time zone,
    logo_url text,
    logo_size integer,
    account_representative_id text,
    account_engineer_id text,
    is_active boolean DEFAULT true,
    is_partner boolean DEFAULT false,
    is_internal boolean DEFAULT false NOT NULL,
    approved_email_domains text[],
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now(),
    archived_by text,
    archived_reason text
);


--
-- Name: archived_customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.archived_customers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: archived_customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.archived_customers_id_seq OWNED BY public.archived_customers.id;


--
-- Name: archived_project_audits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_project_audits (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    user_email character varying NOT NULL,
    user_name character varying NOT NULL,
    field_name character varying NOT NULL,
    old_value text,
    new_value text,
    change_type character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now()
);


--
-- Name: archived_projects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_projects (
    id integer NOT NULL,
    name character varying(100),
    customer_name character varying NOT NULL,
    customer_id integer,
    infrastructure_profile_id integer,
    business_problem text,
    solution_name character varying NOT NULL,
    industry character varying(255),
    environment character varying(100),
    type character varying(100),
    opportunity_name text,
    salesforce_evaluation_link character varying(500),
    opportunity_acv_value text,
    solution_description text,
    policy_considerations text,
    notes text,
    customer_objective text,
    customer_stakeholder character varying,
    status character varying DEFAULT 'planning'::character varying,
    customer_status character varying DEFAULT 'On Time'::character varying,
    start_date timestamp without time zone,
    end_date timestamp without time zone,
    completed_date timestamp without time zone,
    feedback_comments text,
    customer_user_id character varying,
    primary_engineer_id character varying,
    specialist_engineer_id character varying,
    supporting_engineers text[],
    additional_supporting_team text[],
    account_representative_id text,
    opportunity_engineer_id text,
    customer_access_level character varying DEFAULT 'read_only'::character varying,
    customer_users jsonb,
    additional_access jsonb,
    tags text[],
    template_id character varying,
    validation_criteria_template_id integer,
    risk character varying DEFAULT 'None'::character varying,
    ranking character varying DEFAULT 'In Quarter'::character varying,
    customer_logo text,
    customer_artifacts jsonb,
    project_links jsonb,
    risk_score numeric(5,2),
    risk_prediction_data jsonb,
    last_risk_analysis timestamp without time zone,
    tcc_use_project_user boolean,
    tcc_user_id character varying,
    tcc_first_name character varying,
    tcc_last_name character varying,
    tcc_committee_approval boolean,
    compliance_regulations integer[],
    sales_stage character varying(100),
    forecast_category character varying(100),
    mgmt_notes text,
    current_situation text,
    engineer_notes text,
    tap_tcc_approved boolean,
    enable_gap_analysis boolean DEFAULT false,
    deliverables_visibility jsonb,
    map_template_id integer,
    map_template_name character varying(255),
    schedule_by_task_owner boolean DEFAULT true NOT NULL,
    team_id integer,
    subteam_id integer,
    crm_provider character varying(32),
    crm_opportunity_id character varying(64),
    crm_account_id character varying(64),
    created_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now(),
    archived_by character varying NOT NULL,
    archived_reason text
);


--
-- Name: archived_projects_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.archived_projects_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: archived_projects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.archived_projects_id_seq OWNED BY public.archived_projects.id;


--
-- Name: archived_success_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_success_criteria (
    id integer NOT NULL,
    project_id integer NOT NULL,
    product_name character varying(255),
    criterion text,
    expected_outcome text,
    action_item text,
    status character varying(50) DEFAULT 'pending'::character varying,
    notes text,
    is_active boolean DEFAULT true,
    line_number integer,
    component_name text,
    value_mapping_name text,
    priority character varying(20) DEFAULT 'must_have'::character varying NOT NULL,
    map_phase_id integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    archived_at timestamp without time zone DEFAULT now()
);


--
-- Name: archived_users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.archived_users (
    id character varying NOT NULL,
    email character varying,
    password character varying,
    first_name character varying,
    last_name character varying,
    profile_image_url character varying,
    account_id integer,
    all_accounts_access boolean DEFAULT false,
    title character varying,
    region character varying,
    role character varying DEFAULT 'se'::character varying,
    department character varying,
    stakeholder_types text[],
    specialties text[],
    reset_token character varying,
    reset_token_expiry timestamp without time zone,
    is_approved boolean DEFAULT false,
    approved_by character varying,
    approved_at timestamp without time zone,
    is_active boolean DEFAULT true,
    timezone character varying DEFAULT 'America/New_York'::character varying,
    preferred_locale character varying DEFAULT 'en-US'::character varying,
    theme character varying DEFAULT 'light'::character varying,
    sidebar_collapsed boolean DEFAULT false,
    login_count integer DEFAULT 0,
    last_login timestamp without time zone,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    receive_emails boolean DEFAULT true,
    mfa_enabled boolean DEFAULT false,
    mfa_method character varying,
    totp_secret_enc text,
    mfa_enrolled_at timestamp without time zone,
    security_setup_required boolean DEFAULT false,
    manager_id character varying,
    is_protected boolean DEFAULT false,
    sf_access_token text,
    sf_refresh_token text,
    sf_instance_url text,
    sf_connected_at timestamp without time zone,
    show_flight_deck boolean DEFAULT true,
    flight_deck_last_shown_at timestamp without time zone,
    last_accessed_project_id integer,
    skip_welcome_email boolean DEFAULT false,
    force_password_change boolean DEFAULT false,
    password_history text[] DEFAULT ARRAY[]::text[] NOT NULL,
    dup_cleanup_notice_dismissed_at timestamp without time zone,
    demo_mode_forced_on boolean DEFAULT false NOT NULL,
    sso_provider character varying,
    sso_external_id character varying,
    sso_last_login_at timestamp without time zone,
    sso_link_prompt_dismissed_at timestamp without time zone,
    allowed_login_methods character varying DEFAULT 'okta_password'::character varying NOT NULL,
    crm_provider character varying(32),
    crm_contact_id character varying(64),
    crm_synced_at timestamp without time zone,
    crm_email character varying,
    crm_contact_missing_at timestamp without time zone,
    archived_at timestamp without time zone DEFAULT now(),
    archived_by character varying NOT NULL,
    archived_reason text
);


--
-- Name: assessment_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assessment_jobs (
    id integer NOT NULL,
    type character varying(20) DEFAULT 'one_off'::character varying NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    ruleset_id integer,
    ruleset_name character varying,
    project_ids jsonb,
    total_projects integer DEFAULT 0,
    success_count integer DEFAULT 0,
    failed_count integer DEFAULT 0,
    results jsonb,
    triggered_by character varying,
    schedule_id integer,
    started_at timestamp without time zone,
    completed_at timestamp without time zone,
    error_message text,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: assessment_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assessment_jobs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assessment_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assessment_jobs_id_seq OWNED BY public.assessment_jobs.id;


--
-- Name: assessment_rulesets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assessment_rulesets (
    id integer NOT NULL,
    name character varying NOT NULL,
    category character varying NOT NULL,
    description text,
    default_ai_provider character varying,
    default_ai_model character varying,
    additional_instructions text,
    output_format_template text,
    total_weight numeric(5,2) DEFAULT 1.00,
    is_active boolean DEFAULT true,
    is_default boolean DEFAULT false,
    run_count integer DEFAULT 0,
    last_used_at timestamp without time zone,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: assessment_rulesets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assessment_rulesets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assessment_rulesets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assessment_rulesets_id_seq OWNED BY public.assessment_rulesets.id;


--
-- Name: assumption_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assumption_categories (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    icon character varying(100),
    is_system boolean DEFAULT false,
    is_active boolean DEFAULT true,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: assumption_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assumption_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assumption_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assumption_categories_id_seq OWNED BY public.assumption_categories.id;


--
-- Name: assumptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assumptions (
    id integer NOT NULL,
    title character varying(500) NOT NULL,
    description text,
    notes text,
    validation_check text,
    category_id integer,
    solution_id integer,
    solution_ids integer[],
    is_system boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_demo boolean DEFAULT false NOT NULL,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: assumptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assumptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assumptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assumptions_id_seq OWNED BY public.assumptions.id;


--
-- Name: audit_logins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logins (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    user_email character varying NOT NULL,
    user_name character varying NOT NULL,
    login_time timestamp without time zone DEFAULT now(),
    ip_address character varying,
    user_agent character varying,
    session_id character varying,
    login_method character varying DEFAULT 'email'::character varying,
    success boolean DEFAULT true,
    failure_reason character varying,
    event_type character varying DEFAULT 'login'::character varying NOT NULL,
    event_subject character varying,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: audit_logins_cleanup_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logins_cleanup_state (
    id integer DEFAULT 1 NOT NULL,
    last_run_at timestamp with time zone,
    last_removed integer,
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT audit_logins_cleanup_state_singleton CHECK ((id = 1))
);


--
-- Name: audit_logins_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logins_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logins_id_seq OWNED BY public.audit_logins.id;


--
-- Name: auth_rate_limits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_rate_limits (
    bucket_key character varying NOT NULL,
    failed_count integer DEFAULT 0 NOT NULL,
    reset_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: automation_run_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.automation_run_logs (
    id integer NOT NULL,
    schedule_id integer NOT NULL,
    action_type character varying NOT NULL,
    status character varying NOT NULL,
    triggered_by character varying DEFAULT 'scheduler'::character varying NOT NULL,
    started_at timestamp without time zone DEFAULT now() NOT NULL,
    completed_at timestamp without time zone,
    duration_ms integer,
    message text,
    raw_output jsonb
);


--
-- Name: automation_run_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.automation_run_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: automation_run_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.automation_run_logs_id_seq OWNED BY public.automation_run_logs.id;


--
-- Name: branding_assets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branding_assets (
    id integer NOT NULL,
    slot character varying(64) NOT NULL,
    mode character varying(8) NOT NULL,
    storage_key text NOT NULL,
    url text NOT NULL,
    mime character varying(64) NOT NULL,
    size_bytes integer NOT NULL,
    opacity smallint,
    uploaded_by character varying,
    uploaded_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: branding_assets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.branding_assets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: branding_assets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.branding_assets_id_seq OWNED BY public.branding_assets.id;


--
-- Name: client_error_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.client_error_logs (
    id integer NOT NULL,
    error_id character varying(255) NOT NULL,
    "timestamp" timestamp without time zone DEFAULT now(),
    context character varying(500),
    user_id character varying(255),
    message text,
    stack text,
    url text,
    user_agent text,
    app_version character varying(50),
    http_status integer,
    error_hash character varying(64),
    details jsonb
);


--
-- Name: client_error_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.client_error_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: client_error_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.client_error_logs_id_seq OWNED BY public.client_error_logs.id;


--
-- Name: code_scripts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.code_scripts (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    script_type character varying(100) NOT NULL,
    content text NOT NULL,
    solution_ids integer[],
    account_ids integer[],
    owner character varying(100) NOT NULL,
    owner_id character varying NOT NULL,
    project_id integer,
    is_active boolean DEFAULT true,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: code_scripts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.code_scripts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: code_scripts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.code_scripts_id_seq OWNED BY public.code_scripts.id;


--
-- Name: competitor_activity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_activity (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    project_id integer,
    activity_type character varying(100),
    message text,
    created_by_user_id character varying,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_activity_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_activity_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_activity_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_activity_id_seq OWNED BY public.competitor_activity.id;


--
-- Name: competitor_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_documents (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    title character varying(255) NOT NULL,
    document_type character varying(100),
    file_url character varying(500),
    notes text,
    created_by_user_id character varying,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_documents_id_seq OWNED BY public.competitor_documents.id;


--
-- Name: competitor_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_links (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    title character varying(255) NOT NULL,
    url character varying(500) NOT NULL,
    link_type character varying(100),
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_links_id_seq OWNED BY public.competitor_links.id;


--
-- Name: competitor_solutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_solutions (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    solution_id integer NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_solutions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_solutions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_solutions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_solutions_id_seq OWNED BY public.competitor_solutions.id;


--
-- Name: competitor_spaces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_spaces (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    space_id integer NOT NULL,
    is_primary boolean DEFAULT false,
    notes text,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_spaces_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_spaces_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_spaces_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_spaces_id_seq OWNED BY public.competitor_spaces.id;


--
-- Name: competitor_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitor_tags (
    id integer NOT NULL,
    competitor_id integer NOT NULL,
    tag_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: competitor_tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitor_tags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitor_tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitor_tags_id_seq OWNED BY public.competitor_tags.id;


--
-- Name: competitors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitors (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    website_url character varying(500),
    logo_url character varying(500),
    is_active boolean DEFAULT true,
    vendor_type character varying(100),
    company_size_band character varying(100),
    hq_region character varying(255),
    pricing_position character varying(100),
    deployment_model character varying(100),
    summary text,
    strengths text,
    weaknesses text,
    differentiators text,
    common_win_themes text,
    common_loss_themes text,
    counter_positioning text,
    notes text,
    last_reviewed_at timestamp without time zone,
    reviewed_by_user_id character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    created_by_user_id character varying,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: competitors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitors_id_seq OWNED BY public.competitors.id;


--
-- Name: compliance_regulations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.compliance_regulations (
    id integer NOT NULL,
    name character varying NOT NULL,
    long_name character varying,
    category character varying NOT NULL,
    description text,
    industry character varying,
    objective text,
    applicable_regions character varying,
    is_active boolean DEFAULT true,
    status character varying DEFAULT 'active'::character varying,
    priority character varying DEFAULT 'medium'::character varying,
    effective_date timestamp without time zone,
    key_requirements text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: compliance_regulations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.compliance_regulations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: compliance_regulations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.compliance_regulations_id_seq OWNED BY public.compliance_regulations.id;


--
-- Name: components; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.components (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    solution_id integer,
    is_all_solutions boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: components_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.components_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: components_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.components_id_seq OWNED BY public.components.id;


--
-- Name: criteria_agreements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.criteria_agreements (
    id integer NOT NULL,
    project_id integer NOT NULL,
    requested_by_user_id character varying,
    requested_at timestamp without time zone DEFAULT now() NOT NULL,
    recipient_user_ids jsonb DEFAULT '[]'::jsonb NOT NULL,
    agreed_by_user_id character varying,
    agreed_by_name character varying(255),
    agreed_by_title character varying(255),
    agreed_at timestamp without time zone,
    criteria_snapshot jsonb,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: criteria_agreements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.criteria_agreements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: criteria_agreements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.criteria_agreements_id_seq OWNED BY public.criteria_agreements.id;


--
-- Name: criteria_library; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.criteria_library (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    component_id integer,
    is_all_solutions boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: criteria_library_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.criteria_library_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: criteria_library_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.criteria_library_id_seq OWNED BY public.criteria_library.id;


--
-- Name: criteria_outcomes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.criteria_outcomes (
    id integer NOT NULL,
    criteria_id integer NOT NULL,
    outcome_id integer NOT NULL
);


--
-- Name: criteria_outcomes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.criteria_outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: criteria_outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.criteria_outcomes_id_seq OWNED BY public.criteria_outcomes.id;


--
-- Name: criteria_value_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.criteria_value_mappings (
    id integer NOT NULL,
    criteria_id integer NOT NULL,
    value_mapping_id integer NOT NULL
);


--
-- Name: criteria_value_mappings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.criteria_value_mappings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: criteria_value_mappings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.criteria_value_mappings_id_seq OWNED BY public.criteria_value_mappings.id;


--
-- Name: custom_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.custom_reports (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    report_type character varying(50) NOT NULL,
    chart_type character varying(50),
    data_source character varying(100) NOT NULL,
    selected_fields jsonb NOT NULL,
    filters jsonb,
    sort_by character varying(100),
    sort_order character varying(10) DEFAULT 'asc'::character varying,
    group_by character varying(100),
    tags text[],
    created_by character varying NOT NULL,
    is_shared boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: custom_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.custom_reports_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: custom_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.custom_reports_id_seq OWNED BY public.custom_reports.id;


--
-- Name: customer_access; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer_access (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_email character varying NOT NULL,
    permission character varying(10) NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: customer_access_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customer_access_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customer_access_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customer_access_id_seq OWNED BY public.customer_access.id;


--
-- Name: customer_competitors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer_competitors (
    id integer NOT NULL,
    customer_id integer NOT NULL,
    competitor_id integer NOT NULL,
    space_id integer,
    relationship character varying(50),
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: customer_competitors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customer_competitors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customer_competitors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customer_competitors_id_seq OWNED BY public.customer_competitors.id;


--
-- Name: customer_status_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer_status_configs (
    id integer NOT NULL,
    name character varying NOT NULL,
    color character varying NOT NULL,
    icon character varying,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: customer_status_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customer_status_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customer_status_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customer_status_configs_id_seq OWNED BY public.customer_status_configs.id;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id integer NOT NULL,
    account_name text NOT NULL,
    abbreviation character varying(20),
    industry_id integer,
    region text,
    product_interests text[],
    contact_users jsonb DEFAULT '[]'::jsonb,
    salesforce_account_url text,
    crm_provider character varying(32),
    crm_account_id character varying(64),
    crm_synced_at timestamp without time zone,
    website text,
    crm_managed_fields text[],
    crm_linked_by character varying,
    crm_record_missing_at timestamp without time zone,
    crm_link_exception_reason text,
    crm_link_exception_by character varying,
    crm_link_exception_at timestamp without time zone,
    logo_url text,
    logo_size integer,
    account_representative_id text,
    account_engineer_id text,
    is_active boolean DEFAULT true,
    is_partner boolean DEFAULT false,
    is_internal boolean DEFAULT false NOT NULL,
    approved_email_domains text[],
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- Name: dashboard_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dashboard_configs (
    id integer NOT NULL,
    user_id character varying,
    role text DEFAULT 'All'::text,
    config jsonb NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: dashboard_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dashboard_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dashboard_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dashboard_configs_id_seq OWNED BY public.dashboard_configs.id;


--
-- Name: dashboard_layouts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dashboard_layouts (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    user_id character varying,
    page_key character varying(50) DEFAULT 'dashboard'::character varying NOT NULL,
    role character varying(50) DEFAULT 'All'::character varying NOT NULL,
    is_global boolean DEFAULT false,
    is_default boolean DEFAULT false,
    is_protected boolean DEFAULT false NOT NULL,
    layout_config jsonb NOT NULL,
    created_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: dashboard_layouts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dashboard_layouts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dashboard_layouts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dashboard_layouts_id_seq OWNED BY public.dashboard_layouts.id;


--
-- Name: dashboard_metrics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dashboard_metrics (
    id integer NOT NULL,
    name text NOT NULL,
    description text,
    category text,
    type text NOT NULL,
    config jsonb NOT NULL,
    is_system boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: dashboard_metrics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dashboard_metrics_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dashboard_metrics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dashboard_metrics_id_seq OWNED BY public.dashboard_metrics.id;


--
-- Name: db_connections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.db_connections (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    connection_url text NOT NULL,
    branch character varying(50) DEFAULT 'production'::character varying NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    is_system boolean DEFAULT false NOT NULL,
    notes text,
    last_tested_at timestamp without time zone,
    last_test_success boolean,
    last_test_latency_ms integer,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: db_connections_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.db_connections_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: db_connections_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.db_connections_id_seq OWNED BY public.db_connections.id;


--
-- Name: demo_mode_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.demo_mode_events (
    id integer NOT NULL,
    user_id character varying,
    action character varying(64) NOT NULL,
    details text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: demo_mode_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.demo_mode_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: demo_mode_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.demo_mode_events_id_seq OWNED BY public.demo_mode_events.id;


--
-- Name: dependencies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dependencies (
    id integer NOT NULL,
    title character varying(500) NOT NULL,
    description text,
    notes text,
    validation_check text,
    category_id integer,
    solution_id integer,
    solution_ids integer[],
    is_all_solutions boolean DEFAULT true,
    is_system boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_demo boolean DEFAULT false NOT NULL,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: dependencies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dependencies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dependencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dependencies_id_seq OWNED BY public.dependencies.id;


--
-- Name: dependency_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dependency_categories (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    icon character varying(100),
    is_system boolean DEFAULT false,
    is_active boolean DEFAULT true,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: dependency_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dependency_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dependency_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dependency_categories_id_seq OWNED BY public.dependency_categories.id;


--
-- Name: docs_content_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.docs_content_cache (
    id integer NOT NULL,
    repo_config_id integer NOT NULL,
    file_path character varying(500) NOT NULL,
    title character varying(500),
    content text,
    content_hash character varying(64),
    token_estimate integer DEFAULT 0,
    last_commit_sha character varying(40),
    last_modified_at timestamp without time zone,
    fetched_at timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: docs_content_cache_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.docs_content_cache_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: docs_content_cache_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.docs_content_cache_id_seq OWNED BY public.docs_content_cache.id;


--
-- Name: docs_repository_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.docs_repository_configs (
    id integer NOT NULL,
    product_id integer NOT NULL,
    repo_owner character varying(255) DEFAULT ''::character varying NOT NULL,
    repo_name character varying(255) DEFAULT 'docs'::character varying NOT NULL,
    branch character varying(255) DEFAULT 'dev'::character varying NOT NULL,
    docs_path character varying(500) NOT NULL,
    version character varying(50),
    sidebar_path character varying(500),
    is_active boolean DEFAULT true,
    last_sync_at timestamp without time zone,
    last_sync_status character varying(50),
    last_sync_message text,
    total_pages integer DEFAULT 0,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: docs_repository_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.docs_repository_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: docs_repository_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.docs_repository_configs_id_seq OWNED BY public.docs_repository_configs.id;


--
-- Name: docs_sidebar_structure; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.docs_sidebar_structure (
    id integer NOT NULL,
    repo_config_id integer NOT NULL,
    node_key character varying(500) NOT NULL,
    label character varying(500) NOT NULL,
    parent_key character varying(500),
    node_type character varying(50) DEFAULT 'doc'::character varying NOT NULL,
    doc_path character varying(500),
    "position" integer DEFAULT 0,
    depth integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: docs_sidebar_structure_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.docs_sidebar_structure_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: docs_sidebar_structure_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.docs_sidebar_structure_id_seq OWNED BY public.docs_sidebar_structure.id;


--
-- Name: docs_sync_schedule; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.docs_sync_schedule (
    id integer NOT NULL,
    sync_interval_hours integer DEFAULT 24 NOT NULL,
    is_enabled boolean DEFAULT true,
    last_run_at timestamp without time zone,
    next_run_at timestamp without time zone,
    last_run_status character varying(50),
    last_run_message text,
    configured_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: docs_sync_schedule_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.docs_sync_schedule_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: docs_sync_schedule_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.docs_sync_schedule_id_seq OWNED BY public.docs_sync_schedule.id;


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id integer NOT NULL,
    original_name character varying(255) NOT NULL,
    given_name character varying(255) NOT NULL,
    file_name character varying(255) NOT NULL,
    mime_type character varying(100) NOT NULL,
    file_type character varying(100),
    file_size integer NOT NULL,
    uploaded_at timestamp without time zone DEFAULT now(),
    uploaded_by_user_id character varying NOT NULL,
    project_id integer,
    customer_id integer,
    stored_path character varying(500),
    gcs_path character varying(500),
    description text,
    document_type character varying(100),
    solution_ids integer[],
    account_ids integer[],
    owner character varying(100),
    owner_id character varying,
    file_hash character varying(64),
    sensitivity_label character varying(50) DEFAULT 'internal'::character varying,
    scan_status character varying(20) DEFAULT 'pending'::character varying,
    quarantine_reason text,
    scanned_at timestamp without time zone,
    deleted_at timestamp without time zone,
    competitor_id integer,
    is_active boolean DEFAULT true,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- Name: domain_audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.domain_audit_log (
    id integer NOT NULL,
    domain character varying(255) NOT NULL,
    action character varying(20) NOT NULL,
    performed_by character varying,
    performed_at timestamp without time zone DEFAULT now(),
    details text
);


--
-- Name: domain_audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.domain_audit_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: domain_audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.domain_audit_log_id_seq OWNED BY public.domain_audit_log.id;


--
-- Name: email_automation_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_automation_config (
    id integer NOT NULL,
    test_mode_enabled boolean DEFAULT false,
    test_email_addresses text[],
    default_quiet_hours_start integer DEFAULT 22,
    default_quiet_hours_end integer DEFAULT 7,
    max_emails_per_hour integer DEFAULT 500,
    default_suppress_window_minutes integer DEFAULT 120,
    enable_digest_aggregation boolean DEFAULT true,
    quiet_hours_enabled boolean DEFAULT false NOT NULL,
    quiet_hours_scope character varying DEFAULT 'digests'::character varying NOT NULL,
    send_window_timezone character varying,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_automation_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_automation_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_automation_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_automation_config_id_seq OWNED BY public.email_automation_config.id;


--
-- Name: email_configuration; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_configuration (
    id integer NOT NULL,
    enabled boolean DEFAULT true,
    provider character varying NOT NULL,
    auth_type character varying DEFAULT 'smtp'::character varying NOT NULL,
    server character varying,
    port integer DEFAULT 587 NOT NULL,
    from_address character varying NOT NULL,
    reply_to_address character varying,
    username text,
    password text,
    tls boolean DEFAULT false,
    "startTLS" boolean DEFAULT true,
    max_retries integer DEFAULT 3,
    retry_delay integer DEFAULT 5,
    rate_limit integer DEFAULT 60,
    graph_tenant_id character varying,
    graph_client_id character varying,
    graph_sender_email character varying,
    graph_credential_type character varying DEFAULT 'secret'::character varying,
    graph_client_secret text,
    graph_certificate_pem text,
    graph_certificate_thumbprint character varying,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_configuration_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_configuration_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_configuration_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_configuration_id_seq OWNED BY public.email_configuration.id;


--
-- Name: email_designs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_designs (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    html_raw text NOT NULL,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    is_default boolean DEFAULT false,
    design_variables jsonb DEFAULT '{}'::jsonb,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_designs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_designs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_designs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_designs_id_seq OWNED BY public.email_designs.id;


--
-- Name: email_hourly_send_counts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_hourly_send_counts (
    hour_start timestamp with time zone NOT NULL,
    sent_count integer DEFAULT 0 NOT NULL
);


--
-- Name: email_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_logs (
    id integer NOT NULL,
    to_email character varying NOT NULL,
    from_email character varying NOT NULL,
    subject character varying NOT NULL,
    text_content text,
    html_content text,
    email_type character varying DEFAULT 'general'::character varying,
    message_id character varying,
    user_id character varying,
    project_id integer,
    success boolean DEFAULT true,
    error text,
    sent_at timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now(),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: email_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_logs_id_seq OWNED BY public.email_logs.id;


--
-- Name: email_rule_actions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_rule_actions (
    id integer NOT NULL,
    rule_id integer NOT NULL,
    action character varying NOT NULL,
    params jsonb NOT NULL,
    order_index integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_rule_actions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_rule_actions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_rule_actions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_rule_actions_id_seq OWNED BY public.email_rule_actions.id;


--
-- Name: email_rule_audits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_rule_audits (
    id integer NOT NULL,
    rule_id integer,
    event_key character varying NOT NULL,
    input jsonb NOT NULL,
    decision character varying NOT NULL,
    reason text,
    email_log_id integer,
    execution_time_ms integer,
    metadata jsonb,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_rule_audits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_rule_audits_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_rule_audits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_rule_audits_id_seq OWNED BY public.email_rule_audits.id;


--
-- Name: email_rule_conditions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_rule_conditions (
    id integer NOT NULL,
    rule_id integer NOT NULL,
    kind character varying NOT NULL,
    operator character varying NOT NULL,
    value jsonb NOT NULL,
    order_index integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_rule_conditions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_rule_conditions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_rule_conditions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_rule_conditions_id_seq OWNED BY public.email_rule_conditions.id;


--
-- Name: email_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_rules (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    enabled boolean DEFAULT true,
    priority integer DEFAULT 100,
    trigger_keys jsonb NOT NULL,
    continue_on_match boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_rules_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_rules_id_seq OWNED BY public.email_rules.id;


--
-- Name: email_schedules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_schedules (
    id integer NOT NULL,
    action_type character varying DEFAULT 'email_digest'::character varying NOT NULL,
    rule_id integer,
    action_config jsonb,
    rrule text,
    cron character varying,
    timezone character varying DEFAULT 'America/New_York'::character varying,
    next_run_at timestamp without time zone,
    last_run_at timestamp without time zone,
    active boolean DEFAULT true,
    metadata jsonb,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_schedules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_schedules_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_schedules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_schedules_id_seq OWNED BY public.email_schedules.id;


--
-- Name: email_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_templates (
    id integer NOT NULL,
    name character varying NOT NULL,
    template_key character varying NOT NULL,
    description text,
    category character varying NOT NULL,
    design_id integer,
    email_type character varying NOT NULL,
    to_recipients text,
    cc_recipients text,
    bcc_recipients text,
    subject character varying NOT NULL,
    email_content text,
    text_content text,
    html_content text,
    variables jsonb,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    email_safe_mode boolean DEFAULT true,
    include_project_pdf boolean DEFAULT false,
    trigger_events text[],
    recipient_type character varying NOT NULL,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_templates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_templates_id_seq OWNED BY public.email_templates.id;


--
-- Name: email_triggers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_triggers (
    id integer NOT NULL,
    key character varying NOT NULL,
    category character varying NOT NULL,
    type character varying NOT NULL,
    origin character varying NOT NULL,
    source character varying DEFAULT 'custom'::character varying NOT NULL,
    default_enabled boolean DEFAULT true,
    description text,
    metadata_schema jsonb,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: email_triggers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_triggers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: email_triggers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_triggers_id_seq OWNED BY public.email_triggers.id;


--
-- Name: end_date_flags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.end_date_flags (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    badge_text character varying NOT NULL,
    badge_color character varying DEFAULT '#DC2626'::character varying NOT NULL,
    icon character varying,
    trigger_type character varying NOT NULL,
    trigger_value integer NOT NULL,
    priority integer DEFAULT 1,
    project_statuses text[],
    target_field character varying DEFAULT 'project.endDate'::character varying NOT NULL,
    working_days boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: end_date_flags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.end_date_flags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: end_date_flags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.end_date_flags_id_seq OWNED BY public.end_date_flags.id;


--
-- Name: evaluation_request_products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_request_products (
    id integer NOT NULL,
    evaluation_request_id integer NOT NULL,
    product_id integer NOT NULL
);


--
-- Name: evaluation_request_products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evaluation_request_products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evaluation_request_products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evaluation_request_products_id_seq OWNED BY public.evaluation_request_products.id;


--
-- Name: evaluation_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluation_requests (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    customer_id integer NOT NULL,
    start_date timestamp without time zone NOT NULL,
    end_date timestamp without time zone NOT NULL,
    top_reasons text NOT NULL,
    compelling_event text NOT NULL,
    status character varying(50) DEFAULT 'open'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: evaluation_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evaluation_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evaluation_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evaluation_requests_id_seq OWNED BY public.evaluation_requests.id;


--
-- Name: expected_outcomes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expected_outcomes (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    is_all_solutions boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: expected_outcomes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.expected_outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: expected_outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.expected_outcomes_id_seq OWNED BY public.expected_outcomes.id;


--
-- Name: flight_deck_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flight_deck_configs (
    id integer NOT NULL,
    name text NOT NULL,
    target_role character varying,
    scenario character varying DEFAULT 'daily'::character varying NOT NULL,
    selected_days jsonb DEFAULT '[]'::jsonb,
    start_date timestamp without time zone,
    end_date timestamp without time zone,
    is_enabled boolean DEFAULT true,
    priority integer DEFAULT 0,
    enabled_widgets jsonb DEFAULT '[]'::jsonb,
    widget_settings jsonb DEFAULT '{}'::jsonb,
    header_text text,
    tip_display_location character varying DEFAULT 'none'::character varying,
    header_image_url text,
    header_image_alignment character varying DEFAULT 'right'::character varying,
    use_default_header_image boolean DEFAULT true,
    footer_image_url text,
    footer_image_alignment character varying DEFAULT 'left'::character varying,
    use_default_footer_image boolean DEFAULT true,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: flight_deck_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flight_deck_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flight_deck_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flight_deck_configs_id_seq OWNED BY public.flight_deck_configs.id;


--
-- Name: flight_deck_tips; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flight_deck_tips (
    id integer NOT NULL,
    tip_text text NOT NULL,
    is_active boolean DEFAULT true,
    display_order integer DEFAULT 0,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: flight_deck_tips_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flight_deck_tips_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flight_deck_tips_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flight_deck_tips_id_seq OWNED BY public.flight_deck_tips.id;


--
-- Name: holiday_calendars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.holiday_calendars (
    id integer NOT NULL,
    code character varying(40) NOT NULL,
    name character varying(120) NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    last_refreshed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: holiday_calendars_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.holiday_calendars_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: holiday_calendars_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.holiday_calendars_id_seq OWNED BY public.holiday_calendars.id;


--
-- Name: holiday_dates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.holiday_dates (
    id integer NOT NULL,
    calendar_id integer NOT NULL,
    date date NOT NULL,
    name character varying(200) NOT NULL
);


--
-- Name: holiday_dates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.holiday_dates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: holiday_dates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.holiday_dates_id_seq OWNED BY public.holiday_dates.id;


--
-- Name: hubspot_connection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hubspot_connection (
    id integer DEFAULT 1 NOT NULL,
    access_token text NOT NULL,
    portal_id character varying(32),
    portal_name character varying,
    account_type character varying,
    ui_domain character varying,
    last_check jsonb,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: hubspot_owners; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hubspot_owners (
    id character varying(32) NOT NULL,
    hubspot_user_id character varying(32),
    email character varying,
    first_name character varying,
    last_name character varying,
    archived boolean DEFAULT false NOT NULL,
    teams jsonb DEFAULT '[]'::jsonb NOT NULL,
    last_synced_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: impactiq_connection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.impactiq_connection (
    id integer DEFAULT 1 NOT NULL,
    base_url character varying(500) NOT NULL,
    api_key text NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    last_check jsonb,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: industries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.industries (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    icon character varying,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: industries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.industries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: industries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.industries_id_seq OWNED BY public.industries.id;


--
-- Name: industry_compliance_regulations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.industry_compliance_regulations (
    id integer NOT NULL,
    industry_id integer NOT NULL,
    compliance_regulation_id integer,
    is_all boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: industry_compliance_regulations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.industry_compliance_regulations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: industry_compliance_regulations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.industry_compliance_regulations_id_seq OWNED BY public.industry_compliance_regulations.id;


--
-- Name: infrastructure_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.infrastructure_profiles (
    id integer NOT NULL,
    customer_id integer NOT NULL,
    profile_name character varying(255) NOT NULL,
    is_default boolean DEFAULT false,
    discovery_data jsonb,
    created_by character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: infrastructure_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.infrastructure_profiles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: infrastructure_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.infrastructure_profiles_id_seq OWNED BY public.infrastructure_profiles.id;


--
-- Name: job_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_config (
    job_key character varying NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    interval_ms bigint,
    notify_on_error boolean DEFAULT false NOT NULL,
    last_error_email_at timestamp without time zone,
    schedule_hour smallint,
    schedule_minute smallint,
    timezone character varying,
    last_slot_at timestamp without time zone,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: job_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_runs (
    id integer NOT NULL,
    job_key character varying NOT NULL,
    status character varying NOT NULL,
    source character varying DEFAULT 'scheduled'::character varying NOT NULL,
    started_at timestamp without time zone NOT NULL,
    finished_at timestamp without time zone NOT NULL,
    duration_ms integer NOT NULL,
    items_processed integer,
    message text,
    triggered_by character varying
);


--
-- Name: job_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.job_runs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: job_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.job_runs_id_seq OWNED BY public.job_runs.id;


--
-- Name: journey_stages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.journey_stages (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    icon_name character varying(100) DEFAULT 'Circle'::character varying NOT NULL,
    color character varying(50) DEFAULT '#1e40af'::character varying NOT NULL,
    order_index integer DEFAULT 0 NOT NULL,
    agreement_gate boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: journey_stages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.journey_stages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: journey_stages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.journey_stages_id_seq OWNED BY public.journey_stages.id;


--
-- Name: kanban_audit_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kanban_audit_events (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    event_type character varying NOT NULL,
    project_id integer,
    dimension character varying,
    from_status character varying,
    to_status character varying,
    status_id character varying,
    ordered_ids jsonb,
    column_order jsonb,
    meta_patch jsonb,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: kanban_audit_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kanban_audit_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kanban_audit_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kanban_audit_events_id_seq OWNED BY public.kanban_audit_events.id;


--
-- Name: links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.links (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    link_type character varying(100) NOT NULL,
    url text NOT NULL,
    solution_ids integer[],
    account_ids integer[],
    owner character varying(100) NOT NULL,
    owner_id character varying NOT NULL,
    project_id integer,
    competitor_id integer,
    is_active boolean DEFAULT true,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.links_id_seq OWNED BY public.links.id;


--
-- Name: map_assignment_overrides; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_assignment_overrides (
    id integer NOT NULL,
    project_id integer NOT NULL,
    entity_type character varying(50) NOT NULL,
    entity_id integer NOT NULL,
    field_name character varying(100) NOT NULL,
    overridden_at timestamp without time zone DEFAULT now(),
    overridden_by_user_id character varying
);


--
-- Name: map_assignment_overrides_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_assignment_overrides_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_assignment_overrides_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_assignment_overrides_id_seq OWNED BY public.map_assignment_overrides.id;


--
-- Name: map_automation_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_automation_config (
    id integer NOT NULL,
    project_id integer,
    auto_complete_steps_enabled boolean DEFAULT false NOT NULL,
    auto_complete_steps_threshold integer DEFAULT 100 NOT NULL,
    auto_complete_phases_enabled boolean DEFAULT false NOT NULL,
    auto_complete_phases_threshold integer DEFAULT 100 NOT NULL,
    cascade_blocked_enabled boolean DEFAULT false NOT NULL,
    cascade_at_risk_enabled boolean DEFAULT false NOT NULL,
    cascade_deferred_enabled boolean DEFAULT false NOT NULL,
    cascade_stalled_enabled boolean DEFAULT false NOT NULL,
    cascade_complete_enabled boolean DEFAULT false NOT NULL,
    cascade_not_started_enabled boolean DEFAULT false NOT NULL,
    cascade_cancelled_enabled boolean DEFAULT false NOT NULL,
    auto_in_progress_enabled boolean DEFAULT false NOT NULL,
    auto_at_risk_enabled boolean DEFAULT false NOT NULL,
    auto_at_risk_threshold integer DEFAULT 50 NOT NULL,
    cascade_team_owned_enabled boolean DEFAULT false NOT NULL,
    cascade_team_owned_behavior character varying(50) DEFAULT 'only_empty'::character varying NOT NULL,
    cascade_team_owned_phases_to_steps boolean DEFAULT true NOT NULL,
    cascade_team_owned_steps_to_tasks boolean DEFAULT true NOT NULL,
    cascade_customer_user_enabled boolean DEFAULT false NOT NULL,
    cascade_customer_user_behavior character varying(50) DEFAULT 'only_empty'::character varying NOT NULL,
    cascade_customer_user_phases_to_steps boolean DEFAULT true NOT NULL,
    cascade_customer_user_steps_to_tasks boolean DEFAULT true NOT NULL,
    cascade_internal_user_enabled boolean DEFAULT false NOT NULL,
    cascade_internal_user_behavior character varying(50) DEFAULT 'only_empty'::character varying NOT NULL,
    cascade_internal_user_phases_to_steps boolean DEFAULT true NOT NULL,
    cascade_internal_user_steps_to_tasks boolean DEFAULT true NOT NULL,
    cascade_additional_internal_enabled boolean DEFAULT false NOT NULL,
    cascade_additional_internal_behavior character varying(50) DEFAULT 'only_empty'::character varying NOT NULL,
    cascade_additional_internal_phases_to_steps boolean DEFAULT true NOT NULL,
    cascade_additional_internal_steps_to_tasks boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_automation_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_automation_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_automation_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_automation_config_id_seq OWNED BY public.map_automation_config.id;


--
-- Name: map_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_links (
    id integer NOT NULL,
    project_id integer NOT NULL,
    entity_type character varying(50) NOT NULL,
    entity_id integer NOT NULL,
    target_type character varying(50) NOT NULL,
    target_id_or_url text NOT NULL,
    label character varying(255),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: map_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_links_id_seq OWNED BY public.map_links.id;


--
-- Name: map_phases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_phases (
    id integer NOT NULL,
    project_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    stage_id integer,
    status character varying(50) DEFAULT 'not_started'::character varying NOT NULL,
    team_owned character varying(100) DEFAULT 'N/A'::character varying,
    assigned_to_customer_user_id character varying,
    assigned_to_user_id character varying,
    additional_internal_user_id character varying,
    assigned_to_team_id integer,
    start_date timestamp without time zone,
    due_date timestamp without time zone,
    completed_date timestamp without time zone,
    send_external_emails boolean DEFAULT true NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_phases_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_phases_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_phases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_phases_id_seq OWNED BY public.map_phases.id;


--
-- Name: map_steps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_steps (
    id integer NOT NULL,
    project_id integer NOT NULL,
    phase_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    status character varying(50) DEFAULT 'not_started'::character varying NOT NULL,
    team_owned character varying(100) DEFAULT 'N/A'::character varying,
    assigned_to_customer_user_id character varying,
    assigned_to_user_id character varying,
    additional_internal_user_id character varying,
    assigned_to_team_id integer,
    start_date timestamp without time zone,
    due_date timestamp without time zone,
    completed_date timestamp without time zone,
    send_external_emails boolean DEFAULT true NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_steps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_steps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_steps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_steps_id_seq OWNED BY public.map_steps.id;


--
-- Name: map_task_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_task_criteria (
    id integer NOT NULL,
    project_id integer NOT NULL,
    task_id integer NOT NULL,
    criterion_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_task_criteria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_task_criteria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_task_criteria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_task_criteria_id_seq OWNED BY public.map_task_criteria.id;


--
-- Name: map_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_tasks (
    id integer NOT NULL,
    project_id integer NOT NULL,
    phase_id integer NOT NULL,
    step_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    status character varying(50) DEFAULT 'not_started'::character varying NOT NULL,
    team_owned character varying(100) DEFAULT 'N/A'::character varying,
    assigned_to_customer_user_id character varying,
    assigned_to_user_id character varying,
    additional_internal_user_id character varying,
    assigned_to_team_id integer,
    start_date timestamp without time zone,
    due_date timestamp without time zone,
    completed_date timestamp without time zone,
    send_external_emails boolean DEFAULT true NOT NULL,
    depends_on_task_id integer,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_tasks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_tasks_id_seq OWNED BY public.map_tasks.id;


--
-- Name: map_template_applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_template_applications (
    id integer NOT NULL,
    template_id integer NOT NULL,
    project_id integer NOT NULL,
    applied_at timestamp without time zone DEFAULT now(),
    mode character varying(50) DEFAULT 'replace'::character varying NOT NULL,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: map_template_applications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_template_applications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_template_applications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_template_applications_id_seq OWNED BY public.map_template_applications.id;


--
-- Name: map_template_phases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_template_phases (
    id integer NOT NULL,
    template_id integer NOT NULL,
    local_key character varying(100) NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    stage_id integer,
    expected_days integer DEFAULT 0,
    send_external_emails boolean DEFAULT true NOT NULL,
    default_start_offset_days integer DEFAULT 0,
    default_due_offset_days integer DEFAULT 7,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: map_template_phases_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_template_phases_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_template_phases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_template_phases_id_seq OWNED BY public.map_template_phases.id;


--
-- Name: map_template_steps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_template_steps (
    id integer NOT NULL,
    template_id integer NOT NULL,
    phase_local_key character varying(100) NOT NULL,
    local_key character varying(100) NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    expected_days integer DEFAULT 0,
    default_status character varying(50) DEFAULT 'not_started'::character varying NOT NULL,
    team_owned character varying(100) DEFAULT 'N/A'::character varying,
    send_external_emails boolean DEFAULT true NOT NULL,
    default_start_offset_days integer DEFAULT 0,
    default_due_offset_days integer DEFAULT 7,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: map_template_steps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_template_steps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_template_steps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_template_steps_id_seq OWNED BY public.map_template_steps.id;


--
-- Name: map_template_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_template_tasks (
    id integer NOT NULL,
    template_id integer NOT NULL,
    phase_local_key character varying(100) NOT NULL,
    step_local_key character varying(100) NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    expected_hours numeric(5,2) DEFAULT '0'::numeric,
    default_status character varying(50) DEFAULT 'not_started'::character varying NOT NULL,
    team_owned character varying(100) DEFAULT 'N/A'::character varying,
    send_external_emails boolean DEFAULT true NOT NULL,
    default_start_offset_days integer DEFAULT 0,
    default_due_offset_days integer DEFAULT 7,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: map_template_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_template_tasks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_template_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_template_tasks_id_seq OWNED BY public.map_template_tasks.id;


--
-- Name: map_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map_templates (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    icon character varying(100),
    scope character varying(50) DEFAULT 'project'::character varying NOT NULL,
    visibility character varying(50) DEFAULT 'private'::character varying NOT NULL,
    solution_ids jsonb,
    customer_id integer,
    created_by_user_id character varying,
    updated_by_user_id character varying,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: map_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.map_templates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: map_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.map_templates_id_seq OWNED BY public.map_templates.id;


--
-- Name: mcp_tool_calls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mcp_tool_calls (
    id integer NOT NULL,
    api_key_id integer,
    tool character varying(128) NOT NULL,
    args_hash character varying(64),
    status character varying(16) NOT NULL,
    latency_ms integer,
    error text,
    called_at timestamp without time zone DEFAULT now() NOT NULL,
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: mcp_tool_calls_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mcp_tool_calls_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mcp_tool_calls_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mcp_tool_calls_id_seq OWNED BY public.mcp_tool_calls.id;


--
-- Name: metric_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.metric_snapshots (
    id integer NOT NULL,
    metric_key character varying NOT NULL,
    value numeric(20,4) NOT NULL,
    snapshot_date timestamp without time zone NOT NULL,
    snapshot_week character varying,
    metadata jsonb,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: metric_snapshots_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.metric_snapshots_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: metric_snapshots_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.metric_snapshots_id_seq OWNED BY public.metric_snapshots.id;


--
-- Name: mfa_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mfa_events (
    id character varying DEFAULT gen_random_uuid() NOT NULL,
    user_id character varying NOT NULL,
    event_type character varying NOT NULL,
    meta jsonb,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: mfa_recovery_codes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mfa_recovery_codes (
    id character varying DEFAULT gen_random_uuid() NOT NULL,
    user_id character varying NOT NULL,
    code_hash text NOT NULL,
    used_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: n8n_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.n8n_config (
    id integer NOT NULL,
    host_url character varying(500),
    api_key_enc text,
    is_enabled boolean DEFAULT false NOT NULL,
    last_tested_at timestamp without time zone,
    last_test_result character varying(50),
    last_test_error text,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: n8n_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.n8n_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: n8n_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.n8n_config_id_seq OWNED BY public.n8n_config.id;


--
-- Name: outcome_actions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outcome_actions (
    id integer NOT NULL,
    outcome_id integer NOT NULL,
    action_id integer NOT NULL
);


--
-- Name: outcome_actions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.outcome_actions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: outcome_actions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.outcome_actions_id_seq OWNED BY public.outcome_actions.id;


--
-- Name: outcome_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outcome_config (
    id integer NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    acv_threshold numeric(15,2),
    frequency_interval integer,
    logic_mode character varying(30) DEFAULT 'always'::character varying NOT NULL,
    closure_counter integer DEFAULT 0 NOT NULL,
    trigger_source character varying(20) DEFAULT 'either'::character varying NOT NULL,
    enforcement character varying(20) DEFAULT 'prompt'::character varying NOT NULL,
    won_rule character varying(20) DEFAULT 'rules'::character varying NOT NULL,
    lost_rule character varying(20) DEFAULT 'rules'::character varying NOT NULL,
    cancelled_rule character varying(20) DEFAULT 'rules'::character varying NOT NULL,
    won_statuses text[] DEFAULT ARRAY[]::text[] NOT NULL,
    lost_statuses text[] DEFAULT ARRAY[]::text[] NOT NULL,
    cancelled_statuses text[] DEFAULT ARRAY['Cancelled'::text] NOT NULL,
    grace_days integer DEFAULT 7 NOT NULL,
    escalate_after_days integer,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: outcome_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.outcome_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: outcome_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.outcome_config_id_seq OWNED BY public.outcome_config.id;


--
-- Name: outcome_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outcome_requests (
    id integer NOT NULL,
    project_id integer NOT NULL,
    outcome_type character varying(20) NOT NULL,
    source character varying(20) DEFAULT 'status'::character varying NOT NULL,
    required boolean DEFAULT false NOT NULL,
    reason text,
    status character varying(20) DEFAULT 'open'::character varying NOT NULL,
    closed_at timestamp without time zone DEFAULT now() NOT NULL,
    captured_at timestamp without time zone,
    reminded_at timestamp without time zone,
    escalated_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: outcome_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.outcome_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: outcome_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.outcome_requests_id_seq OWNED BY public.outcome_requests.id;


--
-- Name: outlook_map_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outlook_map_events (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    item_type character varying(8) NOT NULL,
    item_id integer NOT NULL,
    project_id integer NOT NULL,
    graph_event_id text NOT NULL,
    due_date character varying(10) NOT NULL,
    subject text NOT NULL,
    synced_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: outlook_map_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.outlook_map_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: outlook_map_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.outlook_map_events_id_seq OWNED BY public.outlook_map_events.id;


--
-- Name: outlook_signin_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outlook_signin_config (
    id integer DEFAULT 1 NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    tenant_id character varying(100) NOT NULL,
    client_id character varying(64) NOT NULL,
    client_secret text NOT NULL,
    read_working_hours boolean DEFAULT false NOT NULL,
    write_map_due_dates boolean DEFAULT false NOT NULL,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT outlook_signin_config_single_row CHECK ((id = 1))
);


--
-- Name: page_view_daily; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.page_view_daily (
    day date NOT NULL,
    page_key character varying(100) NOT NULL,
    user_id character varying NOT NULL,
    views integer DEFAULT 1 NOT NULL,
    last_viewed_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: portal_resources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.portal_resources (
    id integer NOT NULL,
    card character varying(20) NOT NULL,
    title character varying(120) NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    icon character varying(60) NOT NULL,
    icon_color character varying(7) NOT NULL,
    link_type character varying(10) NOT NULL,
    url text NOT NULL,
    is_system boolean DEFAULT false NOT NULL,
    system_key character varying(60),
    portal_position integer,
    owner_id character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: portal_resources_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.portal_resources_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: portal_resources_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.portal_resources_id_seq OWNED BY public.portal_resources.id;


--
-- Name: product_actions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_actions (
    id integer NOT NULL,
    product_id integer NOT NULL,
    action_id integer NOT NULL
);


--
-- Name: product_actions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_actions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_actions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_actions_id_seq OWNED BY public.product_actions.id;


--
-- Name: product_components; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_components (
    id integer NOT NULL,
    product_id integer NOT NULL,
    component_id integer NOT NULL
);


--
-- Name: product_components_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_components_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_components_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_components_id_seq OWNED BY public.product_components.id;


--
-- Name: product_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_criteria (
    id integer NOT NULL,
    product_id integer NOT NULL,
    criteria_id integer NOT NULL
);


--
-- Name: product_criteria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_criteria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_criteria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_criteria_id_seq OWNED BY public.product_criteria.id;


--
-- Name: product_outcomes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_outcomes (
    id integer NOT NULL,
    product_id integer NOT NULL,
    outcome_id integer NOT NULL
);


--
-- Name: product_outcomes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_outcomes_id_seq OWNED BY public.product_outcomes.id;


--
-- Name: product_value_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_value_mappings (
    id integer NOT NULL,
    product_id integer NOT NULL,
    value_mapping_id integer NOT NULL
);


--
-- Name: product_value_mappings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_value_mappings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_value_mappings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_value_mappings_id_seq OWNED BY public.product_value_mappings.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    abbreviation character varying(50) DEFAULT ''::character varying,
    description text,
    solution_type character varying(255),
    solution_icon character varying(255),
    solution_icon_name character varying(64),
    tags text[],
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    documentation_link_id integer,
    docs_repo_config_id integer,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: project_assumptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_assumptions (
    id integer NOT NULL,
    assumption_id integer NOT NULL,
    project_id integer NOT NULL,
    description text,
    notes text,
    validation_check text,
    solution_id integer,
    solution_ids integer[],
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_assumptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_assumptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_assumptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_assumptions_id_seq OWNED BY public.project_assumptions.id;


--
-- Name: project_audits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_audits (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    user_email character varying NOT NULL,
    user_name character varying NOT NULL,
    field_name character varying NOT NULL,
    old_value text,
    new_value text,
    change_type character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_audits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_audits_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_audits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_audits_id_seq OWNED BY public.project_audits.id;


--
-- Name: project_competitors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_competitors (
    id integer NOT NULL,
    project_id integer NOT NULL,
    competitor_id integer NOT NULL,
    space_id integer,
    solution_id integer,
    relationship_type character varying(100),
    competitive_stage character varying(100),
    threat_level character varying(50),
    is_customer_incumbent boolean DEFAULT false,
    is_replacement_target boolean DEFAULT false,
    pricing_pressure character varying(100),
    notes text,
    outcome_notes text,
    owner_user_id character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_competitors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_competitors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_competitors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_competitors_id_seq OWNED BY public.project_competitors.id;


--
-- Name: project_crm_close_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_crm_close_state (
    project_id integer NOT NULL,
    crm_provider character varying(32) NOT NULL,
    is_closed boolean DEFAULT false NOT NULL,
    is_won boolean DEFAULT false NOT NULL,
    checked_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: project_dependencies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_dependencies (
    id integer NOT NULL,
    dependency_id integer NOT NULL,
    project_id integer NOT NULL,
    status character varying(50) DEFAULT 'open'::character varying,
    owner character varying(255),
    due_date timestamp without time zone,
    description text,
    notes text,
    validation_check text,
    solution_id integer,
    solution_ids integer[],
    success_criteria_id integer,
    success_criteria_ids integer[],
    show_on_success_criteria boolean DEFAULT false,
    assigned_user_ids text[],
    assigned_customer_emails text[],
    assigned_teams text[],
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_dependencies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_dependencies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_dependencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_dependencies_id_seq OWNED BY public.project_dependencies.id;


--
-- Name: project_gap_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_gap_links (
    id integer NOT NULL,
    gap_id integer NOT NULL,
    project_id integer NOT NULL,
    linked_by character varying,
    linked_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_gap_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_gap_links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_gap_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_gap_links_id_seq OWNED BY public.project_gap_links.id;


--
-- Name: project_gaps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_gaps (
    id integer NOT NULL,
    gap_name text NOT NULL,
    project_id integer,
    customer_id integer,
    impacted_solution text NOT NULL,
    impacted_component text,
    gap_type text NOT NULL,
    description text NOT NULL,
    status text NOT NULL,
    criticality text NOT NULL,
    workaround_detail text,
    resolution_owner text,
    reported_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    final_disposition_date timestamp without time zone
);


--
-- Name: project_gaps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_gaps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_gaps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_gaps_id_seq OWNED BY public.project_gaps.id;


--
-- Name: project_handoff_contacts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_handoff_contacts (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    responsibility character varying(100),
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_handoff_contacts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_handoff_contacts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_handoff_contacts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_handoff_contacts_id_seq OWNED BY public.project_handoff_contacts.id;


--
-- Name: project_map_notification_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_map_notification_settings (
    id integer NOT NULL,
    project_id integer NOT NULL,
    user_id character varying NOT NULL,
    phases_settings text[] DEFAULT ARRAY['completed'::text],
    steps_settings text[] DEFAULT ARRAY['completed'::text],
    tasks_settings text[] DEFAULT ARRAY['assigned'::text],
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_map_notification_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_map_notification_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_map_notification_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_map_notification_settings_id_seq OWNED BY public.project_map_notification_settings.id;


--
-- Name: project_maps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_maps (
    id integer NOT NULL,
    project_id integer NOT NULL,
    map_name character varying(500) NOT NULL,
    template_name character varying(255),
    assignment_roles text[],
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_maps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_maps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_maps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_maps_id_seq OWNED BY public.project_maps.id;


--
-- Name: project_message_reads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_message_reads (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    project_id integer NOT NULL,
    last_read_message_id integer NOT NULL,
    read_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: project_message_reads_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_message_reads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_message_reads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_message_reads_id_seq OWNED BY public.project_message_reads.id;


--
-- Name: project_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_messages (
    id integer NOT NULL,
    project_id integer NOT NULL,
    author_user_id character varying,
    body text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone
);


--
-- Name: project_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_messages_id_seq OWNED BY public.project_messages.id;


--
-- Name: project_outcomes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_outcomes (
    id integer NOT NULL,
    project_id integer NOT NULL,
    outcome_type character varying(20) NOT NULL,
    technical_fit_score integer,
    tcc_approved boolean DEFAULT false,
    political_alignment_score integer,
    pain_rating integer,
    primary_reason_code character varying(100) NOT NULL,
    executive_summary text,
    competitors text[],
    linked_gap_ids integer[],
    primary_gap_id integer,
    external_system_id character varying(100),
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_outcomes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_outcomes_id_seq OWNED BY public.project_outcomes.id;


--
-- Name: project_risk_predictions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_risk_predictions (
    id integer NOT NULL,
    project_id integer,
    ruleset_id integer,
    overall_risk_score numeric(5,2) NOT NULL,
    risk_level character varying NOT NULL,
    criteria_scores jsonb,
    analysis_results jsonb,
    confidence numeric(3,2),
    trigger_reasons text[],
    recommendations text[],
    alerts_sent boolean DEFAULT false,
    ai_provider character varying,
    ai_model character varying,
    raw_prompt text,
    raw_response text,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: project_risk_predictions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.project_risk_predictions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: project_risk_predictions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.project_risk_predictions_id_seq OWNED BY public.project_risk_predictions.id;


--
-- Name: project_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_templates (
    id character varying NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    industry character varying(255),
    solution_type character varying(255),
    type character varying(100),
    solution_name text[],
    estimated_duration character varying(100),
    duration_working_days integer,
    business_problem text,
    solution_description text,
    customer_objective text,
    policy_considerations text,
    tags text[],
    success_criteria_templates jsonb,
    typical_competitors jsonb,
    project_links jsonb,
    project_documents jsonb,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    map_template_id integer,
    map_template_name character varying(255),
    validation_criteria_template_id integer,
    validation_criteria_template_name character varying(255),
    artifacts_not_applicable boolean DEFAULT true,
    usage_count integer DEFAULT 0,
    is_starred boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: projects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.projects (
    id integer NOT NULL,
    name character varying(100),
    customer_name character varying NOT NULL,
    customer_id integer,
    infrastructure_profile_id integer,
    business_problem text,
    solution_name character varying NOT NULL,
    industry character varying(255),
    environment character varying(100),
    type character varying(100),
    opportunity_name text,
    salesforce_evaluation_link character varying(500),
    opportunity_acv_value text,
    crm_provider character varying(32),
    crm_opportunity_id character varying(64),
    crm_account_id character varying(64),
    solution_description text,
    policy_considerations text,
    notes text,
    customer_objective text,
    customer_stakeholder character varying,
    status character varying DEFAULT 'planning'::character varying,
    customer_status character varying DEFAULT 'On Time'::character varying,
    start_date timestamp without time zone,
    end_date timestamp without time zone,
    completed_date timestamp without time zone,
    feedback_comments text,
    customer_user_id character varying,
    primary_engineer_id character varying,
    specialist_engineer_id character varying,
    supporting_engineers text[],
    additional_supporting_team text[],
    account_representative_id text,
    opportunity_engineer_id text,
    customer_access_level character varying DEFAULT 'read_only'::character varying,
    customer_users jsonb,
    additional_access jsonb,
    tags text[],
    template_id character varying,
    validation_criteria_template_id integer,
    risk character varying DEFAULT 'None'::character varying,
    ranking character varying DEFAULT 'In Quarter'::character varying,
    customer_logo text,
    customer_artifacts jsonb,
    project_links jsonb,
    risk_score numeric(5,2),
    risk_prediction_data jsonb,
    last_risk_analysis timestamp without time zone,
    tcc_use_project_user boolean,
    tcc_user_id character varying,
    tcc_first_name character varying,
    tcc_last_name character varying,
    tcc_committee_approval boolean,
    compliance_regulations integer[],
    map_template_id integer,
    map_template_name character varying(255),
    schedule_by_task_owner boolean DEFAULT true NOT NULL,
    team_id integer,
    subteam_id integer,
    sales_stage character varying(100),
    forecast_category character varying(100),
    mgmt_notes text,
    current_situation text,
    engineer_notes text,
    tap_tcc_approved boolean,
    enable_gap_analysis boolean DEFAULT false,
    deliverables_visibility jsonb,
    created_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: projects_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.projects_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: projects_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.projects_id_seq OWNED BY public.projects.id;


--
-- Name: ranking_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ranking_configs (
    id integer NOT NULL,
    name character varying NOT NULL,
    color character varying NOT NULL,
    icon character varying,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: ranking_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ranking_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ranking_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ranking_configs_id_seq OWNED BY public.ranking_configs.id;


--
-- Name: report_executions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.report_executions (
    id integer NOT NULL,
    report_id integer NOT NULL,
    executed_by character varying NOT NULL,
    execution_time timestamp without time zone DEFAULT now(),
    record_count integer,
    execution_status character varying(20) DEFAULT 'success'::character varying,
    error_message text
);


--
-- Name: report_executions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.report_executions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: report_executions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.report_executions_id_seq OWNED BY public.report_executions.id;


--
-- Name: risk_alerts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.risk_alerts (
    id integer NOT NULL,
    project_id integer,
    risk_prediction_id integer,
    alert_type character varying NOT NULL,
    severity character varying NOT NULL,
    message text NOT NULL,
    recipients text[],
    sent_at timestamp without time zone DEFAULT now(),
    acknowledged boolean DEFAULT false,
    acknowledged_by character varying,
    acknowledged_at timestamp without time zone
);


--
-- Name: risk_alerts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.risk_alerts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: risk_alerts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.risk_alerts_id_seq OWNED BY public.risk_alerts.id;


--
-- Name: risk_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.risk_criteria (
    id integer NOT NULL,
    ruleset_id integer,
    name character varying NOT NULL,
    description text,
    category character varying NOT NULL,
    weight_factor numeric(3,2) DEFAULT 1.0,
    data_sources jsonb,
    doc_sections jsonb,
    trigger_conditions jsonb,
    severity character varying DEFAULT 'medium'::character varying,
    is_active boolean DEFAULT true,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: risk_criteria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.risk_criteria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: risk_criteria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.risk_criteria_id_seq OWNED BY public.risk_criteria.id;


--
-- Name: risk_level_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.risk_level_configs (
    id integer NOT NULL,
    name character varying NOT NULL,
    color character varying NOT NULL,
    icon character varying,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: risk_level_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.risk_level_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: risk_level_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.risk_level_configs_id_seq OWNED BY public.risk_level_configs.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    id integer NOT NULL,
    role_id integer NOT NULL,
    section character varying NOT NULL,
    permission character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: role_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.role_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: role_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.role_permissions_id_seq OWNED BY public.role_permissions.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying NOT NULL,
    display_name character varying NOT NULL,
    description text,
    color character varying DEFAULT '#64748b'::character varying NOT NULL,
    icon character varying,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: salesforce_describe_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_describe_cache (
    id integer NOT NULL,
    object_api_name character varying NOT NULL,
    object_label character varying,
    is_custom_object boolean DEFAULT false,
    fields jsonb NOT NULL,
    key_prefix character varying,
    expires_at timestamp without time zone NOT NULL,
    last_refreshed_at timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_describe_cache_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_describe_cache_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_describe_cache_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_describe_cache_id_seq OWNED BY public.salesforce_describe_cache.id;


--
-- Name: salesforce_field_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_field_mappings (
    id integer NOT NULL,
    crm_provider character varying DEFAULT 'salesforce'::character varying NOT NULL,
    cqi_entity character varying NOT NULL,
    cqi_field_key character varying NOT NULL,
    cqi_field_label character varying NOT NULL,
    cqi_field_type character varying NOT NULL,
    sf_object_api_name character varying NOT NULL,
    sf_object_label character varying,
    sf_field_api_name character varying NOT NULL,
    sf_field_label character varying,
    sf_field_type character varying NOT NULL,
    direction character varying DEFAULT 'bidirectional'::character varying NOT NULL,
    transform_key character varying,
    default_value text,
    unmapped_behavior character varying DEFAULT 'use_default'::character varying NOT NULL,
    is_case_insensitive boolean DEFAULT false,
    is_required boolean DEFAULT false,
    is_active boolean DEFAULT true,
    order_index integer DEFAULT 0,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_field_mappings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_field_mappings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_field_mappings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_field_mappings_id_seq OWNED BY public.salesforce_field_mappings.id;


--
-- Name: salesforce_oauth_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_oauth_config (
    id integer NOT NULL,
    login_url character varying DEFAULT 'https://login.salesforce.com'::character varying NOT NULL,
    custom_domain character varying,
    client_id text NOT NULL,
    client_secret text NOT NULL,
    environment character varying DEFAULT 'production'::character varying NOT NULL,
    is_active boolean DEFAULT true,
    is_mock_mode boolean DEFAULT false,
    last_tested_at timestamp without time zone,
    last_test_result character varying,
    last_test_error text,
    evaluation_object_api_name character varying DEFAULT 'Evaluation__c'::character varying,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_oauth_config_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_oauth_config_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_oauth_config_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_oauth_config_id_seq OWNED BY public.salesforce_oauth_config.id;


--
-- Name: salesforce_record_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_record_links (
    id integer NOT NULL,
    cqi_entity_type character varying NOT NULL,
    cqi_record_id character varying NOT NULL,
    crm_provider character varying DEFAULT 'salesforce'::character varying NOT NULL,
    sf_object_type character varying NOT NULL,
    sf_record_id character varying(32) NOT NULL,
    sf_record_name character varying,
    link_status character varying DEFAULT 'active'::character varying NOT NULL,
    link_status_reason text,
    last_inbound_sync timestamp without time zone,
    last_outbound_sync timestamp without time zone,
    sync_hash text,
    linked_by character varying,
    linked_at timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_record_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_record_links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_record_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_record_links_id_seq OWNED BY public.salesforce_record_links.id;


--
-- Name: salesforce_sync_policies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_sync_policies (
    id integer NOT NULL,
    crm_provider character varying DEFAULT 'salesforce'::character varying NOT NULL,
    entity character varying NOT NULL,
    sf_object character varying NOT NULL,
    manual_enabled boolean DEFAULT true,
    event_enabled boolean DEFAULT true,
    scheduled_enabled boolean DEFAULT false,
    scheduled_cron character varying,
    scheduled_timezone character varying DEFAULT 'UTC'::character varying,
    conflict_strategy character varying DEFAULT 'salesforce_wins'::character varying NOT NULL,
    retry_limit integer DEFAULT 3,
    backoff_seconds integer DEFAULT 60,
    debounce_seconds integer DEFAULT 300,
    batch_size integer DEFAULT 200,
    notify_on_conflict boolean DEFAULT true,
    notify_on_error boolean DEFAULT true,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_sync_policies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_sync_policies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_sync_policies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_sync_policies_id_seq OWNED BY public.salesforce_sync_policies.id;


--
-- Name: salesforce_sync_queue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_sync_queue (
    id integer NOT NULL,
    cqi_entity_type character varying NOT NULL,
    cqi_record_id character varying NOT NULL,
    direction character varying NOT NULL,
    triggered_by_user_id character varying,
    status character varying DEFAULT 'pending'::character varying NOT NULL,
    priority integer DEFAULT 100,
    queued_at timestamp without time zone DEFAULT now(),
    process_after timestamp without time zone,
    processed_at timestamp without time zone,
    batch_id character varying,
    error_message text,
    retry_count integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_sync_queue_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_sync_queue_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_sync_queue_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_sync_queue_id_seq OWNED BY public.salesforce_sync_queue.id;


--
-- Name: salesforce_sync_run_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_sync_run_items (
    id integer NOT NULL,
    run_id integer NOT NULL,
    cqi_entity_type character varying NOT NULL,
    cqi_record_id character varying NOT NULL,
    sf_object_type character varying,
    sf_record_id character varying,
    direction character varying NOT NULL,
    status character varying NOT NULL,
    message text,
    conflict_snapshot jsonb,
    conflict_acknowledged boolean DEFAULT false,
    conflict_acknowledged_by character varying,
    conflict_acknowledged_at timestamp without time zone,
    changes_applied jsonb,
    resolved_at timestamp without time zone,
    resolved_by character varying,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_sync_run_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_sync_run_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_sync_run_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_sync_run_items_id_seq OWNED BY public.salesforce_sync_run_items.id;


--
-- Name: salesforce_sync_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_sync_runs (
    id integer NOT NULL,
    crm_provider character varying DEFAULT 'salesforce'::character varying NOT NULL,
    entity character varying NOT NULL,
    sf_object character varying,
    mode character varying NOT NULL,
    direction character varying NOT NULL,
    triggered_by_user_id character varying,
    oauth_mode character varying,
    status character varying DEFAULT 'pending'::character varying NOT NULL,
    total_records integer DEFAULT 0,
    success_count integer DEFAULT 0,
    error_count integer DEFAULT 0,
    conflict_count integer DEFAULT 0,
    skipped_count integer DEFAULT 0,
    started_at timestamp without time zone,
    completed_at timestamp without time zone,
    duration_ms integer,
    batch_id character varying,
    metadata jsonb,
    error_summary text,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_sync_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_sync_runs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_sync_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_sync_runs_id_seq OWNED BY public.salesforce_sync_runs.id;


--
-- Name: salesforce_value_maps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.salesforce_value_maps (
    id integer NOT NULL,
    mapping_id integer NOT NULL,
    cqi_value character varying NOT NULL,
    sf_value character varying NOT NULL,
    is_default boolean DEFAULT false,
    is_primary_outbound boolean DEFAULT false,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: salesforce_value_maps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.salesforce_value_maps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: salesforce_value_maps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.salesforce_value_maps_id_seq OWNED BY public.salesforce_value_maps.id;


--
-- Name: schema_migration_audit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migration_audit (
    id integer NOT NULL,
    filename text NOT NULL,
    user_id character varying,
    user_email character varying(255),
    success boolean NOT NULL,
    error_message text,
    sql_state character varying(16),
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: schema_migration_audit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.schema_migration_audit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: schema_migration_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.schema_migration_audit_id_seq OWNED BY public.schema_migration_audit.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    filename text NOT NULL,
    checksum text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    sid character varying NOT NULL,
    sess jsonb NOT NULL,
    expire timestamp without time zone NOT NULL
);


--
-- Name: solution_icon_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solution_icon_metadata (
    id integer NOT NULL,
    filename character varying(255) NOT NULL,
    display_name character varying(255),
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: solution_icon_metadata_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.solution_icon_metadata_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: solution_icon_metadata_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.solution_icon_metadata_id_seq OWNED BY public.solution_icon_metadata.id;


--
-- Name: sso_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sso_config (
    id integer DEFAULT 1 NOT NULL,
    provider character varying DEFAULT 'okta'::character varying NOT NULL,
    enabled boolean DEFAULT false NOT NULL,
    issuer_url character varying,
    tenant_id character varying,
    client_id character varying,
    client_secret_enc text,
    redirect_uri character varying,
    allow_jit boolean DEFAULT true NOT NULL,
    scopes character varying DEFAULT 'openid profile email groups'::character varying NOT NULL,
    group_claim_name character varying DEFAULT 'groups'::character varying NOT NULL,
    role_mapping jsonb DEFAULT '{}'::jsonb NOT NULL,
    default_role_for_unmapped character varying DEFAULT 'Engineer'::character varying NOT NULL,
    team_mapping jsonb DEFAULT '[]'::jsonb NOT NULL,
    require_mfa_trust boolean DEFAULT true NOT NULL,
    sync_role_on_every_login boolean DEFAULT false NOT NULL,
    rp_initiated_logout boolean DEFAULT false NOT NULL,
    last_tested_at timestamp without time zone,
    last_test_result character varying,
    last_test_error text,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    CONSTRAINT sso_config_provider_row CHECK ((((id = 1) AND ((provider)::text = 'okta'::text)) OR ((id = 2) AND ((provider)::text = 'azure'::text))))
);


--
-- Name: status_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.status_configs (
    id integer NOT NULL,
    name character varying NOT NULL,
    color character varying NOT NULL,
    icon character varying,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: status_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.status_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: status_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.status_configs_id_seq OWNED BY public.status_configs.id;


--
-- Name: storage_configuration; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.storage_configuration (
    id integer NOT NULL,
    enabled boolean DEFAULT true,
    provider character varying DEFAULT 'local'::character varying NOT NULL,
    singleton_key boolean DEFAULT true NOT NULL,
    gcs_bucket_name text,
    gcs_key_json text,
    aws_region text,
    aws_bucket_name text,
    aws_access_key_id text,
    aws_secret_access_key text,
    azure_account_name text,
    azure_account_key text,
    azure_container_name text,
    azure_sas_token text,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    CONSTRAINT storage_configuration_singleton_true CHECK ((singleton_key = true))
);


--
-- Name: storage_configuration_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.storage_configuration_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: storage_configuration_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.storage_configuration_id_seq OWNED BY public.storage_configuration.id;


--
-- Name: subteam_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subteam_members (
    subteam_id integer NOT NULL,
    user_id character varying NOT NULL,
    role character varying(10) DEFAULT 'member'::character varying NOT NULL,
    source character varying(10) DEFAULT 'manual'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: subteams; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subteams (
    id integer NOT NULL,
    team_id integer NOT NULL,
    parent_subteam_id integer,
    name character varying(120) NOT NULL,
    kind character varying(20),
    crm_departments text[] DEFAULT '{}'::text[] NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: subteams_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.subteams_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: subteams_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.subteams_id_seq OWNED BY public.subteams.id;


--
-- Name: success_criteria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.success_criteria (
    id integer NOT NULL,
    project_id integer NOT NULL,
    product_name character varying(255),
    criterion text,
    expected_outcome text,
    action_item text,
    status character varying(50) DEFAULT 'pending'::character varying,
    notes text,
    is_active boolean DEFAULT true,
    line_number integer,
    component_name text,
    value_mapping_name text,
    priority character varying(20) DEFAULT 'must_have'::character varying NOT NULL,
    map_phase_id integer,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: success_criteria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.success_criteria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: success_criteria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.success_criteria_id_seq OWNED BY public.success_criteria.id;


--
-- Name: support_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_requests (
    id integer NOT NULL,
    type character varying NOT NULL,
    title character varying(255) NOT NULL,
    description text NOT NULL,
    application_page character varying NOT NULL,
    priority character varying DEFAULT 'medium'::character varying NOT NULL,
    status character varying DEFAULT 'Not Started'::character varying NOT NULL,
    customer_id integer,
    submitted_by_user_id character varying NOT NULL,
    assigned_to_user_id character varying,
    attachment_document_id integer,
    submitted_by_name character varying NOT NULL,
    submitted_by_email character varying NOT NULL,
    submitted_date timestamp without time zone DEFAULT now() NOT NULL,
    browser character varying,
    os character varying,
    steps_to_reproduce text,
    expected_behavior text,
    actual_behavior text,
    frequency character varying,
    is_blocking boolean,
    problem_to_solve text,
    proposed_behavior text,
    desired_location character varying,
    priority_hint character varying,
    alternatives_tried text,
    internal_notes text,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: support_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.support_requests_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: support_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.support_requests_id_seq OWNED BY public.support_requests.id;


--
-- Name: system_announcements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_announcements (
    id integer NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    severity character varying DEFAULT 'info'::character varying NOT NULL,
    target_roles jsonb,
    target_user_ids jsonb,
    target_team_ids jsonb,
    target_subteam_ids jsonb,
    start_date timestamp without time zone NOT NULL,
    end_date timestamp without time zone,
    is_active boolean DEFAULT true,
    show_in_header boolean DEFAULT true,
    show_in_footer boolean DEFAULT false,
    send_email boolean DEFAULT false,
    email_template_id integer,
    celebration_effect character varying,
    celebration_config jsonb,
    celebration_on_click character varying DEFAULT 'first'::character varying,
    celebration_on_login character varying DEFAULT 'first'::character varying,
    created_by character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: system_announcements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.system_announcements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: system_announcements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.system_announcements_id_seq OWNED BY public.system_announcements.id;


--
-- Name: system_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_settings (
    id integer NOT NULL,
    key character varying NOT NULL,
    value jsonb NOT NULL,
    description text,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: system_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.system_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: system_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.system_settings_id_seq OWNED BY public.system_settings.id;


--
-- Name: tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tags (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    color character varying(7) DEFAULT '#3B82F6'::character varying,
    description text,
    created_by character varying NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: tags_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tags_id_seq OWNED BY public.tags.id;


--
-- Name: team_members; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.team_members (
    team_id integer NOT NULL,
    user_id character varying NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    source character varying(10) DEFAULT 'manual'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: teams; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.teams (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    slug character varying(120) NOT NULL,
    description text,
    icon character varying(60),
    manager_user_id character varying,
    crm_departments text[] DEFAULT '{}'::text[] NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: teams_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.teams_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: teams_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.teams_id_seq OWNED BY public.teams.id;


--
-- Name: technology_spaces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_spaces (
    id integer NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    display_order integer DEFAULT 0,
    is_active boolean DEFAULT true,
    color character varying(50) DEFAULT 'slate'::character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: technology_spaces_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.technology_spaces_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: technology_spaces_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.technology_spaces_id_seq OWNED BY public.technology_spaces.id;


--
-- Name: trusted_devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trusted_devices (
    id character varying DEFAULT gen_random_uuid() NOT NULL,
    user_id character varying NOT NULL,
    token_hash text NOT NULL,
    user_agent text,
    ip text,
    created_at timestamp without time zone DEFAULT now(),
    expires_at timestamp without time zone NOT NULL
);


--
-- Name: user_accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_accounts (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    account_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    created_by character varying
);


--
-- Name: user_accounts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_accounts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_accounts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_accounts_id_seq OWNED BY public.user_accounts.id;


--
-- Name: user_board_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_board_preferences (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    dimension character varying NOT NULL,
    column_order jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_board_preferences_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_board_preferences_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_board_preferences_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_board_preferences_id_seq OWNED BY public.user_board_preferences.id;


--
-- Name: user_email_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_email_preferences (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    overall_preference character varying DEFAULT 'project_decides'::character varying,
    phases_preference character varying DEFAULT 'project_decides'::character varying,
    steps_preference character varying DEFAULT 'project_decides'::character varying,
    tasks_preference character varying DEFAULT 'project_decides'::character varying,
    quiet_hours_start integer,
    quiet_hours_end integer,
    notification_digest character varying(16) DEFAULT 'off'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_email_preferences_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_email_preferences_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_email_preferences_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_email_preferences_id_seq OWNED BY public.user_email_preferences.id;


--
-- Name: user_holiday_calendars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_holiday_calendars (
    user_id character varying NOT NULL,
    calendar_id integer NOT NULL
);


--
-- Name: user_integrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_integrations (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    provider character varying NOT NULL,
    access_token text,
    refresh_token text,
    instance_url text,
    expires_at timestamp without time zone,
    account_label character varying(320),
    connected_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_integrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_integrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_integrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_integrations_id_seq OWNED BY public.user_integrations.id;


--
-- Name: user_notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_notifications (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    kind character varying(64) NOT NULL,
    project_id integer,
    params jsonb DEFAULT '{}'::jsonb NOT NULL,
    link_path character varying(512),
    actor_user_id character varying,
    read_at timestamp without time zone,
    emailed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: user_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_notifications_id_seq OWNED BY public.user_notifications.id;


--
-- Name: user_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_permissions (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    section character varying NOT NULL,
    permission character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_permissions_id_seq OWNED BY public.user_permissions.id;


--
-- Name: user_report_favorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_report_favorites (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    report_id integer NOT NULL,
    report_type character varying(50) NOT NULL,
    system_report_id character varying(100),
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_report_favorites_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_report_favorites_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_report_favorites_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_report_favorites_id_seq OWNED BY public.user_report_favorites.id;


--
-- Name: user_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_sessions (
    id character varying DEFAULT gen_random_uuid() NOT NULL,
    user_id character varying NOT NULL,
    session_id character varying NOT NULL,
    device_name character varying,
    browser character varying,
    os character varying,
    ip_address character varying,
    user_agent text,
    last_active timestamp without time zone DEFAULT now(),
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: user_time_off; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_time_off (
    id integer NOT NULL,
    user_id character varying NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    note character varying(200),
    source character varying(20) DEFAULT 'manual'::character varying NOT NULL,
    external_id character varying(512),
    created_by character varying,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_time_off_range_check CHECK ((end_date >= start_date)),
    CONSTRAINT user_time_off_source_check CHECK (((source)::text = ANY ((ARRAY['manual'::character varying, 'outlook'::character varying])::text[])))
);


--
-- Name: user_time_off_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_time_off_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_time_off_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_time_off_id_seq OWNED BY public.user_time_off.id;


--
-- Name: user_work_schedules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_work_schedules (
    user_id character varying NOT NULL,
    work_days smallint[] NOT NULL,
    source character varying(20) DEFAULT 'manual'::character varying NOT NULL,
    updated_by character varying,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_work_schedules_source_check CHECK (((source)::text = ANY ((ARRAY['manual'::character varying, 'outlook'::character varying])::text[])))
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id character varying NOT NULL,
    email character varying,
    password character varying,
    first_name character varying,
    last_name character varying,
    profile_image_url character varying,
    account_id integer,
    all_accounts_access boolean DEFAULT false,
    title character varying,
    region character varying,
    role character varying DEFAULT 'se'::character varying,
    department character varying,
    stakeholder_types text[],
    specialties text[],
    reset_token character varying,
    reset_token_expiry timestamp without time zone,
    is_approved boolean DEFAULT false,
    approved_by character varying,
    approved_at timestamp without time zone,
    is_active boolean DEFAULT true,
    timezone character varying DEFAULT 'America/New_York'::character varying,
    preferred_locale character varying DEFAULT 'en-US'::character varying,
    theme character varying DEFAULT 'light'::character varying,
    sidebar_collapsed boolean DEFAULT false,
    login_count integer DEFAULT 0,
    last_login timestamp without time zone,
    created_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    receive_emails boolean DEFAULT true,
    mfa_enabled boolean DEFAULT false,
    mfa_method character varying,
    totp_secret_enc text,
    mfa_enrolled_at timestamp without time zone,
    security_setup_required boolean DEFAULT false,
    manager_id character varying,
    is_protected boolean DEFAULT false,
    sf_access_token text,
    sf_refresh_token text,
    sf_instance_url text,
    sf_connected_at timestamp without time zone,
    skip_welcome_email boolean DEFAULT false,
    force_password_change boolean DEFAULT false,
    password_history text[] DEFAULT ARRAY[]::text[] NOT NULL,
    show_flight_deck boolean DEFAULT true,
    flight_deck_last_shown_at timestamp without time zone,
    demo_mode_forced_on boolean DEFAULT false NOT NULL,
    last_accessed_project_id integer,
    dup_cleanup_notice_dismissed_at timestamp without time zone,
    sso_provider character varying,
    sso_external_id character varying,
    sso_last_login_at timestamp without time zone,
    sso_link_prompt_dismissed_at timestamp without time zone,
    allowed_login_methods character varying DEFAULT 'okta_password'::character varying NOT NULL,
    crm_provider character varying(32),
    crm_contact_id character varying(64),
    crm_synced_at timestamp without time zone,
    crm_email character varying,
    crm_contact_missing_at timestamp without time zone
);


--
-- Name: validation_criteria_template_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.validation_criteria_template_links (
    id integer NOT NULL,
    template_id integer NOT NULL,
    from_id integer NOT NULL,
    to_id integer NOT NULL,
    link_type character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: validation_criteria_template_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.validation_criteria_template_links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: validation_criteria_template_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.validation_criteria_template_links_id_seq OWNED BY public.validation_criteria_template_links.id;


--
-- Name: validation_criteria_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.validation_criteria_templates (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    icon character varying(100) DEFAULT 'LayoutTemplate'::character varying,
    root_solution_id integer,
    instance_entities jsonb DEFAULT '{"links": [], "action": [], "outcome": [], "criteria": [], "solution": [], "component": []}'::jsonb,
    is_starred boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    is_demo boolean DEFAULT false NOT NULL,
    created_by character varying NOT NULL,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: validation_criteria_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.validation_criteria_templates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: validation_criteria_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.validation_criteria_templates_id_seq OWNED BY public.validation_criteria_templates.id;


--
-- Name: value_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.value_mappings (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    is_all_solutions boolean DEFAULT false,
    is_active boolean DEFAULT true,
    is_system boolean DEFAULT false,
    created_by character varying,
    updated_by character varying,
    is_demo boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone
);


--
-- Name: value_mappings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.value_mappings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: value_mappings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.value_mappings_id_seq OWNED BY public.value_mappings.id;


--
-- Name: webauthn_credentials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webauthn_credentials (
    id character varying DEFAULT gen_random_uuid() NOT NULL,
    user_id character varying NOT NULL,
    credential_id text NOT NULL,
    public_key text NOT NULL,
    counter integer DEFAULT 0 NOT NULL,
    transports text,
    device_name text,
    created_at timestamp without time zone DEFAULT now()
);


--
-- Name: webhook_deliveries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhook_deliveries (
    id integer NOT NULL,
    webhook_id integer NOT NULL,
    trigger_key character varying NOT NULL,
    rule_id integer,
    project_id integer,
    status_code integer,
    response_body text,
    response_time_ms integer,
    payload_sent jsonb,
    error_message text,
    attempt_number integer DEFAULT 1,
    success boolean DEFAULT false,
    delivered_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now(),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.webhook_deliveries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.webhook_deliveries_id_seq OWNED BY public.webhook_deliveries.id;


--
-- Name: webhooks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhooks (
    id integer NOT NULL,
    name character varying NOT NULL,
    description text,
    service_type character varying NOT NULL,
    endpoint_url text NOT NULL,
    signing_secret text,
    template jsonb NOT NULL,
    headers jsonb,
    is_active boolean DEFAULT true,
    retry_enabled boolean DEFAULT true,
    max_retries integer DEFAULT 3,
    timeout_ms integer DEFAULT 30000,
    subscribed_events jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_by character varying,
    updated_by character varying,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    is_demo boolean DEFAULT false NOT NULL
);


--
-- Name: webhooks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.webhooks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: webhooks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.webhooks_id_seq OWNED BY public.webhooks.id;


--
-- Name: widget_configs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.widget_configs (
    id integer NOT NULL,
    layout_id integer,
    widget_type character varying(100) NOT NULL,
    widget_id character varying(100) NOT NULL,
    title character varying(255),
    config jsonb,
    grid_position jsonb,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: widget_configs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.widget_configs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: widget_configs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.widget_configs_id_seq OWNED BY public.widget_configs.id;


--
-- Name: access_code_audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_audit_log ALTER COLUMN id SET DEFAULT nextval('public.access_code_audit_log_id_seq'::regclass);


--
-- Name: access_code_usage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_usage ALTER COLUMN id SET DEFAULT nextval('public.access_code_usage_id_seq'::regclass);


--
-- Name: access_codes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_codes ALTER COLUMN id SET DEFAULT nextval('public.access_codes_id_seq'::regclass);


--
-- Name: account_crm_dismissals id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_crm_dismissals ALTER COLUMN id SET DEFAULT nextval('public.account_crm_dismissals_id_seq'::regclass);


--
-- Name: action_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.action_items ALTER COLUMN id SET DEFAULT nextval('public.action_items_id_seq'::regclass);


--
-- Name: activity_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs ALTER COLUMN id SET DEFAULT nextval('public.activity_logs_id_seq'::regclass);


--
-- Name: ai_provider_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_configs ALTER COLUMN id SET DEFAULT nextval('public.ai_provider_configs_id_seq'::regclass);


--
-- Name: allowed_domains id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allowed_domains ALTER COLUMN id SET DEFAULT nextval('public.allowed_domains_id_seq'::regclass);


--
-- Name: announcement_reads id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcement_reads ALTER COLUMN id SET DEFAULT nextval('public.announcement_reads_id_seq'::regclass);


--
-- Name: api_keys id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys ALTER COLUMN id SET DEFAULT nextval('public.api_keys_id_seq'::regclass);


--
-- Name: app_themes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_themes ALTER COLUMN id SET DEFAULT nextval('public.app_themes_id_seq'::regclass);


--
-- Name: archive_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archive_log ALTER COLUMN id SET DEFAULT nextval('public.archive_log_id_seq'::regclass);


--
-- Name: archived_customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_customers ALTER COLUMN id SET DEFAULT nextval('public.archived_customers_id_seq'::regclass);


--
-- Name: archived_projects id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_projects ALTER COLUMN id SET DEFAULT nextval('public.archived_projects_id_seq'::regclass);


--
-- Name: assessment_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_jobs ALTER COLUMN id SET DEFAULT nextval('public.assessment_jobs_id_seq'::regclass);


--
-- Name: assessment_rulesets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_rulesets ALTER COLUMN id SET DEFAULT nextval('public.assessment_rulesets_id_seq'::regclass);


--
-- Name: assumption_categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumption_categories ALTER COLUMN id SET DEFAULT nextval('public.assumption_categories_id_seq'::regclass);


--
-- Name: assumptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions ALTER COLUMN id SET DEFAULT nextval('public.assumptions_id_seq'::regclass);


--
-- Name: audit_logins id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logins ALTER COLUMN id SET DEFAULT nextval('public.audit_logins_id_seq'::regclass);


--
-- Name: automation_run_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.automation_run_logs ALTER COLUMN id SET DEFAULT nextval('public.automation_run_logs_id_seq'::regclass);


--
-- Name: branding_assets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branding_assets ALTER COLUMN id SET DEFAULT nextval('public.branding_assets_id_seq'::regclass);


--
-- Name: client_error_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client_error_logs ALTER COLUMN id SET DEFAULT nextval('public.client_error_logs_id_seq'::regclass);


--
-- Name: code_scripts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.code_scripts ALTER COLUMN id SET DEFAULT nextval('public.code_scripts_id_seq'::regclass);


--
-- Name: competitor_activity id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_activity ALTER COLUMN id SET DEFAULT nextval('public.competitor_activity_id_seq'::regclass);


--
-- Name: competitor_documents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_documents ALTER COLUMN id SET DEFAULT nextval('public.competitor_documents_id_seq'::regclass);


--
-- Name: competitor_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_links ALTER COLUMN id SET DEFAULT nextval('public.competitor_links_id_seq'::regclass);


--
-- Name: competitor_solutions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_solutions ALTER COLUMN id SET DEFAULT nextval('public.competitor_solutions_id_seq'::regclass);


--
-- Name: competitor_spaces id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_spaces ALTER COLUMN id SET DEFAULT nextval('public.competitor_spaces_id_seq'::regclass);


--
-- Name: competitor_tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_tags ALTER COLUMN id SET DEFAULT nextval('public.competitor_tags_id_seq'::regclass);


--
-- Name: competitors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitors ALTER COLUMN id SET DEFAULT nextval('public.competitors_id_seq'::regclass);


--
-- Name: compliance_regulations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compliance_regulations ALTER COLUMN id SET DEFAULT nextval('public.compliance_regulations_id_seq'::regclass);


--
-- Name: components id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.components ALTER COLUMN id SET DEFAULT nextval('public.components_id_seq'::regclass);


--
-- Name: criteria_agreements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_agreements ALTER COLUMN id SET DEFAULT nextval('public.criteria_agreements_id_seq'::regclass);


--
-- Name: criteria_library id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_library ALTER COLUMN id SET DEFAULT nextval('public.criteria_library_id_seq'::regclass);


--
-- Name: criteria_outcomes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_outcomes ALTER COLUMN id SET DEFAULT nextval('public.criteria_outcomes_id_seq'::regclass);


--
-- Name: criteria_value_mappings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_value_mappings ALTER COLUMN id SET DEFAULT nextval('public.criteria_value_mappings_id_seq'::regclass);


--
-- Name: custom_reports id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.custom_reports ALTER COLUMN id SET DEFAULT nextval('public.custom_reports_id_seq'::regclass);


--
-- Name: customer_access id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_access ALTER COLUMN id SET DEFAULT nextval('public.customer_access_id_seq'::regclass);


--
-- Name: customer_competitors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_competitors ALTER COLUMN id SET DEFAULT nextval('public.customer_competitors_id_seq'::regclass);


--
-- Name: customer_status_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_status_configs ALTER COLUMN id SET DEFAULT nextval('public.customer_status_configs_id_seq'::regclass);


--
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- Name: dashboard_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_configs ALTER COLUMN id SET DEFAULT nextval('public.dashboard_configs_id_seq'::regclass);


--
-- Name: dashboard_layouts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_layouts ALTER COLUMN id SET DEFAULT nextval('public.dashboard_layouts_id_seq'::regclass);


--
-- Name: dashboard_metrics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_metrics ALTER COLUMN id SET DEFAULT nextval('public.dashboard_metrics_id_seq'::regclass);


--
-- Name: db_connections id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.db_connections ALTER COLUMN id SET DEFAULT nextval('public.db_connections_id_seq'::regclass);


--
-- Name: demo_mode_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.demo_mode_events ALTER COLUMN id SET DEFAULT nextval('public.demo_mode_events_id_seq'::regclass);


--
-- Name: dependencies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies ALTER COLUMN id SET DEFAULT nextval('public.dependencies_id_seq'::regclass);


--
-- Name: dependency_categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependency_categories ALTER COLUMN id SET DEFAULT nextval('public.dependency_categories_id_seq'::regclass);


--
-- Name: docs_content_cache id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_content_cache ALTER COLUMN id SET DEFAULT nextval('public.docs_content_cache_id_seq'::regclass);


--
-- Name: docs_repository_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_repository_configs ALTER COLUMN id SET DEFAULT nextval('public.docs_repository_configs_id_seq'::regclass);


--
-- Name: docs_sidebar_structure id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sidebar_structure ALTER COLUMN id SET DEFAULT nextval('public.docs_sidebar_structure_id_seq'::regclass);


--
-- Name: docs_sync_schedule id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sync_schedule ALTER COLUMN id SET DEFAULT nextval('public.docs_sync_schedule_id_seq'::regclass);


--
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- Name: domain_audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.domain_audit_log ALTER COLUMN id SET DEFAULT nextval('public.domain_audit_log_id_seq'::regclass);


--
-- Name: email_automation_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_automation_config ALTER COLUMN id SET DEFAULT nextval('public.email_automation_config_id_seq'::regclass);


--
-- Name: email_configuration id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_configuration ALTER COLUMN id SET DEFAULT nextval('public.email_configuration_id_seq'::regclass);


--
-- Name: email_designs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_designs ALTER COLUMN id SET DEFAULT nextval('public.email_designs_id_seq'::regclass);


--
-- Name: email_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_logs ALTER COLUMN id SET DEFAULT nextval('public.email_logs_id_seq'::regclass);


--
-- Name: email_rule_actions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_actions ALTER COLUMN id SET DEFAULT nextval('public.email_rule_actions_id_seq'::regclass);


--
-- Name: email_rule_audits id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_audits ALTER COLUMN id SET DEFAULT nextval('public.email_rule_audits_id_seq'::regclass);


--
-- Name: email_rule_conditions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_conditions ALTER COLUMN id SET DEFAULT nextval('public.email_rule_conditions_id_seq'::regclass);


--
-- Name: email_rules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rules ALTER COLUMN id SET DEFAULT nextval('public.email_rules_id_seq'::regclass);


--
-- Name: email_schedules id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_schedules ALTER COLUMN id SET DEFAULT nextval('public.email_schedules_id_seq'::regclass);


--
-- Name: email_templates id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates ALTER COLUMN id SET DEFAULT nextval('public.email_templates_id_seq'::regclass);


--
-- Name: email_triggers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_triggers ALTER COLUMN id SET DEFAULT nextval('public.email_triggers_id_seq'::regclass);


--
-- Name: end_date_flags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.end_date_flags ALTER COLUMN id SET DEFAULT nextval('public.end_date_flags_id_seq'::regclass);


--
-- Name: evaluation_request_products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_request_products ALTER COLUMN id SET DEFAULT nextval('public.evaluation_request_products_id_seq'::regclass);


--
-- Name: evaluation_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_requests ALTER COLUMN id SET DEFAULT nextval('public.evaluation_requests_id_seq'::regclass);


--
-- Name: expected_outcomes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expected_outcomes ALTER COLUMN id SET DEFAULT nextval('public.expected_outcomes_id_seq'::regclass);


--
-- Name: flight_deck_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_configs ALTER COLUMN id SET DEFAULT nextval('public.flight_deck_configs_id_seq'::regclass);


--
-- Name: flight_deck_tips id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_tips ALTER COLUMN id SET DEFAULT nextval('public.flight_deck_tips_id_seq'::regclass);


--
-- Name: holiday_calendars id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_calendars ALTER COLUMN id SET DEFAULT nextval('public.holiday_calendars_id_seq'::regclass);


--
-- Name: holiday_dates id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_dates ALTER COLUMN id SET DEFAULT nextval('public.holiday_dates_id_seq'::regclass);


--
-- Name: industries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industries ALTER COLUMN id SET DEFAULT nextval('public.industries_id_seq'::regclass);


--
-- Name: industry_compliance_regulations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industry_compliance_regulations ALTER COLUMN id SET DEFAULT nextval('public.industry_compliance_regulations_id_seq'::regclass);


--
-- Name: infrastructure_profiles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.infrastructure_profiles ALTER COLUMN id SET DEFAULT nextval('public.infrastructure_profiles_id_seq'::regclass);


--
-- Name: job_runs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_runs ALTER COLUMN id SET DEFAULT nextval('public.job_runs_id_seq'::regclass);


--
-- Name: journey_stages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.journey_stages ALTER COLUMN id SET DEFAULT nextval('public.journey_stages_id_seq'::regclass);


--
-- Name: kanban_audit_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kanban_audit_events ALTER COLUMN id SET DEFAULT nextval('public.kanban_audit_events_id_seq'::regclass);


--
-- Name: links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.links ALTER COLUMN id SET DEFAULT nextval('public.links_id_seq'::regclass);


--
-- Name: map_assignment_overrides id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_assignment_overrides ALTER COLUMN id SET DEFAULT nextval('public.map_assignment_overrides_id_seq'::regclass);


--
-- Name: map_automation_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_automation_config ALTER COLUMN id SET DEFAULT nextval('public.map_automation_config_id_seq'::regclass);


--
-- Name: map_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_links ALTER COLUMN id SET DEFAULT nextval('public.map_links_id_seq'::regclass);


--
-- Name: map_phases id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases ALTER COLUMN id SET DEFAULT nextval('public.map_phases_id_seq'::regclass);


--
-- Name: map_steps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps ALTER COLUMN id SET DEFAULT nextval('public.map_steps_id_seq'::regclass);


--
-- Name: map_task_criteria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria ALTER COLUMN id SET DEFAULT nextval('public.map_task_criteria_id_seq'::regclass);


--
-- Name: map_tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks ALTER COLUMN id SET DEFAULT nextval('public.map_tasks_id_seq'::regclass);


--
-- Name: map_template_applications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_applications ALTER COLUMN id SET DEFAULT nextval('public.map_template_applications_id_seq'::regclass);


--
-- Name: map_template_phases id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases ALTER COLUMN id SET DEFAULT nextval('public.map_template_phases_id_seq'::regclass);


--
-- Name: map_template_phases local_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases ALTER COLUMN local_key SET DEFAULT ('phase_'::text || (currval('public.map_template_phases_id_seq'::regclass))::text);


--
-- Name: map_template_steps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_steps ALTER COLUMN id SET DEFAULT nextval('public.map_template_steps_id_seq'::regclass);


--
-- Name: map_template_steps local_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_steps ALTER COLUMN local_key SET DEFAULT ('step_'::text || (currval('public.map_template_steps_id_seq'::regclass))::text);


--
-- Name: map_template_tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_tasks ALTER COLUMN id SET DEFAULT nextval('public.map_template_tasks_id_seq'::regclass);


--
-- Name: map_templates id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_templates ALTER COLUMN id SET DEFAULT nextval('public.map_templates_id_seq'::regclass);


--
-- Name: mcp_tool_calls id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mcp_tool_calls ALTER COLUMN id SET DEFAULT nextval('public.mcp_tool_calls_id_seq'::regclass);


--
-- Name: metric_snapshots id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metric_snapshots ALTER COLUMN id SET DEFAULT nextval('public.metric_snapshots_id_seq'::regclass);


--
-- Name: n8n_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.n8n_config ALTER COLUMN id SET DEFAULT nextval('public.n8n_config_id_seq'::regclass);


--
-- Name: outcome_actions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_actions ALTER COLUMN id SET DEFAULT nextval('public.outcome_actions_id_seq'::regclass);


--
-- Name: outcome_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_config ALTER COLUMN id SET DEFAULT nextval('public.outcome_config_id_seq'::regclass);


--
-- Name: outcome_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_requests ALTER COLUMN id SET DEFAULT nextval('public.outcome_requests_id_seq'::regclass);


--
-- Name: outlook_map_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_map_events ALTER COLUMN id SET DEFAULT nextval('public.outlook_map_events_id_seq'::regclass);


--
-- Name: portal_resources id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.portal_resources ALTER COLUMN id SET DEFAULT nextval('public.portal_resources_id_seq'::regclass);


--
-- Name: product_actions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_actions ALTER COLUMN id SET DEFAULT nextval('public.product_actions_id_seq'::regclass);


--
-- Name: product_components id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_components ALTER COLUMN id SET DEFAULT nextval('public.product_components_id_seq'::regclass);


--
-- Name: product_criteria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_criteria ALTER COLUMN id SET DEFAULT nextval('public.product_criteria_id_seq'::regclass);


--
-- Name: product_outcomes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_outcomes ALTER COLUMN id SET DEFAULT nextval('public.product_outcomes_id_seq'::regclass);


--
-- Name: product_value_mappings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_value_mappings ALTER COLUMN id SET DEFAULT nextval('public.product_value_mappings_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: project_assumptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions ALTER COLUMN id SET DEFAULT nextval('public.project_assumptions_id_seq'::regclass);


--
-- Name: project_audits id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_audits ALTER COLUMN id SET DEFAULT nextval('public.project_audits_id_seq'::regclass);


--
-- Name: project_competitors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors ALTER COLUMN id SET DEFAULT nextval('public.project_competitors_id_seq'::regclass);


--
-- Name: project_dependencies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies ALTER COLUMN id SET DEFAULT nextval('public.project_dependencies_id_seq'::regclass);


--
-- Name: project_gap_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links ALTER COLUMN id SET DEFAULT nextval('public.project_gap_links_id_seq'::regclass);


--
-- Name: project_gaps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gaps ALTER COLUMN id SET DEFAULT nextval('public.project_gaps_id_seq'::regclass);


--
-- Name: project_handoff_contacts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_handoff_contacts ALTER COLUMN id SET DEFAULT nextval('public.project_handoff_contacts_id_seq'::regclass);


--
-- Name: project_map_notification_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_map_notification_settings ALTER COLUMN id SET DEFAULT nextval('public.project_map_notification_settings_id_seq'::regclass);


--
-- Name: project_maps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_maps ALTER COLUMN id SET DEFAULT nextval('public.project_maps_id_seq'::regclass);


--
-- Name: project_message_reads id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_message_reads ALTER COLUMN id SET DEFAULT nextval('public.project_message_reads_id_seq'::regclass);


--
-- Name: project_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_messages ALTER COLUMN id SET DEFAULT nextval('public.project_messages_id_seq'::regclass);


--
-- Name: project_outcomes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes ALTER COLUMN id SET DEFAULT nextval('public.project_outcomes_id_seq'::regclass);


--
-- Name: project_risk_predictions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_risk_predictions ALTER COLUMN id SET DEFAULT nextval('public.project_risk_predictions_id_seq'::regclass);


--
-- Name: projects id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects ALTER COLUMN id SET DEFAULT nextval('public.projects_id_seq'::regclass);


--
-- Name: ranking_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ranking_configs ALTER COLUMN id SET DEFAULT nextval('public.ranking_configs_id_seq'::regclass);


--
-- Name: report_executions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_executions ALTER COLUMN id SET DEFAULT nextval('public.report_executions_id_seq'::regclass);


--
-- Name: risk_alerts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_alerts ALTER COLUMN id SET DEFAULT nextval('public.risk_alerts_id_seq'::regclass);


--
-- Name: risk_criteria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_criteria ALTER COLUMN id SET DEFAULT nextval('public.risk_criteria_id_seq'::regclass);


--
-- Name: risk_level_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_level_configs ALTER COLUMN id SET DEFAULT nextval('public.risk_level_configs_id_seq'::regclass);


--
-- Name: role_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions ALTER COLUMN id SET DEFAULT nextval('public.role_permissions_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: salesforce_describe_cache id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_describe_cache ALTER COLUMN id SET DEFAULT nextval('public.salesforce_describe_cache_id_seq'::regclass);


--
-- Name: salesforce_field_mappings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_field_mappings ALTER COLUMN id SET DEFAULT nextval('public.salesforce_field_mappings_id_seq'::regclass);


--
-- Name: salesforce_oauth_config id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_oauth_config ALTER COLUMN id SET DEFAULT nextval('public.salesforce_oauth_config_id_seq'::regclass);


--
-- Name: salesforce_record_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_record_links ALTER COLUMN id SET DEFAULT nextval('public.salesforce_record_links_id_seq'::regclass);


--
-- Name: salesforce_sync_policies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_policies ALTER COLUMN id SET DEFAULT nextval('public.salesforce_sync_policies_id_seq'::regclass);


--
-- Name: salesforce_sync_queue id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_queue ALTER COLUMN id SET DEFAULT nextval('public.salesforce_sync_queue_id_seq'::regclass);


--
-- Name: salesforce_sync_run_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_run_items ALTER COLUMN id SET DEFAULT nextval('public.salesforce_sync_run_items_id_seq'::regclass);


--
-- Name: salesforce_sync_runs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_runs ALTER COLUMN id SET DEFAULT nextval('public.salesforce_sync_runs_id_seq'::regclass);


--
-- Name: salesforce_value_maps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_value_maps ALTER COLUMN id SET DEFAULT nextval('public.salesforce_value_maps_id_seq'::regclass);


--
-- Name: schema_migration_audit id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migration_audit ALTER COLUMN id SET DEFAULT nextval('public.schema_migration_audit_id_seq'::regclass);


--
-- Name: solution_icon_metadata id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solution_icon_metadata ALTER COLUMN id SET DEFAULT nextval('public.solution_icon_metadata_id_seq'::regclass);


--
-- Name: status_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.status_configs ALTER COLUMN id SET DEFAULT nextval('public.status_configs_id_seq'::regclass);


--
-- Name: storage_configuration id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_configuration ALTER COLUMN id SET DEFAULT nextval('public.storage_configuration_id_seq'::regclass);


--
-- Name: subteams id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteams ALTER COLUMN id SET DEFAULT nextval('public.subteams_id_seq'::regclass);


--
-- Name: success_criteria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.success_criteria ALTER COLUMN id SET DEFAULT nextval('public.success_criteria_id_seq'::regclass);


--
-- Name: support_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_requests ALTER COLUMN id SET DEFAULT nextval('public.support_requests_id_seq'::regclass);


--
-- Name: system_announcements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_announcements ALTER COLUMN id SET DEFAULT nextval('public.system_announcements_id_seq'::regclass);


--
-- Name: system_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings ALTER COLUMN id SET DEFAULT nextval('public.system_settings_id_seq'::regclass);


--
-- Name: tags id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags ALTER COLUMN id SET DEFAULT nextval('public.tags_id_seq'::regclass);


--
-- Name: teams id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams ALTER COLUMN id SET DEFAULT nextval('public.teams_id_seq'::regclass);


--
-- Name: technology_spaces id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_spaces ALTER COLUMN id SET DEFAULT nextval('public.technology_spaces_id_seq'::regclass);


--
-- Name: user_accounts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts ALTER COLUMN id SET DEFAULT nextval('public.user_accounts_id_seq'::regclass);


--
-- Name: user_board_preferences id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_board_preferences ALTER COLUMN id SET DEFAULT nextval('public.user_board_preferences_id_seq'::regclass);


--
-- Name: user_email_preferences id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_email_preferences ALTER COLUMN id SET DEFAULT nextval('public.user_email_preferences_id_seq'::regclass);


--
-- Name: user_integrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_integrations ALTER COLUMN id SET DEFAULT nextval('public.user_integrations_id_seq'::regclass);


--
-- Name: user_notifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications ALTER COLUMN id SET DEFAULT nextval('public.user_notifications_id_seq'::regclass);


--
-- Name: user_permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_permissions ALTER COLUMN id SET DEFAULT nextval('public.user_permissions_id_seq'::regclass);


--
-- Name: user_report_favorites id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_report_favorites ALTER COLUMN id SET DEFAULT nextval('public.user_report_favorites_id_seq'::regclass);


--
-- Name: user_time_off id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_time_off ALTER COLUMN id SET DEFAULT nextval('public.user_time_off_id_seq'::regclass);


--
-- Name: validation_criteria_template_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_template_links ALTER COLUMN id SET DEFAULT nextval('public.validation_criteria_template_links_id_seq'::regclass);


--
-- Name: validation_criteria_templates id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_templates ALTER COLUMN id SET DEFAULT nextval('public.validation_criteria_templates_id_seq'::regclass);


--
-- Name: value_mappings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.value_mappings ALTER COLUMN id SET DEFAULT nextval('public.value_mappings_id_seq'::regclass);


--
-- Name: webhook_deliveries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_deliveries ALTER COLUMN id SET DEFAULT nextval('public.webhook_deliveries_id_seq'::regclass);


--
-- Name: webhooks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhooks ALTER COLUMN id SET DEFAULT nextval('public.webhooks_id_seq'::regclass);


--
-- Name: widget_configs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.widget_configs ALTER COLUMN id SET DEFAULT nextval('public.widget_configs_id_seq'::regclass);


--
-- Data for Name: access_code_audit_log; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: access_code_usage; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: access_codes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: account_crm_dismissals; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: account_holiday_calendars; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: action_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.action_items VALUES
	(1, 'Ran three test hires through the HR connector', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.409004', NULL),
	(2, 'Terminated a test user and checked each connected system', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.418505', NULL),
	(3, 'Ran a pilot campaign for two departments', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.424185', NULL),
	(4, 'Walked the internal auditor through the export', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.427461', NULL),
	(5, 'Requested a known toxic combination as a test user', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.43126', NULL),
	(6, 'Ran the orphaned account report and remediated', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.434015', NULL),
	(7, 'Imported privileged accounts and assigned owners', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.444683', NULL),
	(8, 'Checked out and returned a domain admin credential', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.447928', NULL),
	(9, 'Recorded RDP and SSH sessions and searched them', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.451406', NULL),
	(10, 'Requested, approved and let a 30-minute elevation expire', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.45465', NULL),
	(11, 'Moved pilot admins to just-in-time elevation', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.457446', NULL),
	(12, 'Reviewed the risk list with the identity team', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.464145', NULL),
	(13, 'Granted a high-risk entitlement to a test user', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.470639', NULL),
	(14, 'Loaded the full test data set and timed the sync', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.474111', NULL),
	(15, 'Configured the SIEM connector and triggered test events', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.477016', NULL);


--
-- Data for Name: activity_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.activity_logs VALUES
	(1, 1, 'db-test-admin', 'project_created', 'Validation workspace created for Access Analytics.', NULL, NULL, true, '2026-12-31 16:36:22.561607'),
	(2, 1, 'db-test-admin', 'criteria_updated', 'Success criteria agreed with the customer and added to the plan.', NULL, NULL, true, '2026-12-31 16:36:22.561607'),
	(3, 1, 'db-test-admin', 'map_progress', 'Environment connected; core use-case testing under way.', NULL, NULL, true, '2026-12-31 16:36:22.561607'),
	(4, 1, 'db-test-admin', 'status_change', 'Moved to technical close review after the readout.', NULL, NULL, true, '2026-12-31 16:36:22.561607'),
	(5, 2, 'db-test-admin', 'project_created', 'Validation workspace created for Access Analytics, Privileged Access Management.', NULL, NULL, true, '2026-12-31 16:36:22.618216'),
	(6, 2, 'db-test-admin', 'criteria_updated', 'Success criteria agreed with the customer and added to the plan.', NULL, NULL, true, '2026-12-31 16:36:22.618216');


--
-- Data for Name: ai_provider_configs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: allowed_domains; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: announcement_reads; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: api_keys; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: app_state; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.app_state VALUES
	(1, '2026-12-31 16:36:20.760872+00', '2026-12-31 16:36:20.760872+00');


--
-- Data for Name: app_themes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archive_log; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_activity_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_customer_access; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_customers; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_project_audits; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_projects; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_success_criteria; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: archived_users; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: assessment_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.assessment_jobs VALUES
	(1, 'one_off', 'failed', NULL, NULL, '[1]', 1, 0, 1, '[{"error": "AI provider returned 429 Too Many Requests", "success": false, "projectId": 1}]', 'demo-staff-specialist', NULL, '2026-12-16 16:36:22.819', '2026-12-16 16:36:51.819', 'AI provider returned 429 Too Many Requests', true, '2026-12-16 16:36:22.819'),
	(2, 'one_off', 'completed', NULL, NULL, '[1, 2]', 2, 1, 1, '[{"success": true, "projectId": 1}, {"error": "AI provider timed out after 60 seconds", "success": false, "projectId": 2}]', 'demo-staff-specialist', NULL, '2026-12-23 16:36:22.819', '2026-12-23 16:37:00.819', NULL, true, '2026-12-23 16:36:22.819'),
	(3, 'one_off', 'completed', NULL, NULL, '[1, 2]', 2, 2, 0, '[{"success": true, "projectId": 1}, {"success": true, "projectId": 2}]', 'demo-staff-specialist', NULL, '2026-12-30 16:36:22.819', '2026-12-30 16:37:00.819', NULL, true, '2026-12-30 16:36:22.819');


--
-- Data for Name: assessment_rulesets; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: assumption_categories; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: assumptions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.assumptions VALUES
	(1, '[demo] Customer provides a test HR feed', 'A sanitized HR extract with at least 500 identities is available before environment setup starts.', NULL, NULL, NULL, NULL, NULL, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.771126', '2026-12-31 16:36:22.771126'),
	(2, '[demo] Read-only directory access', 'A service account with read access to Active Directory is approved within the first week.', NULL, NULL, NULL, NULL, NULL, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.771126', '2026-12-31 16:36:22.771126'),
	(3, '[demo] Stakeholders join weekly', 'The customer''s IAM lead and an auditor attend the weekly working session.', NULL, NULL, NULL, NULL, NULL, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.771126', '2026-12-31 16:36:22.771126'),
	(4, '[demo] Sandbox, not production', 'All testing runs in a sandbox tenant; no production identities are changed.', NULL, NULL, NULL, NULL, NULL, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.771126', '2026-12-31 16:36:22.771126');


--
-- Data for Name: audit_logins; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: audit_logins_cleanup_state; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.audit_logins_cleanup_state VALUES
	(1, NULL, NULL, '2026-12-31 16:36:20.799229+00');


--
-- Data for Name: auth_rate_limits; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: automation_run_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.automation_run_logs VALUES
	(1, 1, 'report_generation', 'success', 'scheduler', '2026-11-23 14:00:00', '2026-11-23 14:00:00.9', 900, 'Sent "Project Status Report" to 3 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(2, 1, 'report_generation', 'success', 'scheduler', '2026-11-30 14:00:00', '2026-11-30 14:00:01.277', 1277, 'Sent "Project Status Report" to 3 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(3, 1, 'report_generation', 'success', 'scheduler', '2026-12-07 14:00:00', '2026-12-07 14:00:01.654', 1654, 'Sent "Project Status Report" to 3 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(4, 1, 'report_generation', 'failure', 'scheduler', '2026-12-14 14:00:00', '2026-12-14 14:00:02.031', 2031, 'Report not sent: Email service not configured', '{"demo": true, "details": {"delivered": false}, "success": false}'),
	(5, 1, 'report_generation', 'success', 'scheduler', '2026-12-21 14:00:00', '2026-12-21 14:00:02.408', 2408, 'Sent "Project Status Report" to 3 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(6, 1, 'report_generation', 'success', 'scheduler', '2026-12-28 14:00:00', '2026-12-28 14:00:02.785', 2785, 'Sent "Project Status Report" to 3 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(7, 2, 'report_generation', 'success', 'scheduler', '2026-11-20 14:00:00', '2026-11-20 14:00:00.9', 900, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(8, 2, 'report_generation', 'success', 'scheduler', '2026-11-21 14:00:00', '2026-11-21 14:00:01.277', 1277, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(9, 2, 'report_generation', 'success', 'scheduler', '2026-11-22 14:00:00', '2026-11-22 14:00:01.654', 1654, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(10, 2, 'report_generation', 'success', 'scheduler', '2026-11-23 14:00:00', '2026-11-23 14:00:02.031', 2031, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(11, 2, 'report_generation', 'success', 'scheduler', '2026-11-24 14:00:00', '2026-11-24 14:00:02.408', 2408, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(12, 2, 'report_generation', 'success', 'scheduler', '2026-11-25 14:00:00', '2026-11-25 14:00:02.785', 2785, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(13, 2, 'report_generation', 'success', 'scheduler', '2026-11-26 14:00:00', '2026-11-26 14:00:03.162', 3162, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(14, 2, 'report_generation', 'success', 'scheduler', '2026-11-27 14:00:00', '2026-11-27 14:00:01.139', 1139, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(15, 2, 'report_generation', 'success', 'scheduler', '2026-11-28 14:00:00', '2026-11-28 14:00:01.516', 1516, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(16, 2, 'report_generation', 'success', 'scheduler', '2026-11-29 14:00:00', '2026-11-29 14:00:01.893', 1893, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(17, 2, 'report_generation', 'success', 'scheduler', '2026-11-30 14:00:00', '2026-11-30 14:00:02.27', 2270, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(18, 2, 'report_generation', 'success', 'scheduler', '2026-12-01 14:00:00', '2026-12-01 14:00:02.647', 2647, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(19, 2, 'report_generation', 'success', 'scheduler', '2026-12-02 14:00:00', '2026-12-02 14:00:03.024', 3024, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(20, 2, 'report_generation', 'success', 'scheduler', '2026-12-03 14:00:00', '2026-12-03 14:00:01.001', 1001, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(21, 2, 'report_generation', 'success', 'scheduler', '2026-12-04 14:00:00', '2026-12-04 14:00:01.378', 1378, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(22, 2, 'report_generation', 'success', 'scheduler', '2026-12-05 14:00:00', '2026-12-05 14:00:01.755', 1755, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(23, 2, 'report_generation', 'success', 'scheduler', '2026-12-06 14:00:00', '2026-12-06 14:00:02.132', 2132, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(24, 2, 'report_generation', 'success', 'scheduler', '2026-12-07 14:00:00', '2026-12-07 14:00:02.509', 2509, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(25, 2, 'report_generation', 'success', 'scheduler', '2026-12-08 14:00:00', '2026-12-08 14:00:02.886', 2886, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(26, 2, 'report_generation', 'success', 'scheduler', '2026-12-09 14:00:00', '2026-12-09 14:00:03.263', 3263, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(27, 2, 'report_generation', 'success', 'scheduler', '2026-12-10 14:00:00', '2026-12-10 14:00:01.24', 1240, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(28, 2, 'report_generation', 'success', 'scheduler', '2026-12-11 14:00:00', '2026-12-11 14:00:01.617', 1617, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(29, 2, 'report_generation', 'success', 'scheduler', '2026-12-12 14:00:00', '2026-12-12 14:00:01.994', 1994, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(30, 2, 'report_generation', 'success', 'scheduler', '2026-12-13 14:00:00', '2026-12-13 14:00:02.371', 2371, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(31, 2, 'report_generation', 'success', 'scheduler', '2026-12-14 14:00:00', '2026-12-14 14:00:02.748', 2748, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(32, 2, 'report_generation', 'success', 'scheduler', '2026-12-15 14:00:00', '2026-12-15 14:00:03.125', 3125, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(33, 2, 'report_generation', 'success', 'scheduler', '2026-12-16 14:00:00', '2026-12-16 14:00:01.102', 1102, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(34, 2, 'report_generation', 'success', 'scheduler', '2026-12-17 14:00:00', '2026-12-17 14:00:01.479', 1479, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(35, 2, 'report_generation', 'success', 'scheduler', '2026-12-18 14:00:00', '2026-12-18 14:00:01.856', 1856, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(36, 2, 'report_generation', 'success', 'scheduler', '2026-12-19 14:00:00', '2026-12-19 14:00:02.233', 2233, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(37, 2, 'report_generation', 'failure', 'scheduler', '2026-12-20 14:00:00', '2026-12-20 14:00:02.61', 2610, 'Report not sent: Email service not configured', '{"demo": true, "details": {"delivered": false}, "success": false}'),
	(38, 2, 'report_generation', 'success', 'scheduler', '2026-12-21 14:00:00', '2026-12-21 14:00:02.987', 2987, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(39, 2, 'report_generation', 'success', 'scheduler', '2026-12-22 14:00:00', '2026-12-22 14:00:00.964', 964, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(40, 2, 'report_generation', 'success', 'scheduler', '2026-12-23 14:00:00', '2026-12-23 14:00:01.341', 1341, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(41, 2, 'report_generation', 'success', 'scheduler', '2026-12-24 14:00:00', '2026-12-24 14:00:01.718', 1718, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(42, 2, 'report_generation', 'success', 'scheduler', '2026-12-25 14:00:00', '2026-12-25 14:00:02.095', 2095, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(43, 2, 'report_generation', 'success', 'scheduler', '2026-12-26 14:00:00', '2026-12-26 14:00:02.472', 2472, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(44, 2, 'report_generation', 'failure', 'scheduler', '2026-12-27 14:00:00', '2026-12-27 14:00:02.849', 2849, 'Report not sent: Email service not configured', '{"demo": true, "details": {"delivered": false}, "success": false}'),
	(45, 2, 'report_generation', 'success', 'scheduler', '2026-12-28 14:00:00', '2026-12-28 14:00:03.226', 3226, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(46, 2, 'report_generation', 'success', 'scheduler', '2026-12-29 14:00:00', '2026-12-29 14:00:01.203', 1203, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(47, 2, 'report_generation', 'success', 'scheduler', '2026-12-30 14:00:00', '2026-12-30 14:00:01.58', 1580, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(48, 2, 'report_generation', 'success', 'scheduler', '2026-12-31 14:00:00', '2026-12-31 14:00:01.957', 1957, 'Sent "MAP Progress Report" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(49, 3, 'report_generation', 'success', 'scheduler', '2026-12-01 14:00:00', '2026-12-01 14:00:00.9', 900, 'Sent "[demo] Pipeline by forecast category" to 2 recipients', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(50, 4, 'report_generation', 'success', 'scheduler', '2026-11-20 14:00:00', '2026-11-20 14:00:00.9', 900, 'Sent "Risk Analysis Report" to 1 recipient', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(51, 4, 'report_generation', 'success', 'scheduler', '2026-11-27 14:00:00', '2026-11-27 14:00:01.277', 1277, 'Sent "Risk Analysis Report" to 1 recipient', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(52, 4, 'report_generation', 'success', 'scheduler', '2026-12-04 14:00:00', '2026-12-04 14:00:01.654', 1654, 'Sent "Risk Analysis Report" to 1 recipient', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(53, 4, 'report_generation', 'success', 'scheduler', '2026-12-11 14:00:00', '2026-12-11 14:00:02.031', 2031, 'Sent "Risk Analysis Report" to 1 recipient', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(54, 4, 'report_generation', 'success', 'scheduler', '2026-12-18 14:00:00', '2026-12-18 14:00:02.408', 2408, 'Sent "Risk Analysis Report" to 1 recipient', '{"demo": true, "details": {"delivered": true}, "success": true}'),
	(55, 4, 'report_generation', 'failure', 'scheduler', '2026-12-25 14:00:00', '2026-12-25 14:00:02.785', 2785, 'Report not sent: Email service not configured', '{"demo": true, "details": {"delivered": false}, "success": false}');


--
-- Data for Name: branding_assets; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: client_error_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: code_scripts; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.code_scripts VALUES
	(1, 'Identity Governance Connector Health Check', 'Checks that the on-premises connector host can reach the directory and the cloud service.', 'PowerShell', '# Identity Governance: connector health check (Demo Mode sample)
param([string]$Directory = "dc01.example.local", [string]$Service = "service.example.com")

Test-NetConnection -ComputerName $Directory -Port 636 | Select-Object ComputerName, TcpTestSucceeded
Test-NetConnection -ComputerName $Service -Port 443 | Select-Object ComputerName, TcpTestSucceeded
Get-Service -Name "ConnectorAgent" | Select-Object Name, Status', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(2, 'Identity Governance Access Review Export', 'Exports completed access review decisions to CSV for the audit evidence pack.', 'Python', '"""Identity Governance: export access review decisions (Demo Mode sample)."""
import csv

decisions = [
    {"user": "a.lee", "entitlement": "Finance-Approver", "decision": "approve"},
    {"user": "j.diaz", "entitlement": "HR-Admin", "decision": "revoke"},
]

with open("access_review_export.csv", "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=["user", "entitlement", "decision"])
    writer.writeheader()
    writer.writerows(decisions)', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(3, 'Privileged Access Management Connector Health Check', 'Checks that the on-premises connector host can reach the directory and the cloud service.', 'PowerShell', '# Privileged Access Management: connector health check (Demo Mode sample)
param([string]$Directory = "dc01.example.local", [string]$Service = "service.example.com")

Test-NetConnection -ComputerName $Directory -Port 636 | Select-Object ComputerName, TcpTestSucceeded
Test-NetConnection -ComputerName $Service -Port 443 | Select-Object ComputerName, TcpTestSucceeded
Get-Service -Name "ConnectorAgent" | Select-Object Name, Status', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(4, 'Privileged Access Management Access Review Export', 'Exports completed access review decisions to CSV for the audit evidence pack.', 'Python', '"""Privileged Access Management: export access review decisions (Demo Mode sample)."""
import csv

decisions = [
    {"user": "a.lee", "entitlement": "Finance-Approver", "decision": "approve"},
    {"user": "j.diaz", "entitlement": "HR-Admin", "decision": "revoke"},
]

with open("access_review_export.csv", "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=["user", "entitlement", "decision"])
    writer.writeheader()
    writer.writerows(decisions)', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(5, 'Access Analytics Connector Health Check', 'Checks that the on-premises connector host can reach the directory and the cloud service.', 'PowerShell', '# Access Analytics: connector health check (Demo Mode sample)
param([string]$Directory = "dc01.example.local", [string]$Service = "service.example.com")

Test-NetConnection -ComputerName $Directory -Port 636 | Select-Object ComputerName, TcpTestSucceeded
Test-NetConnection -ComputerName $Service -Port 443 | Select-Object ComputerName, TcpTestSucceeded
Get-Service -Name "ConnectorAgent" | Select-Object Name, Status', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(6, 'Access Analytics Access Review Export', 'Exports completed access review decisions to CSV for the audit evidence pack.', 'Python', '"""Access Analytics: export access review decisions (Demo Mode sample)."""
import csv

decisions = [
    {"user": "a.lee", "entitlement": "Finance-Approver", "decision": "approve"},
    {"user": "j.diaz", "entitlement": "HR-Admin", "decision": "revoke"},
]

with open("access_review_export.csv", "w", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=["user", "entitlement", "decision"])
    writer.writeheader()
    writer.writerows(decisions)', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632');


--
-- Data for Name: competitor_activity; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.competitor_activity VALUES
	(1, 1, NULL, 'Added', 'Competitor "[demo] Bluepeak Security" was added to the library.', 'demo-staff-specialist', '2026-12-31 16:36:22.628411'),
	(2, 2, NULL, 'Added', 'Competitor "[demo] Keystone Access" was added to the library.', 'demo-staff-specialist', '2026-12-31 16:36:22.628411'),
	(3, 3, NULL, 'Added', 'Competitor "[demo] Harborline Data" was added to the library.', 'demo-staff-specialist', '2026-12-31 16:36:22.628411');


--
-- Data for Name: competitor_documents; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: competitor_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: competitor_solutions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.competitor_solutions VALUES
	(1, 1, 1, NULL, '2026-12-31 16:36:22.6271'),
	(2, 1, 3, NULL, '2026-12-31 16:36:22.6271'),
	(3, 2, 2, NULL, '2026-12-31 16:36:22.6271'),
	(4, 3, 3, NULL, '2026-12-31 16:36:22.6271');


--
-- Data for Name: competitor_spaces; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.competitor_spaces VALUES
	(1, 1, 1, true, NULL, '2026-12-31 16:36:22.625723'),
	(2, 1, 2, false, NULL, '2026-12-31 16:36:22.625723'),
	(3, 2, 1, true, NULL, '2026-12-31 16:36:22.625723'),
	(4, 3, 2, true, NULL, '2026-12-31 16:36:22.625723');


--
-- Data for Name: competitor_tags; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: competitors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.competitors VALUES
	(1, '[demo] Bluepeak Security', 'demo-bluepeak-security', NULL, NULL, NULL, true, 'Platform', 'Enterprise', 'North America', 'Premium', 'SaaS', 'Broad security platform that bundles identity and data controls into one large contract.', 'Single vendor for many controls; strong executive relationships.', 'Long deployments; identity features trail the specialists.', NULL, NULL, NULL, 'Lead with time to value: show a working access review in the first two weeks.', NULL, '2026-12-31 16:36:22.623', 'demo-staff-specialist', '2026-12-31 16:36:22.623904', '2026-12-31 16:36:22.623904', 'demo-staff-specialist', true),
	(2, '[demo] Keystone Access', 'demo-keystone-access', NULL, NULL, NULL, true, 'Point Product', 'Mid-market', 'Europe', 'Mid', 'Hybrid', 'Privileged access tool popular with mid-sized IT teams.', 'Quick to install; familiar to administrators.', 'No governance or reviews; limited cloud coverage.', NULL, NULL, NULL, 'Show privileged access tied to reviews and leaver processes, not a standalone vault.', NULL, '2026-12-31 16:36:22.623', 'demo-staff-specialist', '2026-12-31 16:36:22.623904', '2026-12-31 16:36:22.623904', 'demo-staff-specialist', true),
	(3, '[demo] Harborline Data', 'demo-harborline-data', NULL, NULL, NULL, true, 'Point Product', 'Mid-market', 'North America', 'Budget', 'SaaS', 'Low-cost data discovery and classification service.', 'Low entry price; fast discovery scans.', 'Finds data but cannot fix who has access to it.', NULL, NULL, NULL, 'Pair discovery with access remediation; ask how findings get closed today.', NULL, '2026-12-31 16:36:22.623', 'demo-staff-specialist', '2026-12-31 16:36:22.623904', '2026-12-31 16:36:22.623904', 'demo-staff-specialist', true);


--
-- Data for Name: compliance_regulations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: components; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.components VALUES
	(1, 'Lifecycle Management', 'Provisioning and deprovisioning driven by the HR record.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.40348', NULL),
	(2, 'Access Certification', 'Manager and owner reviews of who has access to what.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.422261', NULL),
	(3, 'Policy and SoD Controls', 'Separation-of-duties rules checked before access is granted.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.429466', NULL),
	(4, 'Credential Vault', 'Discovery, vaulting and rotation of privileged credentials.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.442112', NULL),
	(5, 'Session Management', 'Brokered, recorded privileged sessions.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.44969', NULL),
	(6, 'Just-in-Time Elevation', 'Time-bound elevation with approval.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.453233', NULL),
	(7, 'Risk Scoring', 'Scores identities by entitlements and behavior.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.462691', NULL),
	(8, 'Reporting and Integrations', 'Dashboards, scale and SIEM export.', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.472517', NULL);


--
-- Data for Name: criteria_agreements; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.criteria_agreements VALUES
	(1, 1, 'demo-staff-se-2', '2026-09-07 16:36:22.52', '["demo-customer-1"]', 'demo-customer-1', 'Donnie Franecki-Ferry', 'Director of IT Security', '2026-09-11 16:36:22.52', '[{"id": 1, "priority": "must_have", "criterion": "The platform handles our identity volume", "lineNumber": 1, "productName": "Access Analytics", "componentName": "Reporting and Integrations", "expectedOutcome": "Full sync of 50,000 identities in under 30 minutes"}, {"id": 2, "priority": "must_have", "criterion": "High-risk identities are ranked automatically", "lineNumber": 2, "productName": "Access Analytics", "componentName": "Risk Scoring", "expectedOutcome": "Top 50 risky identities listed with the reason for each"}, {"id": 3, "priority": "must_have", "criterion": "Security events flow into the SIEM", "lineNumber": 3, "productName": "Access Analytics", "componentName": "Reporting and Integrations", "expectedOutcome": "Access changes visible in the SIEM within 5 minutes"}, {"id": 4, "priority": "nice_to_have", "criterion": "Risky access is flagged when it is granted", "lineNumber": 4, "productName": "Access Analytics", "componentName": "Risk Scoring", "expectedOutcome": "New high-risk entitlements alert the owner within 1 hour"}]', '2026-12-31 16:36:22.558343'),
	(2, 2, 'demo-staff-se-2', '2026-12-20 16:36:22.575', '["demo-customer-2"]', NULL, NULL, NULL, NULL, NULL, '2026-12-31 16:36:22.617492');


--
-- Data for Name: criteria_library; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.criteria_library VALUES
	(1, 'New hires get day-one access automatically from the HR record', NULL, 1, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.406141', NULL),
	(2, 'Leavers lose all access the day they leave', NULL, 1, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.41693', NULL),
	(3, 'Quarterly access reviews run without spreadsheets', NULL, 2, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.423253', NULL),
	(4, 'Auditors can pull evidence without IT help', NULL, 2, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.426536', NULL),
	(5, 'Separation-of-duties conflicts are detected before access is granted', NULL, 3, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.43023', NULL),
	(6, 'Orphaned accounts are found and cleaned up', NULL, 3, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.433228', NULL),
	(7, 'Privileged accounts are inventoried and owned', NULL, 4, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.443516', NULL),
	(8, 'Shared admin passwords rotate after every use', NULL, 4, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.447009', NULL),
	(9, 'Every privileged session is recorded and searchable', NULL, 5, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.4504', NULL),
	(10, 'Admins get elevation only when approved and only for a set time', NULL, 6, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.453944', NULL),
	(11, 'Standing admin rights are removed', NULL, 6, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.456695', NULL),
	(12, 'High-risk identities are ranked automatically', NULL, 7, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.463476', NULL),
	(13, 'Risky access is flagged when it is granted', NULL, 7, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.469708', NULL),
	(14, 'The platform handles our identity volume', NULL, 8, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.47317', NULL),
	(15, 'Security events flow into the SIEM', NULL, 8, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.476375', NULL);


--
-- Data for Name: criteria_outcomes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.criteria_outcomes VALUES
	(1, 1, 1),
	(2, 2, 2),
	(3, 3, 3),
	(4, 4, 4),
	(5, 5, 5),
	(6, 6, 6),
	(7, 7, 7),
	(8, 8, 8),
	(9, 9, 9),
	(10, 10, 10),
	(11, 11, 11),
	(12, 12, 12),
	(13, 13, 13),
	(14, 14, 14),
	(15, 15, 15);


--
-- Data for Name: criteria_value_mappings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.criteria_value_mappings VALUES
	(1, 1, 3),
	(2, 2, 2),
	(3, 3, 1),
	(4, 4, 1),
	(5, 5, 2),
	(6, 6, 2),
	(7, 7, 4),
	(8, 8, 4),
	(9, 9, 5),
	(10, 10, 6),
	(11, 11, 4),
	(12, 12, 7),
	(13, 13, 8),
	(14, 14, 7),
	(15, 15, 8);


--
-- Data for Name: custom_reports; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.custom_reports VALUES
	(1, '[demo] Pipeline by forecast category', 'Open validations with their sales stage, forecast category and ACV.', 'table', NULL, 'projects', '["opportunityName", "accountName", "solutionName", "salesStage", "forecastCategory", "opportunityAcvValue", "endDate"]', NULL, 'forecastCategory', 'asc', NULL, NULL, 'db-test-admin', true, true, '2026-12-31 16:36:22.786389', '2026-12-31 16:36:22.786389'),
	(2, '[demo] Validation results by solution', 'Status, close date and ACV of every validation, grouped by solution.', 'table', NULL, 'projects', '["solutionName", "opportunityName", "status", "completedDate", "opportunityAcvValue"]', NULL, 'solutionName', 'asc', NULL, NULL, 'db-test-admin', true, true, '2026-12-31 16:36:22.786389', '2026-12-31 16:36:22.786389'),
	(3, '[demo] Success criteria status', 'Each project''s criteria with component, expected outcome and status.', 'table', NULL, 'projects', '["opportunityName", "productName", "componentName", "criterion", "expectedOutcome", "criterionStatus"]', NULL, 'opportunityName', 'asc', NULL, NULL, 'db-test-admin', true, true, '2026-12-31 16:36:22.786389', '2026-12-31 16:36:22.786389');


--
-- Data for Name: customer_access; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.customer_access VALUES
	(1, 1, 'db-test-admin@example.com', 'edit', true, '2026-12-31 16:36:22.543943', '2026-12-31 16:36:22.543943'),
	(2, 1, 'donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid', 'view', true, '2026-12-31 16:36:22.543943', '2026-12-31 16:36:22.543943'),
	(3, 1, 'sydni.altenwerth.robel-and-sons@demo.criteriaiq.invalid', 'view', true, '2026-12-31 16:36:22.543943', '2026-12-31 16:36:22.543943'),
	(4, 2, 'db-test-admin@example.com', 'edit', true, '2026-12-31 16:36:22.578996', '2026-12-31 16:36:22.578996'),
	(5, 2, 'tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid', 'view', true, '2026-12-31 16:36:22.578996', '2026-12-31 16:36:22.578996'),
	(6, 2, 'harry.rolfson.bruen-pfannerstill@demo.criteriaiq.invalid', 'view', true, '2026-12-31 16:36:22.578996', '2026-12-31 16:36:22.578996');


--
-- Data for Name: customer_competitors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.customer_competitors VALUES
	(1, 1, 2, 1, 'Own', '2026-12-31 16:36:22.630572'),
	(2, 2, 3, 2, 'Own', '2026-12-31 16:36:22.630572');


--
-- Data for Name: customer_status_configs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.customer_status_configs VALUES
	(1, 'Need Assistance', '#F59E0B', 'HelpCircle', 'Project requires support or guidance', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(2, 'Evaluating Other Vendors', '#F97316', 'Search', 'Customer is comparing alternative solutions', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(3, 'Pending Internal Feedback', '#8B5CF6', 'MessageSquare', 'Waiting for internal review or approval', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(4, 'In CAB', '#0EA5E9', 'Shield', 'In Change Advisory Board review', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(5, 'On Time', '#10B981', 'Clock', 'Project is progressing as expected', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(6, 'Delayed', '#EF4444', 'AlertTriangle', 'Project is behind schedule', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(7, 'Complete', '#059669', 'CheckCircle2', 'All objectives have been met', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(8, 'Selecting Solution', '#6366F1', 'Star', 'Customer has chosen our solution and is finalizing selection', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133'),
	(9, 'On Hold', '#6B7280', 'PauseCircle', 'Project is temporarily paused', true, '2026-12-31 16:36:20.782133', '2026-12-31 16:36:20.782133');


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.customers VALUES
	(1, '[demo] Robel and Sons', 'RS', NULL, 'Zambia', '{"Access Analytics"}', '[{"userId": "demo-customer-1", "stakeholderTypes": ["Technical Champion"]}, {"userId": "demo-customer-1-buyer", "stakeholderTypes": ["Economic Buyer"]}]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'demo-staff-sales', 'demo-staff-se-2', true, false, false, NULL, true, '2025-08-10 16:36:22.509', '2026-12-31 16:36:22.509867'),
	(2, '[demo] Bruen - Pfannerstill', 'BP', NULL, 'Russian Federation', '{"Access Analytics","Privileged Access Management"}', '[{"userId": "demo-customer-2", "stakeholderTypes": ["Technical Champion"]}, {"userId": "demo-customer-2-buyer", "stakeholderTypes": ["Economic Buyer"]}]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'demo-staff-sales', 'demo-staff-se-1', true, false, false, NULL, true, '2025-08-26 16:36:22.566', '2026-12-31 16:36:22.566588');


--
-- Data for Name: dashboard_configs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: dashboard_layouts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: dashboard_metrics; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.dashboard_metrics VALUES
	(1, 'High-Risk Projects', 'Projects flagged with a Red risk rating.', 'AI Risk', 'scalar', '{"source": "projects", "filters": [{"field": "risk", "value": "Red", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(2, 'Total ACV (All Projects)', 'Sum of opportunity ACV across every project.', 'Outcome Intelligence', 'scalar', '{"source": "projects", "filters": [], "operation": "sum", "targetField": "opportunityAcvValue"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(3, 'MAPs in Planning', 'Projects whose status is currently "planning".', 'MAP Management', 'scalar', '{"source": "projects", "filters": [{"field": "status", "value": "planning", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(4, 'Projects Missing Risk Tag', 'Projects with no risk rating set (risk = "None").', 'Automation Diagnostics', 'scalar', '{"source": "projects", "filters": [{"field": "risk", "value": "None", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(5, 'Projects in Pipeline', 'Projects whose forecast category is "Pipeline".', 'Workflow Automation', 'scalar', '{"source": "projects", "filters": [{"field": "forecastCategory", "value": "Pipeline", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(6, 'Active Projects', 'Projects that are not closed, won, lost, or cancelled.', 'General', 'scalar', '{"source": "projects", "filters": [], "operation": "count_active"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(7, 'Customers Behind Schedule', 'Projects whose customer status is "Behind".', 'Email Communications', 'scalar', '{"source": "projects", "filters": [{"field": "customerStatus", "value": "Behind", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(8, 'MAPs Completed', 'Projects whose status is "completed".', 'MAP Management', 'scalar', '{"source": "projects", "filters": [{"field": "status", "value": "completed", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(9, 'Active Projects Trend (12 weeks)', 'Cumulative active-project count snapshot over the last 12 weeks.', 'General', 'series', '{"source": "projects", "filters": [], "operation": "sparkline_active"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(10, 'Customers On Time', 'Projects whose customer status is "On Time".', 'Email Communications', 'scalar', '{"source": "projects", "filters": [{"field": "customerStatus", "value": "On Time", "operator": "equals"}], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(11, 'Total Projects', 'Count of every project in the system (no filters).', 'General', 'scalar', '{"source": "projects", "filters": [], "operation": "count"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(12, 'Projects by Status', 'Distribution of projects across every status value.', 'Automation Diagnostics', 'distribution', '{"source": "projects", "filters": [], "operation": "dist_status"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(13, 'Percent At-Risk', 'Red-risk projects as a percentage of all projects.', 'AI Risk', 'scalar', '{"source": "projects", "filters": [{"field": "risk", "value": "Red", "operator": "equals"}], "operation": "percentage"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(14, 'Won Projects Trend (12 weeks)', 'Closed-won projects per week over the last 12 weeks.', 'Outcome Intelligence', 'series', '{"source": "projects", "filters": [], "operation": "sparkline_won"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(15, 'Average MAP Cycle Time (days)', 'Average duration in days between start and end date for closed projects.', 'MAP Management', 'scalar', '{"source": "projects", "filters": [], "operation": "avg_cycle"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(16, 'Win Rate (%)', 'Closed-won projects as a percentage of closed-won + closed-lost projects.', 'Outcome Intelligence', 'scalar', '{"source": "projects", "filters": [], "operation": "win_rate"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022'),
	(17, 'Projects by Risk Level', 'Distribution of projects across Red, Yellow, and None risk buckets.', 'AI Risk', 'distribution', '{"source": "projects", "filters": [], "operation": "dist_risk"}', true, '2026-12-31 16:36:20.781022', '2026-12-31 16:36:20.781022');


--
-- Data for Name: db_connections; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: demo_mode_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: dependencies; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.dependencies VALUES
	(1, '[demo] Firewall change for the connector', 'The customer''s network team opens outbound HTTPS from the connector host.', NULL, NULL, NULL, NULL, NULL, true, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.772688', '2026-12-31 16:36:22.772688'),
	(2, '[demo] Security questionnaire approved', 'Vendor security review completes before any customer data is loaded.', NULL, NULL, NULL, NULL, NULL, true, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.772688', '2026-12-31 16:36:22.772688'),
	(3, '[demo] SSO test application', 'The customer registers a test application in their identity provider.', NULL, NULL, NULL, NULL, NULL, true, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.772688', '2026-12-31 16:36:22.772688'),
	(4, '[demo] Auditor availability', 'Internal audit reviews the evidence export before the readout.', NULL, NULL, NULL, NULL, NULL, true, false, true, true, 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.772688', '2026-12-31 16:36:22.772688');


--
-- Data for Name: dependency_categories; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: docs_content_cache; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: docs_repository_configs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: docs_sidebar_structure; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: docs_sync_schedule; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.documents VALUES
	(1, 'identity-governance-datasheet.pdf', 'Identity Governance Datasheet', 'identity-governance-datasheet.pdf', 'application/pdf', 'application/pdf', 4022, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/e8571b1f-4a76-41ed-b4d4-9499bf8ed00b/identity-governance-datasheet.pdf', 'demo/documents/e8571b1f-4a76-41ed-b4d4-9499bf8ed00b/identity-governance-datasheet.pdf', 'Capabilities, deployment options and integrations of Identity Governance.', 'Datasheet', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(2, 'identity-governance-battlecard.pdf', 'Identity Governance Battlecard', 'identity-governance-battlecard.pdf', 'application/pdf', 'application/pdf', 4034, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/bf529140-1e0a-40bf-abac-e3b612ef73d7/identity-governance-battlecard.pdf', 'demo/documents/bf529140-1e0a-40bf-abac-e3b612ef73d7/identity-governance-battlecard.pdf', 'How Identity Governance compares with the demo competitors, and how to handle common objections.', 'Battlecard', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(3, 'privileged-access-management-datasheet.pdf', 'Privileged Access Management Datasheet', 'privileged-access-management-datasheet.pdf', 'application/pdf', 'application/pdf', 4033, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/e62e3393-ab2e-4b37-b560-43a17709bc98/privileged-access-management-datasheet.pdf', 'demo/documents/e62e3393-ab2e-4b37-b560-43a17709bc98/privileged-access-management-datasheet.pdf', 'Capabilities, deployment options and integrations of Privileged Access Management.', 'Datasheet', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(4, 'privileged-access-management-battlecard.pdf', 'Privileged Access Management Battlecard', 'privileged-access-management-battlecard.pdf', 'application/pdf', 'application/pdf', 4053, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/d4e61b45-6542-4ad9-aab5-51dbb2c890fe/privileged-access-management-battlecard.pdf', 'demo/documents/d4e61b45-6542-4ad9-aab5-51dbb2c890fe/privileged-access-management-battlecard.pdf', 'How Privileged Access Management compares with the demo competitors, and how to handle common objections.', 'Battlecard', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(5, 'access-analytics-datasheet.pdf', 'Access Analytics Datasheet', 'access-analytics-datasheet.pdf', 'application/pdf', 'application/pdf', 3989, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/8810a760-3306-4c17-bf23-3f9df96a9ecf/access-analytics-datasheet.pdf', 'demo/documents/8810a760-3306-4c17-bf23-3f9df96a9ecf/access-analytics-datasheet.pdf', 'Capabilities, deployment options and integrations of Access Analytics.', 'Datasheet', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(6, 'access-analytics-battlecard.pdf', 'Access Analytics Battlecard', 'access-analytics-battlecard.pdf', 'application/pdf', 'application/pdf', 4028, '2026-09-02 16:36:22.632', 'demo-staff-specialist', NULL, NULL, 'demo/documents/647e4c97-291f-4ceb-b4e1-b5d10be62a2a/access-analytics-battlecard.pdf', 'demo/documents/647e4c97-291f-4ceb-b4e1-b5d10be62a2a/access-analytics-battlecard.pdf', 'How Access Analytics compares with the demo competitors, and how to handle common objections.', 'Battlecard', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, 'internal', 'clean', NULL, '2026-09-02 16:36:22.632', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(7, 'robel-and-sons-current-state-architecture.pdf', 'Robel and Sons Current-State Architecture', 'robel-and-sons-current-state-architecture.pdf', 'application/pdf', 'application/pdf', 4319, '2026-08-03 16:36:22.731', 'demo-staff-sales', NULL, 1, 'demo/documents/ba369305-efe0-4241-8255-c0b31cfb49bc/robel-and-sons-current-state-architecture.pdf', 'demo/documents/ba369305-efe0-4241-8255-c0b31cfb49bc/robel-and-sons-current-state-architecture.pdf', 'Robel and Sons''s directories, HR system and access processes today, shared by the customer.', 'Architecture', '{}', '{1}', 'Marcus Chen (Demo)', 'demo-staff-sales', NULL, 'internal', 'clean', NULL, '2026-08-03 16:36:22.731', NULL, NULL, true, true, '2026-08-03 16:36:22.731', '2026-08-03 16:36:22.731'),
	(8, 'bruen-pfannerstill-current-state-architecture.pdf', 'Bruen - Pfannerstill Current-State Architecture', 'bruen-pfannerstill-current-state-architecture.pdf', 'application/pdf', 'application/pdf', 4331, '2026-08-03 16:36:22.734', 'demo-staff-sales', NULL, 2, 'demo/documents/dcde6212-a8f4-4ce3-bb0f-024ca9308d68/bruen-pfannerstill-current-state-architecture.pdf', 'demo/documents/dcde6212-a8f4-4ce3-bb0f-024ca9308d68/bruen-pfannerstill-current-state-architecture.pdf', 'Bruen - Pfannerstill''s directories, HR system and access processes today, shared by the customer.', 'Architecture', '{}', '{2}', 'Marcus Chen (Demo)', 'demo-staff-sales', NULL, 'internal', 'clean', NULL, '2026-08-03 16:36:22.734', NULL, NULL, true, true, '2026-08-03 16:36:22.734', '2026-08-03 16:36:22.734'),
	(9, 'trial-kickoff-deck.pdf', 'Trial Kickoff Deck', 'trial-kickoff-deck.pdf', 'application/pdf', 'application/pdf', 4337, '2026-09-05 16:36:22.52', 'demo-staff-se-2', 1, 1, 'demo/documents/70d02ba8-3dbc-472d-8ace-50aa85bd0fa3/trial-kickoff-deck.pdf', 'demo/documents/70d02ba8-3dbc-472d-8ace-50aa85bd0fa3/trial-kickoff-deck.pdf', 'Kickoff slides for the Robel and Sons Trial: scope, success criteria, team and timeline.', 'Documentation', '{3}', '{1}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', NULL, 'internal', 'clean', NULL, '2026-09-05 16:36:22.52', NULL, NULL, true, true, '2026-09-05 16:36:22.52', '2026-09-05 16:36:22.52'),
	(10, 'trial-test-plan.pdf', 'Trial Test Plan', 'trial-test-plan.pdf', 'application/pdf', 'application/pdf', 4298, '2026-09-12 16:36:22.52', 'demo-staff-se-2', 1, 1, 'demo/documents/d99fe263-1d71-44c9-acfb-96b53c5aa88b/trial-test-plan.pdf', 'demo/documents/d99fe263-1d71-44c9-acfb-96b53c5aa88b/trial-test-plan.pdf', 'Test cases mapped to the agreed success criteria for Access Analytics.', 'Reference', '{3}', '{1}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', NULL, 'internal', 'clean', NULL, '2026-09-12 16:36:22.52', NULL, NULL, true, true, '2026-09-12 16:36:22.52', '2026-09-12 16:36:22.52'),
	(11, 'solution-architecture.pdf', 'Solution Architecture', 'solution-architecture.pdf', 'application/pdf', 'application/pdf', 4321, '2026-09-19 16:36:22.52', 'demo-staff-se-2', 1, 1, 'demo/documents/0d7418e7-e8fd-4384-9794-af922002b2bc/solution-architecture.pdf', 'demo/documents/0d7418e7-e8fd-4384-9794-af922002b2bc/solution-architecture.pdf', 'How Access Analytics connects to Robel and Sons''s directory, HR system and ticketing tool.', 'Architecture', '{3}', '{1}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', NULL, 'internal', 'clean', NULL, '2026-09-19 16:36:22.52', NULL, NULL, true, true, '2026-09-19 16:36:22.52', '2026-09-19 16:36:22.52'),
	(12, 'pov-kickoff-deck.pdf', 'POV Kickoff Deck', 'pov-kickoff-deck.pdf', 'application/pdf', 'application/pdf', 4384, '2026-12-18 16:36:22.575', 'demo-staff-se-2', 2, 2, 'demo/documents/5e93b7e9-7895-49a8-ae25-801ef747f51c/pov-kickoff-deck.pdf', 'demo/documents/5e93b7e9-7895-49a8-ae25-801ef747f51c/pov-kickoff-deck.pdf', 'Kickoff slides for the Bruen - Pfannerstill POV: scope, success criteria, team and timeline.', 'Documentation', '{3,2}', '{2}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', NULL, 'internal', 'clean', NULL, '2026-12-18 16:36:22.575', NULL, NULL, true, true, '2026-12-18 16:36:22.575', '2026-12-18 16:36:22.575'),
	(13, 'pov-test-plan.pdf', 'POV Test Plan', 'pov-test-plan.pdf', 'application/pdf', 'application/pdf', 4306, '2026-12-25 16:36:22.575', 'demo-staff-se-2', 2, 2, 'demo/documents/2e402712-9829-41a4-a6d9-5edd426394ce/pov-test-plan.pdf', 'demo/documents/2e402712-9829-41a4-a6d9-5edd426394ce/pov-test-plan.pdf', 'Test cases mapped to the agreed success criteria for Access Analytics and Privileged Access Management.', 'Reference', '{3,2}', '{2}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', NULL, 'internal', 'clean', NULL, '2026-12-25 16:36:22.575', NULL, NULL, true, true, '2026-12-25 16:36:22.575', '2026-12-25 16:36:22.575');


--
-- Data for Name: domain_audit_log; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: email_automation_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: email_configuration; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: email_designs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_designs VALUES
	(1, 'CriteriaIQ Default', 'Complete CriteriaIQ corporate email design with header, logo, and footer', '<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>CriteriaIQ Technical Validation</title>
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333; margin: 0; padding: 0; background-color: #f5f5f5;">
  <table width="735" cellpadding="0" cellspacing="0" border="0" style="width: 735px !important; max-width: 735px !important; margin: 0 auto; background-color: #ffffff; box-shadow: 0 0 10px rgba(0,0,0,0.1);">
    <tr>
      <td style="width: 735px !important;">

        <!-- Header -->
        <table width="735" cellpadding="0" cellspacing="0" border="0" style="width: 735px !important; background-color: {{HEADER_BG}} !important; margin: 0 0 30px 0; border-collapse: collapse; table-layout: fixed; height: 52px !important;">
          <tr style="height: 52px !important;">

            <!-- Logo area -->
            <td style="padding: 0; background-color: {{HEADER_BG}} !important; vertical-align: middle; width: 180px; height: 52px !important; position: relative;">
              <table width="180" cellpadding="0" cellspacing="0" border="0" style="height: 52px;">
                <tr>
                  <td style="padding: 2px 0 0 20px; vertical-align: middle; height: 52px;">
                    <img src="{{LOGO_SRC}}" alt="{{LOGO_ALT}}" width="{{LOGO_WIDTH}}" height="{{LOGO_HEIGHT}}" style="height: {{LOGO_HEIGHT}}px !important; width: {{LOGO_WIDTH}}px !important; display: block;">
                  </td>
                </tr>
              </table>
            </td>

            <!-- Right title -->
            <td style="padding: 0; background-color: {{HEADER_BG}} !important; vertical-align: bottom; text-align: right; width: 555px; height: 52px !important; position: relative;">
              <table width="555" cellpadding="0" cellspacing="0" border="0" style="width: 555px !important; max-width: 555px !important; height: 52px;">
                <tr>
                  <td style="padding: 0 20px 4px 0; vertical-align: bottom; text-align: right; height: 52px; width: 100%;">
                    <span style="color: #ffffff; font-size: 14px; font-weight: bold; line-height: 14px;">{{RIGHT_TITLE}}</span>
                  </td>
                </tr>
              </table>
            </td>

          </tr>
        </table>
        <!-- /Header -->

      </td>
    </tr>

    <!-- Body (injected by app) -->
    <tr>
      <td style="padding: 0 30px 30px 30px; width: 735px !important;">
        {{BODY_TEXT_CONTENT}}
      </td>
    </tr>
    <!-- /Body -->

    <!-- Footer -->
    <tr>
      <td style="background-color: #f8f9fa; padding: 20px 30px; border-top: 1px solid #e9ecef; text-align: center; font-size: 12px; color: #6c757d; width: 735px !important;">
        <p style="margin: 0;">{{FOOTER_LINE1}}</p>
        <p style="margin: 5px 0 0 0;">{{FOOTER_LINE2}}</p>
      </td>
    </tr>
    <!-- /Footer -->

  </table>
</body>
</html>', true, true, true, '{"logoAlt": "CriteriaIQ", "logoSrc": "/api/files/system/email-assets/criteriaiq-logo-dark.png", "headerBg": "#1e3a8a", "logoWidth": "160", "logoHeight": "38", "rightTitle": "CriteriaIQ", "footerLine1": "This email was sent from the CriteriaIQ Technical Validation", "footerLine2": "© CriteriaIQ. All rights reserved."}', NULL, '2026-12-31 16:36:20.921574', '2026-12-31 16:36:20.921574');


--
-- Data for Name: email_hourly_send_counts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: email_logs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_logs VALUES
	(1, 'marcus.chen@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'You were added to RS-AAN-1', 'Hi Marcus Chen (Demo), you were added to RS-AAN-1 ([demo] Robel and Sons).', '<p>Hi Marcus Chen (Demo), you were added to RS-AAN-1 ([demo] Robel and Sons).</p>', 'project_assigned', NULL, 'demo-staff-sales', 1, true, NULL, '2026-12-02 00:27:00', '2026-12-02 00:27:00', true),
	(2, 'aisha.okafor@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'You were added to BP-AAN-PAM-2', 'Hi Aisha Okafor (Demo), you were added to BP-AAN-PAM-2 ([demo] Bruen - Pfannerstill).', '<p>Hi Aisha Okafor (Demo), you were added to BP-AAN-PAM-2 ([demo] Bruen - Pfannerstill).</p>', 'project_assigned', NULL, 'demo-staff-se-2', 2, true, NULL, '2026-12-15 12:11:00', '2026-12-15 12:11:00', true),
	(3, 'aisha.okafor@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'RS-AAN-1: a MAP task is due this week', 'A Mutual Action Plan task on RS-AAN-1 is due this week.', '<p>A Mutual Action Plan task on RS-AAN-1 is due this week.</p>', 'map_task_due', NULL, 'demo-staff-se-2', 1, true, NULL, '2026-12-23 21:56:00', '2026-12-23 21:56:00', true),
	(4, 'priya.natarajan@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'BP-AAN-PAM-2: a MAP task is due this week', 'A Mutual Action Plan task on BP-AAN-PAM-2 is due this week.', '<p>A Mutual Action Plan task on BP-AAN-PAM-2 is due this week.</p>', 'map_task_due', NULL, 'demo-staff-specialist', 2, true, NULL, '2026-12-24 00:58:00', '2026-12-24 00:58:00', true),
	(5, 'jordan.rivera@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Weekly validation summary', 'Your weekly validation summary.', '<p>Your weekly validation summary.</p>', 'scheduled_report', NULL, 'demo-staff-se-1', NULL, false, '550 5.1.1 Recipient address rejected: mailbox unavailable', '2026-12-26 09:04:00', '2026-12-26 09:04:00', true),
	(6, 'elena.sokolova@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-lead', NULL, true, NULL, '2026-12-28 18:12:00', '2026-12-28 18:12:00', true),
	(7, 'tomas.herrera@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-proserv-1', NULL, true, NULL, '2026-12-28 23:35:00', '2026-12-28 23:35:00', true),
	(8, 'marcus.chen@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-sales', NULL, true, NULL, '2026-12-29 19:40:00', '2026-12-29 19:40:00', true),
	(9, 'aisha.okafor@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-se-2', NULL, true, NULL, '2026-12-29 21:30:00', '2026-12-29 21:30:00', true),
	(10, 'grace.liu@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-proserv-2', NULL, true, NULL, '2026-12-30 06:29:00', '2026-12-30 06:29:00', true),
	(11, 'priya.natarajan@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-specialist', NULL, true, NULL, '2026-12-30 22:37:00', '2026-12-30 22:37:00', true),
	(12, 'jordan.rivera@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-se-1', NULL, true, NULL, '2026-12-31 06:37:00', '2026-12-31 06:37:00', true),
	(13, 'jordan.rivera@demo.criteriaiq.invalid', 'criteriaiq@demo.criteriaiq.invalid', 'Your CriteriaIQ daily digest', 'Your projects, due tasks and new messages from the last day.', '<p>Your projects, due tasks and new messages from the last day.</p>', 'digest', NULL, 'demo-staff-se-1', NULL, false, 'Connection timed out after 30000 ms', '2026-12-31 08:19:00', '2026-12-31 08:19:00', true);


--
-- Data for Name: email_rule_actions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_rule_actions VALUES
	(1, 1, 'send_email', '{"templateId": 21, "templateKey": "demo_tpl_1798734982784_0_K88Pmm", "recipientUserIds": ["demo-staff-lead"]}', 0, '2026-12-31 16:36:22.821356'),
	(2, 1, 'delay', '{"unit": "days", "duration": 1}', 1, '2026-12-31 16:36:22.821356'),
	(3, 1, 'create_notification', '{"message": "Share the kickoff deck with the customer."}', 2, '2026-12-31 16:36:22.821356'),
	(4, 2, 'celebration', '{}', 0, '2026-12-31 16:36:22.824527'),
	(5, 2, 'create_notification', '{"message": "Evaluation won. Capture the outcome while it is fresh."}', 1, '2026-12-31 16:36:22.824527'),
	(6, 3, 'send_email', '{"templateId": 21, "templateKey": "demo_tpl_1798734982784_0_K88Pmm", "recipientUserIds": ["demo-staff-lead"]}', 0, '2026-12-31 16:36:22.826914'),
	(7, 3, 'create_notification', '{"message": "Risk is now High. Review the risk drivers with the owner."}', 1, '2026-12-31 16:36:22.826914'),
	(8, 4, 'create_notification', '{"message": "A MAP task was completed."}', 0, '2026-12-31 16:36:22.82834'),
	(9, 5, 'log_only', '{}', 0, '2026-12-31 16:36:22.830327'),
	(10, 6, 'log_only', '{}', 0, '2026-12-31 16:36:22.833143');


--
-- Data for Name: email_rule_audits; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_rule_audits VALUES
	(1, 3, 'risk.level_changed', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 1}', 'error', 'An action failed', NULL, 1275, '{"conditions": [{"kind": "risk_level", "value": {"level": "High"}, "operator": "equals"}], "executionResults": [{"error": "Recipient mailbox unavailable (550 5.1.1)", "action": "send_email", "status": "failed", "actionId": 6, "durationMs": 1200}, {"action": "create_notification", "status": "executed", "actionId": 7, "durationMs": 75}]}', true, '2026-12-26 16:36:22.819'),
	(2, 1, 'project.created', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 1}', 'matched', 'All conditions met', NULL, 152, '{"conditions": [], "executionResults": [{"action": "send_email", "status": "executed", "actionId": 1, "durationMs": 40}, {"action": "delay", "status": "skipped", "actionId": 2, "durationMs": 2}, {"action": "create_notification", "status": "executed", "actionId": 3, "durationMs": 110}]}', true, '2026-12-30 04:36:22.819'),
	(3, 4, 'map.task.completed', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 1}', 'matched', 'All conditions met', NULL, 40, '{"conditions": [], "executionResults": [{"action": "create_notification", "status": "executed", "actionId": 8, "durationMs": 40}]}', true, '2026-12-30 08:36:22.819'),
	(4, 5, 'criteria.completed', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 1}', 'no_match', 'Conditions not met: success criteria 75% complete', NULL, 18, '{"conditions": [{"kind": "success_criteria_progress", "value": {"percentage": 100}, "operator": "equals"}], "executionResults": []}', true, '2026-12-30 20:36:22.819'),
	(5, 1, 'project.created', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 2}', 'matched', 'All conditions met', NULL, 152, '{"conditions": [], "executionResults": [{"action": "send_email", "status": "executed", "actionId": 1, "durationMs": 40}, {"action": "delay", "status": "skipped", "actionId": 2, "durationMs": 2}, {"action": "create_notification", "status": "executed", "actionId": 3, "durationMs": 110}]}', true, '2026-12-30 23:36:22.819'),
	(6, 4, 'map.task.completed', '{"userId": "demo-staff-specialist", "metadata": {}, "projectId": 1}', 'matched', 'All conditions met', NULL, 40, '{"conditions": [], "executionResults": [{"action": "create_notification", "status": "executed", "actionId": 8, "durationMs": 40}]}', true, '2026-12-31 14:36:22.819');


--
-- Data for Name: email_rule_conditions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_rule_conditions VALUES
	(1, 2, 'trigger_metadata', 'equals', '{"key": "newStatus", "match": "won"}', 0, '2026-12-31 16:36:22.823511'),
	(2, 3, 'risk_level', 'equals', '{"level": "High"}', 0, '2026-12-31 16:36:22.826307'),
	(3, 5, 'success_criteria_progress', 'equals', '{"percentage": 100}', 0, '2026-12-31 16:36:22.829626'),
	(4, 6, 'project_age', 'greater_than', '{"days": 30}', 0, '2026-12-31 16:36:22.832435');


--
-- Data for Name: email_rules; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_rules VALUES
	(1, 'Welcome a new evaluation', 'Emails the SE lead when an evaluation is created, then reminds the owner a day later to share the kickoff deck.', true, 10, '["project.created"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.820047'),
	(2, 'Celebrate a won evaluation', 'Celebrates with the team and records the win when an evaluation moves to Won.', true, 20, '["project.status_changed"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.822688'),
	(3, 'Escalate high-risk evaluations', 'Tells the SE lead when an evaluation''s risk level rises to High.', true, 30, '["risk.level_changed"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.825424'),
	(4, 'Note completed MAP tasks', 'Notifies the project team each time a MAP task is completed.', true, 40, '["map.task.completed"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.827619'),
	(5, 'Reassess when every criterion is met', 'Runs the AI risk assessment again once all success criteria are complete.', true, 50, '["criteria.completed"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.828938'),
	(6, 'Flag stalled evaluations', 'Logs evaluations with no update in 30 days. Turned off while the team tunes the threshold.', false, 60, '["project.updated"]', true, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-01 16:36:22.819', '2026-12-31 16:36:22.831242');


--
-- Data for Name: email_schedules; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_schedules VALUES
	(1, 'report_generation', NULL, '{"reportId": "project-status", "dateRange": "last_30_days", "recipients": "elena.sokolova@demo.criteriaiq.invalid, jordan.rivera@demo.criteriaiq.invalid, aisha.okafor@demo.criteriaiq.invalid", "reportName": "Project Status Report", "reportType": "project-status", "dateRangeMode": "calendar", "reportCategory": "system", "selectedRecipients": ["elena.sokolova@demo.criteriaiq.invalid", "jordan.rivera@demo.criteriaiq.invalid", "aisha.okafor@demo.criteriaiq.invalid"]}', NULL, '0 9 * * 1', 'America/New_York', '2027-01-04 14:00:00', '2026-12-28 14:00:00', true, '{"createdBy": "demo-staff-lead", "reportName": "Project Status Report", "createdFrom": "reports_section", "reportCategory": "system"}', true, '2026-11-16 16:36:22.787', '2026-12-31 16:36:22.792345'),
	(2, 'report_generation', NULL, '{"reportId": "map-progress", "dateRange": "last_30_days", "recipients": "priya.natarajan@demo.criteriaiq.invalid, elena.sokolova@demo.criteriaiq.invalid", "reportName": "MAP Progress Report", "reportType": "map-progress", "dateRangeMode": "calendar", "reportCategory": "system", "selectedRecipients": ["priya.natarajan@demo.criteriaiq.invalid", "elena.sokolova@demo.criteriaiq.invalid"]}', NULL, '0 9 * * *', 'America/New_York', '2027-01-01 14:00:00', '2026-12-31 14:00:00', true, '{"createdBy": "demo-staff-specialist", "reportName": "MAP Progress Report", "createdFrom": "reports_section", "reportCategory": "system"}', true, '2026-11-16 16:36:22.787', '2026-12-31 16:36:22.79795'),
	(3, 'report_generation', NULL, '{"reportId": "1", "dateRange": "last_30_days", "recipients": "marcus.chen@demo.criteriaiq.invalid, elena.sokolova@demo.criteriaiq.invalid", "reportName": "[demo] Pipeline by forecast category", "reportType": "1", "dateRangeMode": "calendar", "reportCategory": "custom", "selectedRecipients": ["marcus.chen@demo.criteriaiq.invalid", "elena.sokolova@demo.criteriaiq.invalid"]}', NULL, '0 9 1 * *', 'America/New_York', '2027-01-01 14:00:00', '2026-12-01 14:00:00', true, '{"createdBy": "demo-staff-sales", "reportName": "[demo] Pipeline by forecast category", "createdFrom": "reports_section", "reportCategory": "custom"}', true, '2026-11-16 16:36:22.787', '2026-12-31 16:36:22.802311'),
	(4, 'report_generation', NULL, '{"reportId": "risk-analysis", "dateRange": "last_30_days", "recipients": "elena.sokolova@demo.criteriaiq.invalid", "reportName": "Risk Analysis Report", "reportType": "risk-analysis", "dateRangeMode": "calendar", "reportCategory": "system", "selectedRecipients": ["elena.sokolova@demo.criteriaiq.invalid"]}', NULL, '0 9 * * 5', 'America/New_York', NULL, '2026-12-25 14:00:00', false, '{"createdBy": "demo-staff-lead", "reportName": "Risk Analysis Report", "createdFrom": "reports_section", "reportCategory": "system"}', true, '2026-11-16 16:36:22.787', '2026-12-31 16:36:22.805641');


--
-- Data for Name: email_templates; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.email_templates VALUES
	(1, 'Account Approval Notification', 'account_approved', 'Sent when a user account is approved by an administrator', 'Authentication', 1, 'approval', '', '', '', 'Your Account Has Been Approved - Technical Validation Project Manager', '<!-- Green Success Box with Icon Success notice (bulletproof for Outlook) -->
<div style="background-color: #d4edda; border: 1px solid #c3e6cb; color: #155724; padding: 10px; border-radius: 5px; margin: 10px 0;"><strong>🎉 Great news!</strong> Your account has been approved.</div>
<p><strong>Hello Test User,</strong></p>
<p>Your account for CriteriaIQ Technical Validation Project Manager has been approved and is now active for logging in; details are below.</p>
<!-- Account Details Box -->
<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Account Details:</h3>
<ul style="margin: 0; padding-left: 10px;">
<li><strong>Email:</strong> user@example.com</li>
<li><strong>Role:</strong> Engineer</li>
</ul>
</div>
<p>You can now log in and access the platform:</p>
<!-- Access Platform button (Outlook-safe) -->
<table style="margin: 20px 0;" role="presentation" border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td align="left"><!-- [if !mso]><!-- --> <a style="display: inline-block; background: #0f3796; border-radius: 6px; color: #ffffff; font-family: Arial,Helvetica,sans-serif; font-size: 16px; font-weight: bold; line-height: 44px; text-align: center; text-decoration: none; width: 220px; -webkit-text-size-adjust: none;" href="https://your-domain.example.com/dashboard" target="_blank" rel="noopener"> Access Platform </a> <!--<![endif]--></td>
</tr>
</tbody>
</table>
<p><strong>Welcome to CriteriaIQ!</strong></p>', 'Hello {{firstName}} {{lastName}},

Great news! Your account for Technical Validation Project Manager has been approved.

Account Details:
- Email: {{userEmail}}
- Role: {{userRole}}

You can now log in and access the platform at: {{dashboardUrl}}

Welcome to the team!

Technical Validation Project Manager Team
Data Security that Starts with Identity™', '<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Solutions Engineering</title>
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333; margin: 0; padding: 0; background-color: #f5f5f5;">
  <table width="735" cellpadding="0" cellspacing="0" border="0" style="width: 735px !important; max-width: 735px !important; margin: 0 auto; background-color: #ffffff; box-shadow: 0 0 10px rgba(0,0,0,0.1);">
    <tr>
      <td style="width: 735px !important;">

        <!-- Header -->
        <table width="735" cellpadding="0" cellspacing="0" border="0" style="width: 735px !important; background-color: {{HEADER_BG}} !important; margin: 0 0 30px 0; border-collapse: collapse; table-layout: fixed; height: 52px !important;">
          <tr style="height: 52px !important;">

            <!-- Logo area -->
            <td style="padding: 0; background-color: {{HEADER_BG}} !important; vertical-align: middle; width: 180px; height: 52px !important; position: relative;">
              <table width="180" cellpadding="0" cellspacing="0" border="0" style="height: 52px;">
                <tr>
                  <td style="padding: 2px 0 0 20px; vertical-align: middle; height: 52px;">
                    <img src="{{LOGO_SRC}}" alt="{{LOGO_ALT}}" width="{{LOGO_WIDTH}}" height="{{LOGO_HEIGHT}}" style="height: {{LOGO_HEIGHT}}px !important; width: {{LOGO_WIDTH}}px !important; display: block;">
                  </td>
                </tr>
              </table>
            </td>

            <!-- Right title -->
            <td style="padding: 0; background-color: {{HEADER_BG}} !important; vertical-align: bottom; text-align: right; width: 555px; height: 52px !important; position: relative;">
              <table width="555" cellpadding="0" cellspacing="0" border="0" style="height: 52px;">
                <tr>
                  <td style="padding: 0 20px 4px 0; vertical-align: bottom; text-align: right; height: 52px;">
                    <span style="color: #ffffff; font-size: 14px; font-weight: bold; line-height: 14px;">{{RIGHT_TITLE}}</span>
                  </td>
                </tr>
              </table>
            </td>

          </tr>
        </table>
        <!-- /Header -->

      </td>
    </tr>

    <!-- Body (injected by app) -->
    <tr>
      <td style="padding: 0 30px 30px 30px; width: 735px !important;">
        Hello {{firstName}} {{lastName}},

Great news! Your account for Technical Validation Project Manager has been approved.

Account Details:
- Email: {{userEmail}}
- Role: {{userRole}}

You can now log in and access the platform at: {{dashboardUrl}}

Welcome to the team!

Technical Validation Project Manager Team
Data Security that Starts with Identity™
      </td>
    </tr>
    <!-- /Body -->

    <!-- Footer -->
    <tr>
      <td style="background-color: #f8f9fa; padding: 20px 30px; border-top: 1px solid #e9ecef; text-align: center; font-size: 12px; color: #6c757d; width: 735px !important;">
        <p style="margin: 0;">{{FOOTER_LINE1}}</p>
        <p style="margin: 5px 0 0 0;">{{FOOTER_LINE2}}</p>
      </td>
    </tr>
    <!-- /Footer -->

  </table>
</body>
</html>', '["{{firstName}}", "{{lastName}}", "{{userEmail}}", "{{userRole}}", "{{dashboardUrl}}"]', true, true, false, false, false, '{account_approved}', '{},internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(2, 'Evaluation Request Submitted', 'evaluation_request_submitted', 'Notification sent when a customer submits an evaluation request for solutions', 'Project Notifications', 1, 'notification', '{{customerEmail}}', NULL, NULL, 'Your Evaluation Request Has Been Received - {{customerName}}', NULL, 'Dear {{customerName}},

Thank you for your interest in evaluating our solutions. We have received your evaluation request and our team will review it shortly.

Evaluation Request Details:
- Customer: {{customerName}}
- Requested Solutions: {{requestedSolutions}}
- Submission Date: {{submissionDate}}
- Request Status: {{requestStatus}}

Our Solutions Engineering team will contact you within 1-2 business days to discuss your evaluation requirements and coordinate next steps.

If you have any questions in the meantime, please don''t hesitate to contact us.

Best regards,
The Solutions Engineering Team

---
This email was sent from the CriteriaIQ Technical Validation
© your organization. All rights reserved.', '<p style="font-size: 16px; color: #374151; margin-bottom: 20px;">Dear <strong>{{customerName}}</strong>,</p>
      
<p style="color: #374151; line-height: 1.6;">Thank you for your interest in evaluating our solutions. We have received your evaluation request and our team will review it shortly.</p>

<div style="background: #f9fafb; border-left: 4px solid #3b82f6; padding: 20px; margin: 20px 0; border-radius: 0 4px 4px 0;">
  <h3 style="color: #1f2937; margin: 0 0 15px 0; font-size: 18px;">Evaluation Request Details</h3>
  <ul style="color: #374151; line-height: 1.8; margin: 0; padding-left: 20px;">
    <li><strong>Customer:</strong> {{customerName}}</li>
    <li><strong>Requested Solutions:</strong> {{requestedSolutions}}</li>
    <li><strong>Submission Date:</strong> {{submissionDate}}</li>
    <li><strong>Request Status:</strong> <span style="color: #059669; font-weight: bold;">{{requestStatus}}</span></li>
  </ul>
</div>

<p style="color: #374151; line-height: 1.6;">Our Solutions Engineering team will contact you within <strong>1-2 business days</strong> to discuss your evaluation requirements and coordinate next steps.</p>

<p style="color: #374151; line-height: 1.6;">If you have any questions in the meantime, please don''t hesitate to contact us.</p>

<div style="margin: 30px 0; text-align: center;">
  <div style="display: inline-block; background: #3b82f6; color: white; padding: 12px 24px; border-radius: 6px; font-weight: bold;">
    Evaluation Request Submitted Successfully
  </div>
</div>

<p style="color: #374151; margin-bottom: 30px;">Best regards,<br><strong>The Solutions Engineering Team</strong></p>', '["{{customerName}}", "{{requestedSolutions}}", "{{submissionDate}}", "{{requestStatus}}", "{{customerEmail}}"]', true, true, false, true, false, '{evaluation_request_submitted}', 'external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(3, 'MAP Phase Assigned', 'map_phase_assigned', 'Notification sent when a MAP phase is assigned to a user', 'MAP', 1, 'notification', '{{assignedUserEmail}}', NULL, NULL, '[MAP] {{phase.name}} assigned in {{project.name}}', NULL, 'Hello {{assignedUser.firstName}} {{assignedUser.lastName}},

You have been assigned to a new MAP phase in the project "{{project.name}}".

Phase Details:
- Phase: {{phase.name}}
- Description: {{phase.description}}
- Start Date: {{phase.startDate}}
- Target Completion Date: {{phase.targetDate}}
- Status: {{phase.status}}
- Total Steps: {{phase.totalSteps}}
- Total Tasks: {{phase.totalTasks}}

You can view this phase and its steps at: {{projectUrl}}

Please review the phase details and begin work on the associated steps and tasks.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>New MAP Phase Assignment</h2>
<p>Hello {{assignedUser.firstName}} {{assignedUser.lastName}},</p>
<p>You have been assigned to a new MAP phase in the project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Phase Details</h3>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Description:</strong> {{phase.description}}</p>
<p><strong>Start Date:</strong> {{phase.startDate}}</p>
<p><strong>Target Completion Date:</strong> {{phase.targetDate}}</p>
<p><strong>Status:</strong> {{phase.status}}</p>
<p><strong>Total Steps:</strong> {{phase.totalSteps}}</p>
<p><strong>Total Tasks:</strong> {{phase.totalTasks}}</p>
</div>

<p>You can view this phase and its steps at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Please review the phase details and begin work on the associated steps and tasks.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["assignedUser", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_phase_assigned}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(4, 'MAP Phase Completed', 'map_phase_completed', 'Notification sent when a MAP phase is completed', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] Phase Complete: {{phase.name}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

Great news! The MAP phase "{{phase.name}}" has been completed in project "{{project.name}}".

Phase Summary:
- Phase: {{phase.name}}
- Completed Date: {{phase.completedDate}}
- Total Steps: {{phase.totalSteps}}
- Total Tasks: {{phase.totalTasks}}
- Duration: {{phase.duration}} days
- Progress: 100%

View the project at: {{projectUrl}}

Congratulations to everyone involved!

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Phase Completed!</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>Great news! The MAP phase "<strong>{{phase.name}}</strong>" has been completed in project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f0fdf4; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #10b981;">
<h3 style="margin-top: 0; color: #047857;">Phase Summary</h3>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Completed Date:</strong> {{phase.completedDate}}</p>
<p><strong>Total Steps:</strong> {{phase.totalSteps}}</p>
<p><strong>Total Tasks:</strong> {{phase.totalTasks}}</p>
<p><strong>Duration:</strong> {{phase.duration}} days</p>
<p><strong>Progress:</strong> 100%</p>
</div>

<p>View the project at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Congratulations to everyone involved!</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_phase_completed}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(5, 'MAP Phase Due Soon', 'map_phase_due_soon', 'Notification sent when a MAP phase is approaching its target completion date', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] Due Soon: {{phase.name}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

This is a reminder that the MAP phase "{{phase.name}}" in project "{{project.name}}" is approaching its target completion date.

Phase Details:
- Phase: {{phase.name}}
- Target Completion Date: {{phase.targetDate}}
- Days Remaining: {{phase.daysRemaining}}
- Current Status: {{phase.status}}
- Current Progress: {{phase.progressPercent}}%
- Remaining Steps: {{phase.remainingSteps}}
- Remaining Tasks: {{phase.remainingTasks}}

You can view the phase and update progress at: {{projectUrl}}

Please ensure all steps and tasks are on track for timely completion.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Phase Due Soon</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>This is a reminder that the MAP phase "<strong>{{phase.name}}</strong>" in project "<strong>{{project.name}}</strong>" is approaching its target completion date.</p>

<div style="background-color: #fef3c7; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #f59e0b;">
<h3 style="margin-top: 0; color: #b45309;">Phase Details</h3>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Target Completion Date:</strong> {{phase.targetDate}}</p>
<p><strong>Days Remaining:</strong> {{phase.daysRemaining}}</p>
<p><strong>Current Status:</strong> {{phase.status}}</p>
<p><strong>Current Progress:</strong> {{phase.progressPercent}}%</p>
<p><strong>Remaining Steps:</strong> {{phase.remainingSteps}}</p>
<p><strong>Remaining Tasks:</strong> {{phase.remainingTasks}}</p>
</div>

<p>You can view the phase and update progress at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Please ensure all steps and tasks are on track for timely completion.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_phase_due_soon}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(6, 'MAP Phase Status Changed', 'map_phase_status_changed', 'Notification sent when a MAP phase status is updated', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] {{phase.name}} → {{phase.newStatus}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

The status of MAP phase "{{phase.name}}" in project "{{project.name}}" has been updated.

Status Change:
- Phase: {{phase.name}}
- Previous Status: {{phase.oldStatus}}
- New Status: {{phase.newStatus}}
- Changed By: {{changedBy.firstName}} {{changedBy.lastName}}
- Changed At: {{phase.changedAt}}

Phase Progress:
- Total Steps: {{phase.totalSteps}}
- Completed Steps: {{phase.completedSteps}}
- Total Tasks: {{phase.totalTasks}}
- Completed Tasks: {{phase.completedTasks}}
- Overall Progress: {{phase.progressPercent}}%

View the phase at: {{projectUrl}}

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Phase Status Updated</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>The status of MAP phase "<strong>{{phase.name}}</strong>" in project "<strong>{{project.name}}</strong>" has been updated.</p>

<div style="background-color: #eff6ff; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #3b82f6;">
<h3 style="margin-top: 0; color: #1e40af;">Status Change</h3>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Previous Status:</strong> <span style="color: #6b7280;">{{phase.oldStatus}}</span></p>
<p><strong>New Status:</strong> <span style="color: #059669; font-weight: bold;">{{phase.newStatus}}</span></p>
<p><strong>Changed By:</strong> {{changedBy.firstName}} {{changedBy.lastName}}</p>
<p><strong>Changed At:</strong> {{phase.changedAt}}</p>
</div>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Phase Progress</h3>
<p><strong>Total Steps:</strong> {{phase.totalSteps}}</p>
<p><strong>Completed Steps:</strong> {{phase.completedSteps}}</p>
<p><strong>Total Tasks:</strong> {{phase.totalTasks}}</p>
<p><strong>Completed Tasks:</strong> {{phase.completedTasks}}</p>
<p><strong>Overall Progress:</strong> {{phase.progressPercent}}%</p>
</div>

<p>View the phase at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "phase", "project", "projectUrl", "changedBy"]', true, true, false, true, false, '{map_phase_status_changed}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(7, 'MAP Step Assigned', 'map_step_assigned', 'Notification sent when a MAP step is assigned to a user', 'MAP', 1, 'notification', '{{assignedUserEmail}}', NULL, NULL, '[MAP] {{step.name}} assigned in {{project.name}}', NULL, 'Hello {{assignedUser.firstName}} {{assignedUser.lastName}},

You have been assigned to a new MAP step in the project "{{project.name}}".

Step Details:
- Step: {{step.name}}
- Description: {{step.description}}
- Phase: {{phase.name}}
- Start Date: {{step.startDate}}
- Due Date: {{step.dueDate}}
- Status: {{step.status}}
- Total Tasks: {{step.totalTasks}}
- Estimated Hours: {{step.estimatedHours}}

You can view this step and its tasks at: {{projectUrl}}

Please review the step details and begin work on the associated tasks.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>New MAP Step Assignment</h2>
<p>Hello {{assignedUser.firstName}} {{assignedUser.lastName}},</p>
<p>You have been assigned to a new MAP step in the project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Step Details</h3>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Description:</strong> {{step.description}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Start Date:</strong> {{step.startDate}}</p>
<p><strong>Due Date:</strong> {{step.dueDate}}</p>
<p><strong>Status:</strong> {{step.status}}</p>
<p><strong>Total Tasks:</strong> {{step.totalTasks}}</p>
<p><strong>Estimated Hours:</strong> {{step.estimatedHours}}</p>
</div>

<p>You can view this step and its tasks at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Please review the step details and begin work on the associated tasks.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["assignedUser", "step", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_step_assigned}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(8, 'MAP Step Completed', 'map_step_completed', 'Notification sent when a MAP step is completed', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] Step Complete: {{step.name}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

Great news! The MAP step "{{step.name}}" has been completed in project "{{project.name}}".

Step Summary:
- Step: {{step.name}}
- Phase: {{phase.name}}
- Completed Date: {{step.completedDate}}
- Total Tasks: {{step.totalTasks}}
- Completed Tasks: {{step.completedTasks}}
- Actual Hours: {{step.actualHours}}
- Progress: 100%

View the project at: {{projectUrl}}

Congratulations on completing this step!

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Step Completed!</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>Great news! The MAP step "<strong>{{step.name}}</strong>" has been completed in project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f0fdf4; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #10b981;">
<h3 style="margin-top: 0; color: #047857;">Step Summary</h3>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Completed Date:</strong> {{step.completedDate}}</p>
<p><strong>Total Tasks:</strong> {{step.totalTasks}}</p>
<p><strong>Completed Tasks:</strong> {{step.completedTasks}}</p>
<p><strong>Actual Hours:</strong> {{step.actualHours}}</p>
<p><strong>Progress:</strong> 100%</p>
</div>

<p>View the project at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Congratulations on completing this step!</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "step", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_step_completed}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(9, 'MAP Step Due Soon', 'map_step_due_soon', 'Notification sent when a MAP step is approaching its due date', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] Due Soon: {{step.name}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

This is a reminder that the MAP step "{{step.name}}" in project "{{project.name}}" is approaching its due date.

Step Details:
- Step: {{step.name}}
- Phase: {{phase.name}}
- Due Date: {{step.dueDate}}
- Days Remaining: {{step.daysRemaining}}
- Current Status: {{step.status}}
- Current Progress: {{step.progressPercent}}%
- Remaining Tasks: {{step.remainingTasks}}
- Hours Spent: {{step.hoursSpent}}

You can view the step and update progress at: {{projectUrl}}

Please ensure all tasks are on track for timely completion.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Step Due Soon</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>This is a reminder that the MAP step "<strong>{{step.name}}</strong>" in project "<strong>{{project.name}}</strong>" is approaching its due date.</p>

<div style="background-color: #fef3c7; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #f59e0b;">
<h3 style="margin-top: 0; color: #b45309;">Step Details</h3>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Due Date:</strong> {{step.dueDate}}</p>
<p><strong>Days Remaining:</strong> {{step.daysRemaining}}</p>
<p><strong>Current Status:</strong> {{step.status}}</p>
<p><strong>Current Progress:</strong> {{step.progressPercent}}%</p>
<p><strong>Remaining Tasks:</strong> {{step.remainingTasks}}</p>
<p><strong>Hours Spent:</strong> {{step.hoursSpent}}</p>
</div>

<p>You can view the step and update progress at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Please ensure all tasks are on track for timely completion.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "step", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_step_due_soon}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(10, 'MAP Step Status Changed', 'map_step_status_changed', 'Notification sent when a MAP step status is updated', 'MAP', 1, 'notification', '{{projectTeamEmails}}', NULL, NULL, '[MAP] {{step.name}} → {{step.newStatus}} ({{project.name}})', NULL, 'Hello {{recipientUser.firstName}} {{recipientUser.lastName}},

The status of MAP step "{{step.name}}" in project "{{project.name}}" has been updated.

Status Change:
- Step: {{step.name}}
- Phase: {{phase.name}}
- Previous Status: {{step.oldStatus}}
- New Status: {{step.newStatus}}
- Changed By: {{changedBy.firstName}} {{changedBy.lastName}}
- Changed At: {{step.changedAt}}

Step Progress:
- Total Tasks: {{step.totalTasks}}
- Completed Tasks: {{step.completedTasks}}
- Overall Progress: {{step.progressPercent}}%
- Hours Spent: {{step.hoursSpent}}

View the step at: {{projectUrl}}

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Step Status Updated</h2>
<p>Hello {{recipientUser.firstName}} {{recipientUser.lastName}},</p>
<p>The status of MAP step "<strong>{{step.name}}</strong>" in project "<strong>{{project.name}}</strong>" has been updated.</p>

<div style="background-color: #eff6ff; padding: 20px; border-radius: 5px; margin: 20px 0; border-left: 4px solid #3b82f6;">
<h3 style="margin-top: 0; color: #1e40af;">Status Change</h3>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Previous Status:</strong> <span style="color: #6b7280;">{{step.oldStatus}}</span></p>
<p><strong>New Status:</strong> <span style="color: #059669; font-weight: bold;">{{step.newStatus}}</span></p>
<p><strong>Changed By:</strong> {{changedBy.firstName}} {{changedBy.lastName}}</p>
<p><strong>Changed At:</strong> {{step.changedAt}}</p>
</div>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Step Progress</h3>
<p><strong>Total Tasks:</strong> {{step.totalTasks}}</p>
<p><strong>Completed Tasks:</strong> {{step.completedTasks}}</p>
<p><strong>Overall Progress:</strong> {{step.progressPercent}}%</p>
<p><strong>Hours Spent:</strong> {{step.hoursSpent}}</p>
</div>

<p>View the step at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["recipientUser", "step", "phase", "project", "projectUrl", "changedBy"]', true, true, false, true, false, '{map_step_status_changed}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(11, 'MAP Task Assigned', 'map_task_assigned', 'Notification sent when a MAP task is assigned to a user', 'MAP', 1, 'notification', '{{assignedUserEmail}}', '', '', '[MAP] {{task.title}} assigned in {{project.name}}', NULL, 'Hello {{assignedUser.firstName}} {{assignedUser.lastName}},

You have been assigned a new MAP task in the project "{{project.name}}".

Task Details:
- Task: {{task.title}}
- Description: {{task.description}}
- Due Date: {{task.dueDate}}
- Step: {{step.name}}
- Phase: {{phase.name}}
- Status: {{task.status}}

You can view and update this task at: {{projectUrl}}

Please review the task details and update the status as you make progress.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>New MAP Task Assignment</h2>
<p>Hello {{assignedUser.firstName}} {{assignedUser.lastName}},</p>
<p>You have been assigned a new MAP task in the project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Task Details</h3>
<p><strong>Task:</strong> {{task.title}}</p>
<p><strong>Description:</strong> {{task.description}}</p>
<p><strong>Due Date:</strong> {{task.dueDate}}</p>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Status:</strong> {{task.status}}</p>
</div>

<p>You can view and update this task at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>Please review the task details and update the status as you make progress.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["assignedUser", "task", "step", "phase", "project", "projectUrl"]', true, true, false, true, false, '{map_task_assigned}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(12, 'MAP Task Completed', 'map_task_completed', 'Notification sent when a MAP task is completed', 'MAP', 1, 'notification', '{{projectStakeholdersEmails}}', NULL, NULL, '[MAP] Completed: {{task.title}} ({{project.name}})', NULL, 'MAP Task Completed

Great news! A MAP task has been completed in project "{{project.name}}".

Task Details:
- Task: {{task.title}}
- Description: {{task.description}}
- Completed By: {{completedBy.firstName}} {{completedBy.lastName}}
- Completed At: {{completedAt}}
- Step: {{step.name}}
- Phase: {{phase.name}}

Step Progress: {{step.completedTasks}} of {{step.totalTasks}} tasks completed ({{step.progressPercentage}}%)
Phase Progress: {{phase.completedSteps}} of {{phase.totalSteps}} steps completed ({{phase.progressPercentage}}%)

View project details: {{projectUrl}}

CriteriaIQ Technical Validation Team', '<h2>MAP Task Completed</h2>
<div style="background-color: #d4edda; border: 1px solid #c3e6cb; color: #155724; padding: 15px; border-radius: 5px; margin: 20px 0;">
<strong>🎉 Great news!</strong> A MAP task has been completed in project "{{project.name}}".
</div>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Task Details</h3>
<p><strong>Task:</strong> {{task.title}}</p>
<p><strong>Description:</strong> {{task.description}}</p>
<p><strong>Completed By:</strong> {{completedBy.firstName}} {{completedBy.lastName}}</p>
<p><strong>Completed At:</strong> {{completedAt}}</p>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
</div>

<div style="background-color: #e1f5fe; padding: 15px; border-radius: 5px; margin: 20px 0;">
<h4 style="margin-top: 0; color: #01579b;">Progress Update</h4>
<p><strong>Step Progress:</strong> {{step.completedTasks}} of {{step.totalTasks}} tasks completed ({{step.progressPercentage}}%)</p>
<p><strong>Phase Progress:</strong> {{phase.completedSteps}} of {{phase.totalSteps}} steps completed ({{phase.progressPercentage}}%)</p>
</div>

<p>View project details: <a href="{{projectUrl}}">{{projectUrl}}</a></p>

<p>CriteriaIQ Technical Validation Team</p>', '["task", "step", "phase", "project", "completedBy", "completedAt", "projectUrl"]', true, true, false, true, false, '{map_task_completed}', 'internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(13, 'MAP Task Due Soon', 'map_task_due_soon', 'Notification sent when a MAP task is due soon', 'MAP', 1, 'notification', '{{assignedUserEmail}}', '{{projectManagerEmail}}', NULL, '[MAP] Due soon: {{task.title}} ({{project.name}})', NULL, 'MAP Task Due Soon Reminder

Hello {{assignedUser.firstName}} {{assignedUser.lastName}},

This is a friendly reminder that one of your MAP tasks is due soon.

Task Details:
- Task: {{task.title}}
- Description: {{task.description}}
- Due Date: {{task.dueDate}}
- Current Status: {{task.status}}
- Step: {{step.name}}
- Phase: {{phase.name}}
- Days Until Due: {{daysUntilDue}}

Please review the task and update its status if needed: {{projectUrl}}

If you need assistance or an extension, please contact your project manager.

Best regards,
CriteriaIQ Technical Validation Team', '<h2>MAP Task Due Soon Reminder</h2>
<p>Hello {{assignedUser.firstName}} {{assignedUser.lastName}},</p>
<p>This is a friendly reminder that one of your MAP tasks is due soon.</p>

<div style="background-color: #fef3c7; border: 1px solid #f59e0b; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #92400e;">Task Details</h3>
<p><strong>Task:</strong> {{task.title}}</p>
<p><strong>Description:</strong> {{task.description}}</p>
<p><strong>Due Date:</strong> <span style="color: #dc2626;">{{task.dueDate}}</span></p>
<p><strong>Current Status:</strong> {{task.status}}</p>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
<p><strong>Days Until Due:</strong> <span style="color: #dc2626; font-weight: bold;">{{daysUntilDue}}</span></p>
</div>

<p>Please review the task and update its status if needed: <a href="{{projectUrl}}">{{projectUrl}}</a></p>
<p>If you need assistance or an extension, please contact your project manager.</p>

<p>Best regards,<br>
CriteriaIQ Technical Validation Team</p>', '["assignedUser", "task", "step", "phase", "project", "daysUntilDue", "projectUrl"]', true, true, false, true, false, '{map_task_due_soon}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(14, 'MAP Task Status Changed', 'map_task_status_changed', 'Notification sent when a MAP task status changes', 'MAP', 1, 'notification', '{{projectStakeholdersEmails}}', NULL, NULL, '[MAP] {{task.title}} → {{task.status}} ({{project.name}})', NULL, 'MAP Task Status Update

The status of a MAP task has been updated in project "{{project.name}}".

Task Details:
- Task: {{task.title}}
- Previous Status: {{task.previousStatus}}
- New Status: {{task.status}}
- Updated By: {{updatedBy.firstName}} {{updatedBy.lastName}}
- Updated At: {{updatedAt}}
- Step: {{step.name}}
- Phase: {{phase.name}}

You can view the project details at: {{projectUrl}}

CriteriaIQ Technical Validation Team', '<h2>MAP Task Status Update</h2>
<p>The status of a MAP task has been updated in project "<strong>{{project.name}}</strong>".</p>

<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Task Details</h3>
<p><strong>Task:</strong> {{task.title}}</p>
<p><strong>Previous Status:</strong> <span style="color: #dc2626;">{{task.previousStatus}}</span></p>
<p><strong>New Status:</strong> <span style="color: #059669;">{{task.status}}</span></p>
<p><strong>Updated By:</strong> {{updatedBy.firstName}} {{updatedBy.lastName}}</p>
<p><strong>Updated At:</strong> {{updatedAt}}</p>
<p><strong>Step:</strong> {{step.name}}</p>
<p><strong>Phase:</strong> {{phase.name}}</p>
</div>

<p>You can view the project details at: <a href="{{projectUrl}}">{{projectUrl}}</a></p>

<p>CriteriaIQ Technical Validation Team</p>', '["task", "step", "phase", "project", "updatedBy", "updatedAt", "projectUrl"]', true, true, false, true, false, '{map_task_status_changed}', 'internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(15, 'Password Reset Email', 'password_reset', 'Sent when a user requests to reset their password', 'Authentication', 1, 'notification', NULL, NULL, NULL, 'Password Reset - Technical Validation Project Manager', '<h2>Password Reset Request</h2>
<p>Hello,</p>
<p>You have requested to reset your password for your CriteriaIQ Technical Validation Project Manager account.</p>
<p><a style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;" href="{{resetUrl}}">Reset Password</a></p>
<p>If the button does not work, you can copy and paste this link into your browser:</p>
<p><a href="{{resetUrl}}">{{resetUrl}}</a></p>
<p><strong>Note:</strong> This link will expire in 1 hour for security reasons.</p>
<p>If you did not request this password reset, please ignore this email.</p>', 'Technical Validation Project Manager - Password Reset

Hello,

You have requested to reset your password for your Technical Validation Project Manager account.

Please visit the following link to reset your password:
{{resetUrl}}

Note: This link will expire in 1 hour for security reasons.

If you did not request this password reset, please ignore this email.

Technical Validation Project Manager
Data Security that Starts with Identity™', '<h2>Password Reset Request</h2>
<p>Hello,</p>
<p>You have requested to reset your password for your CriteriaIQ Technical Validation Project Manager account.</p>
<a href="{{resetUrl}}" style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;">Reset Password</a>
<p>If the button does not work, you can copy and paste this link into your browser:</p>
<p><a href="{{resetUrl}}">{{resetUrl}}</a></p>
<p><strong>Note:</strong> This link will expire in 1 hour for security reasons.</p>
<p>If you did not request this password reset, please ignore this email.</p>', '["{{resetUrl}}"]', true, true, false, true, false, '{password_reset_requested}', '{},internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(16, 'Project Assignment Notification', 'project_assigned', 'Sent when a user is assigned to a project', 'Project Notifications', 1, 'notification', NULL, NULL, NULL, 'You have been assigned to project: {{projectName}}', NULL, 'Project Assignment Notification

Hello {{userName}},

You have been assigned to a new project in Technical Validation Project Manager.

Project Details:
- Project Name: {{projectName}}
- Customer: {{customerName}}
- Your Role: {{userRole}}
- Project Status: {{projectStatus}}
- Start Date: {{startDate}}

You can access the project details at: {{projectUrl}}

Please review the project requirements and contact your team lead if you have any questions.

Best regards,
Technical Validation Project Manager Team', '<div style="background-color: #e1f5fe; border: 1px solid #01579b; color: #01579b; padding: 15px; border-radius: 5px; margin: 20px 0;">
<strong>📋 You have been assigned to a new project!</strong>
</div>
<h2>New Project Assignment</h2>
<p>Hello {{userName}},</p>
<p>You have been assigned to a new project in CriteriaIQ Technical Validation Project Manager.</p>
<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Project Details:</h3>
<ul style="margin: 0; padding-left: 20px;">
<li><strong>Project Name:</strong> {{projectName}}</li>
<li><strong>Customer:</strong> {{customerName}}</li>
<li><strong>Your Role:</strong> {{userRole}}</li>
<li><strong>Project Status:</strong> <span style="background-color: #e3f2fd; padding: 2px 8px; border-radius: 3px;">{{projectStatus}}</span></li>
<li><strong>Start Date:</strong> {{startDate}}</li>
</ul>
</div>
<p>You can access the project details using the link below:</p>
<a href="{{projectUrl}}" style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;">View Project</a>
<p>Please review the project requirements and contact your team lead if you have any questions.</p>', '["{{userName}}", "{{projectName}}", "{{customerName}}", "{{userRole}}", "{{projectStatus}}", "{{startDate}}", "{{projectUrl}}"]', true, true, false, true, false, '{user_assigned_to_project}', 'team_member,internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(17, 'Project Status Update', 'project_status_update', 'Sent when project status changes', 'Project Notifications', 1, 'project_update', NULL, NULL, NULL, 'Project Status Update: {{projectName}}', NULL, 'Project Status Update

Hello {{userName}},

The status of project "{{projectName}}" has been updated.

Project Details:
- Project: {{projectName}}
- Customer: {{customerName}}
- New Status: {{projectStatus}}
- Primary Engineer: {{primaryEngineer}}

You can view the project details at: {{projectUrl}}

Best regards,
Technical Validation Project Manager Team', '<h2>Project Status Update</h2>
<p>Hello {{userName}},</p>
<p>The status of project "{{projectName}}" has been updated.</p>
<div style="background-color: #f8f9fa; padding: 20px; border-radius: 5px; margin: 20px 0;">
<h3 style="margin-top: 0; color: #1e3a8a;">Project Details:</h3>
<ul style="margin: 0; padding-left: 20px;">
<li><strong>Project:</strong> {{projectName}}</li>
<li><strong>Customer:</strong> {{customerName}}</li>
<li><strong>New Status:</strong> <span style="background-color: #e3f2fd; padding: 2px 8px; border-radius: 3px;">{{projectStatus}}</span></li>
<li><strong>Primary Engineer:</strong> {{primaryEngineer}}</li>
</ul>
</div>
<p>You can view the project details using the link below:</p>
<a href="{{projectUrl}}" style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;">View Project</a>', '["{{projectName}}", "{{customerName}}", "{{projectStatus}}", "{{primaryEngineer}}", "{{userName}}", "{{projectUrl}}"]', true, true, false, true, false, '{project_status_changed}', 'team_member,internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(18, 'System Announcement', 'system_announcement_default', 'Default email template for system announcements. Includes severity-colored header, announcement content, and schedule information. Variables: {{title}}, {{content}}, {{severity}}, {{startDate}}, {{endDate}}, {{severityStyle}}', 'System Alerts', 1, 'notification', NULL, NULL, NULL, '{{severity}} Announcement: {{title}}', '<div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
<div style="padding: 20px; border-radius: 8px; margin-bottom: 20px;">
<h2 style="margin: 0 0 8px 0; color: inherit;">{{title}}</h2>
<span style="font-size: 12px; opacity: 0.9;">{{severity}} Announcement</span></div>
<div style="padding: 0 20px;">{{content}}</div>
<div style="margin-top: 24px; padding: 16px 20px; background-color: #f5f5f5; border-radius: 8px;">
<p style="margin: 0; font-size: 13px; color: #666;"><strong>Effective:</strong> {{startDate}} {{#if endDate}}- {{endDate}}{{/if}}</p>
</div>
<p style="margin-top: 24px; padding: 0 20px; color: #999; font-size: 12px;">This is an automated system announcement from CriteriaIQ Technical Validation.</p>
</div>', NULL, '<div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
  <div style="padding: 20px; border-radius: 8px; margin-bottom: 20px; {{severityStyle}}">
    <h2 style="margin: 0 0 8px 0; color: inherit;">{{title}}</h2>
    <span style="font-size: 12px; opacity: 0.9;">{{severity}} Announcement</span>
  </div>
  <div style="padding: 0 20px;">
    {{content}}
  </div>
  <div style="margin-top: 24px; padding: 16px 20px; background-color: #f5f5f5; border-radius: 8px;">
    <p style="margin: 0; font-size: 13px; color: #666;">
      <strong>Effective:</strong> {{startDate}} {{#if endDate}}- {{endDate}}{{/if}}
    </p>
  </div>
  <p style="margin-top: 24px; padding: 0 20px; color: #999; font-size: 12px;">
    This is an automated system announcement from CriteriaIQ Technical Validation.
  </p>
</div>', '[]', true, true, false, true, false, '{}', 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(19, 'Welcome Email', 'welcome', 'Sent to new users upon account creation', 'Authentication', 1, 'welcome', '', '', '', 'Welcome to CriteriaIQ Technical Validation', '<p>Hello {{firstName}} {{lastName}},</p>
<p>Welcome to CriteriaIQ Technical Validation! Your account has been created with the following details:</p>
<div style="background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin: 15px 0;">
<ul style="margin: 0; padding-left: 20px;">
<li><strong>Email:</strong> {{userEmail}}</li>
<li><strong>Role:</strong> {{userRole}}</li>
</ul>
</div>
<p>You can now access the platform using the link below:</p>
<p><a style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;" href="{{dashboardUrl}}">Access Platform</a></p>
<p>If you have any questions or need assistance, please contact your administrator.</p>', 'Hello {{firstName}} {{lastName}},

Welcome to CriteriaIQ Technical Validation! Your account has been created with the following details:

Email: {{userEmail}}
Role: {{userRole}}

You can now access the platform at: {{dashboardUrl}}

If you have any questions or need assistance, please contact your administrator.

Technical Validation Project Manager
Data Security that Starts with Identity™', '<p>Hello {{firstName}} {{lastName}},</p>
<p>Welcome to CriteriaIQ Technical Validation! Your account has been created with the following details:</p>
<div style="background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin: 15px 0;">
<ul style="margin: 0; padding-left: 20px;">
<li><strong>Email:</strong> {{userEmail}}</li>
<li><strong>Role:</strong> {{userRole}}</li>
</ul>
</div>
<p>You can now access the platform using the link below:</p>
<a href="{{dashboardUrl}}" style="display: inline-block; background-color: #0f3796; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; margin: 20px 0;">Access Platform</a>
<p>If you have any questions or need assistance, please contact your administrator.</p>', '["{{firstName}}", "{{lastName}}", "{{userEmail}}", "{{userRole}}", "{{dashboardUrl}}"]', true, true, false, true, false, '{user_registered}', 'user,internal,external', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(20, 'Generic Configuration Test', 'generic_configuration_test', 'Sent when an administrator uses the ''Test Email'' button in Email Configuration to verify the email transport is working correctly. Uses the default email design.', 'System Alerts', 1, 'configuration_test', '', '', '', '[TEST] CriteriaIQ Email Configuration Test', '<p>This is a test email from <strong>CriteriaIQ</strong> to verify your email configuration is working correctly.</p>', 'This is a test email from CriteriaIQ to verify your email configuration is working correctly.', NULL, '[]', true, true, false, false, false, NULL, 'internal', NULL, NULL, '2026-12-31 16:36:20.930249', '2026-12-31 16:36:20.930249'),
	(21, '[demo] Validation kickoff', 'demo_tpl_1798734982784_0_K88Pmm', 'Sent to the customer team when a validation starts.', 'demo', NULL, 'general', NULL, NULL, NULL, '[demo] Kickoff: your technical validation starts this week', 'Hello,

Thank you for making time for the technical validation. Attached are the agreed success criteria and the plan for the next few weeks. Our first working session covers environment setup and access.

Please reply with anyone else who should join the weekly sessions.', NULL, NULL, NULL, true, false, true, true, false, NULL, 'individual', 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.784981', '2026-12-31 16:36:22.784981'),
	(22, '[demo] Weekly validation status', 'demo_tpl_1798734982784_1_wgGe5b', 'Weekly summary of criteria met, open tasks and risks.', 'demo', NULL, 'general', NULL, NULL, NULL, '[demo] Weekly status: technical validation', 'Hello,

Here is this week''s status: criteria met so far, tasks due next week, and any risks we need your help with. The full detail is on the shared project page.

See you at the next working session.', NULL, NULL, NULL, true, false, true, true, false, NULL, 'individual', 'db-test-admin', 'db-test-admin', '2026-12-31 16:36:22.784981', '2026-12-31 16:36:22.784981');


--
-- Data for Name: email_triggers; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: end_date_flags; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: evaluation_request_products; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: evaluation_requests; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.evaluation_requests VALUES
	(1, 'demo-staff-sales', 1, '2027-01-02 17:24:37.714', '2027-02-24 20:51:43.154', 'Failed the last access-review audit; manual certifications take six weeks each quarter.', 'External audit next quarter; the board wants the findings closed first.', 'open', '2026-12-31 16:36:22.519297', '2026-12-31 16:36:22.519297');


--
-- Data for Name: expected_outcomes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.expected_outcomes VALUES
	(1, 'Provisioning completes within 1 hour of the HR hire event', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.407807', NULL),
	(2, 'Every account disabled within 15 minutes of termination', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.417752', NULL),
	(3, 'Managers certify access in the product; completion above 95%', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.423702', NULL),
	(4, 'Evidence export for the top 10 controls in under 10 minutes', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.427066', NULL),
	(5, 'Conflicting requests are blocked or routed for approval', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.430797', NULL),
	(6, 'Orphaned account count reduced by 90% in the pilot scope', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.433621', NULL),
	(7, '100% of privileged accounts have a named owner', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.444168', NULL),
	(8, 'Rotation completes within 5 minutes of check-in', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.447465', NULL),
	(9, 'Recordings searchable by user, host and command', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.450802', NULL),
	(10, 'Elevation granted in under 5 minutes and removed on expiry', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.454296', NULL),
	(11, 'Standing admin group members reduced by 80% in the pilot scope', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.45709', NULL),
	(12, 'Top 50 risky identities listed with the reason for each', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.463807', NULL),
	(13, 'New high-risk entitlements alert the owner within 1 hour', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.470193', NULL),
	(14, 'Full sync of 50,000 identities in under 30 minutes', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.473534', NULL),
	(15, 'Access changes visible in the SIEM within 5 minutes', NULL, false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.476701', NULL);


--
-- Data for Name: flight_deck_configs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: flight_deck_tips; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: holiday_calendars; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: holiday_dates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: hubspot_connection; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: hubspot_owners; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: impactiq_connection; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: industries; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: industry_compliance_regulations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: infrastructure_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.infrastructure_profiles VALUES
	(1, 1, 'Discovery call', true, '{"cloud_saas_posture": {"cloud_providers": ["gcp"], "region_restrictions": ["EU only"], "tenant_model_preference": "single_tenant"}, "identity_directory": {"ad_users": 18500, "idp_primary": "okta", "mfa_methods": ["push", "totp"], "pam_tooling": [], "ad_forest_count": 3, "directory_types": ["ad_ds", "ldap"], "privileged_access_model": "Shared admin accounts in the server team; named admin accounts for domain admins only.", "identity_source_of_truth": "hris"}, "network_connectivity": {"egress_model": "allowlist_only", "proxy_in_use": true}, "storage_file_systems": {"dfs_in_use": true, "m365_in_scope": true, "db_hosting_model": "hybrid", "primary_db_engine": "sqlserver", "data_stores_in_scope": ["windows_file_shares", "sharepoint"], "file_shares_in_scope": true, "sensitive_data_types": ["pii", "financial"], "object_storage_in_scope": true, "estimated_data_volume_tb": 391, "permissions_risk_pattern": "over_permissive", "top_priority_repositories": ["Finance share", "HR SharePoint site"], "classification_already_exists": true}, "application_landscape": {"hris_system": "Workday", "itsm_platform": "servicenow", "critical_saas_apps": ["Salesforce", "ServiceNow", "Slack"], "m365_adoption_level": "some", "integration_preference": "agent_connector", "automation_tool_standard": "powershell", "secrets_management_standard": "key_vault"}, "security_architecture": {"siem_platform": "qradar", "soar_platform": "none", "vuln_mgmt_tool": "tenable", "log_retention_days": 90, "incident_ticketing_flow": "manual", "mfa_for_privileged_access": true, "immutable_logging_required": false, "security_data_sensitivity_constraints": "high", "privileged_session_monitoring_required": false}, "endpoint_server_platforms": {"edr_platform": ["CrowdStrike Falcon"], "agent_allowed": true, "server_os_mix": "mixed", "endpoint_count": 22200, "endpoint_os_mix": "mixed", "endpoint_mgmt_tool": "intune", "remote_workforce_ratio": "high", "local_admin_rights_model": "few", "exfiltration_channels_of_concern": ["email", "web_upload"], "removable_media_control_required": false}, "operations_service_management": {"monitoring_tool": "scom", "maintenance_window": "Saturdays 22:00–02:00 local time", "environments_present": ["dev", "test", "prod"], "change_mgmt_lead_time_days": 10}}', 'demo-staff-sales', '2026-12-31 16:36:22.774409', '2026-12-31 16:36:22.774409'),
	(2, 2, 'Discovery call', true, '{"cloud_saas_posture": {"cloud_providers": ["azure"], "region_restrictions": [], "tenant_model_preference": "either"}, "identity_directory": {"ad_users": 12500, "idp_primary": "okta", "mfa_methods": ["totp", "fido2"], "pam_tooling": [], "ad_forest_count": 3, "directory_types": ["ad_ds", "ldap"], "privileged_access_model": "Shared admin accounts in the server team; named admin accounts for domain admins only.", "identity_source_of_truth": "hris"}, "network_connectivity": {"egress_model": "default_deny", "proxy_in_use": true}, "storage_file_systems": {"dfs_in_use": false, "m365_in_scope": true, "db_hosting_model": "cloud_managed", "primary_db_engine": "sqlserver", "data_stores_in_scope": ["windows_file_shares", "onedrive", "s3"], "file_shares_in_scope": true, "sensitive_data_types": ["financial", "credentials"], "object_storage_in_scope": false, "estimated_data_volume_tb": 139, "permissions_risk_pattern": "over_permissive", "top_priority_repositories": ["Finance share", "HR SharePoint site"], "classification_already_exists": false}, "application_landscape": {"hris_system": "Workday", "itsm_platform": "servicenow", "critical_saas_apps": ["Salesforce", "ServiceNow", "Slack"], "m365_adoption_level": "some", "integration_preference": "agent_connector", "automation_tool_standard": "terraform", "secrets_management_standard": "aws_secrets"}, "security_architecture": {"siem_platform": "splunk", "soar_platform": "none", "vuln_mgmt_tool": "tenable", "log_retention_days": 365, "incident_ticketing_flow": "manual", "mfa_for_privileged_access": true, "immutable_logging_required": true, "security_data_sensitivity_constraints": "medium", "privileged_session_monitoring_required": true}, "endpoint_server_platforms": {"edr_platform": ["SentinelOne"], "agent_allowed": true, "server_os_mix": "mixed", "endpoint_count": 15000, "endpoint_os_mix": "mac_heavy", "endpoint_mgmt_tool": "mecm", "remote_workforce_ratio": "high", "local_admin_rights_model": "few", "exfiltration_channels_of_concern": ["usb", "email", "web_upload"], "removable_media_control_required": false}, "operations_service_management": {"monitoring_tool": "scom", "maintenance_window": "Saturdays 22:00–02:00 local time", "environments_present": ["dev", "test", "prod"], "change_mgmt_lead_time_days": 10}}', 'demo-staff-sales', '2026-12-31 16:36:22.776306', '2026-12-31 16:36:22.776306');


--
-- Data for Name: job_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: job_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: journey_stages; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.journey_stages VALUES
	(1, 'Plan', 'We agree the scope, the people and the success criteria before any build starts.', 'Search', '#1e40af', 0, false, '2026-12-31 16:36:20.917399', '2026-12-31 16:36:20.917399'),
	(2, 'Build', 'We install and configure the solution in your test environment.', 'Hammer', '#0891b2', 1, true, '2026-12-31 16:36:20.917399', '2026-12-31 16:36:20.917399'),
	(3, 'Validate', 'We run the agreed tests and record each result against its success criterion.', 'FlaskConical', '#d97706', 2, false, '2026-12-31 16:36:20.917399', '2026-12-31 16:36:20.917399'),
	(4, 'Decide', 'We present the results against the criteria you agreed and you decide.', 'Scale', '#7c3aed', 3, false, '2026-12-31 16:36:20.917399', '2026-12-31 16:36:20.917399'),
	(5, 'Handoff', 'We introduce your implementation team and hand over everything we learned.', 'Handshake', '#15803d', 4, false, '2026-12-31 16:36:20.917399', '2026-12-31 16:36:20.917399');


--
-- Data for Name: kanban_audit_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: links; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.links VALUES
	(1, 'Identity Governance Documentation', 'Product documentation for Identity Governance.', 'Documentation', 'https://example.com/demo/docs/iga', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(2, 'Identity Governance Admin Tutorial', 'Step-by-step setup walkthrough for Identity Governance.', 'Tutorial', 'https://example.com/demo/tutorials/iga', '{1}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(3, 'Privileged Access Management Documentation', 'Product documentation for Privileged Access Management.', 'Documentation', 'https://example.com/demo/docs/pam', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(4, 'Privileged Access Management Admin Tutorial', 'Step-by-step setup walkthrough for Privileged Access Management.', 'Tutorial', 'https://example.com/demo/tutorials/pam', '{2}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(5, 'Access Analytics Documentation', 'Product documentation for Access Analytics.', 'Documentation', 'https://example.com/demo/docs/aan', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(6, 'Access Analytics Admin Tutorial', 'Step-by-step setup walkthrough for Access Analytics.', 'Tutorial', 'https://example.com/demo/tutorials/aan', '{3}', '{}', 'Priya Natarajan (Demo)', 'demo-staff-specialist', NULL, NULL, true, true, '2026-09-02 16:36:22.632', '2026-09-02 16:36:22.632'),
	(7, 'Robel and Sons Shared Workspace', 'Shared folder for the Trial with Robel and Sons.', 'Portal', 'https://example.com/demo/workspace/1', '{3}', '{1}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', 1, NULL, true, true, '2026-12-31 16:36:22.74727', '2026-12-31 16:36:22.74727'),
	(8, 'Kickoff Recording', 'Recording of the Trial kickoff call.', 'Video', 'https://example.com/demo/recordings/1', '{3}', '{1}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', 1, NULL, true, true, '2026-12-31 16:36:22.74727', '2026-12-31 16:36:22.74727'),
	(9, 'Bruen - Pfannerstill Shared Workspace', 'Shared folder for the POV with Bruen - Pfannerstill.', 'Portal', 'https://example.com/demo/workspace/2', '{3,2}', '{2}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', 2, NULL, true, true, '2026-12-31 16:36:22.758072', '2026-12-31 16:36:22.758072'),
	(10, 'Kickoff Recording', 'Recording of the POV kickoff call.', 'Video', 'https://example.com/demo/recordings/2', '{3,2}', '{2}', 'Aisha Okafor (Demo)', 'demo-staff-se-2', 2, NULL, true, true, '2026-12-31 16:36:22.758072', '2026-12-31 16:36:22.758072');


--
-- Data for Name: map_assignment_overrides; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: map_automation_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: map_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: map_phases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_phases VALUES
	(1, 1, 'Access Analytics Validation', NULL, 0, 3, 'in_progress', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-09-07 00:00:00', '2027-01-08 00:00:00', NULL, false, true, '2026-12-31 16:36:22.55238', '2026-12-31 16:36:22.55238'),
	(2, 2, 'Kickoff and Discovery', NULL, 0, 1, 'in_progress', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-12-18 00:00:00', '2027-01-04 00:00:00', NULL, true, true, '2026-12-31 16:36:22.585961', '2026-12-31 16:36:22.585961'),
	(3, 2, 'Environment Setup', NULL, 1, 2, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-05 00:00:00', '2027-01-20 00:00:00', NULL, true, true, '2026-12-31 16:36:22.593294', '2026-12-31 16:36:22.593294'),
	(4, 2, 'Validation Testing', NULL, 2, 3, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-21 00:00:00', '2027-02-05 00:00:00', NULL, true, true, '2026-12-31 16:36:22.59837', '2026-12-31 16:36:22.59837'),
	(5, 2, 'Readout and Close', NULL, 3, 4, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-08 00:00:00', '2027-02-23 00:00:00', NULL, true, true, '2026-12-31 16:36:22.603102', '2026-12-31 16:36:22.603102'),
	(6, 2, 'Expansion', NULL, 4, 5, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-24 00:00:00', '2027-03-11 00:00:00', NULL, true, true, '2026-12-31 16:36:22.609407', '2026-12-31 16:36:22.609407');


--
-- Data for Name: map_steps; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_steps VALUES
	(1, 1, 1, 'Connect directories and three applications', NULL, 0, 'complete', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-09-07 00:00:00', '2026-09-30 00:00:00', '2026-09-30 00:00:00', false, true, '2026-12-31 16:36:22.554162', '2026-12-31 16:36:22.554162'),
	(2, 1, 1, 'Run the first full sync and check counts', NULL, 1, 'complete', 'N/A', NULL, 'demo-staff-specialist', NULL, NULL, '2026-10-01 00:00:00', '2026-10-26 00:00:00', '2026-10-26 00:00:00', false, true, '2026-12-31 16:36:22.554162', '2026-12-31 16:36:22.554162'),
	(3, 1, 1, 'Review the identity risk ranking', NULL, 2, 'complete', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-10-27 00:00:00', '2026-11-19 00:00:00', '2026-11-19 00:00:00', false, true, '2026-12-31 16:36:22.554162', '2026-12-31 16:36:22.554162'),
	(4, 1, 1, 'Connect the SIEM and trigger test events', NULL, 3, 'complete', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-11-20 00:00:00', '2026-12-15 00:00:00', '2026-12-15 00:00:00', false, true, '2026-12-31 16:36:22.554162', '2026-12-31 16:36:22.554162'),
	(5, 1, 1, 'Readout of results against the success criteria', NULL, 4, 'in_progress', 'N/A', NULL, 'demo-staff-specialist', NULL, NULL, '2026-12-16 00:00:00', '2027-01-08 00:00:00', NULL, false, true, '2026-12-31 16:36:22.554162', '2026-12-31 16:36:22.554162'),
	(6, 2, 2, 'Align on scope', NULL, 0, 'complete', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-12-18 00:00:00', '2026-12-25 00:00:00', '2026-12-25 00:00:00', true, true, '2026-12-31 16:36:22.587397', '2026-12-31 16:36:22.587397'),
	(7, 2, 2, 'Current-state review', NULL, 1, 'in_progress', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2026-12-28 00:00:00', '2027-01-04 00:00:00', NULL, true, true, '2026-12-31 16:36:22.591197', '2026-12-31 16:36:22.591197'),
	(8, 2, 3, 'Connect sources', NULL, 0, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-05 00:00:00', '2027-01-12 00:00:00', NULL, true, true, '2026-12-31 16:36:22.594141', '2026-12-31 16:36:22.594141'),
	(9, 2, 3, 'Configure policies', NULL, 1, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-13 00:00:00', '2027-01-20 00:00:00', NULL, true, true, '2026-12-31 16:36:22.596309', '2026-12-31 16:36:22.596309'),
	(10, 2, 4, 'Core use cases', NULL, 0, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-21 00:00:00', '2027-01-28 00:00:00', NULL, true, true, '2026-12-31 16:36:22.599353', '2026-12-31 16:36:22.599353'),
	(11, 2, 4, 'Compliance', NULL, 1, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-29 00:00:00', '2027-02-05 00:00:00', NULL, true, true, '2026-12-31 16:36:22.601338', '2026-12-31 16:36:22.601338'),
	(12, 2, 5, 'Results', NULL, 0, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-08 00:00:00', '2027-02-15 00:00:00', NULL, true, true, '2026-12-31 16:36:22.604171', '2026-12-31 16:36:22.604171'),
	(13, 2, 5, 'Decision', NULL, 1, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-16 00:00:00', '2027-02-23 00:00:00', NULL, true, true, '2026-12-31 16:36:22.606221', '2026-12-31 16:36:22.606221'),
	(14, 2, 6, 'Next use cases', NULL, 0, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-24 00:00:00', '2027-03-03 00:00:00', NULL, true, true, '2026-12-31 16:36:22.610465', '2026-12-31 16:36:22.610465'),
	(15, 2, 6, 'Measure value', NULL, 1, 'not_started', 'N/A', NULL, 'demo-staff-se-2', NULL, NULL, '2027-03-04 00:00:00', '2027-03-11 00:00:00', NULL, true, true, '2026-12-31 16:36:22.612261', '2026-12-31 16:36:22.612261');


--
-- Data for Name: map_task_criteria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_task_criteria VALUES
	(1, 2, 9, 5, '2026-12-31 16:36:22.615873'),
	(2, 2, 10, 6, '2026-12-31 16:36:22.615873'),
	(3, 2, 11, 7, '2026-12-31 16:36:22.615873'),
	(4, 2, 12, 8, '2026-12-31 16:36:22.615873'),
	(5, 2, 9, 9, '2026-12-31 16:36:22.615873'),
	(6, 2, 10, 10, '2026-12-31 16:36:22.615873');


--
-- Data for Name: map_tasks; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_tasks VALUES
	(1, 2, 2, 6, 'Kickoff call with stakeholders', NULL, 0, 'complete', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2026-12-18 00:00:00', '2026-12-22 00:00:00', '2026-12-22 00:00:00', true, NULL, true, '2026-12-31 16:36:22.58909', '2026-12-31 16:36:22.58909'),
	(2, 2, 2, 6, 'Confirm success criteria', NULL, 1, 'complete', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2026-12-23 00:00:00', '2026-12-25 00:00:00', '2026-12-25 00:00:00', true, NULL, true, '2026-12-31 16:36:22.58909', '2026-12-31 16:36:22.58909'),
	(3, 2, 2, 7, 'Inventory identity sources', NULL, 0, 'in_progress', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2026-12-28 00:00:00', '2026-12-30 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.592233', '2026-12-31 16:36:22.592233'),
	(4, 2, 2, 7, 'Map critical applications', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2026-12-31 00:00:00', '2027-01-04 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.592233', '2026-12-31 16:36:22.592233'),
	(5, 2, 3, 8, 'Connect Active Directory', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-05 00:00:00', '2027-01-07 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.59496', '2026-12-31 16:36:22.59496'),
	(6, 2, 3, 8, 'Connect HR system', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-08 00:00:00', '2027-01-12 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.59496', '2026-12-31 16:36:22.59496'),
	(7, 2, 3, 9, 'Joiner-mover-leaver rules', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-13 00:00:00', '2027-01-15 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.597356', '2026-12-31 16:36:22.597356'),
	(8, 2, 3, 9, 'Role model draft', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-18 00:00:00', '2027-01-20 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.597356', '2026-12-31 16:36:22.597356'),
	(9, 2, 4, 10, 'Automated onboarding', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-01-21 00:00:00', '2027-01-25 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.600464', '2026-12-31 16:36:22.600464'),
	(10, 2, 4, 10, 'Automated offboarding', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-01-26 00:00:00', '2027-01-28 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.600464', '2026-12-31 16:36:22.600464'),
	(11, 2, 4, 11, 'Audit evidence export', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-01-29 00:00:00', '2027-02-02 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.602174', '2026-12-31 16:36:22.602174'),
	(12, 2, 4, 11, 'Policy violation detection', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-02-03 00:00:00', '2027-02-05 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.602174', '2026-12-31 16:36:22.602174'),
	(13, 2, 5, 12, 'Compile criteria results', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-02-08 00:00:00', '2027-02-10 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.605231', '2026-12-31 16:36:22.605231'),
	(14, 2, 5, 12, 'Business value summary', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-02-11 00:00:00', '2027-02-15 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.605231', '2026-12-31 16:36:22.605231'),
	(15, 2, 5, 13, 'Executive readout meeting', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-02-16 00:00:00', '2027-02-18 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.608362', '2026-12-31 16:36:22.608362'),
	(16, 2, 5, 13, 'Technical close sign-off', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-02-19 00:00:00', '2027-02-23 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.608362', '2026-12-31 16:36:22.608362'),
	(17, 2, 6, 14, 'Identify phase two scope', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-02-24 00:00:00', '2027-02-26 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.611453', '2026-12-31 16:36:22.611453'),
	(18, 2, 6, 14, 'Cloud entitlements review', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-specialist', NULL, NULL, '2027-03-01 00:00:00', '2027-03-03 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.611453', '2026-12-31 16:36:22.611453'),
	(19, 2, 6, 15, 'Hours saved report', NULL, 0, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-03-04 00:00:00', '2027-03-08 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.613069', '2026-12-31 16:36:22.613069'),
	(20, 2, 6, 15, 'Audit findings trend', NULL, 1, 'not_started', 'Internal', NULL, 'demo-staff-se-2', NULL, NULL, '2027-03-09 00:00:00', '2027-03-11 00:00:00', NULL, true, NULL, true, '2026-12-31 16:36:22.613069', '2026-12-31 16:36:22.613069');


--
-- Data for Name: map_template_applications; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_template_applications VALUES
	(1, 3, 1, '2026-08-31 16:36:22.52', 'replace', true),
	(2, 4, 2, '2026-12-10 16:36:22.575', 'replace', true);


--
-- Data for Name: map_template_phases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_template_phases VALUES
	(1, 1, 'phase_1', 'Identity Governance Validation', NULL, 0, 3, 0, false, 0, 7, true),
	(2, 2, 'phase_2', 'Privileged Access Validation', NULL, 0, 3, 0, false, 0, 7, true),
	(3, 3, 'phase_3', 'Access Analytics Validation', NULL, 0, 3, 0, false, 0, 7, true),
	(4, 4, 'phase_1_90rr', 'Kickoff and Discovery', 'Kickoff and Discovery for an identity governance validation.', 0, 1, 0, true, 0, 7, true),
	(5, 4, 'phase_2_Oavu', 'Environment Setup', 'Environment Setup for an identity governance validation.', 1, 2, 0, true, 0, 7, true),
	(6, 4, 'phase_3_lTsv', 'Validation Testing', 'Validation Testing for an identity governance validation.', 2, 3, 0, true, 0, 7, true),
	(7, 4, 'phase_4_inzX', 'Readout and Close', 'Readout and Close for an identity governance validation.', 3, 4, 0, true, 0, 7, true),
	(8, 4, 'phase_5_CYK9', 'Expansion', 'Expansion for an identity governance validation.', 4, 5, 0, true, 0, 7, true);


--
-- Data for Name: map_template_steps; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_template_steps VALUES
	(1, 1, 'phase_1', 'step_1', 'Connect the HR source and two target systems', NULL, 0, 0, 'not_started', 'N/A', false, 0, 4, true),
	(2, 1, 'phase_1', 'step_2', 'Run joiner, mover and leaver test cases', NULL, 1, 0, 'not_started', 'N/A', false, 4, 8, true),
	(3, 1, 'phase_1', 'step_3', 'Launch a pilot access review for two departments', NULL, 2, 0, 'not_started', 'N/A', false, 8, 12, true),
	(4, 1, 'phase_1', 'step_4', 'Load separation-of-duties rules and test a conflict', NULL, 3, 0, 'not_started', 'N/A', false, 12, 16, true),
	(5, 1, 'phase_1', 'step_5', 'Export audit evidence with the internal auditor', NULL, 4, 0, 'not_started', 'N/A', false, 16, 20, true),
	(6, 1, 'phase_1', 'step_6', 'Readout of results against the success criteria', NULL, 5, 0, 'not_started', 'N/A', false, 20, 24, true),
	(7, 2, 'phase_2', 'step_7', 'Discover privileged accounts on pilot servers', NULL, 0, 0, 'not_started', 'N/A', false, 0, 4, true),
	(8, 2, 'phase_2', 'step_8', 'Vault and rotate the discovered credentials', NULL, 1, 0, 'not_started', 'N/A', false, 4, 8, true),
	(9, 2, 'phase_2', 'step_9', 'Broker and record RDP and SSH sessions', NULL, 2, 0, 'not_started', 'N/A', false, 8, 12, true),
	(10, 2, 'phase_2', 'step_10', 'Set up just-in-time elevation with approval', NULL, 3, 0, 'not_started', 'N/A', false, 12, 16, true),
	(11, 2, 'phase_2', 'step_11', 'Review recordings with the security team', NULL, 4, 0, 'not_started', 'N/A', false, 16, 20, true),
	(12, 2, 'phase_2', 'step_12', 'Readout of results against the success criteria', NULL, 5, 0, 'not_started', 'N/A', false, 20, 24, true),
	(13, 3, 'phase_3', 'step_13', 'Connect directories and three applications', NULL, 0, 0, 'not_started', 'N/A', false, 0, 4, true),
	(14, 3, 'phase_3', 'step_14', 'Run the first full sync and check counts', NULL, 1, 0, 'not_started', 'N/A', false, 4, 8, true),
	(15, 3, 'phase_3', 'step_15', 'Review the identity risk ranking', NULL, 2, 0, 'not_started', 'N/A', false, 8, 12, true),
	(16, 3, 'phase_3', 'step_16', 'Connect the SIEM and trigger test events', NULL, 3, 0, 'not_started', 'N/A', false, 12, 16, true),
	(17, 3, 'phase_3', 'step_17', 'Readout of results against the success criteria', NULL, 4, 0, 'not_started', 'N/A', false, 16, 20, true),
	(18, 4, 'phase_1_90rr', 'step_1_1_4xZR', 'Align on scope', NULL, 0, 0, 'not_started', 'N/A', true, 0, 7, true),
	(19, 4, 'phase_1_90rr', 'step_1_2_hjK1', 'Current-state review', NULL, 1, 0, 'not_started', 'N/A', true, 0, 7, true),
	(20, 4, 'phase_2_Oavu', 'step_2_1_gjNp', 'Connect sources', NULL, 0, 0, 'not_started', 'N/A', true, 0, 7, true),
	(21, 4, 'phase_2_Oavu', 'step_2_2_GBiw', 'Configure policies', NULL, 1, 0, 'not_started', 'N/A', true, 0, 7, true),
	(22, 4, 'phase_3_lTsv', 'step_3_1_VRuC', 'Core use cases', NULL, 0, 0, 'not_started', 'N/A', true, 0, 7, true),
	(23, 4, 'phase_3_lTsv', 'step_3_2_D409', 'Compliance', NULL, 1, 0, 'not_started', 'N/A', true, 0, 7, true),
	(24, 4, 'phase_4_inzX', 'step_4_1_6oyo', 'Results', NULL, 0, 0, 'not_started', 'N/A', true, 0, 7, true),
	(25, 4, 'phase_4_inzX', 'step_4_2_gLIb', 'Decision', NULL, 1, 0, 'not_started', 'N/A', true, 0, 7, true),
	(26, 4, 'phase_5_CYK9', 'step_5_1_pRtT', 'Next use cases', NULL, 0, 0, 'not_started', 'N/A', true, 0, 7, true),
	(27, 4, 'phase_5_CYK9', 'step_5_2_WjnC', 'Measure value', NULL, 1, 0, 'not_started', 'N/A', true, 0, 7, true);


--
-- Data for Name: map_template_tasks; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_template_tasks VALUES
	(1, 4, 'phase_1_90rr', 'step_1_1_4xZR', 'Kickoff call with stakeholders', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(2, 4, 'phase_1_90rr', 'step_1_1_4xZR', 'Confirm success criteria', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(3, 4, 'phase_1_90rr', 'step_1_2_hjK1', 'Inventory identity sources', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(4, 4, 'phase_1_90rr', 'step_1_2_hjK1', 'Map critical applications', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(5, 4, 'phase_2_Oavu', 'step_2_1_gjNp', 'Connect Active Directory', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(6, 4, 'phase_2_Oavu', 'step_2_1_gjNp', 'Connect HR system', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(7, 4, 'phase_2_Oavu', 'step_2_2_GBiw', 'Joiner-mover-leaver rules', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(8, 4, 'phase_2_Oavu', 'step_2_2_GBiw', 'Role model draft', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(9, 4, 'phase_3_lTsv', 'step_3_1_VRuC', 'Automated onboarding', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(10, 4, 'phase_3_lTsv', 'step_3_1_VRuC', 'Automated offboarding', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(11, 4, 'phase_3_lTsv', 'step_3_2_D409', 'Audit evidence export', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(12, 4, 'phase_3_lTsv', 'step_3_2_D409', 'Policy violation detection', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(13, 4, 'phase_4_inzX', 'step_4_1_6oyo', 'Compile criteria results', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(14, 4, 'phase_4_inzX', 'step_4_1_6oyo', 'Business value summary', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(15, 4, 'phase_4_inzX', 'step_4_2_gLIb', 'Executive readout meeting', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(16, 4, 'phase_4_inzX', 'step_4_2_gLIb', 'Technical close sign-off', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(17, 4, 'phase_5_CYK9', 'step_5_1_pRtT', 'Identify phase two scope', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(18, 4, 'phase_5_CYK9', 'step_5_1_pRtT', 'Cloud entitlements review', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(19, 4, 'phase_5_CYK9', 'step_5_2_WjnC', 'Hours saved report', NULL, 0, 0.00, 'not_started', 'N/A', true, 0, 7, true),
	(20, 4, 'phase_5_CYK9', 'step_5_2_WjnC', 'Audit findings trend', NULL, 1, 0.00, 'not_started', 'N/A', true, 0, 7, true);


--
-- Data for Name: map_templates; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.map_templates VALUES
	(1, '[demo] Identity Governance Validation', 'Standard validation plan for Identity Governance.', 'ShieldCheck', 'project', 'internal', NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, false, true, '2026-12-31 16:36:22.436119', '2026-12-31 16:36:22.436119'),
	(2, '[demo] Privileged Access Validation', 'Standard validation plan for Privileged Access Management.', 'KeyRound', 'project', 'internal', NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, false, true, '2026-12-31 16:36:22.459378', '2026-12-31 16:36:22.459378'),
	(3, '[demo] Access Analytics Validation', 'Standard validation plan for Access Analytics.', 'ChartNoAxesCombined', 'project', 'internal', NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, false, true, '2026-12-31 16:36:22.478935', '2026-12-31 16:36:22.478935'),
	(4, '[demo] Identity Governance Full Validation', 'Kickoff to readout plan for an identity governance validation.', NULL, 'project', 'public', NULL, NULL, 'demo-staff-lead', NULL, true, false, true, '2026-12-31 16:36:22.481523', '2026-12-31 16:36:22.481523');


--
-- Data for Name: mcp_tool_calls; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.mcp_tool_calls VALUES
	(1, NULL, 'get_project', NULL, 'ok', 146, NULL, '2026-12-25 07:53:00', true),
	(2, NULL, 'get_project', NULL, 'ok', 257, NULL, '2026-12-25 08:15:00', true),
	(3, NULL, 'list_accounts', NULL, 'ok', 121, NULL, '2026-12-26 08:40:00', true),
	(4, NULL, 'list_success_criteria', NULL, 'ok', 159, NULL, '2026-12-26 15:16:00', true),
	(5, NULL, 'get_project', NULL, 'ok', 68, NULL, '2026-12-26 17:02:00', true),
	(6, NULL, 'get_project', NULL, 'ok', 177, NULL, '2026-12-26 19:28:00', true),
	(7, NULL, 'list_success_criteria', NULL, 'ok', 274, NULL, '2026-12-27 05:51:00', true),
	(8, NULL, 'list_projects', NULL, 'ok', 234, NULL, '2026-12-27 05:53:00', true),
	(9, NULL, 'list_success_criteria', NULL, 'ok', 262, NULL, '2026-12-27 09:56:00', true),
	(10, NULL, 'get_project', NULL, 'ok', 109, NULL, '2026-12-27 10:57:00', true),
	(11, NULL, 'list_success_criteria', NULL, 'ok', 225, NULL, '2026-12-27 19:35:00', true),
	(12, NULL, 'list_projects', NULL, 'ok', 257, NULL, '2026-12-27 23:56:00', true),
	(13, NULL, 'list_projects', NULL, 'ok', 137, NULL, '2026-12-28 04:05:00', true),
	(14, NULL, 'get_project', NULL, 'ok', 74, NULL, '2026-12-28 11:25:00', true),
	(15, NULL, 'list_accounts', NULL, 'error', 86, 'Project not found', '2026-12-28 22:16:00', true),
	(16, NULL, 'project_status_summary', NULL, 'ok', 246, NULL, '2026-12-28 23:42:00', true),
	(17, NULL, 'list_success_criteria', NULL, 'throttled', 2, 'Rate limit reached', '2026-12-29 04:42:00', true),
	(18, NULL, 'list_accounts', NULL, 'error', 84, 'Project not found', '2026-12-29 08:19:00', true),
	(19, NULL, 'get_project', NULL, 'ok', 185, NULL, '2026-12-29 13:11:00', true),
	(20, NULL, 'list_projects', NULL, 'ok', 177, NULL, '2026-12-29 13:49:00', true),
	(21, NULL, 'list_accounts', NULL, 'ok', 282, NULL, '2026-12-29 14:14:00', true),
	(22, NULL, 'project_status_summary', NULL, 'ok', 198, NULL, '2026-12-29 23:56:00', true),
	(23, NULL, 'project_status_summary', NULL, 'ok', 53, NULL, '2026-12-30 05:28:00', true),
	(24, NULL, 'project_status_summary', NULL, 'ok', 64, NULL, '2026-12-30 16:14:00', true),
	(25, NULL, 'list_projects', NULL, 'ok', 63, NULL, '2026-12-31 00:55:00', true),
	(26, NULL, 'list_accounts', NULL, 'ok', 43, NULL, '2026-12-31 08:14:00', true),
	(27, NULL, 'list_projects', NULL, 'ok', 67, NULL, '2026-12-31 12:21:00', true);


--
-- Data for Name: metric_snapshots; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.metric_snapshots VALUES
	(1, 'demo:kpi.total_completed_count', 1.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(2, 'demo:kpi.avg_days_to_close', 126.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(3, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(4, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(5, 'demo:kpi.success_rate', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(6, 'demo:kpi.completing_soon_count', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(7, 'demo:kpi.started_this_week_count', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(8, 'demo:kpi.at_risk_count', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(9, 'demo:kpi.won_acv', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(10, 'demo:kpi.lost_acv', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(11, 'demo:kpi.customer_count', 2.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(12, 'demo:map.phases_completed', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(13, 'demo:map.phases_total', 1.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(14, 'demo:map.steps_completed', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(15, 'demo:map.steps_total', 5.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(16, 'demo:map.tasks_completed', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(17, 'demo:map.tasks_total', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(18, 'demo:map.overall_completion', 0.0000, '2026-10-15 16:36:22.838', '2026-W42', '{"demo": true}', '2026-12-31 16:36:22.85105'),
	(19, 'demo:kpi.total_completed_count', 1.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(20, 'demo:kpi.avg_days_to_close', 126.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(21, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(22, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(23, 'demo:kpi.success_rate', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(24, 'demo:kpi.completing_soon_count', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(25, 'demo:kpi.started_this_week_count', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(26, 'demo:kpi.at_risk_count', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(27, 'demo:kpi.won_acv', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(28, 'demo:kpi.lost_acv', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(29, 'demo:kpi.customer_count', 2.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(30, 'demo:map.phases_completed', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(31, 'demo:map.phases_total', 1.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(32, 'demo:map.steps_completed', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(33, 'demo:map.steps_total', 5.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(34, 'demo:map.tasks_completed', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(35, 'demo:map.tasks_total', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(36, 'demo:map.overall_completion', 0.0000, '2026-10-22 16:36:22.852', '2026-W43', '{"demo": true}', '2026-12-31 16:36:22.855954'),
	(37, 'demo:kpi.total_completed_count', 1.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(38, 'demo:kpi.avg_days_to_close', 126.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(39, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(40, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(41, 'demo:kpi.success_rate', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(42, 'demo:kpi.completing_soon_count', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(43, 'demo:kpi.started_this_week_count', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(44, 'demo:kpi.at_risk_count', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(45, 'demo:kpi.won_acv', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(46, 'demo:kpi.lost_acv', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(47, 'demo:kpi.customer_count', 2.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(48, 'demo:map.phases_completed', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(49, 'demo:map.phases_total', 1.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(50, 'demo:map.steps_completed', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(51, 'demo:map.steps_total', 5.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(52, 'demo:map.tasks_completed', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(53, 'demo:map.tasks_total', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(54, 'demo:map.overall_completion', 0.0000, '2026-10-29 16:36:22.856', '2026-W44', '{"demo": true}', '2026-12-31 16:36:22.860033'),
	(55, 'demo:kpi.total_completed_count', 1.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(56, 'demo:kpi.avg_days_to_close', 126.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(57, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(58, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(59, 'demo:kpi.success_rate', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(60, 'demo:kpi.completing_soon_count', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(61, 'demo:kpi.started_this_week_count', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(62, 'demo:kpi.at_risk_count', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(63, 'demo:kpi.won_acv', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(64, 'demo:kpi.lost_acv', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(65, 'demo:kpi.customer_count', 2.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(66, 'demo:map.phases_completed', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(67, 'demo:map.phases_total', 1.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(68, 'demo:map.steps_completed', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(69, 'demo:map.steps_total', 5.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(70, 'demo:map.tasks_completed', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(71, 'demo:map.tasks_total', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(72, 'demo:map.overall_completion', 0.0000, '2026-11-05 16:36:22.861', '2026-W45', '{"demo": true}', '2026-12-31 16:36:22.864783'),
	(73, 'demo:kpi.total_completed_count', 1.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(74, 'demo:kpi.avg_days_to_close', 126.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(75, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(76, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(77, 'demo:kpi.success_rate', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(78, 'demo:kpi.completing_soon_count', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(79, 'demo:kpi.started_this_week_count', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(80, 'demo:kpi.at_risk_count', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(81, 'demo:kpi.won_acv', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(82, 'demo:kpi.lost_acv', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(83, 'demo:kpi.customer_count', 2.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(84, 'demo:map.phases_completed', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(85, 'demo:map.phases_total', 1.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(86, 'demo:map.steps_completed', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(87, 'demo:map.steps_total', 5.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(88, 'demo:map.tasks_completed', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(89, 'demo:map.tasks_total', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(90, 'demo:map.overall_completion', 0.0000, '2026-11-12 16:36:22.865', '2026-W46', '{"demo": true}', '2026-12-31 16:36:22.868492'),
	(145, 'demo:kpi.total_completed_count', 1.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(146, 'demo:kpi.avg_days_to_close', 126.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(147, 'demo:kpi.active_pipeline_acv', 310000.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(148, 'demo:kpi.new_pipeline_this_week', 310000.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(149, 'demo:kpi.success_rate', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(150, 'demo:kpi.completing_soon_count', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(151, 'demo:kpi.started_this_week_count', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(152, 'demo:kpi.at_risk_count', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(153, 'demo:kpi.won_acv', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(154, 'demo:kpi.lost_acv', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(155, 'demo:kpi.customer_count', 2.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(156, 'demo:map.phases_completed', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(157, 'demo:map.phases_total', 6.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(158, 'demo:map.steps_completed', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(159, 'demo:map.steps_total', 15.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(160, 'demo:map.tasks_completed', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(161, 'demo:map.tasks_total', 20.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(162, 'demo:map.overall_completion', 0.0000, '2026-12-10 16:36:22.882', '2026-W50', '{"demo": true}', '2026-12-31 16:36:22.885723'),
	(91, 'demo:kpi.total_completed_count', 1.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(92, 'demo:kpi.avg_days_to_close', 126.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(93, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(94, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(95, 'demo:kpi.success_rate', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(96, 'demo:kpi.completing_soon_count', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(97, 'demo:kpi.started_this_week_count', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(98, 'demo:kpi.at_risk_count', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(99, 'demo:kpi.won_acv', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(100, 'demo:kpi.lost_acv', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(101, 'demo:kpi.customer_count', 2.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(102, 'demo:map.phases_completed', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(103, 'demo:map.phases_total', 1.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(104, 'demo:map.steps_completed', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(105, 'demo:map.steps_total', 5.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(106, 'demo:map.tasks_completed', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(107, 'demo:map.tasks_total', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(108, 'demo:map.overall_completion', 0.0000, '2026-11-19 16:36:22.869', '2026-W47', '{"demo": true}', '2026-12-31 16:36:22.874317'),
	(163, 'demo:kpi.total_completed_count', 1.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(164, 'demo:kpi.avg_days_to_close', 126.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(165, 'demo:kpi.active_pipeline_acv', 310000.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(166, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(167, 'demo:kpi.success_rate', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(168, 'demo:kpi.completing_soon_count', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(169, 'demo:kpi.started_this_week_count', 1.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(170, 'demo:kpi.at_risk_count', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(171, 'demo:kpi.won_acv', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(172, 'demo:kpi.lost_acv', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(173, 'demo:kpi.customer_count', 2.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(174, 'demo:map.phases_completed', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(175, 'demo:map.phases_total', 6.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(176, 'demo:map.steps_completed', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(177, 'demo:map.steps_total', 15.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(178, 'demo:map.tasks_completed', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(179, 'demo:map.tasks_total', 20.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(180, 'demo:map.overall_completion', 0.0000, '2026-12-17 16:36:22.886', '2026-W51', '{"demo": true}', '2026-12-31 16:36:22.88907'),
	(199, 'demo:kpi.total_completed_count', 1.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(200, 'demo:kpi.avg_days_to_close', 126.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(201, 'demo:kpi.active_pipeline_acv', 310000.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(202, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(203, 'demo:kpi.success_rate', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(204, 'demo:kpi.completing_soon_count', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(205, 'demo:kpi.started_this_week_count', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(206, 'demo:kpi.at_risk_count', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(207, 'demo:kpi.won_acv', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(208, 'demo:kpi.lost_acv', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(209, 'demo:kpi.customer_count', 2.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(210, 'demo:map.phases_completed', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(211, 'demo:map.phases_total', 6.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(212, 'demo:map.steps_completed', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(213, 'demo:map.steps_total', 15.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(214, 'demo:map.tasks_completed', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(215, 'demo:map.tasks_total', 20.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(216, 'demo:map.overall_completion', 0.0000, '2026-12-31 16:36:22.893', '2026-W53', '{"demo": true}', '2026-12-31 16:36:22.896085'),
	(109, 'demo:kpi.total_completed_count', 1.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(110, 'demo:kpi.avg_days_to_close', 126.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(111, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(112, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(113, 'demo:kpi.success_rate', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(114, 'demo:kpi.completing_soon_count', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(115, 'demo:kpi.started_this_week_count', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(116, 'demo:kpi.at_risk_count', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(117, 'demo:kpi.won_acv', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(118, 'demo:kpi.lost_acv', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(119, 'demo:kpi.customer_count', 2.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(120, 'demo:map.phases_completed', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(121, 'demo:map.phases_total', 1.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(122, 'demo:map.steps_completed', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(123, 'demo:map.steps_total', 5.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(124, 'demo:map.tasks_completed', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(125, 'demo:map.tasks_total', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(126, 'demo:map.overall_completion', 0.0000, '2026-11-26 16:36:22.875', '2026-W48', '{"demo": true}', '2026-12-31 16:36:22.877897'),
	(127, 'demo:kpi.total_completed_count', 1.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(128, 'demo:kpi.avg_days_to_close', 126.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(129, 'demo:kpi.active_pipeline_acv', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(130, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(131, 'demo:kpi.success_rate', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(132, 'demo:kpi.completing_soon_count', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(133, 'demo:kpi.started_this_week_count', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(134, 'demo:kpi.at_risk_count', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(135, 'demo:kpi.won_acv', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(136, 'demo:kpi.lost_acv', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(137, 'demo:kpi.customer_count', 2.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(138, 'demo:map.phases_completed', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(139, 'demo:map.phases_total', 1.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(140, 'demo:map.steps_completed', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(141, 'demo:map.steps_total', 5.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(142, 'demo:map.tasks_completed', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(143, 'demo:map.tasks_total', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(144, 'demo:map.overall_completion', 0.0000, '2026-12-03 16:36:22.878', '2026-W49', '{"demo": true}', '2026-12-31 16:36:22.881422'),
	(181, 'demo:kpi.total_completed_count', 1.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(182, 'demo:kpi.avg_days_to_close', 126.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619');
INSERT INTO public.metric_snapshots VALUES
	(183, 'demo:kpi.active_pipeline_acv', 310000.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(184, 'demo:kpi.new_pipeline_this_week', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(185, 'demo:kpi.success_rate', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(186, 'demo:kpi.completing_soon_count', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(187, 'demo:kpi.started_this_week_count', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(188, 'demo:kpi.at_risk_count', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(189, 'demo:kpi.won_acv', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(190, 'demo:kpi.lost_acv', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(191, 'demo:kpi.customer_count', 2.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(192, 'demo:map.phases_completed', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(193, 'demo:map.phases_total', 6.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(194, 'demo:map.steps_completed', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(195, 'demo:map.steps_total', 15.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(196, 'demo:map.tasks_completed', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(197, 'demo:map.tasks_total', 20.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619'),
	(198, 'demo:map.overall_completion', 0.0000, '2026-12-24 16:36:22.889', '2026-W52', '{"demo": true}', '2026-12-31 16:36:22.892619');


--
-- Data for Name: mfa_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: n8n_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: outcome_actions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.outcome_actions VALUES
	(1, 1, 1),
	(2, 2, 2),
	(3, 3, 3),
	(4, 4, 4),
	(5, 5, 5),
	(6, 6, 6),
	(7, 7, 7),
	(8, 8, 8),
	(9, 9, 9),
	(10, 10, 10),
	(11, 11, 11),
	(12, 12, 12),
	(13, 13, 13),
	(14, 14, 14),
	(15, 15, 15);


--
-- Data for Name: outcome_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: outcome_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: outlook_map_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: outlook_signin_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: page_view_daily; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: portal_resources; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.portal_resources VALUES
	(1, 'learning', 'Identity Governance Quick Start', 'A one-page walkthrough of connecting your first application and running an access review.', 'Rocket', '#8b5cf6', 'external', 'https://helpcenter.example.com/identity-governance/quick-start', false, NULL, NULL, 'demo-staff-se-1', true, '2026-12-31 16:36:22.760894', '2026-12-31 16:36:22.760894'),
	(2, 'support', 'Office Hours', 'Book a weekly 30-minute session with your engineer to work through questions.', 'CalendarClock', '#0ea5e9', 'external', 'https://www.example.com/office-hours', false, NULL, NULL, 'demo-staff-se-1', true, '2026-12-31 16:36:22.760894', '2026-12-31 16:36:22.760894'),
	(3, 'learning', 'Project Guide', 'How a project runs from kickoff to sign-off, and what we need from your team at each step.', 'BookOpen', '#10b981', 'internal', '/getting-started', false, NULL, NULL, 'demo-staff-specialist', true, '2026-12-31 16:36:22.760894', '2026-12-31 16:36:22.760894');


--
-- Data for Name: product_actions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_actions VALUES
	(1, 1, 1),
	(2, 1, 2),
	(3, 1, 3),
	(4, 1, 4),
	(5, 1, 5),
	(6, 1, 6),
	(7, 2, 7),
	(8, 2, 8),
	(9, 2, 9),
	(10, 2, 10),
	(11, 2, 11),
	(12, 3, 12),
	(13, 3, 13),
	(14, 3, 14),
	(15, 3, 15);


--
-- Data for Name: product_components; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_components VALUES
	(1, 1, 1),
	(2, 1, 2),
	(3, 1, 3),
	(4, 2, 4),
	(5, 2, 5),
	(6, 2, 6),
	(7, 3, 7),
	(8, 3, 8);


--
-- Data for Name: product_criteria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_criteria VALUES
	(1, 1, 1),
	(2, 1, 2),
	(3, 1, 3),
	(4, 1, 4),
	(5, 1, 5),
	(6, 1, 6),
	(7, 2, 7),
	(8, 2, 8),
	(9, 2, 9),
	(10, 2, 10),
	(11, 2, 11),
	(12, 3, 12),
	(13, 3, 13),
	(14, 3, 14),
	(15, 3, 15);


--
-- Data for Name: product_outcomes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_outcomes VALUES
	(1, 1, 1),
	(2, 1, 2),
	(3, 1, 3),
	(4, 1, 4),
	(5, 1, 5),
	(6, 1, 6),
	(7, 2, 7),
	(8, 2, 8),
	(9, 2, 9),
	(10, 2, 10),
	(11, 2, 11),
	(12, 3, 12),
	(13, 3, 13),
	(14, 3, 14),
	(15, 3, 15);


--
-- Data for Name: product_value_mappings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_value_mappings VALUES
	(1, 1, 1),
	(2, 1, 2),
	(3, 1, 3),
	(4, 2, 4),
	(5, 2, 5),
	(6, 2, 6),
	(7, 3, 7),
	(8, 3, 8);


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.products VALUES
	(1, 'Identity Governance', 'IGA', 'Joiner-mover-leaver automation, access reviews and separation-of-duties controls.', 'Solution', NULL, 'ShieldCheck', NULL, true, false, NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.399331', NULL),
	(2, 'Privileged Access Management', 'PAM', 'Vaulting, session recording and just-in-time elevation for privileged accounts.', 'Solution', NULL, 'KeyRound', NULL, true, false, NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.439987', NULL),
	(3, 'Access Analytics', 'AAN', 'Risk scoring and reporting across identities, entitlements and activity.', 'Solution', NULL, 'ChartNoAxesCombined', NULL, true, false, NULL, NULL, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.461189', NULL);


--
-- Data for Name: project_assumptions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_assumptions VALUES
	(1, 1, 1, NULL, 'Confirmed with the customer on the kickoff call.', NULL, NULL, '{3}', 'demo-staff-specialist', NULL, '2026-09-06 16:36:22.52', '2026-12-31 16:36:22.778543'),
	(2, 2, 1, NULL, NULL, NULL, NULL, '{3}', 'demo-staff-specialist', NULL, '2026-09-06 16:36:22.52', '2026-12-31 16:36:22.778543'),
	(3, 1, 2, NULL, 'Confirmed with the customer on the kickoff call.', NULL, NULL, '{3,2}', 'demo-staff-specialist', NULL, '2026-12-19 16:36:22.575', '2026-12-31 16:36:22.782526'),
	(4, 2, 2, NULL, NULL, NULL, NULL, '{3,2}', 'demo-staff-specialist', NULL, '2026-12-19 16:36:22.575', '2026-12-31 16:36:22.782526');


--
-- Data for Name: project_audits; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_audits VALUES
	(1, 1, 'demo-staff-se-2', 'aisha.okafor@demo.criteriaiq.invalid', 'Aisha Okafor (Demo)', 'status', 'Planning', 'In Progress', 'update', '2026-10-14 16:16:22.527'),
	(2, 1, 'demo-staff-se-2', 'aisha.okafor@demo.criteriaiq.invalid', 'Aisha Okafor (Demo)', 'status', 'In Progress', 'Completed', 'update', '2026-11-22 15:56:22.535'),
	(3, 1, 'demo-customer-1', 'donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid', 'Donnie Franecki-Ferry', 'customerStatus', 'On Time', 'In CAB', 'update', '2026-12-12 03:46:22.538'),
	(4, 2, 'demo-customer-2', 'tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid', 'Tyreek Douglas', 'customerStatus', 'On Time', 'Need Assistance', 'update', '2026-12-25 04:06:22.576');


--
-- Data for Name: project_competitors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_competitors VALUES
	(1, 1, 1, 1, 3, 'Evaluating', NULL, 'High', false, false, NULL, NULL, NULL, 'demo-staff-specialist', '2026-12-31 16:36:22.629533', '2026-12-31 16:36:22.629533');


--
-- Data for Name: project_crm_close_state; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_dependencies; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_dependencies VALUES
	(1, 1, 1, 'resolved', NULL, '2026-09-12 16:36:22.52', NULL, NULL, NULL, NULL, '{3}', 1, '{1}', true, NULL, '{donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-09-06 16:36:22.52', '2026-12-31 16:36:22.780492'),
	(2, 2, 1, 'resolved', NULL, '2026-09-19 16:36:22.52', NULL, NULL, NULL, NULL, '{3}', NULL, NULL, false, NULL, '{donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-09-06 16:36:22.52', '2026-12-31 16:36:22.780492'),
	(3, 3, 1, 'resolved', NULL, '2026-09-26 16:36:22.52', NULL, NULL, NULL, NULL, '{3}', NULL, NULL, false, NULL, '{donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-09-06 16:36:22.52', '2026-12-31 16:36:22.780492'),
	(4, 1, 2, 'open', NULL, '2026-12-25 16:36:22.575', NULL, NULL, NULL, NULL, '{3,2}', 5, '{5}', true, NULL, '{tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-12-19 16:36:22.575', '2026-12-31 16:36:22.783627'),
	(5, 2, 2, 'open', NULL, '2027-01-01 16:36:22.575', NULL, NULL, NULL, NULL, '{3,2}', NULL, NULL, false, NULL, '{tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-12-19 16:36:22.575', '2026-12-31 16:36:22.783627'),
	(6, 3, 2, 'open', NULL, '2027-01-08 16:36:22.575', NULL, NULL, NULL, NULL, '{3,2}', NULL, NULL, false, NULL, '{tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid}', NULL, 'demo-staff-specialist', NULL, '2026-12-19 16:36:22.575', '2026-12-31 16:36:22.783627');


--
-- Data for Name: project_gap_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_gaps; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_gaps VALUES
	(1, 'Session recordings kept only 90 days', 1, 1, 'Access Analytics', 'Reporting and Integrations', 'Policy/Compliance', 'The customer''s regulator requires 1 year of privileged session recordings.', 'Workaround Available', 'Nice to Have', 'Archive recordings to the customer''s own storage monthly.', 'Product Management', 'demo-staff-se-2', '2026-09-19 16:36:22.52', '2026-12-31 16:36:22.559717', NULL),
	(2, 'Review reminders cannot be localized', 1, 1, 'Access Analytics', 'Reporting and Integrations', 'Feature', 'Access review reminder emails are English only; the customer has reviewers in Germany and Brazil.', 'Submitted', 'Nice to Have', NULL, 'Product Management', 'demo-staff-se-2', '2026-09-19 16:36:22.52', '2026-12-31 16:36:22.559717', NULL);


--
-- Data for Name: project_handoff_contacts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_map_notification_settings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_maps; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_maps VALUES
	(1, 1, 'MAP#1 - [demo] Robel and Sons - 08/31/2026', '[demo] Access Analytics Validation', NULL, '2026-08-31 16:36:22.52', '2026-12-31 16:36:22.548371'),
	(2, 2, 'MAP#2 - [demo] Bruen - Pfannerstill - 12/10/2026', '[demo] Identity Governance Full Validation', NULL, '2026-12-10 16:36:22.575', '2026-12-31 16:36:22.580162');


--
-- Data for Name: project_message_reads; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_messages; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_messages VALUES
	(1, 1, 'demo-customer-1', 'Our auditors liked the evidence report. Can we get the summary deck before the readout?', '2026-12-29 16:36:22.562', NULL),
	(2, 1, 'demo-staff-se-2', 'Yes, I''ll share the readout deck by Thursday along with the success criteria results.', '2026-12-31 08:36:22.562', NULL),
	(3, 2, 'demo-staff-se-2', 'Welcome aboard! We''ve shared the plan for the Access Analytics, Privileged Access Management evaluation. Could you confirm who joins the kickoff?', '2026-12-28 16:36:22.618', NULL),
	(4, 2, 'demo-customer-2', 'Thanks. Our identity architect and the service desk lead will join. Is Tuesday at 10 still good?', '2026-12-29 14:36:22.618', NULL),
	(5, 2, 'demo-staff-se-2', 'Tuesday at 10 works. I''ll send the invite with the agenda today.', '2026-12-30 14:36:22.618', NULL);


--
-- Data for Name: project_outcomes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_risk_predictions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_templates; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_templates VALUES
	('demo-tpl-iga-1798734982767', '[demo] Identity Governance Proof of Concept', 'Standard Identity Governance validation: Lifecycle Management, Access Certification, Policy and SoD Controls.', 'CloudLAB', 'Identity Governance', 'POC', '{"Identity Governance"}', '4-6 weeks', 25, 'Manual lifecycle management work and audit findings the current tools cannot close.', NULL, 'Prove Identity Governance meets the agreed success criteria in the customer''s environment.', NULL, '{IGA,POC}', '[{"criterion": "New hires get day-one access automatically from the HR record", "actionItem": "Ran three test hires through the HR connector", "productName": "Identity Governance", "componentName": "Lifecycle Management", "expectedOutcome": "Provisioning completes within 1 hour of the HR hire event", "valueMappingName": "Cut help desk workload"}, {"criterion": "Leavers lose all access the day they leave", "actionItem": "Terminated a test user and checked each connected system", "productName": "Identity Governance", "componentName": "Lifecycle Management", "expectedOutcome": "Every account disabled within 15 minutes of termination", "valueMappingName": "Lower access-related risk"}, {"criterion": "Quarterly access reviews run without spreadsheets", "actionItem": "Ran a pilot campaign for two departments", "productName": "Identity Governance", "componentName": "Access Certification", "expectedOutcome": "Managers certify access in the product; completion above 95%", "valueMappingName": "Reduce audit preparation time"}, {"criterion": "Auditors can pull evidence without IT help", "actionItem": "Walked the internal auditor through the export", "productName": "Identity Governance", "componentName": "Access Certification", "expectedOutcome": "Evidence export for the top 10 controls in under 10 minutes", "valueMappingName": "Reduce audit preparation time"}, {"criterion": "Separation-of-duties conflicts are detected before access is granted", "actionItem": "Requested a known toxic combination as a test user", "productName": "Identity Governance", "componentName": "Policy and SoD Controls", "expectedOutcome": "Conflicting requests are blocked or routed for approval", "valueMappingName": "Lower access-related risk"}, {"criterion": "Orphaned accounts are found and cleaned up", "actionItem": "Ran the orphaned account report and remediated", "productName": "Identity Governance", "componentName": "Policy and SoD Controls", "expectedOutcome": "Orphaned account count reduced by 90% in the pilot scope", "valueMappingName": "Lower access-related risk"}]', NULL, NULL, NULL, true, false, 4, '[demo] Identity Governance Full Validation', 1, 'Identity Governance evaluation criteria', true, 0, false, 'demo-staff-lead', 'demo-staff-lead', true, '2026-12-31 16:36:22.768318', '2026-12-31 16:36:22.768318'),
	('demo-tpl-pam-1798734982767', '[demo] Privileged Access Management Proof of Concept', 'Standard Privileged Access Management validation: Credential Vault, Session Management, Just-in-Time Elevation.', 'OnPremise PreProd', 'Privileged Access Management', 'POC', '{"Privileged Access Management"}', '4-6 weeks', 25, 'Manual credential vault work and audit findings the current tools cannot close.', NULL, 'Prove Privileged Access Management meets the agreed success criteria in the customer''s environment.', NULL, '{PAM,POC}', '[{"criterion": "Privileged accounts are inventoried and owned", "actionItem": "Imported privileged accounts and assigned owners", "productName": "Privileged Access Management", "componentName": "Credential Vault", "expectedOutcome": "100% of privileged accounts have a named owner", "valueMappingName": "Contain privileged account misuse"}, {"criterion": "Shared admin passwords rotate after every use", "actionItem": "Checked out and returned a domain admin credential", "productName": "Privileged Access Management", "componentName": "Credential Vault", "expectedOutcome": "Rotation completes within 5 minutes of check-in", "valueMappingName": "Contain privileged account misuse"}, {"criterion": "Every privileged session is recorded and searchable", "actionItem": "Recorded RDP and SSH sessions and searched them", "productName": "Privileged Access Management", "componentName": "Session Management", "expectedOutcome": "Recordings searchable by user, host and command", "valueMappingName": "Pass privileged access audit findings"}, {"criterion": "Admins get elevation only when approved and only for a set time", "actionItem": "Requested, approved and let a 30-minute elevation expire", "productName": "Privileged Access Management", "componentName": "Just-in-Time Elevation", "expectedOutcome": "Elevation granted in under 5 minutes and removed on expiry", "valueMappingName": "Speed up admin work"}, {"criterion": "Standing admin rights are removed", "actionItem": "Moved pilot admins to just-in-time elevation", "productName": "Privileged Access Management", "componentName": "Just-in-Time Elevation", "expectedOutcome": "Standing admin group members reduced by 80% in the pilot scope", "valueMappingName": "Contain privileged account misuse"}]', NULL, NULL, NULL, true, false, 2, '[demo] Privileged Access Validation', 2, 'Privileged Access Management evaluation criteria', true, 0, false, 'demo-staff-lead', 'demo-staff-lead', true, '2026-12-31 16:36:22.768318', '2026-12-31 16:36:22.768318'),
	('demo-tpl-aan-1798734982767', '[demo] Access Analytics Proof of Concept', 'Standard Access Analytics validation: Risk Scoring, Reporting and Integrations.', 'SaaS', 'Access Analytics', 'POC', '{"Access Analytics"}', '4-6 weeks', 25, 'Manual risk scoring work and audit findings the current tools cannot close.', NULL, 'Prove Access Analytics meets the agreed success criteria in the customer''s environment.', NULL, '{AAN,POC}', '[{"criterion": "High-risk identities are ranked automatically", "actionItem": "Reviewed the risk list with the identity team", "productName": "Access Analytics", "componentName": "Risk Scoring", "expectedOutcome": "Top 50 risky identities listed with the reason for each", "valueMappingName": "See identity risk in one place"}, {"criterion": "Risky access is flagged when it is granted", "actionItem": "Granted a high-risk entitlement to a test user", "productName": "Access Analytics", "componentName": "Risk Scoring", "expectedOutcome": "New high-risk entitlements alert the owner within 1 hour", "valueMappingName": "Feed the security operations center"}, {"criterion": "The platform handles our identity volume", "actionItem": "Loaded the full test data set and timed the sync", "productName": "Access Analytics", "componentName": "Reporting and Integrations", "expectedOutcome": "Full sync of 50,000 identities in under 30 minutes", "valueMappingName": "See identity risk in one place"}, {"criterion": "Security events flow into the SIEM", "actionItem": "Configured the SIEM connector and triggered test events", "productName": "Access Analytics", "componentName": "Reporting and Integrations", "expectedOutcome": "Access changes visible in the SIEM within 5 minutes", "valueMappingName": "Feed the security operations center"}]', NULL, NULL, NULL, true, false, 3, '[demo] Access Analytics Validation', 3, 'Access Analytics evaluation criteria', true, 0, false, 'demo-staff-lead', 'demo-staff-lead', true, '2026-12-31 16:36:22.768318', '2026-12-31 16:36:22.768318');


--
-- Data for Name: projects; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.projects VALUES
	(1, 'RS-AAN-1', '[demo] Robel and Sons', 1, 1, 'The organization lacks centralized visibility into user access, privileged accounts go unreviewed, and manual compliance processes create audit risk.', 'Access Analytics', NULL, 'CloudLAB', 'Trial', '[demo] Robel and Sons Access Analytics Trial', 'https://example.invalid/demo/vFL1zg8U', '$244,000', NULL, NULL, NULL, 'Access Analytics addresses the customer''s core identity security challenges by providing unified visibility, automated governance workflows, and continuous compliance reporting across hybrid environments. The solution integrates with existing directory services and cloud platforms to accelerate time-to-value.', 'Applicable regulatory frameworks for the industry, internal information security policy, and vendor contractual obligations.', 'Initial scoping call completed. Customer stakeholders include CISO, IT Director, and Compliance Officer. Technical environment documentation requested.', 'Establish a scalable identity governance program, automate access certifications, and achieve continuous compliance posture aligned to industry frameworks.', NULL, 'Completed', 'In CAB', '2026-09-05 16:36:22.52', '2027-01-09 16:36:22.52', NULL, NULL, 'demo-customer-1', 'demo-staff-se-2', 'demo-staff-specialist', '{demo-staff-se-1,db-test-admin}', NULL, 'demo-staff-sales', NULL, 'read_only', '[{"userId": "demo-customer-1", "permission": "View"}, {"userId": "demo-customer-1-buyer", "permission": "View"}]', NULL, '{"[demo] Competitive","[demo] Net New"}', NULL, 3, 'Red', 'In Quarter', NULL, '[{"name": "Trial Kickoff Deck", "size": 4337, "type": "application/pdf", "documentId": 9, "documentData": {"id": 9, "owner": "Aisha Okafor (Demo)", "isDemo": true, "gcsPath": "demo/documents/70d02ba8-3dbc-472d-8ace-50aa85bd0fa3/trial-kickoff-deck.pdf", "ownerId": "demo-staff-se-2", "fileHash": null, "fileName": "trial-kickoff-deck.pdf", "fileSize": 4337, "fileType": "application/pdf", "isActive": true, "mimeType": "application/pdf", "createdAt": "2026-09-05T16:36:22.520Z", "deletedAt": null, "givenName": "Trial Kickoff Deck", "projectId": 1, "scannedAt": "2026-09-05T16:36:22.520Z", "updatedAt": "2026-09-05T16:36:22.520Z", "accountIds": [1], "customerId": 1, "scanStatus": "clean", "storedPath": "demo/documents/70d02ba8-3dbc-472d-8ace-50aa85bd0fa3/trial-kickoff-deck.pdf", "uploadedAt": "2026-09-05T16:36:22.520Z", "description": "Kickoff slides for the Robel and Sons Trial: scope, success criteria, team and timeline.", "solutionIds": [3], "competitorId": null, "documentType": "Documentation", "originalName": "trial-kickoff-deck.pdf", "quarantineReason": null, "sensitivityLabel": "internal", "uploadedByUserId": "demo-staff-se-2"}, "lastModified": 1788626182520, "isExistingDocument": true}, {"name": "Trial Test Plan", "size": 4298, "type": "application/pdf", "documentId": 10, "documentData": {"id": 10, "owner": "Aisha Okafor (Demo)", "isDemo": true, "gcsPath": "demo/documents/d99fe263-1d71-44c9-acfb-96b53c5aa88b/trial-test-plan.pdf", "ownerId": "demo-staff-se-2", "fileHash": null, "fileName": "trial-test-plan.pdf", "fileSize": 4298, "fileType": "application/pdf", "isActive": true, "mimeType": "application/pdf", "createdAt": "2026-09-12T16:36:22.520Z", "deletedAt": null, "givenName": "Trial Test Plan", "projectId": 1, "scannedAt": "2026-09-12T16:36:22.520Z", "updatedAt": "2026-09-12T16:36:22.520Z", "accountIds": [1], "customerId": 1, "scanStatus": "clean", "storedPath": "demo/documents/d99fe263-1d71-44c9-acfb-96b53c5aa88b/trial-test-plan.pdf", "uploadedAt": "2026-09-12T16:36:22.520Z", "description": "Test cases mapped to the agreed success criteria for Access Analytics.", "solutionIds": [3], "competitorId": null, "documentType": "Reference", "originalName": "trial-test-plan.pdf", "quarantineReason": null, "sensitivityLabel": "internal", "uploadedByUserId": "demo-staff-se-2"}, "lastModified": 1789230982520, "isExistingDocument": true}, {"name": "Solution Architecture", "size": 4321, "type": "application/pdf", "documentId": 11, "documentData": {"id": 11, "owner": "Aisha Okafor (Demo)", "isDemo": true, "gcsPath": "demo/documents/0d7418e7-e8fd-4384-9794-af922002b2bc/solution-architecture.pdf", "ownerId": "demo-staff-se-2", "fileHash": null, "fileName": "solution-architecture.pdf", "fileSize": 4321, "fileType": "application/pdf", "isActive": true, "mimeType": "application/pdf", "createdAt": "2026-09-19T16:36:22.520Z", "deletedAt": null, "givenName": "Solution Architecture", "projectId": 1, "scannedAt": "2026-09-19T16:36:22.520Z", "updatedAt": "2026-09-19T16:36:22.520Z", "accountIds": [1], "customerId": 1, "scanStatus": "clean", "storedPath": "demo/documents/0d7418e7-e8fd-4384-9794-af922002b2bc/solution-architecture.pdf", "uploadedAt": "2026-09-19T16:36:22.520Z", "description": "How Access Analytics connects to Robel and Sons''s directory, HR system and ticketing tool.", "solutionIds": [3], "competitorId": null, "documentType": "Architecture", "originalName": "solution-architecture.pdf", "quarantineReason": null, "sensitivityLabel": "internal", "uploadedByUserId": "demo-staff-se-2"}, "lastModified": 1789835782520, "isExistingDocument": true}]', '[{"url": "https://example.com/demo/workspace/1", "name": "Robel and Sons Shared Workspace", "linkId": "7", "linkType": "Portal", "description": "Shared folder for the Trial with Robel and Sons."}, {"url": "https://example.com/demo/recordings/1", "name": "Kickoff Recording", "linkId": "8", "linkType": "Video", "description": "Recording of the Trial kickoff call."}]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3, '[demo] Access Analytics Validation', true, 1, 3, 'Negotiate', 'Best Case', NULL, 'Weekly working sessions with the customer''s IAM team; next milestone is the pilot readout.', NULL, NULL, true, '{"tabs": {"map": true, "gaps": false, "artifacts": true, "projectiq-coach": false, "success-criteria": true, "assumptions-dependencies": true}, "cardVisible": true}', NULL, true, '2026-08-31 16:36:22.52', '2026-12-25 16:36:22.538'),
	(2, 'BP-AAN-PAM-2', '[demo] Bruen - Pfannerstill', 2, 2, 'The organization lacks centralized visibility into user access, privileged accounts go unreviewed, and manual compliance processes create audit risk.', 'Access Analytics, Privileged Access Management', NULL, 'CloudLAB', 'POV', '[demo] Bruen - Pfannerstill Access Analytics, Privileged Access Management POV', 'https://example.invalid/demo/KVwIoVeT', '$310,000', NULL, NULL, NULL, 'Access Analytics, Privileged Access Management addresses the customer''s core identity security challenges by providing unified visibility, automated governance workflows, and continuous compliance reporting across hybrid environments. The solution integrates with existing directory services and cloud platforms to accelerate time-to-value.', 'Applicable regulatory frameworks for the industry, internal information security policy, and vendor contractual obligations.', 'Initial scoping call completed. Customer stakeholders include CISO, IT Director, and Compliance Officer. Technical environment documentation requested.', 'Establish a scalable identity governance program, automate access certifications, and achieve continuous compliance posture aligned to industry frameworks.', NULL, 'Planning', 'Need Assistance', '2026-12-18 16:36:22.575', '2027-04-06 16:36:22.575', NULL, NULL, 'demo-customer-2', 'demo-staff-se-2', 'demo-staff-specialist', '{demo-staff-lead}', NULL, 'demo-staff-sales', NULL, 'read_only', '[{"userId": "demo-customer-2", "permission": "View"}, {"userId": "demo-customer-2-buyer", "permission": "View"}]', NULL, '{"[demo] Audit Driven","[demo] Cloud First"}', NULL, 3, 'None', 'In Quarter', NULL, '[{"name": "POV Kickoff Deck", "size": 4384, "type": "application/pdf", "documentId": 12, "documentData": {"id": 12, "owner": "Aisha Okafor (Demo)", "isDemo": true, "gcsPath": "demo/documents/5e93b7e9-7895-49a8-ae25-801ef747f51c/pov-kickoff-deck.pdf", "ownerId": "demo-staff-se-2", "fileHash": null, "fileName": "pov-kickoff-deck.pdf", "fileSize": 4384, "fileType": "application/pdf", "isActive": true, "mimeType": "application/pdf", "createdAt": "2026-12-18T16:36:22.575Z", "deletedAt": null, "givenName": "POV Kickoff Deck", "projectId": 2, "scannedAt": "2026-12-18T16:36:22.575Z", "updatedAt": "2026-12-18T16:36:22.575Z", "accountIds": [2], "customerId": 2, "scanStatus": "clean", "storedPath": "demo/documents/5e93b7e9-7895-49a8-ae25-801ef747f51c/pov-kickoff-deck.pdf", "uploadedAt": "2026-12-18T16:36:22.575Z", "description": "Kickoff slides for the Bruen - Pfannerstill POV: scope, success criteria, team and timeline.", "solutionIds": [3, 2], "competitorId": null, "documentType": "Documentation", "originalName": "pov-kickoff-deck.pdf", "quarantineReason": null, "sensitivityLabel": "internal", "uploadedByUserId": "demo-staff-se-2"}, "lastModified": 1797611782575, "isExistingDocument": true}, {"name": "POV Test Plan", "size": 4306, "type": "application/pdf", "documentId": 13, "documentData": {"id": 13, "owner": "Aisha Okafor (Demo)", "isDemo": true, "gcsPath": "demo/documents/2e402712-9829-41a4-a6d9-5edd426394ce/pov-test-plan.pdf", "ownerId": "demo-staff-se-2", "fileHash": null, "fileName": "pov-test-plan.pdf", "fileSize": 4306, "fileType": "application/pdf", "isActive": true, "mimeType": "application/pdf", "createdAt": "2026-12-25T16:36:22.575Z", "deletedAt": null, "givenName": "POV Test Plan", "projectId": 2, "scannedAt": "2026-12-25T16:36:22.575Z", "updatedAt": "2026-12-25T16:36:22.575Z", "accountIds": [2], "customerId": 2, "scanStatus": "clean", "storedPath": "demo/documents/2e402712-9829-41a4-a6d9-5edd426394ce/pov-test-plan.pdf", "uploadedAt": "2026-12-25T16:36:22.575Z", "description": "Test cases mapped to the agreed success criteria for Access Analytics and Privileged Access Management.", "solutionIds": [3, 2], "competitorId": null, "documentType": "Reference", "originalName": "pov-test-plan.pdf", "quarantineReason": null, "sensitivityLabel": "internal", "uploadedByUserId": "demo-staff-se-2"}, "lastModified": 1798216582575, "isExistingDocument": true}]', '[{"url": "https://example.com/demo/workspace/2", "name": "Bruen - Pfannerstill Shared Workspace", "linkId": "9", "linkType": "Portal", "description": "Shared folder for the POV with Bruen - Pfannerstill."}, {"url": "https://example.com/demo/recordings/2", "name": "Kickoff Recording", "linkId": "10", "linkType": "Video", "description": "Recording of the POV kickoff call."}]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 4, '[demo] Identity Governance Full Validation', true, 2, 5, 'Align', 'Pipeline', NULL, 'Weekly working sessions with the customer''s IAM team; next milestone is the pilot readout.', NULL, NULL, true, '{"tabs": {"map": true, "gaps": false, "artifacts": true, "projectiq-coach": false, "success-criteria": true, "assumptions-dependencies": true}, "cardVisible": true}', NULL, true, '2026-12-10 16:36:22.575', '2026-12-29 16:36:22.575');


--
-- Data for Name: ranking_configs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.ranking_configs VALUES
	(1, 'In Quarter', '#14B8A6', 'CalendarHeart', 'Expected to close this quarter', true, '2026-12-31 16:36:22.505921', '2026-12-31 16:36:22.505921'),
	(2, 'Upside', '#3B82F6', 'CalendarArrowUp', 'Potential upside opportunity', true, '2026-12-31 16:36:22.505921', '2026-12-31 16:36:22.505921'),
	(3, 'Stretch', '#FACC15', 'CalendarArrowDown', 'Stretch goal', true, '2026-12-31 16:36:22.505921', '2026-12-31 16:36:22.505921'),
	(4, 'Out Quarter', '#F97316', 'CalendarClock', 'Expected beyond this quarter', true, '2026-12-31 16:36:22.505921', '2026-12-31 16:36:22.505921'),
	(5, 'Burn it Down', '#DC2626', 'CalendarX', 'Not pursuing', true, '2026-12-31 16:36:22.505921', '2026-12-31 16:36:22.505921');


--
-- Data for Name: report_executions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: risk_alerts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: risk_criteria; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: risk_level_configs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.risk_level_configs VALUES
	(1, 'Red', '#DC2626', 'ServerCrash', 'High risk - immediate attention required', true, '2026-12-31 16:36:22.504071', '2026-12-31 16:36:22.504071'),
	(2, 'Yellow', '#EAB308', 'ServerCog', 'Medium risk - monitoring needed', true, '2026-12-31 16:36:22.504071', '2026-12-31 16:36:22.504071'),
	(3, 'None', '#14B8A6', 'Server', 'No identified risks', true, '2026-12-31 16:36:22.504071', '2026-12-31 16:36:22.504071');


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.roles VALUES
	(1, 'Admin', 'Admin', 'Full system administrator access', '#dc2626', 'UserStar', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(2, 'CX', 'CX', 'Customer Experience and Customer Success team access.', '#be185d', 'UserCheck', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(3, 'Customer', 'Customer', 'External customer access to assigned projects.', '#059669', 'User', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(4, 'Engineer', 'Engineer', 'Solution Engineer with project management access', '#2563eb', 'UserCog', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(5, 'Guest', 'Guest', 'Limited read-only access', '#6b7280', 'UserPlus', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(6, 'Leader', 'Leader', 'Engineering Leader', '#003785', 'Crown', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(7, 'Partner', 'Partner', 'Partner organization access', '#ca8a04', 'Users', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(8, 'ProServ', 'Services', 'Professional Services team access', '#ea580c', 'UserSearch', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(9, 'Product', 'Product', 'Product team access to analytics and feedback', '#16d05a', 'UserLock', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(10, 'Sales', 'Sales', 'Sales team access to projects and analytics', '#7c3aed', 'UserPen', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643'),
	(11, 'Support', 'Support', 'Customer Support team access', '#0891b2', 'PhoneCall', true, true, '2026-12-31 16:36:20.914643', '2026-12-31 16:36:20.914643');


--
-- Data for Name: salesforce_describe_cache; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_field_mappings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_oauth_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_record_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_sync_policies; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_sync_queue; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_sync_run_items; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_sync_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: salesforce_value_maps; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: schema_migration_audit; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.schema_migrations VALUES
	('001_migrate_end_date_flags_colors.sql', '3d5ea80812a7a31c760fd81cc0cc5e431c0a97b58dcac6b6b134682f1c7e619a', '2026-12-31 16:36:20.732233+00'),
	('002_create_validation_criteria_templates.sql', 'debf1e31129193195c0e5bd44800fa7e386f85882b2f97b2e5025f4a05b626ed', '2026-12-31 16:36:20.735321+00'),
	('019-add-customer-competitor-relationship.sql', 'dec3e6f6b6dbf50815728afbef3247a1c84f505e775d680847328a60fb811248', '2026-12-31 16:36:20.738815+00'),
	('020_create_client_error_logs.sql', '5804fcc8c07afa18dcf79c29c136206a3dd01ae4edd44e8627e1b31be00f646b', '2026-12-31 16:36:20.739744+00'),
	('021_add_system_active_audit_fields.sql', '4f966861e88ef2ee6fa55389613f86a4aa8159c92ed2eb125f4197cba380880f', '2026-12-31 16:36:20.741663+00'),
	('022_add_assumptions_solution_ids.sql', '84f2d8d525354e660a59bf909b1d7055f2ae18433db73f3b82b638563cafe09e', '2026-12-31 16:36:20.742717+00'),
	('023_dependencies_nullable_project_id.sql', '53f54c38cb0e7247a45e61a9597b24f56df0621b8b1af258498dd74ada0a3f35', '2026-12-31 16:36:20.74358+00'),
	('024_add_target_field_to_end_date_flags.sql', '0fca52ed91c7f43635f2a550d9fd39f5dfc50ac3c4f3b5a7baaf083fae25cdd8', '2026-12-31 16:36:20.749323+00'),
	('025_storage_configuration.sql', 'b069cce315da2dbd27751582301564cec1a6e8c3ac17035f29b8079915b222cd', '2026-12-31 16:36:20.750384+00'),
	('026_normalize_custom_report_list_filters.sql', 'c41069a5a6d0f57b9d2169830860e9433551e51ab051a402062bbd1999975f6f', '2026-12-31 16:36:20.752108+00'),
	('027_add_user_password_history.sql', 'e13e349ec0cec9cc0ff4f65880900fee81d1a28cbaa0c8f8baf18075bcecb2a6', '2026-12-31 16:36:20.753515+00'),
	('028_split_assumptions_dependencies_to_join_tables.sql', 'c9cb49f02b70b14755bd5ec4902029adf75d747ccb89fcda992fa3096e28ce45', '2026-12-31 16:36:20.75449+00'),
	('029_create_app_state.sql', 'ccb3255870f849cd6ee897a2ddc571ac005d6138f9caf5790224da1ead50c6de', '2026-12-31 16:36:20.760872+00'),
	('030_add_archive_table_missing_columns.sql', 'bad8dd2f624e6646f4310021f1d3641064fcadc801b080a6842fb998ebed7c6b', '2026-12-31 16:36:20.763113+00'),
	('031_add_archived_reason_to_users_and_projects.sql', 'ba6c6a7cc703599f7f988827aa24a19e37177b445cd7de2908ecc8e4a33452cd', '2026-12-31 16:36:20.764051+00'),
	('031_drop_unused_customer_archive_columns.sql', 'c2103d775894f2424c1a65f1dfa77538520e79fc89997b61c061dda395c6cf2f', '2026-12-31 16:36:20.764823+00'),
	('032_create_archived_project_related_tables.sql', '35ecd41adf86570bc5b8baf9dce9969356f01e4ecce23b942f9bd4c40296ad9e', '2026-12-31 16:36:20.765588+00'),
	('033_drop_engineer_id_fks.sql', '6115a0879224c4ed76cc3224a33fbfd062cdf1103af790ced4f159ffd625da57', '2026-12-31 16:36:20.768271+00'),
	('034_users_email_lower_idx.sql', 'c73b6bdb2e9396c0b8b1e8f4af89bc48d1196926d7a0a19e6abc210ef6475c28', '2026-12-31 16:36:20.76896+00'),
	('035_drop_more_user_fks_on_projects.sql', '154ab2e363d2fb9aadf61a275e3bb0cea76727d67951f8a9a10b239075270f0d', '2026-12-31 16:36:20.770454+00'),
	('035_users_email_case_insensitive_unique.sql', 'b315975f98d172a59f4c334e6e59aad5a7d94e30c071791809e818fe2b7ee257', '2026-12-31 16:36:20.771119+00'),
	('036_drop_user_fks_for_archive_user_sweep.sql', '207d9304df4d296c31cc881452cf79b713af6b9bf8a6dcb92a80bd25d1bac676', '2026-12-31 16:36:20.773437+00'),
	('037_add_users_dup_cleanup_notice_dismissed_at.sql', '8cede6b082e96ad78224d866ab94bb6cc49677b4d6671da78f468afca1a4ca8d', '2026-12-31 16:36:20.774933+00'),
	('037_archived_users_email_case_insensitive_unique.sql', '89bada253cc54b999b5986aad1b5f296a6c74ea87fe39c84f983d3ea7feb4e79', '2026-12-31 16:36:20.775808+00'),
	('037_install_missing_audit_user_fks.sql', 'a6a25af2f3a8e4024885f3af6baef644390f6b6963a490eb6147c77772f66fdd', '2026-12-31 16:36:20.776928+00'),
	('038_add_is_protected_to_dashboard_layouts.sql', 'a0b8f05426e3576f1f46d5eac212ccd6c70222b63d5cedd49a2711633121ea67', '2026-12-31 16:36:20.778943+00'),
	('038_add_user_email_to_archive_log.sql', '0eff6047bd189fae54bf9b091e14be8e660f3f028f7234e54c3a1252505536a4', '2026-12-31 16:36:20.78037+00'),
	('039_seed_default_metric_library.sql', 'ce295a4baeaa70040ff7dd0a2c3f59ceaf2a785a46161eb955d324948938fad0', '2026-12-31 16:36:20.781022+00'),
	('040_seed_account_statuses.sql', '9bbf04542992006db3c7a35d40473be08d310508194b0aba96157d8caeb51bcd', '2026-12-31 16:36:20.782133+00'),
	('041_add_email_designs_is_default.sql', '15e8e0627b7f0eb6ab2d23ecb1f73b895332962178fd12fed1a699f052885a72', '2026-12-31 16:36:20.783253+00'),
	('041_compliance_regulations_name_unique.sql', '40c42f17e0485eac75317dcf49fc68d47a31eeb1b2f2941db06fa4369db1097d', '2026-12-31 16:36:20.783996+00'),
	('041_rename_email_templates_recipient_columns.sql', '0b5b18f6c63e7c0ac894f7c81d285e6df5cdced8fb69edcf3ba8dc954895ccc0', '2026-12-31 16:36:20.785225+00'),
	('043_create_auth_rate_limits.sql', '95f790750695386358193879e48bf09b3a0d7afaf865867072d98729c02f4283', '2026-12-31 16:36:20.794121+00'),
	('044_add_industry_compliance_regulations_unique.sql', '1faa58627050d3d90b2bce96e19ff19c423e869c50aa800266bedb55c6acd5c1', '2026-12-31 16:36:20.795005+00'),
	('045_map_templates_created_by_user_id_nullable.sql', 'aa3b498f8301c09a62365a8905e52290fba65cb039a26d6a6deaa9993f84a5d9', '2026-12-31 16:36:20.79622+00'),
	('046_remove_docs_sync_email_schedule.sql', '9ad85666fe8f2d70b8f5f7b53662006332d5cabf541583bdf89ec0451c6e887e', '2026-12-31 16:36:20.797116+00'),
	('047_add_dup_cleanup_dismissed_to_archived_users.sql', '4676e3ab5f4774f94870317440e3bf51f0d1a6c30153461d41d31032380ef232', '2026-12-31 16:36:20.798003+00'),
	('048_audit_logins_login_time_idx.sql', '3accec954e868ac568c89b1c2f68a8d3869c24ca02e0d4fb77ec4083cef42855', '2026-12-31 16:36:20.798582+00'),
	('049_audit_logins_cleanup_state.sql', '03dd039def1db6495349ae9db57c9b3c718c3a3e9be2521d5d98069e436e8d48', '2026-12-31 16:36:20.799229+00'),
	('050_audit_logins_event_type.sql', '9e1d5e022206565763606309b1c2dc7fbe23194014d523ff33024f7680964fc1', '2026-12-31 16:36:20.803737+00'),
	('051_demo_mode_isolation.sql', '7ac99175f3fd47dfd879e15f4ac4ac86d563f0263b792958e2c137dcfe4c9ed1', '2026-12-31 16:36:20.80539+00'),
	('052_seed_demo_mode_role_permissions.sql', '2d9ed727e21a1bfa096137482ba073e2c6830bcf5a949a26b22e4a674df2c492', '2026-12-31 16:36:20.809678+00'),
	('053_archive_demo_mode_columns.sql', '9823da0d9900781581e2daf7c06cb4220913f134e23a12479cc69efc489d7c15', '2026-12-31 16:36:20.810867+00'),
	('054_projects_map_template_link.sql', '9db5c5c3432d6c8bed5819f48322f927e8cc213e949045c4667a67299b33fc9e', '2026-12-31 16:36:20.811825+00'),
	('055_archive_projects_map_template_columns.sql', 'fa4d0fa70295b883797bae7589b7dab4d8ff476208ebd3120453c762d0af1726', '2026-12-31 16:36:20.813072+00'),
	('056_api_keys_and_n8n_config.sql', 'bd77841bfb2b088a0c218f2104fe8dd0900e4a9c0439ac262f971d74c6e66b90', '2026-12-31 16:36:20.813618+00'),
	('057_add_n8n_workflow_filters.sql', 'dad317c9208f90f715c9e69feddd474c6334518beae2ea7c6f9d68a61fd11364', '2026-12-31 16:36:20.81499+00'),
	('058_add_n8n_trigger_type_filters.sql', '6c728260c0849862fef2c838d0c26f6c1c3fba3f7ede9fbc4de06b33971d2959', '2026-12-31 16:36:20.816315+00'),
	('059_add_is_internal_to_customers.sql', 'bdbf55ed2f08cbdac3fbd689cd2105ae21f998f47ff280fcc36a7b74905fe3da', '2026-12-31 16:36:20.817274+00'),
	('060_add_bypass_limits_to_access_codes.sql', '6a3409710370e6f6b25b377f19c440dacc1c6f7f6b175fbf8b9d969cb557d495', '2026-12-31 16:36:20.818002+00'),
	('061_add_n8n_updated_within_filter.sql', '46b351e3d5019e07caa331c5b80cad3e8c33bdc04e47400baba24cfa1523f583', '2026-12-31 16:36:20.81867+00'),
	('062_add_domains_to_access_codes.sql', 'f091fa026ee2a3000d8120689f67473575701b7534e0788297121c9772f255f5', '2026-12-31 16:36:20.819404+00'),
	('063_add_approved_email_domains_to_customers.sql', 'cb3e97fa2780d6cc07a51bebb5aec9ce7494a453d798e700a9cb2a530ace237c', '2026-12-31 16:36:20.819934+00'),
	('064_add_email_graph_columns.sql', '5bffd96bbff6af81d9264a758be6909dec868b3bcb2747095f5af3a7d24a9ca1', '2026-12-31 16:36:20.820418+00'),
	('065_components_solution_id_drop_notnull.sql', '757831c88831599e37b16c4796e6146975ad9a964110790f206a9c3f3684b6b8', '2026-12-31 16:36:20.821311+00'),
	('066_error_audit_log_v2_columns.sql', '475101fdc10b32a29b07ea7e9b769e745728bbe8da573ae80bbdfacb4862d483', '2026-12-31 16:36:20.82182+00'),
	('067_create_branding_assets.sql', 'b5ff53976d689e3b498a88ca52f1062bea39e1625bc3c72f5a627d07cb026fb8', '2026-12-31 16:36:20.823334+00'),
	('068_create_solution_icon_metadata.sql', '0e1939ab460a85b988689ea2e8f2df3bd304d6c04f09c38fd1c97f726a08bb46', '2026-12-31 16:36:20.824906+00'),
	('069_flight_deck_use_default_image.sql', '71130aac894ba2391ffb706ef85925a69e0f53632869e3ce9c4208ad9f17dd66', '2026-12-31 16:36:20.825782+00'),
	('070_announcement_celebration_frequency.sql', '1cebbddbc7d50527a3b4d10f634956278893a416ece205cb647d712ea7a363c2', '2026-12-31 16:36:20.826691+00'),
	('071_add_sso_config_and_users_sso.sql', '2f201805565683c854935e2a4e830a7b3dcc2ef9d1e3847684875fc188d8df52', '2026-12-31 16:36:20.827322+00'),
	('072_archived_users_sso_columns.sql', 'a04a63e67aaae9bd9fcf7a85d52303acf1583faf674c8434fcc41656b9bfa270', '2026-12-31 16:36:20.828231+00'),
	('075_users_allowed_login_methods.sql', '1a6d2d633256d0a5e95a76378ed870bcc787a0808bcc3f1de8d35962fa41ab91', '2026-12-31 16:36:20.82875+00'),
	('076_app_themes_and_company_logo.sql', '1e82bd32c6adaed49c74171f7e2542418a596cd10abf3ad5abc88015107e7b00', '2026-12-31 16:36:20.830254+00'),
	('077_app_theme_logo_variants.sql', '6077cab26401ffe6ee7f9922f3baa818b667506d4df4f3031e4906aa1bd28c97', '2026-12-31 16:36:20.831666+00'),
	('078_sso_config_azure.sql', 'c538946748d55c53611186f3e1b3370bda489d2d4baaf2e5794d0ced67b930c9', '2026-12-31 16:36:20.832304+00'),
	('079_mcp_tool_calls.sql', '9482a995cfd3a67413f8d2a11226c429bcfca4a5a73cff91cf8e453dcaf827d8', '2026-12-31 16:36:20.833164+00'),
	('080_webhook_subscribed_events.sql', '2e30aee2d0dd559ed1dcc5715bccd673219eecee8ab917d0ceb3a4a2a10bfcfb', '2026-12-31 16:36:20.833781+00'),
	('081_drop_n8n_workflow_filters.sql', 'f9941764be89b6aa6284d5fdbb6a9d62296c6eb4f72857c574f3ffcf993d72ba', '2026-12-31 16:36:20.834636+00'),
	('082_salesforce_sync_issue_resolution.sql', '249347e329c792f4a83d8430216332183ca5c16aeb017234b3d42a5b5b9d2598', '2026-12-31 16:36:20.836013+00'),
	('083_user_integrations.sql', '0260461f46db313406dcd8da7ac0cb07ad2709d01c6557015b12463e69b44989', '2026-12-31 16:36:20.836772+00'),
	('084_job_scheduler.sql', '90cb39a98d1fe3561339f3af98b948d0c11b8dc9ba1e37d2b20b9f7611d49278', '2026-12-31 16:36:20.837815+00'),
	('085_job_config_last_slot.sql', 'bfab9c16aa08d3ca07c1ba50570fbc2b7464ba3e16a0404079b8786ca82d8df6', '2026-12-31 16:36:20.842516+00'),
	('086_project_crm_record_ids.sql', 'b2a863c3b9f88409c5794dc780d9a3a222bbf1dae191307bad7aa3acfd1d98f5', '2026-12-31 16:36:20.843646+00'),
	('087_email_send_window.sql', '4c255e823923bfa964e78685fa9fa7e35af83fdebaa423f9ca870153ce91797d', '2026-12-31 16:36:20.844739+00'),
	('088_remove_blank_digest_schedules.sql', '404bc74dae91d44018eca668fdaea3dd6fbb14b2debe6017d6d4ffcbb4a60ca9', '2026-12-31 16:36:20.845855+00'),
	('089_hubspot_connection.sql', '672faae7862054e871b6aa81b3ce87f110bef12145b151f5c57f60b99bc204b4', '2026-12-31 16:36:20.846903+00'),
	('090_crm_provider_on_sync_tables.sql', '0eb1e335f089e0d9869cfb131fffba783e519a5cc56d9fb29fbc66243ea9b650', '2026-12-31 16:36:20.848017+00'),
	('091_optional_validation_record_link.sql', '624c015edd944f5319c02895da0d94321c14048f3e9381c192fc8800dba7e094', '2026-12-31 16:36:20.850198+00'),
	('092_user_notifications.sql', 'f8f3dcb18c7a932c3afbe8b9d93f6024f65f972828d63238402e1bffc7ff50c0', '2026-12-31 16:36:20.85334+00'),
	('093_impactiq_connection.sql', 'a0a13781b71d8f070e9c4924362e0c7c0e20d919219e7d12e47648fc131b1499', '2026-12-31 16:36:20.854692+00'),
	('094_clear_legacy_user_sf_tokens.sql', '72a89bc4217e962b07656ef50d6ed67a6810b167e7246c54a245ce5b0f3658df', '2026-12-31 16:36:20.855791+00'),
	('095_page_view_daily.sql', '9ab454fe1f78703aa1f4aecb90242b20ecefecc6e3795fbb31dd43c7ea797c95', '2026-12-31 16:36:20.856747+00'),
	('096_welcome_email_to_scheduler.sql', '633d0d3120855d0d3297340d314dcb59aa3e10eaf385f89e014e9427398e98ba', '2026-12-31 16:36:20.857679+00'),
	('097_outcome_requests.sql', '970199e8552be011e23ab81d6d3937cb89ef807257f138a9d3973630d08efaeb', '2026-12-31 16:36:20.85987+00'),
	('098_outcome_capture_rules.sql', 'bae3c81a902cc985e341fa84213702e8f0f22a36fa358b811d3dc2a1ffb53755', '2026-12-31 16:36:20.862243+00'),
	('099_retire_backup_destinations.sql', '1fe2d3469513dd3e5192e88fbd59d93a5d2894b73250dcd9ef4b07b030a8184b', '2026-12-31 16:36:20.863791+00'),
	('100_drop_table_sync_configs.sql', '2bdd8735dd16e7d8b66a0f697a2e8a5349283b4ceec3c229f32970b937c73e8a', '2026-12-31 16:36:20.865063+00'),
	('101_holiday_calendars.sql', '08de5be8c772098572cc191b0ea96af1d6a9a0e20229cabf54ba7c181b2adad6', '2026-12-31 16:36:20.866057+00'),
	('102_outlook_signin.sql', '1ef09a5ab6a30cdc3be4c3edc7ebb86d942cb0158ce273141f0a8ed3b645a9b9', '2026-12-31 16:36:20.866979+00'),
	('103_map_working_day_scheduling.sql', 'd32f19afc20a2cec1b689f5f67277811a509e6417b428951e25b3aa7c5c4f4db', '2026-12-31 16:36:20.868337+00'),
	('104_teams.sql', '8a4b2459efbe314a5dc09c85d274169381b07d572877df71d3623a5888e5b5d8', '2026-12-31 16:36:20.869691+00'),
	('105_project_teams.sql', '1174ff205661b0a721cadfbd4b52c652c778c3ca87a1adb75bc097d4c0dc180e', '2026-12-31 16:36:20.871764+00'),
	('106_announcement_team_targets.sql', 'b0e000c546d37faada22cafde3e2106cc162fcd2620432282e7ca40e348435c9', '2026-12-31 16:36:20.872729+00'),
	('106_end_date_flag_working_days.sql', 'cce8202aabbd9ce84db0bfcffd41af20c9d4e92ce98212f69249245e72328614', '2026-12-31 16:36:20.873434+00'),
	('107_user_work_schedules.sql', 'd099af9e99b90d49ee40c58727f15c9b370ec072b594fb13c2cfc90d094a24be', '2026-12-31 16:36:20.874486+00'),
	('108_outlook_read_working_hours.sql', '8b1d8a42f113001ba5e65ea404120e13f599126e6dc693e37a097886d573b27d', '2026-12-31 16:36:20.875983+00'),
	('109_account_holiday_calendars.sql', 'e4fcb284a318b45d12befb0dfee7d8bee583fd9ee5f588370b4b55997c003877', '2026-12-31 16:36:20.876789+00'),
	('110_project_template_duration.sql', '991bba9cecb2cc8becaa72d79501958947e8fb37579017bfe21f0ccaba5a994c', '2026-12-31 16:36:20.877901+00'),
	('111_outlook_map_due_dates.sql', 'cea91e45a5b9e8c55e3a127f3ca9e2b252ac452e47c3c15a9619c73c7949fbba', '2026-12-31 16:36:20.879175+00'),
	('112_team_membership_sources.sql', 'dace05dc0c7bf800d8046ea5f0be74399dc6f5143f19b796f236a3d6194d2e0d', '2026-12-31 16:36:20.88071+00'),
	('113_team_crm_departments.sql', '63ee7ed7c33e740a6dbbce6d41246f1aed03e19a916cc946c8c926d53062be87', '2026-12-31 16:36:20.881805+00'),
	('114_demo_validation_library.sql', 'f741a04936d232096da72277955f668f7ac11c282f42f7759eb23ae98e410bd3', '2026-12-31 16:36:20.882755+00'),
	('115_demo_teams.sql', 'da971a3bfbac0d68d4a237aae6dc33f39b60575d5dc4903d89c50cd299b76b5f', '2026-12-31 16:36:20.884393+00'),
	('116_subteam_crm_departments.sql', '87b4dddfcd726f12139b012bfdc4e34d4e8705416b5e34e549d4b4cc943874b1', '2026-12-31 16:36:20.885252+00'),
	('117_demo_report_schedules.sql', 'f856459ddf268115c499d81ed063d62c5c762474ec6518d2b4acae10c26b41a6', '2026-12-31 16:36:20.885911+00'),
	('118_map_team_assignment.sql', 'bcc24344b3d18318d5a16b94c51ad3ebc4b6e0247c3491bac4b40f0a00c847df', '2026-12-31 16:36:20.886721+00'),
	('119_demo_competitors.sql', '8304c941ae057bed0c767213ed7e8c55856044eb85d52af0d52cc99824801322', '2026-12-31 16:36:20.887694+00'),
	('119_project_template_links_docs.sql', 'd9210c23b2344b7889cbbf5f1e8cc526170c1985057b3988b5e3ca2da1d01116', '2026-12-31 16:36:20.888485+00'),
	('120_project_customer_id.sql', '301beccc9ce029c2438d78e6f3d26495ecb283be3c8655b8ab0e58225d4651d8', '2026-12-31 16:36:20.889386+00'),
	('121_customer_crm_account_id.sql', 'd3071d3bf597cffa92ec54a58f0f6c4def5ff1a9d6abe67873a8e6eddd7d2d3c', '2026-12-31 16:36:20.89154+00'),
	('122_account_crm_managed_fields.sql', 'edfc13e024f9ad904f641e77f53482482fb46931500e9dd5edb5a394d723ace0', '2026-12-31 16:36:20.892624+00'),
	('123_account_crm_dismissals.sql', 'c7c806425cf65dff91b282b1fcf95938404b7cd63d440606250266d6741bd99d', '2026-12-31 16:36:20.894015+00'),
	('124_user_crm_contacts.sql', 'bcab078c50c7db32cf8c91d595a1908c62c61fdd6b19967d21413774d3e64796', '2026-12-31 16:36:20.894961+00'),
	('125_project_infrastructure_profile.sql', 'eae88e9496063a755fdc135bcbeb1cce50419a7123d7282d682250f7da3446c2', '2026-12-31 16:36:20.895942+00'),
	('126_demo_artifacts.sql', '7f4f6388979ce5c6da92008e1bf7359b4ec2afd51fa9b4a381e549e97b2ce1dd', '2026-12-31 16:36:20.896567+00'),
	('127_project_messages.sql', '96acdef1850b57b2b25438f678c85abe8f07524d617c7dd1a25130ea52ca2b47', '2026-12-31 16:36:20.897196+00'),
	('128_drop_execution_plans.sql', 'aa1c976b4cbe26a573213574a63a106e179dd0b71c03338aa4f691a2457290a8', '2026-12-31 16:36:20.897936+00'),
	('129_value_journey.sql', '6205542507f997fd6793c1f34e1239b1832f1b731e498189ec999fe87a2ed849', '2026-12-31 16:36:20.899565+00'),
	('130_project_message_reads.sql', '0213374a72f8b2ebbc7cf6b2d854efd1dc97d608ffb8d708a15e49bc6e1e442d', '2026-12-31 16:36:20.901476+00'),
	('131_portal_resources.sql', '22c41012896985fdeac9739a7d81be13e49198907766e55620dcddd75641dffa', '2026-12-31 16:36:20.902121+00'),
	('132_solution_icon_name.sql', '999650ac34ea78a81a58a2d2269072a09fabd04a43587109618d9d520d549ab4', '2026-12-31 16:36:20.902962+00'),
	('133_demo_integration_history.sql', 'd50baadb23c48ba0ef6bb2fedd68a22e22991552d2e5cf87c139b46e6b7696c8', '2026-12-31 16:36:20.903768+00'),
	('134_demo_mode_events.sql', '02f2ae94f47a0e38ff58d3f2475852ad674c5b825a253088d507d26e6a4a97d6', '2026-12-31 16:36:20.904833+00'),
	('135_demo_automation_assessments_templates.sql', '91fbdd3bd85f1081f472dbeaefe748094c0b93a7c3b4b6da579025bbf694e90f', '2026-12-31 16:36:20.905942+00');


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: solution_icon_metadata; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: sso_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: status_configs; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.status_configs VALUES
	(1, 'Planning', '#3B82F6', 'GitPullRequestClosed', 'Initial planning phase', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(2, 'In Progress', '#6366F1', 'Footprints', 'Currently being executed', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(3, 'Completed', '#F97316', 'CalendarCheck', 'Successfully completed', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(4, 'TCC', '#10B981', 'PlaneTakeoff', 'Technically Cleared To Close', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(5, 'Closed Won', '#059669', 'Trophy', 'Successfully closed', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(6, 'Closed Lost', '#DC2626', 'KeyboardOff', 'Closed without success', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(7, 'On Hold', '#EAB308', 'Hourglass', 'Temporarily paused', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061'),
	(8, 'Cancelled', '#64748B', 'CalendarX', 'Project cancelled', true, '2026-12-31 16:36:22.501061', '2026-12-31 16:36:22.501061');


--
-- Data for Name: storage_configuration; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: subteam_members; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.subteam_members VALUES
	(1, 'demo-staff-lead', 'leader', 'manual', '2026-12-31 16:36:22.388244'),
	(1, 'demo-staff-se-1', 'member', 'manual', '2026-12-31 16:36:22.388244'),
	(1, 'demo-staff-se-2', 'member', 'manual', '2026-12-31 16:36:22.388244'),
	(2, 'demo-staff-se-1', 'leader', 'manual', '2026-12-31 16:36:22.390034'),
	(3, 'demo-staff-se-2', 'leader', 'manual', '2026-12-31 16:36:22.391658'),
	(4, 'demo-staff-specialist', 'leader', 'manual', '2026-12-31 16:36:22.393045'),
	(5, 'demo-staff-sales', 'leader', 'manual', '2026-12-31 16:36:22.396644'),
	(5, 'demo-staff-lead', 'member', 'manual', '2026-12-31 16:36:22.396644');


--
-- Data for Name: subteams; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.subteams VALUES
	(1, 1, NULL, 'North America', 'region', '{}', true, '2026-12-31 16:36:22.386954', '2026-12-31 16:36:22.386954'),
	(2, 1, 1, 'East', 'region', '{}', true, '2026-12-31 16:36:22.389359', '2026-12-31 16:36:22.389359'),
	(3, 1, 1, 'West', 'region', '{}', true, '2026-12-31 16:36:22.390779', '2026-12-31 16:36:22.390779'),
	(4, 1, NULL, 'Identity Specialists', 'product', '{}', true, '2026-12-31 16:36:22.392303', '2026-12-31 16:36:22.392303'),
	(5, 2, NULL, 'Strategic Accounts', 'type', '{}', true, '2026-12-31 16:36:22.395874', '2026-12-31 16:36:22.395874');


--
-- Data for Name: success_criteria; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.success_criteria VALUES
	(1, 1, 'Access Analytics', 'The platform handles our identity volume', 'Full sync of 50,000 identities in under 30 minutes', 'Loaded the full test data set and timed the sync', 'complete', 'Verified with the customer team.', true, 1, 'Reporting and Integrations', 'See identity risk in one place', 'must_have', 1, '2026-12-31 16:36:22.556693', '2026-12-31 16:36:22.556693'),
	(2, 1, 'Access Analytics', 'High-risk identities are ranked automatically', 'Top 50 risky identities listed with the reason for each', 'Reviewed the risk list with the identity team', 'complete', 'Verified with the customer team.', true, 2, 'Risk Scoring', 'See identity risk in one place', 'must_have', 1, '2026-12-31 16:36:22.556693', '2026-12-31 16:36:22.556693'),
	(3, 1, 'Access Analytics', 'Security events flow into the SIEM', 'Access changes visible in the SIEM within 5 minutes', 'Configured the SIEM connector and triggered test events', 'complete', 'Verified with the customer team.', true, 3, 'Reporting and Integrations', 'Feed the security operations center', 'must_have', 1, '2026-12-31 16:36:22.556693', '2026-12-31 16:36:22.556693'),
	(4, 1, 'Access Analytics', 'Risky access is flagged when it is granted', 'New high-risk entitlements alert the owner within 1 hour', 'Granted a high-risk entitlement to a test user', 'in_progress', NULL, true, 4, 'Risk Scoring', 'Feed the security operations center', 'nice_to_have', 1, '2026-12-31 16:36:22.556693', '2026-12-31 16:36:22.556693'),
	(5, 2, 'Privileged Access Management', 'Standing admin rights are removed', 'Standing admin group members reduced by 80% in the pilot scope', 'Moved pilot admins to just-in-time elevation', 'pending', NULL, true, 1, 'Just-in-Time Elevation', 'Contain privileged account misuse', 'must_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338'),
	(6, 2, 'Privileged Access Management', 'Shared admin passwords rotate after every use', 'Rotation completes within 5 minutes of check-in', 'Checked out and returned a domain admin credential', 'pending', NULL, true, 2, 'Credential Vault', 'Contain privileged account misuse', 'must_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338'),
	(7, 2, 'Privileged Access Management', 'Privileged accounts are inventoried and owned', '100% of privileged accounts have a named owner', 'Imported privileged accounts and assigned owners', 'pending', NULL, true, 3, 'Credential Vault', 'Contain privileged account misuse', 'must_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338'),
	(8, 2, 'Access Analytics', 'Security events flow into the SIEM', 'Access changes visible in the SIEM within 5 minutes', 'Configured the SIEM connector and triggered test events', 'pending', NULL, true, 4, 'Reporting and Integrations', 'Feed the security operations center', 'must_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338'),
	(9, 2, 'Privileged Access Management', 'Admins get elevation only when approved and only for a set time', 'Elevation granted in under 5 minutes and removed on expiry', 'Requested, approved and let a 30-minute elevation expire', 'pending', NULL, true, 5, 'Just-in-Time Elevation', 'Speed up admin work', 'nice_to_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338'),
	(10, 2, 'Access Analytics', 'High-risk identities are ranked automatically', 'Top 50 risky identities listed with the reason for each', 'Reviewed the risk list with the identity team', 'pending', NULL, true, 6, 'Risk Scoring', 'See identity risk in one place', 'nice_to_have', 4, '2026-12-31 16:36:22.614338', '2026-12-31 16:36:22.614338');


--
-- Data for Name: support_requests; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.support_requests VALUES
	(1, 'issue', 'Readout report is missing the criteria notes', '[demo] Robel and Sons exported the readout report and the notes column was empty for completed criteria.', '/project', 'medium', 'In Progress', 1, 'demo-customer-1', 'demo-staff-se-2', NULL, 'Donnie Franecki-Ferry', 'donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid', '2026-12-31 16:36:22.517702', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-31 16:36:22.517702', '2026-12-31 16:36:22.517702'),
	(2, 'feature', 'Let our auditors see the evidence tab', '[demo] Bruen - Pfannerstill would like read-only access for two internal auditors during the validation.', '/project', 'low', 'Not Started', 2, 'demo-customer-2', 'demo-staff-se-2', NULL, 'Tyreek Douglas', 'tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid', '2026-12-31 16:36:22.574446', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-31 16:36:22.574446', '2026-12-31 16:36:22.574446');


--
-- Data for Name: system_announcements; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.system_announcements VALUES
	(1, '[demo] New validation playbook', 'The Q4 validation playbook is in Knowledge › Resource Content. It covers the five journey stages and the criteria agreement.', 'info', NULL, NULL, NULL, NULL, '2026-12-29 16:36:00', '2027-01-12 16:36:00', true, true, false, false, NULL, NULL, NULL, 'first', 'first', 'demo-staff-specialist', '2026-12-31 16:36:22.81837', '2026-12-31 16:36:22.81837', true),
	(2, '[demo] Planned maintenance on Saturday', 'CriteriaIQ will be unavailable for about 30 minutes on Saturday from 06:00 UTC while we upgrade the database.', 'warning', NULL, NULL, NULL, NULL, '2026-12-31 10:36:00', '2027-01-04 16:36:00', true, true, false, false, NULL, NULL, NULL, 'first', 'first', 'demo-staff-specialist', '2026-12-31 16:36:22.81837', '2026-12-31 16:36:22.81837', true);


--
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.system_settings VALUES
	(1, 'demo_mode_app_wide', '{"enabled": false}', 'Task #723 — when enabled, every authenticated user is in demo mode regardless of session/per-user flags.', NULL, '2026-12-31 16:36:20.80539', '2026-12-31 16:36:20.80539');


--
-- Data for Name: tags; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tags VALUES
	(1, '[demo] Audit Driven', '#2563EB', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256'),
	(2, '[demo] Competitive', '#DC2626', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256'),
	(3, '[demo] Expansion', '#059669', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256'),
	(4, '[demo] Net New', '#7C3AED', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256'),
	(5, '[demo] Executive Sponsor', '#D97706', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256'),
	(6, '[demo] Cloud First', '#0891B2', NULL, 'db-test-admin', true, '2026-12-31 16:36:22.355256');


--
-- Data for Name: team_members; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.team_members VALUES
	(1, 'demo-staff-lead', true, 'manual', '2026-12-31 16:36:22.385556'),
	(1, 'demo-staff-se-1', true, 'manual', '2026-12-31 16:36:22.385556'),
	(1, 'demo-staff-se-2', true, 'manual', '2026-12-31 16:36:22.385556'),
	(1, 'demo-staff-specialist', true, 'manual', '2026-12-31 16:36:22.385556'),
	(2, 'demo-staff-sales', true, 'manual', '2026-12-31 16:36:22.394775'),
	(2, 'demo-staff-lead', false, 'manual', '2026-12-31 16:36:22.394775');


--
-- Data for Name: teams; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.teams VALUES
	(1, '[demo] Solutions Engineering', 'demo-solutions-engineering', 'Pre-sales engineers who run technical validations, grouped by region and specialty.', 'Network', 'demo-staff-lead', '{}', true, true, '2026-12-31 16:36:22.384249', '2026-12-31 16:36:22.384249'),
	(2, '[demo] Enterprise Sales', 'demo-enterprise-sales', 'Account executives who own the demo accounts and their opportunities.', 'Briefcase', 'demo-staff-sales', '{}', true, true, '2026-12-31 16:36:22.393797', '2026-12-31 16:36:22.393797');


--
-- Data for Name: technology_spaces; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.technology_spaces VALUES
	(1, 'IAM', 'Identity & Access', 'Who has access to what, how it is granted, reviewed and removed.', 1, true, '#3b82f6', true, '2026-12-31 16:36:22.62169', '2026-12-31 16:36:22.62169'),
	(2, 'DATA', 'Data Protection', 'Finding sensitive data and controlling who can reach it.', 2, true, '#10b981', true, '2026-12-31 16:36:22.62169', '2026-12-31 16:36:22.62169');


--
-- Data for Name: trusted_devices; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_accounts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_board_preferences; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_email_preferences; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_holiday_calendars; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_integrations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_notifications; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_notifications VALUES
	(1, 'db-test-admin', 'criterion_completed', 1, '{"projectName": "Access Analytics", "customerName": "[demo] Robel and Sons", "criterionName": "Auditors can pull evidence without IT help"}', '/project/1?tab=success-criteria', 'demo-staff-se-2', NULL, NULL, '2026-12-31 16:36:22.564426');


--
-- Data for Name: user_permissions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_report_favorites; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_sessions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_time_off; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_work_schedules; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES
	('db-test-admin', 'db-test-admin@example.com', NULL, 'Database', 'Admin', NULL, NULL, false, NULL, NULL, 'Admin', NULL, NULL, NULL, NULL, NULL, false, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:20.934588', '2026-12-31 16:36:20.934588', true, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, false, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-se-1', 'jordan.rivera@demo.criteriaiq.invalid', NULL, 'Jordan', 'Rivera (Demo)', NULL, NULL, false, 'Solutions Engineer', NULL, 'Engineer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.35878', '2026-12-31 16:36:22.35878', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-se-2', 'aisha.okafor@demo.criteriaiq.invalid', NULL, 'Aisha', 'Okafor (Demo)', NULL, NULL, false, 'Solutions Engineer', NULL, 'Engineer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.366777', '2026-12-31 16:36:22.366777', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-specialist', 'priya.natarajan@demo.criteriaiq.invalid', NULL, 'Priya', 'Natarajan (Demo)', NULL, NULL, false, 'Identity Specialist', NULL, 'Engineer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.370307', '2026-12-31 16:36:22.370307', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-sales', 'marcus.chen@demo.criteriaiq.invalid', NULL, 'Marcus', 'Chen (Demo)', NULL, NULL, false, 'Account Executive', NULL, 'Sales', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.373296', '2026-12-31 16:36:22.373296', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-lead', 'elena.sokolova@demo.criteriaiq.invalid', NULL, 'Elena', 'Sokolova (Demo)', NULL, NULL, false, 'SE Manager', NULL, 'Engineer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.376257', '2026-12-31 16:36:22.376257', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-proserv-1', 'tomas.herrera@demo.criteriaiq.invalid', NULL, 'Tomas', 'Herrera (Demo)', NULL, NULL, false, 'Implementation Consultant', NULL, 'ProServ', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.378726', '2026-12-31 16:36:22.378726', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-staff-proserv-2', 'grace.liu@demo.criteriaiq.invalid', NULL, 'Grace', 'Liu (Demo)', NULL, NULL, false, 'Solution Architect', NULL, 'ProServ', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.381184', '2026-12-31 16:36:22.381184', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-customer-1', 'donnie.franecki-ferry.robel-and-sons@demo.criteriaiq.invalid', NULL, 'Donnie', 'Franecki-Ferry (Demo)', NULL, 1, false, 'Director of IT Security', NULL, 'Customer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.511945', '2026-12-31 16:36:22.511945', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-customer-1-buyer', 'sydni.altenwerth.robel-and-sons@demo.criteriaiq.invalid', NULL, 'Sydni', 'Altenwerth (Demo)', NULL, 1, false, 'CIO', NULL, 'Customer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.514403', '2026-12-31 16:36:22.514403', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-customer-2', 'tyreek.douglas.bruen-pfannerstill@demo.criteriaiq.invalid', NULL, 'Tyreek', 'Douglas (Demo)', NULL, 2, false, 'IAM Program Manager', NULL, 'Customer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.56833', '2026-12-31 16:36:22.56833', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL),
	('demo-customer-2-buyer', 'harry.rolfson.bruen-pfannerstill@demo.criteriaiq.invalid', NULL, 'Harry', 'Rolfson (Demo)', NULL, 2, false, 'CIO', NULL, 'Customer', NULL, NULL, NULL, NULL, NULL, true, NULL, NULL, true, 'America/New_York', 'en-US', 'light', false, 0, NULL, NULL, '2026-12-31 16:36:22.571767', '2026-12-31 16:36:22.571767', false, false, NULL, NULL, NULL, false, NULL, false, NULL, NULL, NULL, NULL, true, false, '{}', true, NULL, false, NULL, NULL, NULL, NULL, NULL, NULL, 'okta_password', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: validation_criteria_template_links; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: validation_criteria_templates; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.validation_criteria_templates VALUES
	(1, 'Identity Governance evaluation criteria', 'The standard Identity Governance success criteria, with the outcome each one proves and the action that shows it.', 'ShieldCheck', 1, '{"links": [{"toId": "component-1-demo", "type": "solution-component", "fromId": "solution-1-demo"}, {"toId": "criteria-1-demo", "type": "component-criteria", "fromId": "component-1-demo"}, {"toId": "outcome-1-demo", "type": "criteria-outcome", "fromId": "criteria-1-demo"}, {"toId": "action-1-demo", "type": "outcome-action", "fromId": "outcome-1-demo"}, {"toId": "criteria-2-demo", "type": "component-criteria", "fromId": "component-1-demo"}, {"toId": "outcome-2-demo", "type": "criteria-outcome", "fromId": "criteria-2-demo"}, {"toId": "action-2-demo", "type": "outcome-action", "fromId": "outcome-2-demo"}, {"toId": "component-2-demo", "type": "solution-component", "fromId": "solution-1-demo"}, {"toId": "criteria-3-demo", "type": "component-criteria", "fromId": "component-2-demo"}, {"toId": "outcome-3-demo", "type": "criteria-outcome", "fromId": "criteria-3-demo"}, {"toId": "action-3-demo", "type": "outcome-action", "fromId": "outcome-3-demo"}, {"toId": "criteria-4-demo", "type": "component-criteria", "fromId": "component-2-demo"}, {"toId": "outcome-4-demo", "type": "criteria-outcome", "fromId": "criteria-4-demo"}, {"toId": "action-4-demo", "type": "outcome-action", "fromId": "outcome-4-demo"}, {"toId": "component-3-demo", "type": "solution-component", "fromId": "solution-1-demo"}, {"toId": "criteria-5-demo", "type": "component-criteria", "fromId": "component-3-demo"}, {"toId": "outcome-5-demo", "type": "criteria-outcome", "fromId": "criteria-5-demo"}, {"toId": "action-5-demo", "type": "outcome-action", "fromId": "outcome-5-demo"}, {"toId": "criteria-6-demo", "type": "component-criteria", "fromId": "component-3-demo"}, {"toId": "outcome-6-demo", "type": "criteria-outcome", "fromId": "criteria-6-demo"}, {"toId": "action-6-demo", "type": "outcome-action", "fromId": "outcome-6-demo"}], "action": [{"id": "action-1-demo", "name": "Ran three test hires through the HR connector", "type": "action", "libraryId": 1}, {"id": "action-2-demo", "name": "Terminated a test user and checked each connected system", "type": "action", "libraryId": 2}, {"id": "action-3-demo", "name": "Ran a pilot campaign for two departments", "type": "action", "libraryId": 3}, {"id": "action-4-demo", "name": "Walked the internal auditor through the export", "type": "action", "libraryId": 4}, {"id": "action-5-demo", "name": "Requested a known toxic combination as a test user", "type": "action", "libraryId": 5}, {"id": "action-6-demo", "name": "Ran the orphaned account report and remediated", "type": "action", "libraryId": 6}], "outcome": [{"id": "outcome-1-demo", "name": "Provisioning completes within 1 hour of the HR hire event", "type": "outcome", "libraryId": 1}, {"id": "outcome-2-demo", "name": "Every account disabled within 15 minutes of termination", "type": "outcome", "libraryId": 2}, {"id": "outcome-3-demo", "name": "Managers certify access in the product; completion above 95%", "type": "outcome", "libraryId": 3}, {"id": "outcome-4-demo", "name": "Evidence export for the top 10 controls in under 10 minutes", "type": "outcome", "libraryId": 4}, {"id": "outcome-5-demo", "name": "Conflicting requests are blocked or routed for approval", "type": "outcome", "libraryId": 5}, {"id": "outcome-6-demo", "name": "Orphaned account count reduced by 90% in the pilot scope", "type": "outcome", "libraryId": 6}], "criteria": [{"id": "criteria-1-demo", "name": "New hires get day-one access automatically from the HR record", "type": "criteria", "libraryId": 1}, {"id": "criteria-2-demo", "name": "Leavers lose all access the day they leave", "type": "criteria", "libraryId": 2}, {"id": "criteria-3-demo", "name": "Quarterly access reviews run without spreadsheets", "type": "criteria", "libraryId": 3}, {"id": "criteria-4-demo", "name": "Auditors can pull evidence without IT help", "type": "criteria", "libraryId": 4}, {"id": "criteria-5-demo", "name": "Separation-of-duties conflicts are detected before access is granted", "type": "criteria", "libraryId": 5}, {"id": "criteria-6-demo", "name": "Orphaned accounts are found and cleaned up", "type": "criteria", "libraryId": 6}], "solution": [{"id": "solution-1-demo", "name": "Identity Governance", "type": "solution", "libraryId": 1}], "component": [{"id": "component-1-demo", "name": "Lifecycle Management", "type": "component", "libraryId": 1}, {"id": "component-2-demo", "name": "Access Certification", "type": "component", "libraryId": 2}, {"id": "component-3-demo", "name": "Policy and SoD Controls", "type": "component", "libraryId": 3}]}', true, true, false, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-31 16:36:22.762346', '2026-12-31 16:36:22.762346'),
	(2, 'Privileged Access Management evaluation criteria', 'The standard Privileged Access Management success criteria, with the outcome each one proves and the action that shows it.', 'KeyRound', 2, '{"links": [{"toId": "component-4-demo", "type": "solution-component", "fromId": "solution-2-demo"}, {"toId": "criteria-7-demo", "type": "component-criteria", "fromId": "component-4-demo"}, {"toId": "outcome-7-demo", "type": "criteria-outcome", "fromId": "criteria-7-demo"}, {"toId": "action-7-demo", "type": "outcome-action", "fromId": "outcome-7-demo"}, {"toId": "criteria-8-demo", "type": "component-criteria", "fromId": "component-4-demo"}, {"toId": "outcome-8-demo", "type": "criteria-outcome", "fromId": "criteria-8-demo"}, {"toId": "action-8-demo", "type": "outcome-action", "fromId": "outcome-8-demo"}, {"toId": "component-5-demo", "type": "solution-component", "fromId": "solution-2-demo"}, {"toId": "criteria-9-demo", "type": "component-criteria", "fromId": "component-5-demo"}, {"toId": "outcome-9-demo", "type": "criteria-outcome", "fromId": "criteria-9-demo"}, {"toId": "action-9-demo", "type": "outcome-action", "fromId": "outcome-9-demo"}, {"toId": "component-6-demo", "type": "solution-component", "fromId": "solution-2-demo"}, {"toId": "criteria-10-demo", "type": "component-criteria", "fromId": "component-6-demo"}, {"toId": "outcome-10-demo", "type": "criteria-outcome", "fromId": "criteria-10-demo"}, {"toId": "action-10-demo", "type": "outcome-action", "fromId": "outcome-10-demo"}, {"toId": "criteria-11-demo", "type": "component-criteria", "fromId": "component-6-demo"}, {"toId": "outcome-11-demo", "type": "criteria-outcome", "fromId": "criteria-11-demo"}, {"toId": "action-11-demo", "type": "outcome-action", "fromId": "outcome-11-demo"}], "action": [{"id": "action-7-demo", "name": "Imported privileged accounts and assigned owners", "type": "action", "libraryId": 7}, {"id": "action-8-demo", "name": "Checked out and returned a domain admin credential", "type": "action", "libraryId": 8}, {"id": "action-9-demo", "name": "Recorded RDP and SSH sessions and searched them", "type": "action", "libraryId": 9}, {"id": "action-10-demo", "name": "Requested, approved and let a 30-minute elevation expire", "type": "action", "libraryId": 10}, {"id": "action-11-demo", "name": "Moved pilot admins to just-in-time elevation", "type": "action", "libraryId": 11}], "outcome": [{"id": "outcome-7-demo", "name": "100% of privileged accounts have a named owner", "type": "outcome", "libraryId": 7}, {"id": "outcome-8-demo", "name": "Rotation completes within 5 minutes of check-in", "type": "outcome", "libraryId": 8}, {"id": "outcome-9-demo", "name": "Recordings searchable by user, host and command", "type": "outcome", "libraryId": 9}, {"id": "outcome-10-demo", "name": "Elevation granted in under 5 minutes and removed on expiry", "type": "outcome", "libraryId": 10}, {"id": "outcome-11-demo", "name": "Standing admin group members reduced by 80% in the pilot scope", "type": "outcome", "libraryId": 11}], "criteria": [{"id": "criteria-7-demo", "name": "Privileged accounts are inventoried and owned", "type": "criteria", "libraryId": 7}, {"id": "criteria-8-demo", "name": "Shared admin passwords rotate after every use", "type": "criteria", "libraryId": 8}, {"id": "criteria-9-demo", "name": "Every privileged session is recorded and searchable", "type": "criteria", "libraryId": 9}, {"id": "criteria-10-demo", "name": "Admins get elevation only when approved and only for a set time", "type": "criteria", "libraryId": 10}, {"id": "criteria-11-demo", "name": "Standing admin rights are removed", "type": "criteria", "libraryId": 11}], "solution": [{"id": "solution-2-demo", "name": "Privileged Access Management", "type": "solution", "libraryId": 2}], "component": [{"id": "component-4-demo", "name": "Credential Vault", "type": "component", "libraryId": 4}, {"id": "component-5-demo", "name": "Session Management", "type": "component", "libraryId": 5}, {"id": "component-6-demo", "name": "Just-in-Time Elevation", "type": "component", "libraryId": 6}]}', false, true, false, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-31 16:36:22.764207', '2026-12-31 16:36:22.764207'),
	(3, 'Access Analytics evaluation criteria', 'The standard Access Analytics success criteria, with the outcome each one proves and the action that shows it.', 'ChartNoAxesCombined', 3, '{"links": [{"toId": "component-7-demo", "type": "solution-component", "fromId": "solution-3-demo"}, {"toId": "criteria-12-demo", "type": "component-criteria", "fromId": "component-7-demo"}, {"toId": "outcome-12-demo", "type": "criteria-outcome", "fromId": "criteria-12-demo"}, {"toId": "action-12-demo", "type": "outcome-action", "fromId": "outcome-12-demo"}, {"toId": "criteria-13-demo", "type": "component-criteria", "fromId": "component-7-demo"}, {"toId": "outcome-13-demo", "type": "criteria-outcome", "fromId": "criteria-13-demo"}, {"toId": "action-13-demo", "type": "outcome-action", "fromId": "outcome-13-demo"}, {"toId": "component-8-demo", "type": "solution-component", "fromId": "solution-3-demo"}, {"toId": "criteria-14-demo", "type": "component-criteria", "fromId": "component-8-demo"}, {"toId": "outcome-14-demo", "type": "criteria-outcome", "fromId": "criteria-14-demo"}, {"toId": "action-14-demo", "type": "outcome-action", "fromId": "outcome-14-demo"}, {"toId": "criteria-15-demo", "type": "component-criteria", "fromId": "component-8-demo"}, {"toId": "outcome-15-demo", "type": "criteria-outcome", "fromId": "criteria-15-demo"}, {"toId": "action-15-demo", "type": "outcome-action", "fromId": "outcome-15-demo"}], "action": [{"id": "action-12-demo", "name": "Reviewed the risk list with the identity team", "type": "action", "libraryId": 12}, {"id": "action-13-demo", "name": "Granted a high-risk entitlement to a test user", "type": "action", "libraryId": 13}, {"id": "action-14-demo", "name": "Loaded the full test data set and timed the sync", "type": "action", "libraryId": 14}, {"id": "action-15-demo", "name": "Configured the SIEM connector and triggered test events", "type": "action", "libraryId": 15}], "outcome": [{"id": "outcome-12-demo", "name": "Top 50 risky identities listed with the reason for each", "type": "outcome", "libraryId": 12}, {"id": "outcome-13-demo", "name": "New high-risk entitlements alert the owner within 1 hour", "type": "outcome", "libraryId": 13}, {"id": "outcome-14-demo", "name": "Full sync of 50,000 identities in under 30 minutes", "type": "outcome", "libraryId": 14}, {"id": "outcome-15-demo", "name": "Access changes visible in the SIEM within 5 minutes", "type": "outcome", "libraryId": 15}], "criteria": [{"id": "criteria-12-demo", "name": "High-risk identities are ranked automatically", "type": "criteria", "libraryId": 12}, {"id": "criteria-13-demo", "name": "Risky access is flagged when it is granted", "type": "criteria", "libraryId": 13}, {"id": "criteria-14-demo", "name": "The platform handles our identity volume", "type": "criteria", "libraryId": 14}, {"id": "criteria-15-demo", "name": "Security events flow into the SIEM", "type": "criteria", "libraryId": 15}], "solution": [{"id": "solution-3-demo", "name": "Access Analytics", "type": "solution", "libraryId": 3}], "component": [{"id": "component-7-demo", "name": "Risk Scoring", "type": "component", "libraryId": 7}, {"id": "component-8-demo", "name": "Reporting and Integrations", "type": "component", "libraryId": 8}]}', false, true, false, true, 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-31 16:36:22.765272', '2026-12-31 16:36:22.765272');


--
-- Data for Name: value_mappings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.value_mappings VALUES
	(1, 'Reduce audit preparation time', 'Evidence is produced from the platform instead of spreadsheets.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.400984', NULL),
	(2, 'Lower access-related risk', 'Fewer standing and orphaned entitlements.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.400984', NULL),
	(3, 'Cut help desk workload', 'Fewer manual access tickets.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.400984', NULL),
	(4, 'Contain privileged account misuse', 'No shared or standing admin credentials.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.440715', NULL),
	(5, 'Pass privileged access audit findings', 'Recorded, attributable admin sessions.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.440715', NULL),
	(6, 'Speed up admin work', 'Approved elevation in minutes, not tickets.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.440715', NULL),
	(7, 'See identity risk in one place', 'One risk view across directories and applications.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.461759', NULL),
	(8, 'Feed the security operations center', 'Access signals reach the SIEM.', false, true, false, 'demo-staff-specialist', 'demo-staff-specialist', true, '2026-12-31 16:36:22.461759', NULL);


--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: webhook_deliveries; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.webhook_deliveries VALUES
	(1, 1, 'project.status_changed', NULL, 1, 200, '{"ok":true}', 183, '{"event": "project.status_changed", "source": "CriteriaIQ", "project": {"id": 1, "name": "RS-AAN-1", "status": "Completed", "account": "[demo] Robel and Sons"}}', NULL, 1, true, '2026-12-14 05:04:00.183', '2026-12-14 05:04:00', true),
	(2, 1, 'map.phase.completed', NULL, 1, 502, 'Bad Gateway', 630, '{"event": "map.phase.completed", "source": "CriteriaIQ", "project": {"id": 1, "name": "RS-AAN-1", "status": "Completed", "account": "[demo] Robel and Sons"}}', 'HTTP 502: Bad Gateway', 1, false, '2026-12-18 04:15:00.63', '2026-12-18 04:15:00', true),
	(3, 1, 'map.phase.completed', NULL, 1, 200, '{"ok":true}', 671, '{"event": "map.phase.completed", "source": "CriteriaIQ", "project": {"id": 1, "name": "RS-AAN-1", "status": "Completed", "account": "[demo] Robel and Sons"}}', NULL, 2, true, '2026-12-18 04:16:00.671', '2026-12-18 04:16:00', true),
	(4, 1, 'project.created', NULL, 1, 200, '{"ok":true}', 180, '{"event": "project.created", "source": "CriteriaIQ", "project": {"id": 1, "name": "RS-AAN-1", "status": "Completed", "account": "[demo] Robel and Sons"}}', NULL, 1, true, '2026-12-18 19:49:00.18', '2026-12-18 19:49:00', true),
	(5, 1, 'project.created', NULL, 2, 200, '{"ok":true}', 454, '{"event": "project.created", "source": "CriteriaIQ", "project": {"id": 2, "name": "BP-AAN-PAM-2", "status": "Planning", "account": "[demo] Bruen - Pfannerstill"}}', NULL, 1, true, '2026-12-25 20:48:00.454', '2026-12-25 20:48:00', true),
	(6, 2, 'project.status_changed', NULL, 1, 200, '{"ok":true}', 147, '{"event": "project.status_changed", "source": "CriteriaIQ", "project": {"id": 1, "name": "RS-AAN-1", "status": "Completed", "account": "[demo] Robel and Sons"}}', NULL, 1, true, '2026-12-21 00:00:00.147', '2026-12-21 00:00:00', true);


--
-- Data for Name: webhooks; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.webhooks VALUES
	(1, '[demo] n8n: project events', 'Sends project events to the sales operations workflow in n8n.', 'n8n', 'https://n8n.demo.criteriaiq.invalid/webhook/criteriaiq-events', NULL, '{"data": "{{json metadata}}", "event": "{{triggerKey}}", "source": "CriteriaIQ", "projectId": "{{json projectId}}", "occurredAt": "{{occurredAt}}"}', NULL, false, true, 3, 30000, '["project.created", "project.status_changed", "map.phase.completed"]', 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-31 16:36:22.811486', '2026-12-31 16:36:22.811486', true),
	(2, '[demo] Teams: SE channel', 'Posts status changes to the Solutions Engineering channel.', 'teams', 'https://teams.demo.criteriaiq.invalid/webhookb2/se-channel', NULL, '{"text": "{{projectName}} is now {{projectStatus}}", "@type": "MessageCard", "summary": "{{triggerKey}} - {{projectName}}"}', NULL, false, true, 3, 30000, '["project.status_changed", "risk.level_changed"]', 'demo-staff-specialist', 'demo-staff-specialist', '2026-12-31 16:36:22.814568', '2026-12-31 16:36:22.814568', true);


--
-- Data for Name: widget_configs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: access_code_audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.access_code_audit_log_id_seq', 1, false);


--
-- Name: access_code_usage_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.access_code_usage_id_seq', 1, false);


--
-- Name: access_codes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.access_codes_id_seq', 1, false);


--
-- Name: account_crm_dismissals_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.account_crm_dismissals_id_seq', 1, false);


--
-- Name: action_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.action_items_id_seq', 15, true);


--
-- Name: activity_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.activity_logs_id_seq', 6, true);


--
-- Name: ai_provider_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ai_provider_configs_id_seq', 1, false);


--
-- Name: allowed_domains_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.allowed_domains_id_seq', 1, false);


--
-- Name: announcement_reads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.announcement_reads_id_seq', 1, false);


--
-- Name: api_keys_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.api_keys_id_seq', 1, false);


--
-- Name: app_themes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.app_themes_id_seq', 1, false);


--
-- Name: archive_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.archive_log_id_seq', 1, false);


--
-- Name: archived_customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.archived_customers_id_seq', 1, false);


--
-- Name: archived_projects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.archived_projects_id_seq', 1, false);


--
-- Name: assessment_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.assessment_jobs_id_seq', 3, true);


--
-- Name: assessment_rulesets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.assessment_rulesets_id_seq', 1, false);


--
-- Name: assumption_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.assumption_categories_id_seq', 1, false);


--
-- Name: assumptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.assumptions_id_seq', 4, true);


--
-- Name: audit_logins_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logins_id_seq', 1, false);


--
-- Name: automation_run_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.automation_run_logs_id_seq', 55, true);


--
-- Name: branding_assets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.branding_assets_id_seq', 1, false);


--
-- Name: client_error_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.client_error_logs_id_seq', 1, false);


--
-- Name: code_scripts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.code_scripts_id_seq', 6, true);


--
-- Name: competitor_activity_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_activity_id_seq', 3, true);


--
-- Name: competitor_documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_documents_id_seq', 1, false);


--
-- Name: competitor_links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_links_id_seq', 1, false);


--
-- Name: competitor_solutions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_solutions_id_seq', 4, true);


--
-- Name: competitor_spaces_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_spaces_id_seq', 4, true);


--
-- Name: competitor_tags_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitor_tags_id_seq', 1, false);


--
-- Name: competitors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.competitors_id_seq', 3, true);


--
-- Name: compliance_regulations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.compliance_regulations_id_seq', 1, false);


--
-- Name: components_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.components_id_seq', 8, true);


--
-- Name: criteria_agreements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.criteria_agreements_id_seq', 2, true);


--
-- Name: criteria_library_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.criteria_library_id_seq', 15, true);


--
-- Name: criteria_outcomes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.criteria_outcomes_id_seq', 15, true);


--
-- Name: criteria_value_mappings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.criteria_value_mappings_id_seq', 15, true);


--
-- Name: custom_reports_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.custom_reports_id_seq', 3, true);


--
-- Name: customer_access_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_access_id_seq', 6, true);


--
-- Name: customer_competitors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_competitors_id_seq', 2, true);


--
-- Name: customer_status_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_status_configs_id_seq', 9, true);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customers_id_seq', 2, true);


--
-- Name: dashboard_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dashboard_configs_id_seq', 1, false);


--
-- Name: dashboard_layouts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dashboard_layouts_id_seq', 1, false);


--
-- Name: dashboard_metrics_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dashboard_metrics_id_seq', 17, true);


--
-- Name: db_connections_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.db_connections_id_seq', 1, false);


--
-- Name: demo_mode_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.demo_mode_events_id_seq', 1, false);


--
-- Name: dependencies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dependencies_id_seq', 4, true);


--
-- Name: dependency_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dependency_categories_id_seq', 1, false);


--
-- Name: docs_content_cache_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.docs_content_cache_id_seq', 1, false);


--
-- Name: docs_repository_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.docs_repository_configs_id_seq', 1, false);


--
-- Name: docs_sidebar_structure_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.docs_sidebar_structure_id_seq', 1, false);


--
-- Name: docs_sync_schedule_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.docs_sync_schedule_id_seq', 1, false);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.documents_id_seq', 13, true);


--
-- Name: domain_audit_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.domain_audit_log_id_seq', 1, false);


--
-- Name: email_automation_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_automation_config_id_seq', 1, false);


--
-- Name: email_configuration_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_configuration_id_seq', 1, false);


--
-- Name: email_designs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_designs_id_seq', 1, true);


--
-- Name: email_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_logs_id_seq', 13, true);


--
-- Name: email_rule_actions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_rule_actions_id_seq', 10, true);


--
-- Name: email_rule_audits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_rule_audits_id_seq', 6, true);


--
-- Name: email_rule_conditions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_rule_conditions_id_seq', 4, true);


--
-- Name: email_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_rules_id_seq', 6, true);


--
-- Name: email_schedules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_schedules_id_seq', 4, true);


--
-- Name: email_templates_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_templates_id_seq', 22, true);


--
-- Name: email_triggers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.email_triggers_id_seq', 1, false);


--
-- Name: end_date_flags_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.end_date_flags_id_seq', 1, false);


--
-- Name: evaluation_request_products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evaluation_request_products_id_seq', 1, false);


--
-- Name: evaluation_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evaluation_requests_id_seq', 1, true);


--
-- Name: expected_outcomes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expected_outcomes_id_seq', 15, true);


--
-- Name: flight_deck_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.flight_deck_configs_id_seq', 1, false);


--
-- Name: flight_deck_tips_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.flight_deck_tips_id_seq', 1, false);


--
-- Name: holiday_calendars_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.holiday_calendars_id_seq', 1, false);


--
-- Name: holiday_dates_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.holiday_dates_id_seq', 1, false);


--
-- Name: industries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.industries_id_seq', 1, false);


--
-- Name: industry_compliance_regulations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.industry_compliance_regulations_id_seq', 1, false);


--
-- Name: infrastructure_profiles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.infrastructure_profiles_id_seq', 2, true);


--
-- Name: job_runs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.job_runs_id_seq', 1, false);


--
-- Name: journey_stages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.journey_stages_id_seq', 5, true);


--
-- Name: kanban_audit_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kanban_audit_events_id_seq', 1, false);


--
-- Name: links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.links_id_seq', 10, true);


--
-- Name: map_assignment_overrides_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_assignment_overrides_id_seq', 1, false);


--
-- Name: map_automation_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_automation_config_id_seq', 1, false);


--
-- Name: map_links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_links_id_seq', 1, false);


--
-- Name: map_phases_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_phases_id_seq', 6, true);


--
-- Name: map_steps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_steps_id_seq', 15, true);


--
-- Name: map_task_criteria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_task_criteria_id_seq', 6, true);


--
-- Name: map_tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_tasks_id_seq', 20, true);


--
-- Name: map_template_applications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_template_applications_id_seq', 2, true);


--
-- Name: map_template_phases_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_template_phases_id_seq', 8, true);


--
-- Name: map_template_steps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_template_steps_id_seq', 27, true);


--
-- Name: map_template_tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_template_tasks_id_seq', 20, true);


--
-- Name: map_templates_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_templates_id_seq', 4, true);


--
-- Name: mcp_tool_calls_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.mcp_tool_calls_id_seq', 27, true);


--
-- Name: metric_snapshots_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.metric_snapshots_id_seq', 216, true);


--
-- Name: n8n_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.n8n_config_id_seq', 1, false);


--
-- Name: outcome_actions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.outcome_actions_id_seq', 15, true);


--
-- Name: outcome_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.outcome_config_id_seq', 1, false);


--
-- Name: outcome_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.outcome_requests_id_seq', 1, false);


--
-- Name: outlook_map_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.outlook_map_events_id_seq', 1, false);


--
-- Name: portal_resources_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.portal_resources_id_seq', 3, true);


--
-- Name: product_actions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_actions_id_seq', 15, true);


--
-- Name: product_components_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_components_id_seq', 8, true);


--
-- Name: product_criteria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_criteria_id_seq', 15, true);


--
-- Name: product_outcomes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_outcomes_id_seq', 15, true);


--
-- Name: product_value_mappings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_value_mappings_id_seq', 8, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 3, true);


--
-- Name: project_assumptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_assumptions_id_seq', 4, true);


--
-- Name: project_audits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_audits_id_seq', 4, true);


--
-- Name: project_competitors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_competitors_id_seq', 1, true);


--
-- Name: project_dependencies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_dependencies_id_seq', 6, true);


--
-- Name: project_gap_links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_gap_links_id_seq', 1, false);


--
-- Name: project_gaps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_gaps_id_seq', 2, true);


--
-- Name: project_handoff_contacts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_handoff_contacts_id_seq', 1, false);


--
-- Name: project_map_notification_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_map_notification_settings_id_seq', 1, false);


--
-- Name: project_maps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_maps_id_seq', 2, true);


--
-- Name: project_message_reads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_message_reads_id_seq', 1, false);


--
-- Name: project_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_messages_id_seq', 5, true);


--
-- Name: project_outcomes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_outcomes_id_seq', 1, false);


--
-- Name: project_risk_predictions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.project_risk_predictions_id_seq', 1, false);


--
-- Name: projects_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.projects_id_seq', 2, true);


--
-- Name: ranking_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ranking_configs_id_seq', 5, true);


--
-- Name: report_executions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.report_executions_id_seq', 1, false);


--
-- Name: risk_alerts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.risk_alerts_id_seq', 1, false);


--
-- Name: risk_criteria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.risk_criteria_id_seq', 1, false);


--
-- Name: risk_level_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.risk_level_configs_id_seq', 3, true);


--
-- Name: role_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.role_permissions_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 11, true);


--
-- Name: salesforce_describe_cache_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_describe_cache_id_seq', 1, false);


--
-- Name: salesforce_field_mappings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_field_mappings_id_seq', 1, false);


--
-- Name: salesforce_oauth_config_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_oauth_config_id_seq', 1, false);


--
-- Name: salesforce_record_links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_record_links_id_seq', 1, false);


--
-- Name: salesforce_sync_policies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_sync_policies_id_seq', 1, false);


--
-- Name: salesforce_sync_queue_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_sync_queue_id_seq', 1, false);


--
-- Name: salesforce_sync_run_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_sync_run_items_id_seq', 1, false);


--
-- Name: salesforce_sync_runs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_sync_runs_id_seq', 1, false);


--
-- Name: salesforce_value_maps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.salesforce_value_maps_id_seq', 1, false);


--
-- Name: schema_migration_audit_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.schema_migration_audit_id_seq', 1, false);


--
-- Name: solution_icon_metadata_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.solution_icon_metadata_id_seq', 1, false);


--
-- Name: status_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.status_configs_id_seq', 8, true);


--
-- Name: storage_configuration_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.storage_configuration_id_seq', 1, false);


--
-- Name: subteams_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subteams_id_seq', 5, true);


--
-- Name: success_criteria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.success_criteria_id_seq', 10, true);


--
-- Name: support_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_requests_id_seq', 2, true);


--
-- Name: system_announcements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.system_announcements_id_seq', 2, true);


--
-- Name: system_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.system_settings_id_seq', 1, true);


--
-- Name: tags_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tags_id_seq', 6, true);


--
-- Name: teams_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.teams_id_seq', 2, true);


--
-- Name: technology_spaces_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.technology_spaces_id_seq', 2, true);


--
-- Name: user_accounts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_accounts_id_seq', 1, false);


--
-- Name: user_board_preferences_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_board_preferences_id_seq', 1, false);


--
-- Name: user_email_preferences_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_email_preferences_id_seq', 1, false);


--
-- Name: user_integrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_integrations_id_seq', 1, false);


--
-- Name: user_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_notifications_id_seq', 1, true);


--
-- Name: user_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_permissions_id_seq', 1, false);


--
-- Name: user_report_favorites_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_report_favorites_id_seq', 1, false);


--
-- Name: user_time_off_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_time_off_id_seq', 1, false);


--
-- Name: validation_criteria_template_links_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.validation_criteria_template_links_id_seq', 1, false);


--
-- Name: validation_criteria_templates_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.validation_criteria_templates_id_seq', 3, true);


--
-- Name: value_mappings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.value_mappings_id_seq', 8, true);


--
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.webhook_deliveries_id_seq', 6, true);


--
-- Name: webhooks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.webhooks_id_seq', 2, true);


--
-- Name: widget_configs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.widget_configs_id_seq', 1, false);


--
-- Name: access_code_audit_log access_code_audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_audit_log
    ADD CONSTRAINT access_code_audit_log_pkey PRIMARY KEY (id);


--
-- Name: access_code_usage access_code_usage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_usage
    ADD CONSTRAINT access_code_usage_pkey PRIMARY KEY (id);


--
-- Name: access_codes access_codes_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_codes
    ADD CONSTRAINT access_codes_code_unique UNIQUE (code);


--
-- Name: access_codes access_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_codes
    ADD CONSTRAINT access_codes_pkey PRIMARY KEY (id);


--
-- Name: account_crm_dismissals account_crm_dismissals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_crm_dismissals
    ADD CONSTRAINT account_crm_dismissals_pkey PRIMARY KEY (id);


--
-- Name: account_holiday_calendars account_holiday_calendars_account_id_calendar_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_holiday_calendars
    ADD CONSTRAINT account_holiday_calendars_account_id_calendar_id_pk PRIMARY KEY (account_id, calendar_id);


--
-- Name: action_items action_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.action_items
    ADD CONSTRAINT action_items_pkey PRIMARY KEY (id);


--
-- Name: activity_logs activity_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_pkey PRIMARY KEY (id);


--
-- Name: ai_provider_configs ai_provider_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_configs
    ADD CONSTRAINT ai_provider_configs_pkey PRIMARY KEY (id);


--
-- Name: allowed_domains allowed_domains_domain_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allowed_domains
    ADD CONSTRAINT allowed_domains_domain_unique UNIQUE (domain);


--
-- Name: allowed_domains allowed_domains_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allowed_domains
    ADD CONSTRAINT allowed_domains_pkey PRIMARY KEY (id);


--
-- Name: announcement_reads announcement_reads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_pkey PRIMARY KEY (id);


--
-- Name: api_keys api_keys_key_hash_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_key_hash_unique UNIQUE (key_hash);


--
-- Name: api_keys api_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_pkey PRIMARY KEY (id);


--
-- Name: app_state app_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_state
    ADD CONSTRAINT app_state_pkey PRIMARY KEY (id);


--
-- Name: app_themes app_themes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_themes
    ADD CONSTRAINT app_themes_pkey PRIMARY KEY (id);


--
-- Name: archive_log archive_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archive_log
    ADD CONSTRAINT archive_log_pkey PRIMARY KEY (id);


--
-- Name: archived_activity_logs archived_activity_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_activity_logs
    ADD CONSTRAINT archived_activity_logs_pkey PRIMARY KEY (id);


--
-- Name: archived_customer_access archived_customer_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_customer_access
    ADD CONSTRAINT archived_customer_access_pkey PRIMARY KEY (id);


--
-- Name: archived_customers archived_customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_customers
    ADD CONSTRAINT archived_customers_pkey PRIMARY KEY (id);


--
-- Name: archived_project_audits archived_project_audits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_project_audits
    ADD CONSTRAINT archived_project_audits_pkey PRIMARY KEY (id);


--
-- Name: archived_projects archived_projects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_projects
    ADD CONSTRAINT archived_projects_pkey PRIMARY KEY (id);


--
-- Name: archived_success_criteria archived_success_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_success_criteria
    ADD CONSTRAINT archived_success_criteria_pkey PRIMARY KEY (id);


--
-- Name: archived_users archived_users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_users
    ADD CONSTRAINT archived_users_email_unique UNIQUE (email);


--
-- Name: archived_users archived_users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_users
    ADD CONSTRAINT archived_users_pkey PRIMARY KEY (id);


--
-- Name: assessment_jobs assessment_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_jobs
    ADD CONSTRAINT assessment_jobs_pkey PRIMARY KEY (id);


--
-- Name: assessment_rulesets assessment_rulesets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_rulesets
    ADD CONSTRAINT assessment_rulesets_pkey PRIMARY KEY (id);


--
-- Name: assumption_categories assumption_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumption_categories
    ADD CONSTRAINT assumption_categories_pkey PRIMARY KEY (id);


--
-- Name: assumptions assumptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions
    ADD CONSTRAINT assumptions_pkey PRIMARY KEY (id);


--
-- Name: audit_logins_cleanup_state audit_logins_cleanup_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logins_cleanup_state
    ADD CONSTRAINT audit_logins_cleanup_state_pkey PRIMARY KEY (id);


--
-- Name: audit_logins audit_logins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logins
    ADD CONSTRAINT audit_logins_pkey PRIMARY KEY (id);


--
-- Name: auth_rate_limits auth_rate_limits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_rate_limits
    ADD CONSTRAINT auth_rate_limits_pkey PRIMARY KEY (bucket_key);


--
-- Name: automation_run_logs automation_run_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.automation_run_logs
    ADD CONSTRAINT automation_run_logs_pkey PRIMARY KEY (id);


--
-- Name: branding_assets branding_assets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branding_assets
    ADD CONSTRAINT branding_assets_pkey PRIMARY KEY (id);


--
-- Name: client_error_logs client_error_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client_error_logs
    ADD CONSTRAINT client_error_logs_pkey PRIMARY KEY (id);


--
-- Name: code_scripts code_scripts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.code_scripts
    ADD CONSTRAINT code_scripts_pkey PRIMARY KEY (id);


--
-- Name: competitor_activity competitor_activity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_activity
    ADD CONSTRAINT competitor_activity_pkey PRIMARY KEY (id);


--
-- Name: competitor_documents competitor_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_documents
    ADD CONSTRAINT competitor_documents_pkey PRIMARY KEY (id);


--
-- Name: competitor_links competitor_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_links
    ADD CONSTRAINT competitor_links_pkey PRIMARY KEY (id);


--
-- Name: competitor_solutions competitor_solutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_solutions
    ADD CONSTRAINT competitor_solutions_pkey PRIMARY KEY (id);


--
-- Name: competitor_spaces competitor_spaces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_spaces
    ADD CONSTRAINT competitor_spaces_pkey PRIMARY KEY (id);


--
-- Name: competitor_tags competitor_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_tags
    ADD CONSTRAINT competitor_tags_pkey PRIMARY KEY (id);


--
-- Name: competitors competitors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitors
    ADD CONSTRAINT competitors_pkey PRIMARY KEY (id);


--
-- Name: competitors competitors_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitors
    ADD CONSTRAINT competitors_slug_unique UNIQUE (slug);


--
-- Name: compliance_regulations compliance_regulations_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compliance_regulations
    ADD CONSTRAINT compliance_regulations_name_unique UNIQUE (name);


--
-- Name: compliance_regulations compliance_regulations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compliance_regulations
    ADD CONSTRAINT compliance_regulations_pkey PRIMARY KEY (id);


--
-- Name: components components_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.components
    ADD CONSTRAINT components_pkey PRIMARY KEY (id);


--
-- Name: criteria_agreements criteria_agreements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_agreements
    ADD CONSTRAINT criteria_agreements_pkey PRIMARY KEY (id);


--
-- Name: criteria_library criteria_library_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_library
    ADD CONSTRAINT criteria_library_pkey PRIMARY KEY (id);


--
-- Name: criteria_outcomes criteria_outcomes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_outcomes
    ADD CONSTRAINT criteria_outcomes_pkey PRIMARY KEY (id);


--
-- Name: criteria_value_mappings criteria_value_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_value_mappings
    ADD CONSTRAINT criteria_value_mappings_pkey PRIMARY KEY (id);


--
-- Name: custom_reports custom_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.custom_reports
    ADD CONSTRAINT custom_reports_pkey PRIMARY KEY (id);


--
-- Name: customer_access customer_access_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_access
    ADD CONSTRAINT customer_access_pkey PRIMARY KEY (id);


--
-- Name: customer_competitors customer_competitors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_competitors
    ADD CONSTRAINT customer_competitors_pkey PRIMARY KEY (id);


--
-- Name: customer_status_configs customer_status_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_status_configs
    ADD CONSTRAINT customer_status_configs_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: dashboard_configs dashboard_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_configs
    ADD CONSTRAINT dashboard_configs_pkey PRIMARY KEY (id);


--
-- Name: dashboard_layouts dashboard_layouts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_layouts
    ADD CONSTRAINT dashboard_layouts_pkey PRIMARY KEY (id);


--
-- Name: dashboard_metrics dashboard_metrics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_metrics
    ADD CONSTRAINT dashboard_metrics_pkey PRIMARY KEY (id);


--
-- Name: db_connections db_connections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.db_connections
    ADD CONSTRAINT db_connections_pkey PRIMARY KEY (id);


--
-- Name: demo_mode_events demo_mode_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.demo_mode_events
    ADD CONSTRAINT demo_mode_events_pkey PRIMARY KEY (id);


--
-- Name: dependencies dependencies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies
    ADD CONSTRAINT dependencies_pkey PRIMARY KEY (id);


--
-- Name: dependency_categories dependency_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependency_categories
    ADD CONSTRAINT dependency_categories_pkey PRIMARY KEY (id);


--
-- Name: docs_content_cache docs_content_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_content_cache
    ADD CONSTRAINT docs_content_cache_pkey PRIMARY KEY (id);


--
-- Name: docs_repository_configs docs_repository_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_repository_configs
    ADD CONSTRAINT docs_repository_configs_pkey PRIMARY KEY (id);


--
-- Name: docs_sidebar_structure docs_sidebar_structure_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sidebar_structure
    ADD CONSTRAINT docs_sidebar_structure_pkey PRIMARY KEY (id);


--
-- Name: docs_sync_schedule docs_sync_schedule_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sync_schedule
    ADD CONSTRAINT docs_sync_schedule_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: domain_audit_log domain_audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.domain_audit_log
    ADD CONSTRAINT domain_audit_log_pkey PRIMARY KEY (id);


--
-- Name: email_automation_config email_automation_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_automation_config
    ADD CONSTRAINT email_automation_config_pkey PRIMARY KEY (id);


--
-- Name: email_configuration email_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_configuration
    ADD CONSTRAINT email_configuration_pkey PRIMARY KEY (id);


--
-- Name: email_designs email_designs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_designs
    ADD CONSTRAINT email_designs_pkey PRIMARY KEY (id);


--
-- Name: email_hourly_send_counts email_hourly_send_counts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_hourly_send_counts
    ADD CONSTRAINT email_hourly_send_counts_pkey PRIMARY KEY (hour_start);


--
-- Name: email_logs email_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_logs
    ADD CONSTRAINT email_logs_pkey PRIMARY KEY (id);


--
-- Name: email_rule_actions email_rule_actions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_actions
    ADD CONSTRAINT email_rule_actions_pkey PRIMARY KEY (id);


--
-- Name: email_rule_audits email_rule_audits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_audits
    ADD CONSTRAINT email_rule_audits_pkey PRIMARY KEY (id);


--
-- Name: email_rule_conditions email_rule_conditions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_conditions
    ADD CONSTRAINT email_rule_conditions_pkey PRIMARY KEY (id);


--
-- Name: email_rules email_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rules
    ADD CONSTRAINT email_rules_pkey PRIMARY KEY (id);


--
-- Name: email_schedules email_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_schedules
    ADD CONSTRAINT email_schedules_pkey PRIMARY KEY (id);


--
-- Name: email_templates email_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates
    ADD CONSTRAINT email_templates_pkey PRIMARY KEY (id);


--
-- Name: email_templates email_templates_template_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates
    ADD CONSTRAINT email_templates_template_key_unique UNIQUE (template_key);


--
-- Name: email_triggers email_triggers_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_triggers
    ADD CONSTRAINT email_triggers_key_unique UNIQUE (key);


--
-- Name: email_triggers email_triggers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_triggers
    ADD CONSTRAINT email_triggers_pkey PRIMARY KEY (id);


--
-- Name: end_date_flags end_date_flags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.end_date_flags
    ADD CONSTRAINT end_date_flags_pkey PRIMARY KEY (id);


--
-- Name: evaluation_request_products evaluation_request_products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_request_products
    ADD CONSTRAINT evaluation_request_products_pkey PRIMARY KEY (id);


--
-- Name: evaluation_requests evaluation_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_requests
    ADD CONSTRAINT evaluation_requests_pkey PRIMARY KEY (id);


--
-- Name: expected_outcomes expected_outcomes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expected_outcomes
    ADD CONSTRAINT expected_outcomes_pkey PRIMARY KEY (id);


--
-- Name: flight_deck_configs flight_deck_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_configs
    ADD CONSTRAINT flight_deck_configs_pkey PRIMARY KEY (id);


--
-- Name: flight_deck_tips flight_deck_tips_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_tips
    ADD CONSTRAINT flight_deck_tips_pkey PRIMARY KEY (id);


--
-- Name: holiday_calendars holiday_calendars_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_calendars
    ADD CONSTRAINT holiday_calendars_code_unique UNIQUE (code);


--
-- Name: holiday_calendars holiday_calendars_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_calendars
    ADD CONSTRAINT holiday_calendars_pkey PRIMARY KEY (id);


--
-- Name: holiday_dates holiday_dates_calendar_date_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_dates
    ADD CONSTRAINT holiday_dates_calendar_date_unique UNIQUE (calendar_id, date);


--
-- Name: holiday_dates holiday_dates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_dates
    ADD CONSTRAINT holiday_dates_pkey PRIMARY KEY (id);


--
-- Name: hubspot_connection hubspot_connection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hubspot_connection
    ADD CONSTRAINT hubspot_connection_pkey PRIMARY KEY (id);


--
-- Name: hubspot_owners hubspot_owners_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hubspot_owners
    ADD CONSTRAINT hubspot_owners_pkey PRIMARY KEY (id);


--
-- Name: impactiq_connection impactiq_connection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impactiq_connection
    ADD CONSTRAINT impactiq_connection_pkey PRIMARY KEY (id);


--
-- Name: industries industries_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industries
    ADD CONSTRAINT industries_name_unique UNIQUE (name);


--
-- Name: industries industries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industries
    ADD CONSTRAINT industries_pkey PRIMARY KEY (id);


--
-- Name: industry_compliance_regulations industry_compliance_regulations_industry_regulation_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industry_compliance_regulations
    ADD CONSTRAINT industry_compliance_regulations_industry_regulation_unique UNIQUE NULLS NOT DISTINCT (industry_id, compliance_regulation_id);


--
-- Name: industry_compliance_regulations industry_compliance_regulations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industry_compliance_regulations
    ADD CONSTRAINT industry_compliance_regulations_pkey PRIMARY KEY (id);


--
-- Name: infrastructure_profiles infrastructure_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.infrastructure_profiles
    ADD CONSTRAINT infrastructure_profiles_pkey PRIMARY KEY (id);


--
-- Name: job_config job_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_config
    ADD CONSTRAINT job_config_pkey PRIMARY KEY (job_key);


--
-- Name: job_runs job_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_runs
    ADD CONSTRAINT job_runs_pkey PRIMARY KEY (id);


--
-- Name: journey_stages journey_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.journey_stages
    ADD CONSTRAINT journey_stages_pkey PRIMARY KEY (id);


--
-- Name: kanban_audit_events kanban_audit_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kanban_audit_events
    ADD CONSTRAINT kanban_audit_events_pkey PRIMARY KEY (id);


--
-- Name: links links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.links
    ADD CONSTRAINT links_pkey PRIMARY KEY (id);


--
-- Name: map_assignment_overrides map_assignment_overrides_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_assignment_overrides
    ADD CONSTRAINT map_assignment_overrides_pkey PRIMARY KEY (id);


--
-- Name: map_automation_config map_automation_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_automation_config
    ADD CONSTRAINT map_automation_config_pkey PRIMARY KEY (id);


--
-- Name: map_automation_config map_automation_config_project_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_automation_config
    ADD CONSTRAINT map_automation_config_project_id_unique UNIQUE (project_id);


--
-- Name: map_links map_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_links
    ADD CONSTRAINT map_links_pkey PRIMARY KEY (id);


--
-- Name: map_phases map_phases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_pkey PRIMARY KEY (id);


--
-- Name: map_steps map_steps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_pkey PRIMARY KEY (id);


--
-- Name: map_task_criteria map_task_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria
    ADD CONSTRAINT map_task_criteria_pkey PRIMARY KEY (id);


--
-- Name: map_tasks map_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_pkey PRIMARY KEY (id);


--
-- Name: map_template_applications map_template_applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_applications
    ADD CONSTRAINT map_template_applications_pkey PRIMARY KEY (id);


--
-- Name: map_template_phases map_template_phases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases
    ADD CONSTRAINT map_template_phases_pkey PRIMARY KEY (id);


--
-- Name: map_template_steps map_template_steps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_steps
    ADD CONSTRAINT map_template_steps_pkey PRIMARY KEY (id);


--
-- Name: map_template_tasks map_template_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_tasks
    ADD CONSTRAINT map_template_tasks_pkey PRIMARY KEY (id);


--
-- Name: map_templates map_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_templates
    ADD CONSTRAINT map_templates_pkey PRIMARY KEY (id);


--
-- Name: mcp_tool_calls mcp_tool_calls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mcp_tool_calls
    ADD CONSTRAINT mcp_tool_calls_pkey PRIMARY KEY (id);


--
-- Name: metric_snapshots metric_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metric_snapshots
    ADD CONSTRAINT metric_snapshots_pkey PRIMARY KEY (id);


--
-- Name: mfa_events mfa_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mfa_events
    ADD CONSTRAINT mfa_events_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_codes mfa_recovery_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: n8n_config n8n_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.n8n_config
    ADD CONSTRAINT n8n_config_pkey PRIMARY KEY (id);


--
-- Name: outcome_actions outcome_actions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_actions
    ADD CONSTRAINT outcome_actions_pkey PRIMARY KEY (id);


--
-- Name: outcome_config outcome_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_config
    ADD CONSTRAINT outcome_config_pkey PRIMARY KEY (id);


--
-- Name: outcome_requests outcome_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_requests
    ADD CONSTRAINT outcome_requests_pkey PRIMARY KEY (id);


--
-- Name: outcome_requests outcome_requests_project_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_requests
    ADD CONSTRAINT outcome_requests_project_id_unique UNIQUE (project_id);


--
-- Name: outlook_map_events outlook_map_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_map_events
    ADD CONSTRAINT outlook_map_events_pkey PRIMARY KEY (id);


--
-- Name: outlook_map_events outlook_map_events_user_item; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_map_events
    ADD CONSTRAINT outlook_map_events_user_item UNIQUE (user_id, item_type, item_id);


--
-- Name: outlook_signin_config outlook_signin_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_signin_config
    ADD CONSTRAINT outlook_signin_config_pkey PRIMARY KEY (id);


--
-- Name: page_view_daily page_view_daily_day_page_key_user_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_view_daily
    ADD CONSTRAINT page_view_daily_day_page_key_user_id_pk PRIMARY KEY (day, page_key, user_id);


--
-- Name: portal_resources portal_resources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.portal_resources
    ADD CONSTRAINT portal_resources_pkey PRIMARY KEY (id);


--
-- Name: product_actions product_actions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_actions
    ADD CONSTRAINT product_actions_pkey PRIMARY KEY (id);


--
-- Name: product_components product_components_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_components
    ADD CONSTRAINT product_components_pkey PRIMARY KEY (id);


--
-- Name: product_criteria product_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_criteria
    ADD CONSTRAINT product_criteria_pkey PRIMARY KEY (id);


--
-- Name: product_outcomes product_outcomes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_outcomes
    ADD CONSTRAINT product_outcomes_pkey PRIMARY KEY (id);


--
-- Name: product_value_mappings product_value_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_value_mappings
    ADD CONSTRAINT product_value_mappings_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: project_assumptions project_assumptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_pkey PRIMARY KEY (id);


--
-- Name: project_audits project_audits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_audits
    ADD CONSTRAINT project_audits_pkey PRIMARY KEY (id);


--
-- Name: project_competitors project_competitors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_pkey PRIMARY KEY (id);


--
-- Name: project_crm_close_state project_crm_close_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_crm_close_state
    ADD CONSTRAINT project_crm_close_state_pkey PRIMARY KEY (project_id);


--
-- Name: project_dependencies project_dependencies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_pkey PRIMARY KEY (id);


--
-- Name: project_gap_links project_gap_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links
    ADD CONSTRAINT project_gap_links_pkey PRIMARY KEY (id);


--
-- Name: project_gaps project_gaps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gaps
    ADD CONSTRAINT project_gaps_pkey PRIMARY KEY (id);


--
-- Name: project_handoff_contacts project_handoff_contacts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_handoff_contacts
    ADD CONSTRAINT project_handoff_contacts_pkey PRIMARY KEY (id);


--
-- Name: project_map_notification_settings project_map_notification_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_map_notification_settings
    ADD CONSTRAINT project_map_notification_settings_pkey PRIMARY KEY (id);


--
-- Name: project_maps project_maps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_maps
    ADD CONSTRAINT project_maps_pkey PRIMARY KEY (id);


--
-- Name: project_maps project_maps_project_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_maps
    ADD CONSTRAINT project_maps_project_id_unique UNIQUE (project_id);


--
-- Name: project_message_reads project_message_reads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_message_reads
    ADD CONSTRAINT project_message_reads_pkey PRIMARY KEY (id);


--
-- Name: project_message_reads project_message_reads_user_project_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_message_reads
    ADD CONSTRAINT project_message_reads_user_project_unique UNIQUE (user_id, project_id);


--
-- Name: project_messages project_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_messages
    ADD CONSTRAINT project_messages_pkey PRIMARY KEY (id);


--
-- Name: project_outcomes project_outcomes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes
    ADD CONSTRAINT project_outcomes_pkey PRIMARY KEY (id);


--
-- Name: project_risk_predictions project_risk_predictions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_risk_predictions
    ADD CONSTRAINT project_risk_predictions_pkey PRIMARY KEY (id);


--
-- Name: project_templates project_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_templates
    ADD CONSTRAINT project_templates_pkey PRIMARY KEY (id);


--
-- Name: projects projects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_pkey PRIMARY KEY (id);


--
-- Name: ranking_configs ranking_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ranking_configs
    ADD CONSTRAINT ranking_configs_pkey PRIMARY KEY (id);


--
-- Name: report_executions report_executions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_executions
    ADD CONSTRAINT report_executions_pkey PRIMARY KEY (id);


--
-- Name: risk_alerts risk_alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_alerts
    ADD CONSTRAINT risk_alerts_pkey PRIMARY KEY (id);


--
-- Name: risk_criteria risk_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_criteria
    ADD CONSTRAINT risk_criteria_pkey PRIMARY KEY (id);


--
-- Name: risk_level_configs risk_level_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_level_configs
    ADD CONSTRAINT risk_level_configs_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (id);


--
-- Name: roles roles_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_unique UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: salesforce_describe_cache salesforce_describe_cache_object_api_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_describe_cache
    ADD CONSTRAINT salesforce_describe_cache_object_api_name_unique UNIQUE (object_api_name);


--
-- Name: salesforce_describe_cache salesforce_describe_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_describe_cache
    ADD CONSTRAINT salesforce_describe_cache_pkey PRIMARY KEY (id);


--
-- Name: salesforce_field_mappings salesforce_field_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_field_mappings
    ADD CONSTRAINT salesforce_field_mappings_pkey PRIMARY KEY (id);


--
-- Name: salesforce_oauth_config salesforce_oauth_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_oauth_config
    ADD CONSTRAINT salesforce_oauth_config_pkey PRIMARY KEY (id);


--
-- Name: salesforce_record_links salesforce_record_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_record_links
    ADD CONSTRAINT salesforce_record_links_pkey PRIMARY KEY (id);


--
-- Name: salesforce_sync_policies salesforce_sync_policies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_policies
    ADD CONSTRAINT salesforce_sync_policies_pkey PRIMARY KEY (id);


--
-- Name: salesforce_sync_queue salesforce_sync_queue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_queue
    ADD CONSTRAINT salesforce_sync_queue_pkey PRIMARY KEY (id);


--
-- Name: salesforce_sync_run_items salesforce_sync_run_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_run_items
    ADD CONSTRAINT salesforce_sync_run_items_pkey PRIMARY KEY (id);


--
-- Name: salesforce_sync_runs salesforce_sync_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_runs
    ADD CONSTRAINT salesforce_sync_runs_pkey PRIMARY KEY (id);


--
-- Name: salesforce_value_maps salesforce_value_maps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_value_maps
    ADD CONSTRAINT salesforce_value_maps_pkey PRIMARY KEY (id);


--
-- Name: schema_migration_audit schema_migration_audit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migration_audit
    ADD CONSTRAINT schema_migration_audit_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (filename);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (sid);


--
-- Name: solution_icon_metadata solution_icon_metadata_filename_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solution_icon_metadata
    ADD CONSTRAINT solution_icon_metadata_filename_unique UNIQUE (filename);


--
-- Name: solution_icon_metadata solution_icon_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solution_icon_metadata
    ADD CONSTRAINT solution_icon_metadata_pkey PRIMARY KEY (id);


--
-- Name: sso_config sso_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sso_config
    ADD CONSTRAINT sso_config_pkey PRIMARY KEY (id);


--
-- Name: status_configs status_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.status_configs
    ADD CONSTRAINT status_configs_pkey PRIMARY KEY (id);


--
-- Name: storage_configuration storage_configuration_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_configuration
    ADD CONSTRAINT storage_configuration_pkey PRIMARY KEY (id);


--
-- Name: subteam_members subteam_members_subteam_id_user_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteam_members
    ADD CONSTRAINT subteam_members_subteam_id_user_id_pk PRIMARY KEY (subteam_id, user_id);


--
-- Name: subteams subteams_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteams
    ADD CONSTRAINT subteams_pkey PRIMARY KEY (id);


--
-- Name: success_criteria success_criteria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.success_criteria
    ADD CONSTRAINT success_criteria_pkey PRIMARY KEY (id);


--
-- Name: support_requests support_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_pkey PRIMARY KEY (id);


--
-- Name: system_announcements system_announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_announcements
    ADD CONSTRAINT system_announcements_pkey PRIMARY KEY (id);


--
-- Name: system_settings system_settings_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_key_unique UNIQUE (key);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (id);


--
-- Name: tags tags_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags
    ADD CONSTRAINT tags_name_unique UNIQUE (name);


--
-- Name: tags tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags
    ADD CONSTRAINT tags_pkey PRIMARY KEY (id);


--
-- Name: team_members team_members_team_id_user_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_team_id_user_id_pk PRIMARY KEY (team_id, user_id);


--
-- Name: teams teams_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_pkey PRIMARY KEY (id);


--
-- Name: teams teams_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_slug_unique UNIQUE (slug);


--
-- Name: technology_spaces technology_spaces_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_spaces
    ADD CONSTRAINT technology_spaces_code_unique UNIQUE (code);


--
-- Name: technology_spaces technology_spaces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_spaces
    ADD CONSTRAINT technology_spaces_pkey PRIMARY KEY (id);


--
-- Name: trusted_devices trusted_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trusted_devices
    ADD CONSTRAINT trusted_devices_pkey PRIMARY KEY (id);


--
-- Name: evaluation_request_products unique_evaluation_request_product; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_request_products
    ADD CONSTRAINT unique_evaluation_request_product UNIQUE (evaluation_request_id, product_id);


--
-- Name: project_gap_links unique_gap_project_link; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links
    ADD CONSTRAINT unique_gap_project_link UNIQUE (gap_id, project_id);


--
-- Name: map_assignment_overrides unique_map_assignment_override; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_assignment_overrides
    ADD CONSTRAINT unique_map_assignment_override UNIQUE (entity_type, entity_id, field_name);


--
-- Name: project_outcomes unique_project_outcome; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes
    ADD CONSTRAINT unique_project_outcome UNIQUE (project_id);


--
-- Name: project_map_notification_settings unique_project_user_notif; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_map_notification_settings
    ADD CONSTRAINT unique_project_user_notif UNIQUE (project_id, user_id);


--
-- Name: docs_content_cache unique_repo_file; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_content_cache
    ADD CONSTRAINT unique_repo_file UNIQUE (repo_config_id, file_path);


--
-- Name: salesforce_field_mappings unique_sf_mapping; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_field_mappings
    ADD CONSTRAINT unique_sf_mapping UNIQUE (cqi_entity, cqi_field_key, sf_object_api_name, sf_field_api_name);


--
-- Name: salesforce_record_links unique_sf_record_link_cqi; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_record_links
    ADD CONSTRAINT unique_sf_record_link_cqi UNIQUE (cqi_entity_type, cqi_record_id);


--
-- Name: salesforce_record_links unique_sf_record_link_sf; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_record_links
    ADD CONSTRAINT unique_sf_record_link_sf UNIQUE (sf_record_id);


--
-- Name: salesforce_sync_policies unique_sf_sync_policy_entity_object; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_policies
    ADD CONSTRAINT unique_sf_sync_policy_entity_object UNIQUE (entity, sf_object);


--
-- Name: salesforce_value_maps unique_sf_value_map; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_value_maps
    ADD CONSTRAINT unique_sf_value_map UNIQUE (mapping_id, cqi_value, sf_value);


--
-- Name: validation_criteria_template_links unique_template_link; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_template_links
    ADD CONSTRAINT unique_template_link UNIQUE (template_id, from_id, to_id, link_type);


--
-- Name: user_accounts unique_user_account; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT unique_user_account UNIQUE (user_id, account_id);


--
-- Name: announcement_reads unique_user_announcement_read; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT unique_user_announcement_read UNIQUE (user_id, announcement_id);


--
-- Name: user_board_preferences unique_user_dimension; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_board_preferences
    ADD CONSTRAINT unique_user_dimension UNIQUE (user_id, dimension);


--
-- Name: user_integrations unique_user_integration; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_integrations
    ADD CONSTRAINT unique_user_integration UNIQUE (user_id, provider);


--
-- Name: map_task_criteria uq_map_task_criterion; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria
    ADD CONSTRAINT uq_map_task_criterion UNIQUE (task_id, criterion_id);


--
-- Name: project_handoff_contacts uq_project_handoff_contact; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_handoff_contacts
    ADD CONSTRAINT uq_project_handoff_contact UNIQUE (project_id, user_id);


--
-- Name: map_template_phases uq_template_phase_local_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases
    ADD CONSTRAINT uq_template_phase_local_key UNIQUE (template_id, local_key);


--
-- Name: map_template_steps uq_template_step_local_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_steps
    ADD CONSTRAINT uq_template_step_local_key UNIQUE (template_id, local_key);


--
-- Name: user_accounts user_accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT user_accounts_pkey PRIMARY KEY (id);


--
-- Name: user_board_preferences user_board_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_board_preferences
    ADD CONSTRAINT user_board_preferences_pkey PRIMARY KEY (id);


--
-- Name: user_email_preferences user_email_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_email_preferences
    ADD CONSTRAINT user_email_preferences_pkey PRIMARY KEY (id);


--
-- Name: user_email_preferences user_email_preferences_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_email_preferences
    ADD CONSTRAINT user_email_preferences_user_id_unique UNIQUE (user_id);


--
-- Name: user_holiday_calendars user_holiday_calendars_user_id_calendar_id_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_holiday_calendars
    ADD CONSTRAINT user_holiday_calendars_user_id_calendar_id_pk PRIMARY KEY (user_id, calendar_id);


--
-- Name: user_integrations user_integrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_integrations
    ADD CONSTRAINT user_integrations_pkey PRIMARY KEY (id);


--
-- Name: user_notifications user_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications
    ADD CONSTRAINT user_notifications_pkey PRIMARY KEY (id);


--
-- Name: user_permissions user_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_pkey PRIMARY KEY (id);


--
-- Name: user_report_favorites user_report_favorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_report_favorites
    ADD CONSTRAINT user_report_favorites_pkey PRIMARY KEY (id);


--
-- Name: user_sessions user_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_pkey PRIMARY KEY (id);


--
-- Name: user_sessions user_sessions_session_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_session_id_unique UNIQUE (session_id);


--
-- Name: user_time_off user_time_off_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_time_off
    ADD CONSTRAINT user_time_off_pkey PRIMARY KEY (id);


--
-- Name: user_time_off user_time_off_user_external_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_time_off
    ADD CONSTRAINT user_time_off_user_external_unique UNIQUE (user_id, external_id);


--
-- Name: user_work_schedules user_work_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_work_schedules
    ADD CONSTRAINT user_work_schedules_pkey PRIMARY KEY (user_id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: validation_criteria_template_links validation_criteria_template_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_template_links
    ADD CONSTRAINT validation_criteria_template_links_pkey PRIMARY KEY (id);


--
-- Name: validation_criteria_templates validation_criteria_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_templates
    ADD CONSTRAINT validation_criteria_templates_pkey PRIMARY KEY (id);


--
-- Name: value_mappings value_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.value_mappings
    ADD CONSTRAINT value_mappings_pkey PRIMARY KEY (id);


--
-- Name: webauthn_credentials webauthn_credentials_credential_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_credential_id_unique UNIQUE (credential_id);


--
-- Name: webauthn_credentials webauthn_credentials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_pkey PRIMARY KEY (id);


--
-- Name: webhook_deliveries webhook_deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_pkey PRIMARY KEY (id);


--
-- Name: webhooks webhooks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhooks
    ADD CONSTRAINT webhooks_pkey PRIMARY KEY (id);


--
-- Name: widget_configs widget_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.widget_configs
    ADD CONSTRAINT widget_configs_pkey PRIMARY KEY (id);


--
-- Name: IDX_audit_logins_event_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_audit_logins_event_type" ON public.audit_logins USING btree (event_type);


--
-- Name: IDX_audit_logins_login_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_audit_logins_login_time" ON public.audit_logins USING btree (login_time);


--
-- Name: IDX_session_expire; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "IDX_session_expire" ON public.sessions USING btree (expire);


--
-- Name: account_crm_dismissals_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX account_crm_dismissals_unique ON public.account_crm_dismissals USING btree (customer_id, crm_provider, crm_account_id);


--
-- Name: app_themes_single_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX app_themes_single_active ON public.app_themes USING btree (is_active) WHERE is_active;


--
-- Name: archived_users_email_lower_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX archived_users_email_lower_unique ON public.archived_users USING btree (lower((email)::text));


--
-- Name: branding_assets_slot_mode_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX branding_assets_slot_mode_unique ON public.branding_assets USING btree (slot, mode);


--
-- Name: customers_crm_account_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX customers_crm_account_unique ON public.customers USING btree (crm_provider, crm_account_id) WHERE (crm_account_id IS NOT NULL);


--
-- Name: idx_access_code_audit_action; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_code_audit_action ON public.access_code_audit_log USING btree (action);


--
-- Name: idx_access_code_audit_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_code_audit_code ON public.access_code_audit_log USING btree (access_code_id);


--
-- Name: idx_access_code_usage_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_code_usage_code ON public.access_code_usage USING btree (access_code_id);


--
-- Name: idx_access_code_usage_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_code_usage_user ON public.access_code_usage USING btree (user_id);


--
-- Name: idx_access_codes_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_codes_account ON public.access_codes USING btree (associated_account_id);


--
-- Name: idx_access_codes_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_codes_active ON public.access_codes USING btree (is_active);


--
-- Name: idx_access_codes_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_access_codes_code ON public.access_codes USING btree (code);


--
-- Name: idx_action_items_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_action_items_is_demo ON public.action_items USING btree (is_demo);


--
-- Name: idx_activity_logs_composite; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_activity_logs_composite ON public.activity_logs USING btree (project_id, target_type, created_at);


--
-- Name: idx_activity_logs_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_activity_logs_is_demo ON public.activity_logs USING btree (is_demo);


--
-- Name: idx_ai_provider_configs_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_provider_configs_active ON public.ai_provider_configs USING btree (is_active);


--
-- Name: idx_ai_provider_configs_default; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_provider_configs_default ON public.ai_provider_configs USING btree (is_default);


--
-- Name: idx_ai_provider_configs_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_provider_configs_is_demo ON public.ai_provider_configs USING btree (is_demo);


--
-- Name: idx_ai_provider_configs_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_provider_configs_provider ON public.ai_provider_configs USING btree (provider);


--
-- Name: idx_allowed_domains_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_allowed_domains_account ON public.allowed_domains USING btree (account_id);


--
-- Name: idx_allowed_domains_domain; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_allowed_domains_domain ON public.allowed_domains USING btree (domain);


--
-- Name: idx_announcement_reads_announcement; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_announcement_reads_announcement ON public.announcement_reads USING btree (announcement_id);


--
-- Name: idx_announcement_reads_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_announcement_reads_user ON public.announcement_reads USING btree (user_id);


--
-- Name: idx_archived_activity_logs_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_archived_activity_logs_project_id ON public.archived_activity_logs USING btree (project_id);


--
-- Name: idx_archived_customer_access_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_archived_customer_access_project_id ON public.archived_customer_access USING btree (project_id);


--
-- Name: idx_archived_project_audits_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_archived_project_audits_project_id ON public.archived_project_audits USING btree (project_id);


--
-- Name: idx_archived_success_criteria_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_archived_success_criteria_project_id ON public.archived_success_criteria USING btree (project_id);


--
-- Name: idx_assessment_jobs_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_assessment_jobs_is_demo ON public.assessment_jobs USING btree (is_demo);


--
-- Name: idx_assumptions_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_assumptions_category_id ON public.assumptions USING btree (category_id);


--
-- Name: idx_assumptions_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_assumptions_is_demo ON public.assumptions USING btree (is_demo);


--
-- Name: idx_auth_rate_limits_reset_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_auth_rate_limits_reset_at ON public.auth_rate_limits USING btree (reset_at);


--
-- Name: idx_client_error_logs_error_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_error_logs_error_hash ON public.client_error_logs USING btree (error_hash);


--
-- Name: idx_client_error_logs_timestamp; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_error_logs_timestamp ON public.client_error_logs USING btree ("timestamp" DESC);


--
-- Name: idx_client_error_logs_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_client_error_logs_user_id ON public.client_error_logs USING btree (user_id);


--
-- Name: idx_components_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_components_is_demo ON public.components USING btree (is_demo);


--
-- Name: idx_criteria_agreements_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_criteria_agreements_project ON public.criteria_agreements USING btree (project_id, requested_at);


--
-- Name: idx_criteria_library_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_criteria_library_is_demo ON public.criteria_library USING btree (is_demo);


--
-- Name: idx_custom_reports_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_custom_reports_is_demo ON public.custom_reports USING btree (is_demo);


--
-- Name: idx_customer_access_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_customer_access_is_demo ON public.customer_access USING btree (is_demo);


--
-- Name: idx_customers_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_customers_is_demo ON public.customers USING btree (is_demo);


--
-- Name: idx_dashboard_configs_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_configs_active ON public.dashboard_configs USING btree (is_active);


--
-- Name: idx_dashboard_configs_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_configs_role ON public.dashboard_configs USING btree (role);


--
-- Name: idx_dashboard_configs_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_configs_user ON public.dashboard_configs USING btree (user_id);


--
-- Name: idx_dashboard_layouts_global; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_layouts_global ON public.dashboard_layouts USING btree (is_global);


--
-- Name: idx_dashboard_layouts_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_layouts_is_demo ON public.dashboard_layouts USING btree (is_demo);


--
-- Name: idx_dashboard_layouts_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_layouts_lookup ON public.dashboard_layouts USING btree (page_key, role);


--
-- Name: idx_dashboard_layouts_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dashboard_layouts_user ON public.dashboard_layouts USING btree (user_id);


--
-- Name: idx_demo_mode_events_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_demo_mode_events_created_at ON public.demo_mode_events USING btree (created_at);


--
-- Name: idx_dependencies_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dependencies_category_id ON public.dependencies USING btree (category_id);


--
-- Name: idx_dependencies_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dependencies_is_demo ON public.dependencies USING btree (is_demo);


--
-- Name: idx_docs_content_repo_config; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_docs_content_repo_config ON public.docs_content_cache USING btree (repo_config_id);


--
-- Name: idx_domain_audit_action; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_domain_audit_action ON public.domain_audit_log USING btree (action);


--
-- Name: idx_domain_audit_domain; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_domain_audit_domain ON public.domain_audit_log USING btree (domain);


--
-- Name: idx_email_logs_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_logs_is_demo ON public.email_logs USING btree (is_demo);


--
-- Name: idx_email_rule_actions_rule; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_actions_rule ON public.email_rule_actions USING btree (rule_id);


--
-- Name: idx_email_rule_audits_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_audits_created ON public.email_rule_audits USING btree (created_at);


--
-- Name: idx_email_rule_audits_decision; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_audits_decision ON public.email_rule_audits USING btree (decision);


--
-- Name: idx_email_rule_audits_event; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_audits_event ON public.email_rule_audits USING btree (event_key);


--
-- Name: idx_email_rule_audits_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_audits_is_demo ON public.email_rule_audits USING btree (is_demo);


--
-- Name: idx_email_rule_audits_rule; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_audits_rule ON public.email_rule_audits USING btree (rule_id);


--
-- Name: idx_email_rule_conditions_rule; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rule_conditions_rule ON public.email_rule_conditions USING btree (rule_id);


--
-- Name: idx_email_rules_enabled; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rules_enabled ON public.email_rules USING btree (enabled);


--
-- Name: idx_email_rules_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rules_is_demo ON public.email_rules USING btree (is_demo);


--
-- Name: idx_email_rules_priority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_rules_priority ON public.email_rules USING btree (priority);


--
-- Name: idx_email_schedules_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_schedules_active ON public.email_schedules USING btree (active);


--
-- Name: idx_email_schedules_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_schedules_is_demo ON public.email_schedules USING btree (is_demo);


--
-- Name: idx_email_schedules_next_run; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_schedules_next_run ON public.email_schedules USING btree (next_run_at);


--
-- Name: idx_email_templates_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_templates_is_demo ON public.email_templates USING btree (is_demo);


--
-- Name: idx_email_triggers_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_triggers_category ON public.email_triggers USING btree (category);


--
-- Name: idx_email_triggers_origin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_triggers_origin ON public.email_triggers USING btree (origin);


--
-- Name: idx_email_triggers_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_email_triggers_source ON public.email_triggers USING btree (source);


--
-- Name: idx_expected_outcomes_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expected_outcomes_is_demo ON public.expected_outcomes USING btree (is_demo);


--
-- Name: idx_flight_deck_configs_enabled; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_flight_deck_configs_enabled ON public.flight_deck_configs USING btree (is_enabled);


--
-- Name: idx_flight_deck_configs_priority; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_flight_deck_configs_priority ON public.flight_deck_configs USING btree (priority);


--
-- Name: idx_flight_deck_configs_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_flight_deck_configs_role ON public.flight_deck_configs USING btree (target_role);


--
-- Name: idx_flight_deck_configs_scenario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_flight_deck_configs_scenario ON public.flight_deck_configs USING btree (scenario);


--
-- Name: idx_flight_deck_tips_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_flight_deck_tips_active ON public.flight_deck_tips USING btree (is_active);


--
-- Name: idx_hubspot_owners_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hubspot_owners_email ON public.hubspot_owners USING btree (lower((email)::text));


--
-- Name: idx_infrastructure_profiles_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_infrastructure_profiles_customer ON public.infrastructure_profiles USING btree (customer_id);


--
-- Name: idx_infrastructure_profiles_default; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_infrastructure_profiles_default ON public.infrastructure_profiles USING btree (is_default);


--
-- Name: idx_job_runs_job_key_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_runs_job_key_started ON public.job_runs USING btree (job_key, started_at);


--
-- Name: idx_job_runs_started; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_runs_started ON public.job_runs USING btree (started_at);


--
-- Name: idx_map_assignment_overrides_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_assignment_overrides_entity ON public.map_assignment_overrides USING btree (entity_type, entity_id);


--
-- Name: idx_map_assignment_overrides_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_assignment_overrides_project ON public.map_assignment_overrides USING btree (project_id);


--
-- Name: idx_map_automation_config_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_automation_config_project ON public.map_automation_config USING btree (project_id);


--
-- Name: idx_map_links_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_links_entity ON public.map_links USING btree (entity_type, entity_id);


--
-- Name: idx_map_links_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_links_is_demo ON public.map_links USING btree (is_demo);


--
-- Name: idx_map_links_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_links_project ON public.map_links USING btree (project_id);


--
-- Name: idx_map_links_target; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_links_target ON public.map_links USING btree (target_type);


--
-- Name: idx_map_phases_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_phases_is_demo ON public.map_phases USING btree (is_demo);


--
-- Name: idx_map_phases_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_phases_order ON public.map_phases USING btree (project_id, order_index);


--
-- Name: idx_map_phases_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_phases_project ON public.map_phases USING btree (project_id);


--
-- Name: idx_map_phases_team; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_phases_team ON public.map_phases USING btree (assigned_to_team_id);


--
-- Name: idx_map_steps_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_is_demo ON public.map_steps USING btree (is_demo);


--
-- Name: idx_map_steps_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_order ON public.map_steps USING btree (phase_id, order_index);


--
-- Name: idx_map_steps_phase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_phase ON public.map_steps USING btree (phase_id);


--
-- Name: idx_map_steps_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_project ON public.map_steps USING btree (project_id);


--
-- Name: idx_map_steps_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_status ON public.map_steps USING btree (status);


--
-- Name: idx_map_steps_team; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_steps_team ON public.map_steps USING btree (assigned_to_team_id);


--
-- Name: idx_map_task_criteria_criterion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_task_criteria_criterion ON public.map_task_criteria USING btree (criterion_id);


--
-- Name: idx_map_task_criteria_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_task_criteria_project ON public.map_task_criteria USING btree (project_id);


--
-- Name: idx_map_tasks_dependency; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_dependency ON public.map_tasks USING btree (depends_on_task_id);


--
-- Name: idx_map_tasks_due_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_due_date ON public.map_tasks USING btree (due_date);


--
-- Name: idx_map_tasks_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_is_demo ON public.map_tasks USING btree (is_demo);


--
-- Name: idx_map_tasks_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_order ON public.map_tasks USING btree (step_id, order_index);


--
-- Name: idx_map_tasks_phase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_phase ON public.map_tasks USING btree (phase_id);


--
-- Name: idx_map_tasks_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_project ON public.map_tasks USING btree (project_id);


--
-- Name: idx_map_tasks_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_status ON public.map_tasks USING btree (status);


--
-- Name: idx_map_tasks_step; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_step ON public.map_tasks USING btree (step_id);


--
-- Name: idx_map_tasks_team; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_tasks_team ON public.map_tasks USING btree (assigned_to_team_id);


--
-- Name: idx_map_template_applications_applied_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_applications_applied_at ON public.map_template_applications USING btree (applied_at);


--
-- Name: idx_map_template_applications_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_applications_is_demo ON public.map_template_applications USING btree (is_demo);


--
-- Name: idx_map_template_applications_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_applications_project ON public.map_template_applications USING btree (project_id);


--
-- Name: idx_map_template_applications_template; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_applications_template ON public.map_template_applications USING btree (template_id);


--
-- Name: idx_map_template_phases_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_phases_is_demo ON public.map_template_phases USING btree (is_demo);


--
-- Name: idx_map_template_phases_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_phases_order ON public.map_template_phases USING btree (template_id, order_index);


--
-- Name: idx_map_template_phases_template; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_phases_template ON public.map_template_phases USING btree (template_id);


--
-- Name: idx_map_template_steps_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_steps_is_demo ON public.map_template_steps USING btree (is_demo);


--
-- Name: idx_map_template_steps_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_steps_order ON public.map_template_steps USING btree (template_id, phase_local_key, order_index);


--
-- Name: idx_map_template_steps_phase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_steps_phase ON public.map_template_steps USING btree (template_id, phase_local_key);


--
-- Name: idx_map_template_steps_template; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_steps_template ON public.map_template_steps USING btree (template_id);


--
-- Name: idx_map_template_tasks_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_tasks_is_demo ON public.map_template_tasks USING btree (is_demo);


--
-- Name: idx_map_template_tasks_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_tasks_order ON public.map_template_tasks USING btree (template_id, phase_local_key, step_local_key, order_index);


--
-- Name: idx_map_template_tasks_phase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_tasks_phase ON public.map_template_tasks USING btree (template_id, phase_local_key);


--
-- Name: idx_map_template_tasks_step; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_tasks_step ON public.map_template_tasks USING btree (template_id, phase_local_key, step_local_key);


--
-- Name: idx_map_template_tasks_template; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_template_tasks_template ON public.map_template_tasks USING btree (template_id);


--
-- Name: idx_map_templates_creator; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_templates_creator ON public.map_templates USING btree (created_by_user_id);


--
-- Name: idx_map_templates_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_templates_is_demo ON public.map_templates USING btree (is_demo);


--
-- Name: idx_map_templates_scope; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_templates_scope ON public.map_templates USING btree (scope);


--
-- Name: idx_map_templates_visibility; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_map_templates_visibility ON public.map_templates USING btree (visibility);


--
-- Name: idx_mcp_tool_calls_called_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mcp_tool_calls_called_at ON public.mcp_tool_calls USING btree (called_at);


--
-- Name: idx_mcp_tool_calls_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mcp_tool_calls_is_demo ON public.mcp_tool_calls USING btree (is_demo);


--
-- Name: idx_metric_snapshots_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_metric_snapshots_date ON public.metric_snapshots USING btree (snapshot_date);


--
-- Name: idx_metric_snapshots_key; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_metric_snapshots_key ON public.metric_snapshots USING btree (metric_key);


--
-- Name: idx_metric_snapshots_key_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_metric_snapshots_key_date ON public.metric_snapshots USING btree (metric_key, snapshot_date);


--
-- Name: idx_metric_snapshots_week; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_metric_snapshots_week ON public.metric_snapshots USING btree (snapshot_week);


--
-- Name: idx_mfa_events_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mfa_events_type ON public.mfa_events USING btree (event_type);


--
-- Name: idx_mfa_events_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mfa_events_user ON public.mfa_events USING btree (user_id);


--
-- Name: idx_mfa_recovery_codes_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mfa_recovery_codes_user ON public.mfa_recovery_codes USING btree (user_id);


--
-- Name: idx_outcome_requests_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_outcome_requests_status ON public.outcome_requests USING btree (status);


--
-- Name: idx_page_view_daily_day; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_page_view_daily_day ON public.page_view_daily USING btree (day);


--
-- Name: idx_portal_resources_card; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_portal_resources_card ON public.portal_resources USING btree (card);


--
-- Name: idx_products_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_is_demo ON public.products USING btree (is_demo);


--
-- Name: idx_project_assumptions_assumption_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_assumptions_assumption_id ON public.project_assumptions USING btree (assumption_id);


--
-- Name: idx_project_assumptions_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_assumptions_project_id ON public.project_assumptions USING btree (project_id);


--
-- Name: idx_project_dependencies_dependency_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_dependencies_dependency_id ON public.project_dependencies USING btree (dependency_id);


--
-- Name: idx_project_dependencies_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_dependencies_project_id ON public.project_dependencies USING btree (project_id);


--
-- Name: idx_project_dependencies_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_dependencies_status ON public.project_dependencies USING btree (status);


--
-- Name: idx_project_gap_links_gap; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gap_links_gap ON public.project_gap_links USING btree (gap_id);


--
-- Name: idx_project_gap_links_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gap_links_project ON public.project_gap_links USING btree (project_id);


--
-- Name: idx_project_gaps_criticality; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gaps_criticality ON public.project_gaps USING btree (criticality);


--
-- Name: idx_project_gaps_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gaps_customer ON public.project_gaps USING btree (customer_id);


--
-- Name: idx_project_gaps_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gaps_project ON public.project_gaps USING btree (project_id);


--
-- Name: idx_project_gaps_solution; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gaps_solution ON public.project_gaps USING btree (impacted_solution);


--
-- Name: idx_project_gaps_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_gaps_status ON public.project_gaps USING btree (status);


--
-- Name: idx_project_map_notif_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_map_notif_project ON public.project_map_notification_settings USING btree (project_id);


--
-- Name: idx_project_map_notif_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_map_notif_user ON public.project_map_notification_settings USING btree (user_id);


--
-- Name: idx_project_maps_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_maps_project ON public.project_maps USING btree (project_id);


--
-- Name: idx_project_messages_project_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_messages_project_created ON public.project_messages USING btree (project_id, created_at);


--
-- Name: idx_project_outcomes_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_outcomes_created ON public.project_outcomes USING btree (created_at);


--
-- Name: idx_project_outcomes_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_outcomes_project ON public.project_outcomes USING btree (project_id);


--
-- Name: idx_project_outcomes_reason; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_outcomes_reason ON public.project_outcomes USING btree (primary_reason_code);


--
-- Name: idx_project_outcomes_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_outcomes_type ON public.project_outcomes USING btree (outcome_type);


--
-- Name: idx_project_templates_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_templates_is_demo ON public.project_templates USING btree (is_demo);


--
-- Name: idx_projects_crm_account_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_crm_account_id ON public.projects USING btree (crm_account_id);


--
-- Name: idx_projects_crm_opportunity_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_crm_opportunity_id ON public.projects USING btree (crm_opportunity_id);


--
-- Name: idx_projects_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_customer_id ON public.projects USING btree (customer_id);


--
-- Name: idx_projects_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_is_demo ON public.projects USING btree (is_demo);


--
-- Name: idx_projects_team_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_team_id ON public.projects USING btree (team_id);


--
-- Name: idx_schema_migration_audit_applied_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_schema_migration_audit_applied_at ON public.schema_migration_audit USING btree (applied_at);


--
-- Name: idx_schema_migration_audit_filename; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_schema_migration_audit_filename ON public.schema_migration_audit USING btree (filename);


--
-- Name: idx_sf_describe_cache_expires; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_describe_cache_expires ON public.salesforce_describe_cache USING btree (expires_at);


--
-- Name: idx_sf_describe_cache_object; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_describe_cache_object ON public.salesforce_describe_cache USING btree (object_api_name);


--
-- Name: idx_sf_mappings_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_mappings_active ON public.salesforce_field_mappings USING btree (is_active);


--
-- Name: idx_sf_mappings_crm_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_mappings_crm_provider ON public.salesforce_field_mappings USING btree (crm_provider);


--
-- Name: idx_sf_mappings_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_mappings_entity ON public.salesforce_field_mappings USING btree (cqi_entity);


--
-- Name: idx_sf_mappings_sf_object; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_mappings_sf_object ON public.salesforce_field_mappings USING btree (sf_object_api_name);


--
-- Name: idx_sf_record_links_cqi; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_record_links_cqi ON public.salesforce_record_links USING btree (cqi_entity_type, cqi_record_id);


--
-- Name: idx_sf_record_links_crm_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_record_links_crm_provider ON public.salesforce_record_links USING btree (crm_provider);


--
-- Name: idx_sf_record_links_sf; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_record_links_sf ON public.salesforce_record_links USING btree (sf_record_id);


--
-- Name: idx_sf_record_links_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_record_links_status ON public.salesforce_record_links USING btree (link_status);


--
-- Name: idx_sf_sync_policies_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_policies_entity ON public.salesforce_sync_policies USING btree (entity);


--
-- Name: idx_sf_sync_policies_sf_object; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_policies_sf_object ON public.salesforce_sync_policies USING btree (sf_object);


--
-- Name: idx_sf_sync_queue_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_queue_entity ON public.salesforce_sync_queue USING btree (cqi_entity_type, cqi_record_id);


--
-- Name: idx_sf_sync_queue_process_after; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_queue_process_after ON public.salesforce_sync_queue USING btree (process_after);


--
-- Name: idx_sf_sync_queue_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_queue_status ON public.salesforce_sync_queue USING btree (status);


--
-- Name: idx_sf_sync_run_items_conflict; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_run_items_conflict ON public.salesforce_sync_run_items USING btree (conflict_acknowledged);


--
-- Name: idx_sf_sync_run_items_record; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_run_items_record ON public.salesforce_sync_run_items USING btree (cqi_entity_type, cqi_record_id);


--
-- Name: idx_sf_sync_run_items_run; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_run_items_run ON public.salesforce_sync_run_items USING btree (run_id);


--
-- Name: idx_sf_sync_run_items_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_run_items_status ON public.salesforce_sync_run_items USING btree (status);


--
-- Name: idx_sf_sync_runs_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_runs_created ON public.salesforce_sync_runs USING btree (created_at);


--
-- Name: idx_sf_sync_runs_crm_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_runs_crm_provider ON public.salesforce_sync_runs USING btree (crm_provider);


--
-- Name: idx_sf_sync_runs_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_runs_entity ON public.salesforce_sync_runs USING btree (entity);


--
-- Name: idx_sf_sync_runs_mode; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_runs_mode ON public.salesforce_sync_runs USING btree (mode);


--
-- Name: idx_sf_sync_runs_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_sync_runs_status ON public.salesforce_sync_runs USING btree (status);


--
-- Name: idx_sf_value_maps_mapping; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sf_value_maps_mapping ON public.salesforce_value_maps USING btree (mapping_id);


--
-- Name: idx_subteam_members_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subteam_members_user ON public.subteam_members USING btree (user_id);


--
-- Name: idx_subteams_team; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subteams_team ON public.subteams USING btree (team_id);


--
-- Name: idx_success_criteria_map_phase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_success_criteria_map_phase ON public.success_criteria USING btree (map_phase_id);


--
-- Name: idx_success_criteria_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_success_criteria_project ON public.success_criteria USING btree (project_id);


--
-- Name: idx_support_requests_assigned_to; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_assigned_to ON public.support_requests USING btree (assigned_to_user_id);


--
-- Name: idx_support_requests_customer_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_customer_status ON public.support_requests USING btree (customer_id, status);


--
-- Name: idx_support_requests_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_status ON public.support_requests USING btree (status);


--
-- Name: idx_support_requests_submitted_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_submitted_by ON public.support_requests USING btree (submitted_by_user_id);


--
-- Name: idx_support_requests_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_type ON public.support_requests USING btree (type);


--
-- Name: idx_support_requests_updated_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_support_requests_updated_at ON public.support_requests USING btree (updated_at);


--
-- Name: idx_system_announcements_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_system_announcements_active ON public.system_announcements USING btree (is_active);


--
-- Name: idx_system_announcements_dates; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_system_announcements_dates ON public.system_announcements USING btree (start_date, end_date);


--
-- Name: idx_system_announcements_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_system_announcements_is_demo ON public.system_announcements USING btree (is_demo);


--
-- Name: idx_system_announcements_severity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_system_announcements_severity ON public.system_announcements USING btree (severity);


--
-- Name: idx_system_settings_key; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_system_settings_key ON public.system_settings USING btree (key);


--
-- Name: idx_tags_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tags_is_demo ON public.tags USING btree (is_demo);


--
-- Name: idx_team_members_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_team_members_user ON public.team_members USING btree (user_id);


--
-- Name: idx_teams_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_teams_is_demo ON public.teams USING btree (is_demo);


--
-- Name: idx_user_accounts_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_accounts_account ON public.user_accounts USING btree (account_id);


--
-- Name: idx_user_accounts_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_accounts_user ON public.user_accounts USING btree (user_id);


--
-- Name: idx_user_email_prefs_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_email_prefs_user ON public.user_email_preferences USING btree (user_id);


--
-- Name: idx_user_integrations_provider; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_integrations_provider ON public.user_integrations USING btree (provider);


--
-- Name: idx_user_notifications_unread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_notifications_unread ON public.user_notifications USING btree (user_id, read_at);


--
-- Name: idx_user_notifications_user_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_notifications_user_created ON public.user_notifications USING btree (user_id, created_at);


--
-- Name: idx_user_sessions_session_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_sessions_session_id ON public.user_sessions USING btree (session_id);


--
-- Name: idx_user_sessions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_sessions_user ON public.user_sessions USING btree (user_id);


--
-- Name: idx_user_time_off_user_end; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_time_off_user_end ON public.user_time_off USING btree (user_id, end_date);


--
-- Name: idx_users_demo_mode_forced_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_demo_mode_forced_on ON public.users USING btree (demo_mode_forced_on);


--
-- Name: idx_validation_criteria_templates_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_validation_criteria_templates_is_demo ON public.validation_criteria_templates USING btree (is_demo);


--
-- Name: idx_value_mappings_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_value_mappings_is_demo ON public.value_mappings USING btree (is_demo);


--
-- Name: idx_vcrit_template_links_from; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vcrit_template_links_from ON public.validation_criteria_template_links USING btree (from_id);


--
-- Name: idx_vcrit_template_links_template; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vcrit_template_links_template ON public.validation_criteria_template_links USING btree (template_id);


--
-- Name: idx_vcrit_template_links_to; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vcrit_template_links_to ON public.validation_criteria_template_links USING btree (to_id);


--
-- Name: idx_vcrit_templates_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vcrit_templates_created_by ON public.validation_criteria_templates USING btree (created_by);


--
-- Name: idx_vcrit_templates_starred; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vcrit_templates_starred ON public.validation_criteria_templates USING btree (is_starred);


--
-- Name: idx_webhook_deliveries_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhook_deliveries_created ON public.webhook_deliveries USING btree (created_at);


--
-- Name: idx_webhook_deliveries_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhook_deliveries_is_demo ON public.webhook_deliveries USING btree (is_demo);


--
-- Name: idx_webhook_deliveries_success; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhook_deliveries_success ON public.webhook_deliveries USING btree (success);


--
-- Name: idx_webhook_deliveries_trigger; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhook_deliveries_trigger ON public.webhook_deliveries USING btree (trigger_key);


--
-- Name: idx_webhook_deliveries_webhook; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhook_deliveries_webhook ON public.webhook_deliveries USING btree (webhook_id);


--
-- Name: idx_webhooks_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhooks_created_by ON public.webhooks USING btree (created_by);


--
-- Name: idx_webhooks_is_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhooks_is_active ON public.webhooks USING btree (is_active);


--
-- Name: idx_webhooks_is_demo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhooks_is_demo ON public.webhooks USING btree (is_demo);


--
-- Name: idx_webhooks_service_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhooks_service_type ON public.webhooks USING btree (service_type);


--
-- Name: idx_webhooks_subscribed_events; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_webhooks_subscribed_events ON public.webhooks USING gin (subscribed_events);


--
-- Name: idx_widget_configs_layout; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_widget_configs_layout ON public.widget_configs USING btree (layout_id);


--
-- Name: idx_widget_configs_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_widget_configs_type ON public.widget_configs USING btree (widget_type);


--
-- Name: portal_resources_system_key_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX portal_resources_system_key_unique ON public.portal_resources USING btree (system_key);


--
-- Name: storage_configuration_singleton; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX storage_configuration_singleton ON public.storage_configuration USING btree (singleton_key);


--
-- Name: team_members_one_default; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX team_members_one_default ON public.team_members USING btree (user_id) WHERE is_default;


--
-- Name: teams_name_lower_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX teams_name_lower_unique ON public.teams USING btree (lower((name)::text));


--
-- Name: uq_dashboard_layouts_protected_page_role; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_dashboard_layouts_protected_page_role ON public.dashboard_layouts USING btree (page_key, role) WHERE (is_protected = true);


--
-- Name: users_crm_contact_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_crm_contact_unique ON public.users USING btree (crm_provider, crm_contact_id) WHERE (crm_contact_id IS NOT NULL);


--
-- Name: users_email_lower_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_lower_unique ON public.users USING btree (lower((email)::text));


--
-- Name: users_sso_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_sso_idx ON public.users USING btree (sso_provider, sso_external_id) WHERE (sso_external_id IS NOT NULL);


--
-- Name: access_code_audit_log access_code_audit_log_performed_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_audit_log
    ADD CONSTRAINT access_code_audit_log_performed_by_users_id_fk FOREIGN KEY (performed_by) REFERENCES public.users(id);


--
-- Name: access_code_usage access_code_usage_access_code_id_access_codes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_usage
    ADD CONSTRAINT access_code_usage_access_code_id_access_codes_id_fk FOREIGN KEY (access_code_id) REFERENCES public.access_codes(id) ON DELETE CASCADE;


--
-- Name: access_code_usage access_code_usage_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_code_usage
    ADD CONSTRAINT access_code_usage_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: access_codes access_codes_associated_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_codes
    ADD CONSTRAINT access_codes_associated_account_id_customers_id_fk FOREIGN KEY (associated_account_id) REFERENCES public.customers(id);


--
-- Name: access_codes access_codes_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.access_codes
    ADD CONSTRAINT access_codes_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: account_crm_dismissals account_crm_dismissals_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_crm_dismissals
    ADD CONSTRAINT account_crm_dismissals_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: account_holiday_calendars account_holiday_calendars_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_holiday_calendars
    ADD CONSTRAINT account_holiday_calendars_account_id_customers_id_fk FOREIGN KEY (account_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: account_holiday_calendars account_holiday_calendars_calendar_id_holiday_calendars_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account_holiday_calendars
    ADD CONSTRAINT account_holiday_calendars_calendar_id_holiday_calendars_id_fk FOREIGN KEY (calendar_id) REFERENCES public.holiday_calendars(id) ON DELETE CASCADE;


--
-- Name: action_items action_items_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.action_items
    ADD CONSTRAINT action_items_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: action_items action_items_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.action_items
    ADD CONSTRAINT action_items_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: activity_logs activity_logs_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: ai_provider_configs ai_provider_configs_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_configs
    ADD CONSTRAINT ai_provider_configs_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: allowed_domains allowed_domains_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allowed_domains
    ADD CONSTRAINT allowed_domains_account_id_customers_id_fk FOREIGN KEY (account_id) REFERENCES public.customers(id) ON DELETE SET NULL;


--
-- Name: allowed_domains allowed_domains_added_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allowed_domains
    ADD CONSTRAINT allowed_domains_added_by_users_id_fk FOREIGN KEY (added_by) REFERENCES public.users(id);


--
-- Name: announcement_reads announcement_reads_announcement_id_system_announcements_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_announcement_id_system_announcements_id_fk FOREIGN KEY (announcement_id) REFERENCES public.system_announcements(id) ON DELETE CASCADE;


--
-- Name: announcement_reads announcement_reads_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcement_reads
    ADD CONSTRAINT announcement_reads_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: api_keys api_keys_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: app_themes app_themes_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_themes
    ADD CONSTRAINT app_themes_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: archived_users archived_users_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.archived_users
    ADD CONSTRAINT archived_users_account_id_customers_id_fk FOREIGN KEY (account_id) REFERENCES public.customers(id);


--
-- Name: assessment_jobs assessment_jobs_ruleset_id_assessment_rulesets_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_jobs
    ADD CONSTRAINT assessment_jobs_ruleset_id_assessment_rulesets_id_fk FOREIGN KEY (ruleset_id) REFERENCES public.assessment_rulesets(id);


--
-- Name: assessment_jobs assessment_jobs_triggered_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_jobs
    ADD CONSTRAINT assessment_jobs_triggered_by_users_id_fk FOREIGN KEY (triggered_by) REFERENCES public.users(id);


--
-- Name: assessment_rulesets assessment_rulesets_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_rulesets
    ADD CONSTRAINT assessment_rulesets_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: assumption_categories assumption_categories_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumption_categories
    ADD CONSTRAINT assumption_categories_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: assumption_categories assumption_categories_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumption_categories
    ADD CONSTRAINT assumption_categories_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: assumptions assumptions_category_id_assumption_categories_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions
    ADD CONSTRAINT assumptions_category_id_assumption_categories_id_fk FOREIGN KEY (category_id) REFERENCES public.assumption_categories(id) ON DELETE SET NULL;


--
-- Name: assumptions assumptions_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions
    ADD CONSTRAINT assumptions_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: assumptions assumptions_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions
    ADD CONSTRAINT assumptions_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: assumptions assumptions_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assumptions
    ADD CONSTRAINT assumptions_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: automation_run_logs automation_run_logs_schedule_id_email_schedules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.automation_run_logs
    ADD CONSTRAINT automation_run_logs_schedule_id_email_schedules_id_fk FOREIGN KEY (schedule_id) REFERENCES public.email_schedules(id) ON DELETE CASCADE;


--
-- Name: branding_assets branding_assets_uploaded_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branding_assets
    ADD CONSTRAINT branding_assets_uploaded_by_users_id_fk FOREIGN KEY (uploaded_by) REFERENCES public.users(id);


--
-- Name: code_scripts code_scripts_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.code_scripts
    ADD CONSTRAINT code_scripts_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: competitor_activity competitor_activity_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_activity
    ADD CONSTRAINT competitor_activity_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_activity competitor_activity_created_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_activity
    ADD CONSTRAINT competitor_activity_created_by_user_id_users_id_fk FOREIGN KEY (created_by_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: competitor_activity competitor_activity_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_activity
    ADD CONSTRAINT competitor_activity_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE SET NULL;


--
-- Name: competitor_documents competitor_documents_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_documents
    ADD CONSTRAINT competitor_documents_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_documents competitor_documents_created_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_documents
    ADD CONSTRAINT competitor_documents_created_by_user_id_users_id_fk FOREIGN KEY (created_by_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: competitor_links competitor_links_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_links
    ADD CONSTRAINT competitor_links_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_solutions competitor_solutions_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_solutions
    ADD CONSTRAINT competitor_solutions_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_solutions competitor_solutions_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_solutions
    ADD CONSTRAINT competitor_solutions_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: competitor_spaces competitor_spaces_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_spaces
    ADD CONSTRAINT competitor_spaces_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_spaces competitor_spaces_space_id_technology_spaces_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_spaces
    ADD CONSTRAINT competitor_spaces_space_id_technology_spaces_id_fk FOREIGN KEY (space_id) REFERENCES public.technology_spaces(id) ON DELETE CASCADE;


--
-- Name: competitor_tags competitor_tags_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_tags
    ADD CONSTRAINT competitor_tags_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: competitor_tags competitor_tags_tag_id_tags_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitor_tags
    ADD CONSTRAINT competitor_tags_tag_id_tags_id_fk FOREIGN KEY (tag_id) REFERENCES public.tags(id) ON DELETE CASCADE;


--
-- Name: competitors competitors_created_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitors
    ADD CONSTRAINT competitors_created_by_user_id_users_id_fk FOREIGN KEY (created_by_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: competitors competitors_reviewed_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitors
    ADD CONSTRAINT competitors_reviewed_by_user_id_users_id_fk FOREIGN KEY (reviewed_by_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: components components_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.components
    ADD CONSTRAINT components_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: components components_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.components
    ADD CONSTRAINT components_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id);


--
-- Name: components components_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.components
    ADD CONSTRAINT components_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: criteria_agreements criteria_agreements_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_agreements
    ADD CONSTRAINT criteria_agreements_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: criteria_library criteria_library_component_id_components_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_library
    ADD CONSTRAINT criteria_library_component_id_components_id_fk FOREIGN KEY (component_id) REFERENCES public.components(id);


--
-- Name: criteria_library criteria_library_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_library
    ADD CONSTRAINT criteria_library_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: criteria_library criteria_library_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_library
    ADD CONSTRAINT criteria_library_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: criteria_outcomes criteria_outcomes_criteria_id_criteria_library_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_outcomes
    ADD CONSTRAINT criteria_outcomes_criteria_id_criteria_library_id_fk FOREIGN KEY (criteria_id) REFERENCES public.criteria_library(id);


--
-- Name: criteria_outcomes criteria_outcomes_outcome_id_expected_outcomes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_outcomes
    ADD CONSTRAINT criteria_outcomes_outcome_id_expected_outcomes_id_fk FOREIGN KEY (outcome_id) REFERENCES public.expected_outcomes(id);


--
-- Name: criteria_value_mappings criteria_value_mappings_criteria_id_criteria_library_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_value_mappings
    ADD CONSTRAINT criteria_value_mappings_criteria_id_criteria_library_id_fk FOREIGN KEY (criteria_id) REFERENCES public.criteria_library(id);


--
-- Name: criteria_value_mappings criteria_value_mappings_value_mapping_id_value_mappings_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criteria_value_mappings
    ADD CONSTRAINT criteria_value_mappings_value_mapping_id_value_mappings_id_fk FOREIGN KEY (value_mapping_id) REFERENCES public.value_mappings(id);


--
-- Name: customer_access customer_access_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_access
    ADD CONSTRAINT customer_access_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: customer_competitors customer_competitors_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_competitors
    ADD CONSTRAINT customer_competitors_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: customer_competitors customer_competitors_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_competitors
    ADD CONSTRAINT customer_competitors_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: customer_competitors customer_competitors_space_id_technology_spaces_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_competitors
    ADD CONSTRAINT customer_competitors_space_id_technology_spaces_id_fk FOREIGN KEY (space_id) REFERENCES public.technology_spaces(id) ON DELETE SET NULL;


--
-- Name: customers customers_industry_id_industries_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_industry_id_industries_id_fk FOREIGN KEY (industry_id) REFERENCES public.industries(id);


--
-- Name: dashboard_configs dashboard_configs_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_configs
    ADD CONSTRAINT dashboard_configs_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: dashboard_layouts dashboard_layouts_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_layouts
    ADD CONSTRAINT dashboard_layouts_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: dashboard_layouts dashboard_layouts_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dashboard_layouts
    ADD CONSTRAINT dashboard_layouts_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: demo_mode_events demo_mode_events_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.demo_mode_events
    ADD CONSTRAINT demo_mode_events_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: dependencies dependencies_category_id_dependency_categories_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies
    ADD CONSTRAINT dependencies_category_id_dependency_categories_id_fk FOREIGN KEY (category_id) REFERENCES public.dependency_categories(id) ON DELETE SET NULL;


--
-- Name: dependencies dependencies_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies
    ADD CONSTRAINT dependencies_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: dependencies dependencies_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies
    ADD CONSTRAINT dependencies_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: dependencies dependencies_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependencies
    ADD CONSTRAINT dependencies_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: dependency_categories dependency_categories_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependency_categories
    ADD CONSTRAINT dependency_categories_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: dependency_categories dependency_categories_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dependency_categories
    ADD CONSTRAINT dependency_categories_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: docs_content_cache docs_content_cache_repo_config_id_docs_repository_configs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_content_cache
    ADD CONSTRAINT docs_content_cache_repo_config_id_docs_repository_configs_id_fk FOREIGN KEY (repo_config_id) REFERENCES public.docs_repository_configs(id) ON DELETE CASCADE;


--
-- Name: docs_repository_configs docs_repository_configs_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_repository_configs
    ADD CONSTRAINT docs_repository_configs_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: docs_repository_configs docs_repository_configs_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_repository_configs
    ADD CONSTRAINT docs_repository_configs_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: docs_sidebar_structure docs_sidebar_structure_repo_config_id_docs_repository_configs_i; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sidebar_structure
    ADD CONSTRAINT docs_sidebar_structure_repo_config_id_docs_repository_configs_i FOREIGN KEY (repo_config_id) REFERENCES public.docs_repository_configs(id) ON DELETE CASCADE;


--
-- Name: docs_sync_schedule docs_sync_schedule_configured_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docs_sync_schedule
    ADD CONSTRAINT docs_sync_schedule_configured_by_users_id_fk FOREIGN KEY (configured_by) REFERENCES public.users(id);


--
-- Name: documents documents_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: documents documents_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: domain_audit_log domain_audit_log_performed_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.domain_audit_log
    ADD CONSTRAINT domain_audit_log_performed_by_users_id_fk FOREIGN KEY (performed_by) REFERENCES public.users(id);


--
-- Name: email_automation_config email_automation_config_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_automation_config
    ADD CONSTRAINT email_automation_config_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: email_configuration email_configuration_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_configuration
    ADD CONSTRAINT email_configuration_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: email_configuration email_configuration_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_configuration
    ADD CONSTRAINT email_configuration_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: email_designs email_designs_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_designs
    ADD CONSTRAINT email_designs_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: email_logs email_logs_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_logs
    ADD CONSTRAINT email_logs_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: email_logs email_logs_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_logs
    ADD CONSTRAINT email_logs_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: email_rule_actions email_rule_actions_rule_id_email_rules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_actions
    ADD CONSTRAINT email_rule_actions_rule_id_email_rules_id_fk FOREIGN KEY (rule_id) REFERENCES public.email_rules(id) ON DELETE CASCADE;


--
-- Name: email_rule_audits email_rule_audits_email_log_id_email_logs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_audits
    ADD CONSTRAINT email_rule_audits_email_log_id_email_logs_id_fk FOREIGN KEY (email_log_id) REFERENCES public.email_logs(id);


--
-- Name: email_rule_audits email_rule_audits_rule_id_email_rules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_audits
    ADD CONSTRAINT email_rule_audits_rule_id_email_rules_id_fk FOREIGN KEY (rule_id) REFERENCES public.email_rules(id) ON DELETE SET NULL;


--
-- Name: email_rule_conditions email_rule_conditions_rule_id_email_rules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rule_conditions
    ADD CONSTRAINT email_rule_conditions_rule_id_email_rules_id_fk FOREIGN KEY (rule_id) REFERENCES public.email_rules(id) ON DELETE CASCADE;


--
-- Name: email_rules email_rules_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rules
    ADD CONSTRAINT email_rules_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: email_rules email_rules_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_rules
    ADD CONSTRAINT email_rules_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: email_schedules email_schedules_rule_id_email_rules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_schedules
    ADD CONSTRAINT email_schedules_rule_id_email_rules_id_fk FOREIGN KEY (rule_id) REFERENCES public.email_rules(id) ON DELETE CASCADE;


--
-- Name: email_templates email_templates_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates
    ADD CONSTRAINT email_templates_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: email_templates email_templates_design_id_email_designs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates
    ADD CONSTRAINT email_templates_design_id_email_designs_id_fk FOREIGN KEY (design_id) REFERENCES public.email_designs(id);


--
-- Name: email_templates email_templates_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_templates
    ADD CONSTRAINT email_templates_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: end_date_flags end_date_flags_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.end_date_flags
    ADD CONSTRAINT end_date_flags_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: evaluation_request_products evaluation_request_products_evaluation_request_id_evaluation_re; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_request_products
    ADD CONSTRAINT evaluation_request_products_evaluation_request_id_evaluation_re FOREIGN KEY (evaluation_request_id) REFERENCES public.evaluation_requests(id) ON DELETE CASCADE;


--
-- Name: evaluation_request_products evaluation_request_products_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_request_products
    ADD CONSTRAINT evaluation_request_products_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: evaluation_requests evaluation_requests_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluation_requests
    ADD CONSTRAINT evaluation_requests_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: expected_outcomes expected_outcomes_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expected_outcomes
    ADD CONSTRAINT expected_outcomes_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: expected_outcomes expected_outcomes_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expected_outcomes
    ADD CONSTRAINT expected_outcomes_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: flight_deck_configs flight_deck_configs_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_configs
    ADD CONSTRAINT flight_deck_configs_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: flight_deck_tips flight_deck_tips_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flight_deck_tips
    ADD CONSTRAINT flight_deck_tips_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: holiday_dates holiday_dates_calendar_id_holiday_calendars_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.holiday_dates
    ADD CONSTRAINT holiday_dates_calendar_id_holiday_calendars_id_fk FOREIGN KEY (calendar_id) REFERENCES public.holiday_calendars(id) ON DELETE CASCADE;


--
-- Name: hubspot_connection hubspot_connection_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hubspot_connection
    ADD CONSTRAINT hubspot_connection_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: impactiq_connection impactiq_connection_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.impactiq_connection
    ADD CONSTRAINT impactiq_connection_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: industry_compliance_regulations industry_compliance_regulations_compliance_regulation_id_compli; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industry_compliance_regulations
    ADD CONSTRAINT industry_compliance_regulations_compliance_regulation_id_compli FOREIGN KEY (compliance_regulation_id) REFERENCES public.compliance_regulations(id) ON DELETE CASCADE;


--
-- Name: industry_compliance_regulations industry_compliance_regulations_industry_id_industries_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.industry_compliance_regulations
    ADD CONSTRAINT industry_compliance_regulations_industry_id_industries_id_fk FOREIGN KEY (industry_id) REFERENCES public.industries(id) ON DELETE CASCADE;


--
-- Name: infrastructure_profiles infrastructure_profiles_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.infrastructure_profiles
    ADD CONSTRAINT infrastructure_profiles_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: kanban_audit_events kanban_audit_events_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kanban_audit_events
    ADD CONSTRAINT kanban_audit_events_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: links links_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.links
    ADD CONSTRAINT links_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: map_assignment_overrides map_assignment_overrides_overridden_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_assignment_overrides
    ADD CONSTRAINT map_assignment_overrides_overridden_by_user_id_users_id_fk FOREIGN KEY (overridden_by_user_id) REFERENCES public.users(id);


--
-- Name: map_assignment_overrides map_assignment_overrides_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_assignment_overrides
    ADD CONSTRAINT map_assignment_overrides_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_automation_config map_automation_config_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_automation_config
    ADD CONSTRAINT map_automation_config_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_links map_links_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_links
    ADD CONSTRAINT map_links_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_phases map_phases_additional_internal_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_additional_internal_user_id_users_id_fk FOREIGN KEY (additional_internal_user_id) REFERENCES public.users(id);


--
-- Name: map_phases map_phases_assigned_to_customer_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_assigned_to_customer_user_id_users_id_fk FOREIGN KEY (assigned_to_customer_user_id) REFERENCES public.users(id);


--
-- Name: map_phases map_phases_assigned_to_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_assigned_to_team_id_teams_id_fk FOREIGN KEY (assigned_to_team_id) REFERENCES public.teams(id) ON DELETE SET NULL;


--
-- Name: map_phases map_phases_assigned_to_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_assigned_to_user_id_users_id_fk FOREIGN KEY (assigned_to_user_id) REFERENCES public.users(id);


--
-- Name: map_phases map_phases_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_phases map_phases_stage_id_journey_stages_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_phases
    ADD CONSTRAINT map_phases_stage_id_journey_stages_id_fk FOREIGN KEY (stage_id) REFERENCES public.journey_stages(id) ON DELETE SET NULL;


--
-- Name: map_steps map_steps_additional_internal_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_additional_internal_user_id_users_id_fk FOREIGN KEY (additional_internal_user_id) REFERENCES public.users(id);


--
-- Name: map_steps map_steps_assigned_to_customer_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_assigned_to_customer_user_id_users_id_fk FOREIGN KEY (assigned_to_customer_user_id) REFERENCES public.users(id);


--
-- Name: map_steps map_steps_assigned_to_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_assigned_to_team_id_teams_id_fk FOREIGN KEY (assigned_to_team_id) REFERENCES public.teams(id) ON DELETE SET NULL;


--
-- Name: map_steps map_steps_assigned_to_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_assigned_to_user_id_users_id_fk FOREIGN KEY (assigned_to_user_id) REFERENCES public.users(id);


--
-- Name: map_steps map_steps_phase_id_map_phases_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_phase_id_map_phases_id_fk FOREIGN KEY (phase_id) REFERENCES public.map_phases(id) ON DELETE CASCADE;


--
-- Name: map_steps map_steps_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_steps
    ADD CONSTRAINT map_steps_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_task_criteria map_task_criteria_criterion_id_success_criteria_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria
    ADD CONSTRAINT map_task_criteria_criterion_id_success_criteria_id_fk FOREIGN KEY (criterion_id) REFERENCES public.success_criteria(id) ON DELETE CASCADE;


--
-- Name: map_task_criteria map_task_criteria_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria
    ADD CONSTRAINT map_task_criteria_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_task_criteria map_task_criteria_task_id_map_tasks_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_task_criteria
    ADD CONSTRAINT map_task_criteria_task_id_map_tasks_id_fk FOREIGN KEY (task_id) REFERENCES public.map_tasks(id) ON DELETE CASCADE;


--
-- Name: map_tasks map_tasks_additional_internal_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_additional_internal_user_id_users_id_fk FOREIGN KEY (additional_internal_user_id) REFERENCES public.users(id);


--
-- Name: map_tasks map_tasks_assigned_to_customer_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_assigned_to_customer_user_id_users_id_fk FOREIGN KEY (assigned_to_customer_user_id) REFERENCES public.users(id);


--
-- Name: map_tasks map_tasks_assigned_to_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_assigned_to_team_id_teams_id_fk FOREIGN KEY (assigned_to_team_id) REFERENCES public.teams(id) ON DELETE SET NULL;


--
-- Name: map_tasks map_tasks_assigned_to_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_assigned_to_user_id_users_id_fk FOREIGN KEY (assigned_to_user_id) REFERENCES public.users(id);


--
-- Name: map_tasks map_tasks_depends_on_task_id_map_tasks_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_depends_on_task_id_map_tasks_id_fk FOREIGN KEY (depends_on_task_id) REFERENCES public.map_tasks(id);


--
-- Name: map_tasks map_tasks_phase_id_map_phases_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_phase_id_map_phases_id_fk FOREIGN KEY (phase_id) REFERENCES public.map_phases(id) ON DELETE CASCADE;


--
-- Name: map_tasks map_tasks_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_tasks map_tasks_step_id_map_steps_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_tasks
    ADD CONSTRAINT map_tasks_step_id_map_steps_id_fk FOREIGN KEY (step_id) REFERENCES public.map_steps(id) ON DELETE CASCADE;


--
-- Name: map_template_applications map_template_applications_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_applications
    ADD CONSTRAINT map_template_applications_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: map_template_applications map_template_applications_template_id_map_templates_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_applications
    ADD CONSTRAINT map_template_applications_template_id_map_templates_id_fk FOREIGN KEY (template_id) REFERENCES public.map_templates(id) ON DELETE CASCADE;


--
-- Name: map_template_phases map_template_phases_stage_id_journey_stages_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases
    ADD CONSTRAINT map_template_phases_stage_id_journey_stages_id_fk FOREIGN KEY (stage_id) REFERENCES public.journey_stages(id) ON DELETE SET NULL;


--
-- Name: map_template_phases map_template_phases_template_id_map_templates_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_phases
    ADD CONSTRAINT map_template_phases_template_id_map_templates_id_fk FOREIGN KEY (template_id) REFERENCES public.map_templates(id) ON DELETE CASCADE;


--
-- Name: map_template_steps map_template_steps_template_id_map_templates_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_steps
    ADD CONSTRAINT map_template_steps_template_id_map_templates_id_fk FOREIGN KEY (template_id) REFERENCES public.map_templates(id) ON DELETE CASCADE;


--
-- Name: map_template_tasks map_template_tasks_template_id_map_templates_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_template_tasks
    ADD CONSTRAINT map_template_tasks_template_id_map_templates_id_fk FOREIGN KEY (template_id) REFERENCES public.map_templates(id) ON DELETE CASCADE;


--
-- Name: map_templates map_templates_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_templates
    ADD CONSTRAINT map_templates_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: map_templates map_templates_updated_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map_templates
    ADD CONSTRAINT map_templates_updated_by_user_id_users_id_fk FOREIGN KEY (updated_by_user_id) REFERENCES public.users(id);


--
-- Name: mcp_tool_calls mcp_tool_calls_api_key_id_api_keys_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mcp_tool_calls
    ADD CONSTRAINT mcp_tool_calls_api_key_id_api_keys_id_fk FOREIGN KEY (api_key_id) REFERENCES public.api_keys(id) ON DELETE SET NULL;


--
-- Name: mfa_events mfa_events_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mfa_events
    ADD CONSTRAINT mfa_events_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_codes mfa_recovery_codes_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: outcome_actions outcome_actions_action_id_action_items_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_actions
    ADD CONSTRAINT outcome_actions_action_id_action_items_id_fk FOREIGN KEY (action_id) REFERENCES public.action_items(id);


--
-- Name: outcome_actions outcome_actions_outcome_id_expected_outcomes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_actions
    ADD CONSTRAINT outcome_actions_outcome_id_expected_outcomes_id_fk FOREIGN KEY (outcome_id) REFERENCES public.expected_outcomes(id);


--
-- Name: outcome_config outcome_config_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_config
    ADD CONSTRAINT outcome_config_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: outcome_requests outcome_requests_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outcome_requests
    ADD CONSTRAINT outcome_requests_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: outlook_map_events outlook_map_events_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_map_events
    ADD CONSTRAINT outlook_map_events_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: outlook_map_events outlook_map_events_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_map_events
    ADD CONSTRAINT outlook_map_events_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: outlook_signin_config outlook_signin_config_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outlook_signin_config
    ADD CONSTRAINT outlook_signin_config_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: page_view_daily page_view_daily_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_view_daily
    ADD CONSTRAINT page_view_daily_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_actions product_actions_action_id_action_items_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_actions
    ADD CONSTRAINT product_actions_action_id_action_items_id_fk FOREIGN KEY (action_id) REFERENCES public.action_items(id);


--
-- Name: product_actions product_actions_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_actions
    ADD CONSTRAINT product_actions_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_components product_components_component_id_components_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_components
    ADD CONSTRAINT product_components_component_id_components_id_fk FOREIGN KEY (component_id) REFERENCES public.components(id);


--
-- Name: product_components product_components_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_components
    ADD CONSTRAINT product_components_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_criteria product_criteria_criteria_id_criteria_library_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_criteria
    ADD CONSTRAINT product_criteria_criteria_id_criteria_library_id_fk FOREIGN KEY (criteria_id) REFERENCES public.criteria_library(id);


--
-- Name: product_criteria product_criteria_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_criteria
    ADD CONSTRAINT product_criteria_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_outcomes product_outcomes_outcome_id_expected_outcomes_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_outcomes
    ADD CONSTRAINT product_outcomes_outcome_id_expected_outcomes_id_fk FOREIGN KEY (outcome_id) REFERENCES public.expected_outcomes(id);


--
-- Name: product_outcomes product_outcomes_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_outcomes
    ADD CONSTRAINT product_outcomes_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_value_mappings product_value_mappings_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_value_mappings
    ADD CONSTRAINT product_value_mappings_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_value_mappings product_value_mappings_value_mapping_id_value_mappings_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_value_mappings
    ADD CONSTRAINT product_value_mappings_value_mapping_id_value_mappings_id_fk FOREIGN KEY (value_mapping_id) REFERENCES public.value_mappings(id);


--
-- Name: products products_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: products products_docs_repo_config_id_docs_repository_configs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_docs_repo_config_id_docs_repository_configs_id_fk FOREIGN KEY (docs_repo_config_id) REFERENCES public.docs_repository_configs(id);


--
-- Name: products products_documentation_link_id_links_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_documentation_link_id_links_id_fk FOREIGN KEY (documentation_link_id) REFERENCES public.links(id);


--
-- Name: products products_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: project_assumptions project_assumptions_assumption_id_assumptions_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_assumption_id_assumptions_id_fk FOREIGN KEY (assumption_id) REFERENCES public.assumptions(id) ON DELETE CASCADE;


--
-- Name: project_assumptions project_assumptions_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: project_assumptions project_assumptions_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_assumptions project_assumptions_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: project_assumptions project_assumptions_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_assumptions
    ADD CONSTRAINT project_assumptions_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: project_audits project_audits_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_audits
    ADD CONSTRAINT project_audits_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_competitors project_competitors_competitor_id_competitors_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_competitor_id_competitors_id_fk FOREIGN KEY (competitor_id) REFERENCES public.competitors(id) ON DELETE CASCADE;


--
-- Name: project_competitors project_competitors_owner_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_owner_user_id_users_id_fk FOREIGN KEY (owner_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: project_competitors project_competitors_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_competitors project_competitors_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id);


--
-- Name: project_competitors project_competitors_space_id_technology_spaces_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_competitors
    ADD CONSTRAINT project_competitors_space_id_technology_spaces_id_fk FOREIGN KEY (space_id) REFERENCES public.technology_spaces(id);


--
-- Name: project_crm_close_state project_crm_close_state_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_crm_close_state
    ADD CONSTRAINT project_crm_close_state_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_dependencies project_dependencies_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: project_dependencies project_dependencies_dependency_id_dependencies_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_dependency_id_dependencies_id_fk FOREIGN KEY (dependency_id) REFERENCES public.dependencies(id) ON DELETE CASCADE;


--
-- Name: project_dependencies project_dependencies_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_dependencies project_dependencies_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_solution_id_products_id_fk FOREIGN KEY (solution_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: project_dependencies project_dependencies_success_criteria_id_success_criteria_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_success_criteria_id_success_criteria_id_fk FOREIGN KEY (success_criteria_id) REFERENCES public.success_criteria(id) ON DELETE SET NULL;


--
-- Name: project_dependencies project_dependencies_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_dependencies
    ADD CONSTRAINT project_dependencies_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: project_gap_links project_gap_links_gap_id_project_gaps_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links
    ADD CONSTRAINT project_gap_links_gap_id_project_gaps_id_fk FOREIGN KEY (gap_id) REFERENCES public.project_gaps(id) ON DELETE CASCADE;


--
-- Name: project_gap_links project_gap_links_linked_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links
    ADD CONSTRAINT project_gap_links_linked_by_users_id_fk FOREIGN KEY (linked_by) REFERENCES public.users(id);


--
-- Name: project_gap_links project_gap_links_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gap_links
    ADD CONSTRAINT project_gap_links_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_gaps project_gaps_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gaps
    ADD CONSTRAINT project_gaps_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id) ON DELETE SET NULL;


--
-- Name: project_gaps project_gaps_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gaps
    ADD CONSTRAINT project_gaps_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_gaps project_gaps_reported_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_gaps
    ADD CONSTRAINT project_gaps_reported_by_users_id_fk FOREIGN KEY (reported_by) REFERENCES public.users(id);


--
-- Name: project_handoff_contacts project_handoff_contacts_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_handoff_contacts
    ADD CONSTRAINT project_handoff_contacts_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_map_notification_settings project_map_notification_settings_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_map_notification_settings
    ADD CONSTRAINT project_map_notification_settings_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_map_notification_settings project_map_notification_settings_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_map_notification_settings
    ADD CONSTRAINT project_map_notification_settings_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_maps project_maps_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_maps
    ADD CONSTRAINT project_maps_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_message_reads project_message_reads_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_message_reads
    ADD CONSTRAINT project_message_reads_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_message_reads project_message_reads_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_message_reads
    ADD CONSTRAINT project_message_reads_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_messages project_messages_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_messages
    ADD CONSTRAINT project_messages_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_outcomes project_outcomes_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes
    ADD CONSTRAINT project_outcomes_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: project_outcomes project_outcomes_primary_gap_id_project_gaps_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes
    ADD CONSTRAINT project_outcomes_primary_gap_id_project_gaps_id_fk FOREIGN KEY (primary_gap_id) REFERENCES public.project_gaps(id) ON DELETE SET NULL;


--
-- Name: project_outcomes project_outcomes_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_outcomes
    ADD CONSTRAINT project_outcomes_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_risk_predictions project_risk_predictions_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_risk_predictions
    ADD CONSTRAINT project_risk_predictions_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: project_risk_predictions project_risk_predictions_ruleset_id_assessment_rulesets_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_risk_predictions
    ADD CONSTRAINT project_risk_predictions_ruleset_id_assessment_rulesets_id_fk FOREIGN KEY (ruleset_id) REFERENCES public.assessment_rulesets(id);


--
-- Name: project_templates project_templates_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_templates
    ADD CONSTRAINT project_templates_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: project_templates project_templates_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_templates
    ADD CONSTRAINT project_templates_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: project_templates project_templates_validation_criteria_template_id_validation_cr; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_templates
    ADD CONSTRAINT project_templates_validation_criteria_template_id_validation_cr FOREIGN KEY (validation_criteria_template_id) REFERENCES public.validation_criteria_templates(id) ON DELETE SET NULL;


--
-- Name: projects projects_subteam_id_subteams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_subteam_id_subteams_id_fk FOREIGN KEY (subteam_id) REFERENCES public.subteams(id) ON DELETE SET NULL;


--
-- Name: projects projects_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_team_id_teams_id_fk FOREIGN KEY (team_id) REFERENCES public.teams(id) ON DELETE SET NULL;


--
-- Name: projects projects_validation_criteria_template_id_validation_criteria_te; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_validation_criteria_template_id_validation_criteria_te FOREIGN KEY (validation_criteria_template_id) REFERENCES public.validation_criteria_templates(id) ON DELETE SET NULL;


--
-- Name: report_executions report_executions_report_id_custom_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_executions
    ADD CONSTRAINT report_executions_report_id_custom_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.custom_reports(id) ON DELETE CASCADE;


--
-- Name: risk_alerts risk_alerts_acknowledged_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_alerts
    ADD CONSTRAINT risk_alerts_acknowledged_by_users_id_fk FOREIGN KEY (acknowledged_by) REFERENCES public.users(id);


--
-- Name: risk_alerts risk_alerts_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_alerts
    ADD CONSTRAINT risk_alerts_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id);


--
-- Name: risk_alerts risk_alerts_risk_prediction_id_project_risk_predictions_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_alerts
    ADD CONSTRAINT risk_alerts_risk_prediction_id_project_risk_predictions_id_fk FOREIGN KEY (risk_prediction_id) REFERENCES public.project_risk_predictions(id);


--
-- Name: risk_criteria risk_criteria_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_criteria
    ADD CONSTRAINT risk_criteria_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: risk_criteria risk_criteria_ruleset_id_assessment_rulesets_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.risk_criteria
    ADD CONSTRAINT risk_criteria_ruleset_id_assessment_rulesets_id_fk FOREIGN KEY (ruleset_id) REFERENCES public.assessment_rulesets(id);


--
-- Name: role_permissions role_permissions_role_id_roles_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_roles_id_fk FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: salesforce_field_mappings salesforce_field_mappings_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_field_mappings
    ADD CONSTRAINT salesforce_field_mappings_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: salesforce_field_mappings salesforce_field_mappings_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_field_mappings
    ADD CONSTRAINT salesforce_field_mappings_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: salesforce_oauth_config salesforce_oauth_config_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_oauth_config
    ADD CONSTRAINT salesforce_oauth_config_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: salesforce_oauth_config salesforce_oauth_config_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_oauth_config
    ADD CONSTRAINT salesforce_oauth_config_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: salesforce_record_links salesforce_record_links_linked_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_record_links
    ADD CONSTRAINT salesforce_record_links_linked_by_users_id_fk FOREIGN KEY (linked_by) REFERENCES public.users(id);


--
-- Name: salesforce_sync_policies salesforce_sync_policies_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_policies
    ADD CONSTRAINT salesforce_sync_policies_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: salesforce_sync_policies salesforce_sync_policies_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_policies
    ADD CONSTRAINT salesforce_sync_policies_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: salesforce_sync_queue salesforce_sync_queue_triggered_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_queue
    ADD CONSTRAINT salesforce_sync_queue_triggered_by_user_id_users_id_fk FOREIGN KEY (triggered_by_user_id) REFERENCES public.users(id);


--
-- Name: salesforce_sync_run_items salesforce_sync_run_items_conflict_acknowledged_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_run_items
    ADD CONSTRAINT salesforce_sync_run_items_conflict_acknowledged_by_users_id_fk FOREIGN KEY (conflict_acknowledged_by) REFERENCES public.users(id);


--
-- Name: salesforce_sync_run_items salesforce_sync_run_items_resolved_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_run_items
    ADD CONSTRAINT salesforce_sync_run_items_resolved_by_users_id_fk FOREIGN KEY (resolved_by) REFERENCES public.users(id);


--
-- Name: salesforce_sync_run_items salesforce_sync_run_items_run_id_salesforce_sync_runs_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_run_items
    ADD CONSTRAINT salesforce_sync_run_items_run_id_salesforce_sync_runs_id_fk FOREIGN KEY (run_id) REFERENCES public.salesforce_sync_runs(id) ON DELETE CASCADE;


--
-- Name: salesforce_sync_runs salesforce_sync_runs_triggered_by_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_sync_runs
    ADD CONSTRAINT salesforce_sync_runs_triggered_by_user_id_users_id_fk FOREIGN KEY (triggered_by_user_id) REFERENCES public.users(id);


--
-- Name: salesforce_value_maps salesforce_value_maps_mapping_id_salesforce_field_mappings_id_f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.salesforce_value_maps
    ADD CONSTRAINT salesforce_value_maps_mapping_id_salesforce_field_mappings_id_f FOREIGN KEY (mapping_id) REFERENCES public.salesforce_field_mappings(id) ON DELETE CASCADE;


--
-- Name: storage_configuration storage_configuration_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_configuration
    ADD CONSTRAINT storage_configuration_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: storage_configuration storage_configuration_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_configuration
    ADD CONSTRAINT storage_configuration_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: subteam_members subteam_members_subteam_id_subteams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteam_members
    ADD CONSTRAINT subteam_members_subteam_id_subteams_id_fk FOREIGN KEY (subteam_id) REFERENCES public.subteams(id) ON DELETE CASCADE;


--
-- Name: subteam_members subteam_members_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteam_members
    ADD CONSTRAINT subteam_members_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: subteams subteams_parent_subteam_id_subteams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteams
    ADD CONSTRAINT subteams_parent_subteam_id_subteams_id_fk FOREIGN KEY (parent_subteam_id) REFERENCES public.subteams(id) ON DELETE SET NULL;


--
-- Name: subteams subteams_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subteams
    ADD CONSTRAINT subteams_team_id_teams_id_fk FOREIGN KEY (team_id) REFERENCES public.teams(id) ON DELETE CASCADE;


--
-- Name: success_criteria success_criteria_map_phase_id_map_phases_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.success_criteria
    ADD CONSTRAINT success_criteria_map_phase_id_map_phases_id_fk FOREIGN KEY (map_phase_id) REFERENCES public.map_phases(id) ON DELETE SET NULL;


--
-- Name: success_criteria success_criteria_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.success_criteria
    ADD CONSTRAINT success_criteria_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: support_requests support_requests_assigned_to_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_assigned_to_user_id_users_id_fk FOREIGN KEY (assigned_to_user_id) REFERENCES public.users(id);


--
-- Name: support_requests support_requests_attachment_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_attachment_document_id_documents_id_fk FOREIGN KEY (attachment_document_id) REFERENCES public.documents(id);


--
-- Name: support_requests support_requests_customer_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_requests
    ADD CONSTRAINT support_requests_customer_id_customers_id_fk FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: system_announcements system_announcements_email_template_id_email_templates_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_announcements
    ADD CONSTRAINT system_announcements_email_template_id_email_templates_id_fk FOREIGN KEY (email_template_id) REFERENCES public.email_templates(id);


--
-- Name: system_settings system_settings_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: team_members team_members_team_id_teams_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_team_id_teams_id_fk FOREIGN KEY (team_id) REFERENCES public.teams(id) ON DELETE CASCADE;


--
-- Name: team_members team_members_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.team_members
    ADD CONSTRAINT team_members_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: teams teams_manager_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.teams
    ADD CONSTRAINT teams_manager_user_id_users_id_fk FOREIGN KEY (manager_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: trusted_devices trusted_devices_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trusted_devices
    ADD CONSTRAINT trusted_devices_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_accounts user_accounts_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT user_accounts_account_id_customers_id_fk FOREIGN KEY (account_id) REFERENCES public.customers(id) ON DELETE CASCADE;


--
-- Name: user_accounts user_accounts_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT user_accounts_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: user_accounts user_accounts_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_accounts
    ADD CONSTRAINT user_accounts_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_email_preferences user_email_preferences_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_email_preferences
    ADD CONSTRAINT user_email_preferences_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_holiday_calendars user_holiday_calendars_calendar_id_holiday_calendars_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_holiday_calendars
    ADD CONSTRAINT user_holiday_calendars_calendar_id_holiday_calendars_id_fk FOREIGN KEY (calendar_id) REFERENCES public.holiday_calendars(id) ON DELETE CASCADE;


--
-- Name: user_holiday_calendars user_holiday_calendars_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_holiday_calendars
    ADD CONSTRAINT user_holiday_calendars_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_integrations user_integrations_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_integrations
    ADD CONSTRAINT user_integrations_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_notifications user_notifications_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications
    ADD CONSTRAINT user_notifications_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: user_notifications user_notifications_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_notifications
    ADD CONSTRAINT user_notifications_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_permissions user_permissions_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_report_favorites user_report_favorites_report_id_custom_reports_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_report_favorites
    ADD CONSTRAINT user_report_favorites_report_id_custom_reports_id_fk FOREIGN KEY (report_id) REFERENCES public.custom_reports(id);


--
-- Name: user_sessions user_sessions_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_time_off user_time_off_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_time_off
    ADD CONSTRAINT user_time_off_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: user_time_off user_time_off_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_time_off
    ADD CONSTRAINT user_time_off_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_work_schedules user_work_schedules_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_work_schedules
    ADD CONSTRAINT user_work_schedules_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: user_work_schedules user_work_schedules_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_work_schedules
    ADD CONSTRAINT user_work_schedules_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users users_account_id_customers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_account_id_customers_id_fk FOREIGN KEY (account_id) REFERENCES public.customers(id);


--
-- Name: users users_last_accessed_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_last_accessed_project_id_projects_id_fk FOREIGN KEY (last_accessed_project_id) REFERENCES public.projects(id);


--
-- Name: validation_criteria_template_links validation_criteria_template_links_template_id_validation_crite; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_template_links
    ADD CONSTRAINT validation_criteria_template_links_template_id_validation_crite FOREIGN KEY (template_id) REFERENCES public.validation_criteria_templates(id) ON DELETE CASCADE;


--
-- Name: validation_criteria_templates validation_criteria_templates_root_solution_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_templates
    ADD CONSTRAINT validation_criteria_templates_root_solution_id_products_id_fk FOREIGN KEY (root_solution_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: validation_criteria_templates validation_criteria_templates_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.validation_criteria_templates
    ADD CONSTRAINT validation_criteria_templates_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: value_mappings value_mappings_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.value_mappings
    ADD CONSTRAINT value_mappings_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: value_mappings value_mappings_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.value_mappings
    ADD CONSTRAINT value_mappings_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: webauthn_credentials webauthn_credentials_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: webhook_deliveries webhook_deliveries_project_id_projects_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_project_id_projects_id_fk FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE SET NULL;


--
-- Name: webhook_deliveries webhook_deliveries_rule_id_email_rules_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_rule_id_email_rules_id_fk FOREIGN KEY (rule_id) REFERENCES public.email_rules(id) ON DELETE SET NULL;


--
-- Name: webhook_deliveries webhook_deliveries_webhook_id_webhooks_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_webhook_id_webhooks_id_fk FOREIGN KEY (webhook_id) REFERENCES public.webhooks(id) ON DELETE CASCADE;


--
-- Name: webhooks webhooks_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhooks
    ADD CONSTRAINT webhooks_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: webhooks webhooks_updated_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhooks
    ADD CONSTRAINT webhooks_updated_by_users_id_fk FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: widget_configs widget_configs_layout_id_dashboard_layouts_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.widget_configs
    ADD CONSTRAINT widget_configs_layout_id_dashboard_layouts_id_fk FOREIGN KEY (layout_id) REFERENCES public.dashboard_layouts(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict aCXWWf5PdViGDPQcgKXTcFETD5HdDXUcHnpBu68pyKokuziIbH99RE1j8w5WAz6

