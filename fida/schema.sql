--
-- PostgreSQL database dump
--

\restrict ycO6D5zj3INvHwr9Vy3ghAQdw0YO1sA83J5BEhs1MzKLP6Jg66lZioMhwU7p4bp

-- Dumped from database version 17.10 (Debian 17.10-1.pgdg13+1)
-- Dumped by pg_dump version 17.10 (Debian 17.10-1.pgdg13+1)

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
-- Name: FIDA_SAVE_STOCK_MARKET_CAP_DAILY_TRACKING(character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying); Type: PROCEDURE; Schema: public; Owner: fida_user
--

CREATE PROCEDURE public."FIDA_SAVE_STOCK_MARKET_CAP_DAILY_TRACKING"(IN p_uuid character varying, IN p_source character varying, IN p_agent_name character varying, IN p_create_time character varying, IN p_update_time character varying, IN p_custom_state character varying, IN p_status character varying, IN p_market_cap character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO "FIDA_STOCK_MARKET_CAP_DAILY_TRACKING" (
        "UUID", "SOURCE", "AGENT_NAME", "CREATE_TIME", "UPDATE_TIME",
        "CUSTOM_STATE", "STATUS", "MARKET_CAP"
    ) VALUES (
        p_uuid, p_source, p_agent_name, p_create_time, p_update_time,
        p_custom_state, p_status, p_market_cap
    );
END;
$$;


ALTER PROCEDURE public."FIDA_SAVE_STOCK_MARKET_CAP_DAILY_TRACKING"(IN p_uuid character varying, IN p_source character varying, IN p_agent_name character varying, IN p_create_time character varying, IN p_update_time character varying, IN p_custom_state character varying, IN p_status character varying, IN p_market_cap character varying) OWNER TO fida_user;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: FIDA_STOCK_MARKET_CAP_DAILY_TRACKING; Type: TABLE; Schema: public; Owner: fida_user
--

CREATE TABLE public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING" (
    "ID" bigint NOT NULL,
    "UUID" character varying(255),
    "SOURCE" character varying(255),
    "AGENT_NAME" character varying(255),
    "CREATE_TIME" character varying(255),
    "UPDATE_TIME" character varying(255),
    "CUSTOM_STATE" character varying(255),
    "STATUS" character varying(255),
    "MARKET_CAP" character varying(255)
);


ALTER TABLE public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING" OWNER TO fida_user;

--
-- Name: FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq; Type: SEQUENCE; Schema: public; Owner: fida_user
--

CREATE SEQUENCE public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq" OWNER TO fida_user;

--
-- Name: FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: fida_user
--

ALTER SEQUENCE public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq" OWNED BY public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING"."ID";


--
-- Name: FIDA_STOCK_MARKET_CAP_DAILY_TRACKING ID; Type: DEFAULT; Schema: public; Owner: fida_user
--

ALTER TABLE ONLY public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING" ALTER COLUMN "ID" SET DEFAULT nextval('public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_ID_seq"'::regclass);


--
-- Name: FIDA_STOCK_MARKET_CAP_DAILY_TRACKING FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_pkey; Type: CONSTRAINT; Schema: public; Owner: fida_user
--

ALTER TABLE ONLY public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING"
    ADD CONSTRAINT "FIDA_STOCK_MARKET_CAP_DAILY_TRACKING_pkey" PRIMARY KEY ("ID");


--
-- Name: idx_fida_uuid; Type: INDEX; Schema: public; Owner: fida_user
--

CREATE INDEX idx_fida_uuid ON public."FIDA_STOCK_MARKET_CAP_DAILY_TRACKING" USING btree ("UUID");


--
-- PostgreSQL database dump complete
--

\unrestrict ycO6D5zj3INvHwr9Vy3ghAQdw0YO1sA83J5BEhs1MzKLP6Jg66lZioMhwU7p4bp

