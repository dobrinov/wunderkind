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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: active_storage_attachments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_attachments (
    id bigint NOT NULL,
    name character varying NOT NULL,
    record_type character varying NOT NULL,
    record_id bigint NOT NULL,
    blob_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_attachments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_attachments_id_seq OWNED BY public.active_storage_attachments.id;


--
-- Name: active_storage_blobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_blobs (
    id bigint NOT NULL,
    key character varying NOT NULL,
    filename character varying NOT NULL,
    content_type character varying,
    metadata text,
    service_name character varying NOT NULL,
    byte_size bigint NOT NULL,
    checksum character varying,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_blobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_blobs_id_seq OWNED BY public.active_storage_blobs.id;


--
-- Name: active_storage_variant_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_variant_records (
    id bigint NOT NULL,
    blob_id bigint NOT NULL,
    variation_digest character varying NOT NULL
);


--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_variant_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_variant_records_id_seq OWNED BY public.active_storage_variant_records.id;


--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: assignment_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assignment_questions (
    id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    question_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    "position" integer NOT NULL,
    hints_revealed integer DEFAULT 0 NOT NULL,
    served_at timestamp(6) without time zone
);


--
-- Name: assignment_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assignment_questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assignment_questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assignment_questions_id_seq OWNED BY public.assignment_questions.id;


--
-- Name: assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assignments (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    completed_at timestamp without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    feedback_after_answer boolean,
    kind integer DEFAULT 0 NOT NULL,
    hints_allowed boolean,
    abandoned_at timestamp(6) without time zone,
    competition_slug character varying,
    paper_year integer,
    paper_grade integer,
    paper_round character varying,
    parent_assignment_id bigint
);


--
-- Name: assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assignments_id_seq OWNED BY public.assignments.id;


--
-- Name: award_settlements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.award_settlements (
    id bigint NOT NULL,
    game character varying NOT NULL,
    period_start date NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: award_settlements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.award_settlements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: award_settlements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.award_settlements_id_seq OWNED BY public.award_settlements.id;


--
-- Name: awards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.awards (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    game character varying NOT NULL,
    kind character varying NOT NULL,
    tier integer,
    number integer,
    period_start date NOT NULL,
    period_end date NOT NULL,
    place integer,
    participants integer,
    xp integer,
    cup_id bigint,
    celebrated_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    steps integer
);


--
-- Name: awards_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.awards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: awards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.awards_id_seq OWNED BY public.awards.id;


--
-- Name: badge_awards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.badge_awards (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    badge_key character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    rung integer DEFAULT 1 NOT NULL,
    seen_at timestamp(6) without time zone
);


--
-- Name: badge_awards_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.badge_awards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: badge_awards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.badge_awards_id_seq OWNED BY public.badge_awards.id;


--
-- Name: challenge_answers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenge_answers (
    id bigint NOT NULL,
    challenge_participant_id bigint NOT NULL,
    challenge_question_id bigint NOT NULL,
    value character varying NOT NULL,
    response jsonb DEFAULT '{}'::jsonb NOT NULL,
    correct boolean NOT NULL,
    duration_ms integer NOT NULL,
    points integer DEFAULT 0 NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: challenge_answers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenge_answers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenge_answers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenge_answers_id_seq OWNED BY public.challenge_answers.id;


--
-- Name: challenge_participants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenge_participants (
    id bigint NOT NULL,
    challenge_id bigint NOT NULL,
    user_id bigint NOT NULL,
    score integer DEFAULT 0 NOT NULL,
    correct_count integer DEFAULT 0 NOT NULL,
    total_ms integer DEFAULT 0 NOT NULL,
    xp_earned integer DEFAULT 0 NOT NULL,
    question_started_at timestamp(6) without time zone,
    finished_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    ready_at timestamp(6) without time zone,
    started_at timestamp(6) without time zone
);


--
-- Name: challenge_participants_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenge_participants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenge_participants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenge_participants_id_seq OWNED BY public.challenge_participants.id;


--
-- Name: challenge_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenge_questions (
    id bigint NOT NULL,
    challenge_id bigint NOT NULL,
    question_id bigint NOT NULL,
    "position" integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: challenge_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenge_questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenge_questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenge_questions_id_seq OWNED BY public.challenge_questions.id;


--
-- Name: challenge_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenge_topics (
    id bigint NOT NULL,
    challenge_id bigint NOT NULL,
    topic_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: challenge_topics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenge_topics_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenge_topics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenge_topics_id_seq OWNED BY public.challenge_topics.id;


--
-- Name: challenges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenges (
    id bigint NOT NULL,
    status integer DEFAULT 0 NOT NULL,
    question_count integer NOT NULL,
    seconds_per_question integer NOT NULL,
    target_elo integer NOT NULL,
    started_at timestamp(6) without time zone,
    finished_at timestamp(6) without time zone,
    winner_id bigint,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    paired_at timestamp(6) without time zone,
    starts_at timestamp(6) without time zone,
    invited_user_id bigint
);


--
-- Name: challenges_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenges_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenges_id_seq OWNED BY public.challenges.id;


--
-- Name: competition_editions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competition_editions (
    id bigint NOT NULL,
    competition_id bigint NOT NULL,
    year integer NOT NULL,
    format jsonb,
    note jsonb,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: competition_editions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competition_editions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competition_editions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competition_editions_id_seq OWNED BY public.competition_editions.id;


--
-- Name: competition_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competition_entries (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    competition_slug character varying NOT NULL,
    season character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: competition_entries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competition_entries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competition_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competition_entries_id_seq OWNED BY public.competition_entries.id;


--
-- Name: competition_rounds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competition_rounds (
    id bigint NOT NULL,
    competition_edition_id bigint NOT NULL,
    name jsonb DEFAULT '{}'::jsonb NOT NULL,
    date date NOT NULL,
    approximate boolean DEFAULT false NOT NULL,
    note jsonb,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: competition_rounds_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competition_rounds_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competition_rounds_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competition_rounds_id_seq OWNED BY public.competition_rounds.id;


--
-- Name: competitions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.competitions (
    id bigint NOT NULL,
    slug character varying NOT NULL,
    kind character varying NOT NULL,
    short character varying,
    name jsonb DEFAULT '{}'::jsonb NOT NULL,
    organizer character varying NOT NULL,
    grade_min integer NOT NULL,
    grade_max integer NOT NULL,
    style character varying NOT NULL,
    url character varying,
    archive_url character varying,
    topic_names jsonb DEFAULT '[]'::jsonb NOT NULL,
    programme_from integer,
    programme_to integer,
    description jsonb DEFAULT '{}'::jsonb NOT NULL,
    format jsonb DEFAULT '{}'::jsonb NOT NULL,
    grade_page integer,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: competitions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.competitions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: competitions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.competitions_id_seq OWNED BY public.competitions.id;


--
-- Name: family_invitations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.family_invitations (
    id bigint NOT NULL,
    inviter_id bigint NOT NULL,
    email character varying,
    token character varying NOT NULL,
    code character varying NOT NULL,
    expires_at timestamp(6) without time zone NOT NULL,
    accepted_by_id bigint,
    accepted_at timestamp(6) without time zone,
    revoked_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: family_invitations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.family_invitations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: family_invitations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.family_invitations_id_seq OWNED BY public.family_invitations.id;


--
-- Name: friendships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friendships (
    id bigint NOT NULL,
    requester_id bigint NOT NULL,
    addressee_id bigint NOT NULL,
    status integer DEFAULT 0 NOT NULL,
    accepted_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: friendships_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.friendships_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: friendships_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.friendships_id_seq OWNED BY public.friendships.id;


--
-- Name: goal_awards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.goal_awards (
    id bigint NOT NULL,
    goal_id bigint NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    reward text NOT NULL,
    earned_at timestamp(6) without time zone NOT NULL,
    used_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    celebrated_at timestamp(6) without time zone
);


--
-- Name: goal_awards_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.goal_awards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: goal_awards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.goal_awards_id_seq OWNED BY public.goal_awards.id;


--
-- Name: goals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.goals (
    id bigint NOT NULL,
    parent_id bigint NOT NULL,
    child_id bigint NOT NULL,
    metric integer NOT NULL,
    mode integer NOT NULL,
    period integer NOT NULL,
    target integer NOT NULL,
    threshold integer,
    starts_on date NOT NULL,
    ends_on date,
    reward text NOT NULL,
    archived_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    criteria jsonb,
    celebration character varying,
    parent_assignment_id bigint
);


--
-- Name: goals_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.goals_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: goals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.goals_id_seq OWNED BY public.goals.id;


--
-- Name: league_memberships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.league_memberships (
    id bigint NOT NULL,
    league_id bigint NOT NULL,
    user_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: league_memberships_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.league_memberships_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: league_memberships_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.league_memberships_id_seq OWNED BY public.league_memberships.id;


--
-- Name: leagues; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leagues (
    id bigint NOT NULL,
    name character varying NOT NULL,
    owner_id bigint NOT NULL,
    code character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: leagues_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.leagues_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: leagues_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.leagues_id_seq OWNED BY public.leagues.id;


--
-- Name: parent_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parent_assignments (
    id bigint NOT NULL,
    child_id bigint NOT NULL,
    parent_id bigint NOT NULL,
    exercises character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    question_count integer NOT NULL,
    level integer DEFAULT 1 NOT NULL,
    schedule integer DEFAULT 0 NOT NULL,
    weekdays integer[] DEFAULT '{}'::integer[] NOT NULL,
    starts_on date NOT NULL,
    ends_on date,
    available_from_minute integer,
    archived_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: parent_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.parent_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: parent_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.parent_assignments_id_seq OWNED BY public.parent_assignments.id;


--
-- Name: parent_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.parent_links (
    id bigint NOT NULL,
    parent_id bigint NOT NULL,
    child_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: parent_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.parent_links_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: parent_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.parent_links_id_seq OWNED BY public.parent_links.id;


--
-- Name: possible_answers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.possible_answers (
    id bigint NOT NULL,
    question_id bigint NOT NULL,
    value text NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    correct boolean DEFAULT false NOT NULL,
    "position" integer DEFAULT 0 NOT NULL
);


--
-- Name: possible_answers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.possible_answers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: possible_answers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.possible_answers_id_seq OWNED BY public.possible_answers.id;


--
-- Name: practice_focus_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.practice_focus_topics (
    id bigint NOT NULL,
    practice_focus_id bigint NOT NULL,
    topic_id bigint NOT NULL
);


--
-- Name: practice_focus_topics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.practice_focus_topics_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: practice_focus_topics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.practice_focus_topics_id_seq OWNED BY public.practice_focus_topics.id;


--
-- Name: practice_focuses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.practice_focuses (
    id bigint NOT NULL,
    child_id bigint NOT NULL,
    parent_id bigint NOT NULL,
    target integer NOT NULL,
    reward text,
    starting_ratings jsonb DEFAULT '{}'::jsonb NOT NULL,
    completed_at timestamp(6) without time zone,
    celebrated_at timestamp(6) without time zone,
    reward_given_at timestamp(6) without time zone,
    archived_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: practice_focuses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.practice_focuses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: practice_focuses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.practice_focuses_id_seq OWNED BY public.practice_focuses.id;


--
-- Name: push_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.push_subscriptions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    endpoint text NOT NULL,
    p256dh character varying NOT NULL,
    auth character varying NOT NULL,
    user_agent character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: push_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.push_subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: push_subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.push_subscriptions_id_seq OWNED BY public.push_subscriptions.id;


--
-- Name: question_hints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_hints (
    id bigint NOT NULL,
    question_id bigint NOT NULL,
    ladder jsonb DEFAULT '[]'::jsonb NOT NULL,
    wrong_answer_explanations jsonb DEFAULT '{}'::jsonb NOT NULL,
    model character varying,
    reviewed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: question_hints_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_hints_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_hints_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_hints_id_seq OWNED BY public.question_hints.id;


--
-- Name: question_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_images (
    id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: question_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_images_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_images_id_seq OWNED BY public.question_images.id;


--
-- Name: question_report_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_report_messages (
    id bigint NOT NULL,
    question_report_id bigint NOT NULL,
    author_id bigint,
    kind integer DEFAULT 0 NOT NULL,
    body text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    corrected_question_id bigint,
    side integer DEFAULT 1 NOT NULL
);


--
-- Name: question_report_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_report_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_report_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_report_messages_id_seq OWNED BY public.question_report_messages.id;


--
-- Name: question_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_reports (
    id bigint NOT NULL,
    question_id bigint NOT NULL,
    user_id bigint NOT NULL,
    reason integer,
    note text,
    status integer DEFAULT 0 NOT NULL,
    resolver_id bigint,
    resolved_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    seen_at timestamp(6) without time zone,
    archived_at timestamp(6) without time zone,
    snapshot jsonb,
    kind integer DEFAULT 0 NOT NULL,
    device jsonb
);


--
-- Name: question_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_reports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_reports_id_seq OWNED BY public.question_reports.id;


--
-- Name: question_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_revisions (
    id bigint NOT NULL,
    question_id bigint NOT NULL,
    author_id bigint,
    action character varying NOT NULL,
    diff jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: question_revisions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_revisions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_revisions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_revisions_id_seq OWNED BY public.question_revisions.id;


--
-- Name: question_scripts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.question_scripts (
    id bigint NOT NULL,
    code text NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: question_scripts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.question_scripts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: question_scripts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.question_scripts_id_seq OWNED BY public.question_scripts.id;


--
-- Name: questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.questions (
    id bigint NOT NULL,
    text text,
    answer text,
    explanation text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    elo integer DEFAULT 1200 NOT NULL,
    attachable_type character varying,
    attachable_id bigint,
    attachable_parameters jsonb,
    body jsonb NOT NULL,
    body_text text NOT NULL,
    answer_type integer DEFAULT 1 NOT NULL,
    grading jsonb DEFAULT '{}'::jsonb NOT NULL,
    status integer DEFAULT 0 NOT NULL,
    author_id bigint,
    suggested_by_id bigint,
    source jsonb,
    problem_type character varying,
    family character varying,
    taught_from_grade smallint,
    CONSTRAINT questions_attachable_consistency CHECK (((attachable_id IS NULL) OR ((attachable_id IS NOT NULL) AND (attachable_type IS NOT NULL))))
);


--
-- Name: questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.questions_id_seq OWNED BY public.questions.id;


--
-- Name: questions_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.questions_topics (
    topic_id bigint NOT NULL,
    question_id bigint NOT NULL
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: sign_ins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sign_ins (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    via character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: sign_ins_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sign_ins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sign_ins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sign_ins_id_seq OWNED BY public.sign_ins.id;


--
-- Name: sitemap_pages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sitemap_pages (
    id bigint NOT NULL,
    path character varying NOT NULL,
    fingerprint character varying NOT NULL,
    changed_on date NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: sitemap_pages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sitemap_pages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sitemap_pages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sitemap_pages_id_seq OWNED BY public.sitemap_pages.id;


--
-- Name: skills; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.skills (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    topic_id bigint NOT NULL,
    rating integer DEFAULT 1200 NOT NULL,
    games_count integer DEFAULT 0 NOT NULL,
    last_practiced_at timestamp(6) without time zone,
    review_due_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    review_interval_days integer DEFAULT 1 NOT NULL,
    mastered_at timestamp(6) without time zone,
    deferred_until timestamp(6) without time zone,
    base_rating integer
);


--
-- Name: skills_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.skills_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: skills_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.skills_id_seq OWNED BY public.skills.id;


--
-- Name: step_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.step_events (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    amount integer NOT NULL,
    energy integer DEFAULT 0 NOT NULL,
    reason character varying NOT NULL,
    source_type character varying,
    source_id bigint,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: step_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.step_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: step_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.step_events_id_seq OWNED BY public.step_events.id;


--
-- Name: topic_prerequisites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.topic_prerequisites (
    id bigint NOT NULL,
    topic_id bigint NOT NULL,
    prerequisite_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: topic_prerequisites_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.topic_prerequisites_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: topic_prerequisites_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.topic_prerequisites_id_seq OWNED BY public.topic_prerequisites.id;


--
-- Name: topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.topics (
    id bigint NOT NULL,
    name character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    slug character varying NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    parent_id bigint,
    previous_slugs character varying[] DEFAULT '{}'::character varying[] NOT NULL
);


--
-- Name: topics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.topics_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: topics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.topics_id_seq OWNED BY public.topics.id;


--
-- Name: user_answers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_answers (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    assignment_question_id bigint NOT NULL,
    value text NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    correct boolean NOT NULL,
    response jsonb NOT NULL,
    duration_ms integer,
    skipped boolean DEFAULT false NOT NULL,
    rating_before integer,
    question_rating_before integer
);


--
-- Name: user_answers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_answers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_answers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_answers_id_seq OWNED BY public.user_answers.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying NOT NULL,
    email character varying,
    password_digest character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    elo integer DEFAULT 1200 NOT NULL,
    feedback_after_answer boolean DEFAULT true NOT NULL,
    role integer DEFAULT 0 NOT NULL,
    nickname character varying,
    locale character varying DEFAULT 'bg'::character varying NOT NULL,
    daily_minutes_target integer,
    total_xp integer DEFAULT 0 NOT NULL,
    current_streak integer DEFAULT 0 NOT NULL,
    longest_streak integer DEFAULT 0 NOT NULL,
    last_active_on date,
    streak_freezes integer DEFAULT 0 NOT NULL,
    link_code character varying,
    verified_at timestamp(6) without time zone,
    managed_by_id bigint,
    sound_effects boolean DEFAULT true NOT NULL,
    last_changelog_version character varying,
    placed_at timestamp(6) without time zone,
    friend_code character varying,
    last_seen_at timestamp(6) without time zone,
    last_login_at timestamp(6) without time zone,
    birth_year integer,
    grade_offset integer DEFAULT 0 NOT NULL,
    weekly_report boolean DEFAULT true NOT NULL,
    weekly_report_sent_on date,
    leagues_allowed boolean,
    introduced_features character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    toured_at timestamp(6) without time zone,
    show_all_features boolean DEFAULT false NOT NULL,
    report_activity boolean DEFAULT true NOT NULL,
    admin_landing character varying DEFAULT 'last'::character varying NOT NULL,
    name_for_children character varying,
    child_reminder_sent_at timestamp(6) without time zone,
    profile_pin_digest character varying,
    climb_base_elo integer,
    pending_link_code character varying,
    child_reminders_sent integer DEFAULT 0 NOT NULL,
    leaderboard_name character varying,
    leaderboard_invite_dismissed_at timestamp(6) without time zone,
    leaderboard_seen_rank integer,
    leaderboard_seen_week date,
    CONSTRAINT users_grade_offset_range CHECK (((grade_offset >= '-2'::integer) AND (grade_offset <= 2)))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: xp_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.xp_events (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    amount integer NOT NULL,
    reason character varying NOT NULL,
    source_type character varying,
    source_id bigint,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: xp_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.xp_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: xp_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.xp_events_id_seq OWNED BY public.xp_events.id;


--
-- Name: active_storage_attachments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments ALTER COLUMN id SET DEFAULT nextval('public.active_storage_attachments_id_seq'::regclass);


--
-- Name: active_storage_blobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_blobs ALTER COLUMN id SET DEFAULT nextval('public.active_storage_blobs_id_seq'::regclass);


--
-- Name: active_storage_variant_records id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records ALTER COLUMN id SET DEFAULT nextval('public.active_storage_variant_records_id_seq'::regclass);


--
-- Name: assignment_questions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignment_questions ALTER COLUMN id SET DEFAULT nextval('public.assignment_questions_id_seq'::regclass);


--
-- Name: assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments ALTER COLUMN id SET DEFAULT nextval('public.assignments_id_seq'::regclass);


--
-- Name: award_settlements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.award_settlements ALTER COLUMN id SET DEFAULT nextval('public.award_settlements_id_seq'::regclass);


--
-- Name: awards id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awards ALTER COLUMN id SET DEFAULT nextval('public.awards_id_seq'::regclass);


--
-- Name: badge_awards id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badge_awards ALTER COLUMN id SET DEFAULT nextval('public.badge_awards_id_seq'::regclass);


--
-- Name: challenge_answers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_answers ALTER COLUMN id SET DEFAULT nextval('public.challenge_answers_id_seq'::regclass);


--
-- Name: challenge_participants id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_participants ALTER COLUMN id SET DEFAULT nextval('public.challenge_participants_id_seq'::regclass);


--
-- Name: challenge_questions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_questions ALTER COLUMN id SET DEFAULT nextval('public.challenge_questions_id_seq'::regclass);


--
-- Name: challenge_topics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_topics ALTER COLUMN id SET DEFAULT nextval('public.challenge_topics_id_seq'::regclass);


--
-- Name: challenges id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges ALTER COLUMN id SET DEFAULT nextval('public.challenges_id_seq'::regclass);


--
-- Name: competition_editions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_editions ALTER COLUMN id SET DEFAULT nextval('public.competition_editions_id_seq'::regclass);


--
-- Name: competition_entries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_entries ALTER COLUMN id SET DEFAULT nextval('public.competition_entries_id_seq'::regclass);


--
-- Name: competition_rounds id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_rounds ALTER COLUMN id SET DEFAULT nextval('public.competition_rounds_id_seq'::regclass);


--
-- Name: competitions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitions ALTER COLUMN id SET DEFAULT nextval('public.competitions_id_seq'::regclass);


--
-- Name: family_invitations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.family_invitations ALTER COLUMN id SET DEFAULT nextval('public.family_invitations_id_seq'::regclass);


--
-- Name: friendships id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships ALTER COLUMN id SET DEFAULT nextval('public.friendships_id_seq'::regclass);


--
-- Name: goal_awards id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goal_awards ALTER COLUMN id SET DEFAULT nextval('public.goal_awards_id_seq'::regclass);


--
-- Name: goals id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goals ALTER COLUMN id SET DEFAULT nextval('public.goals_id_seq'::regclass);


--
-- Name: league_memberships id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league_memberships ALTER COLUMN id SET DEFAULT nextval('public.league_memberships_id_seq'::regclass);


--
-- Name: leagues id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leagues ALTER COLUMN id SET DEFAULT nextval('public.leagues_id_seq'::regclass);


--
-- Name: parent_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_assignments ALTER COLUMN id SET DEFAULT nextval('public.parent_assignments_id_seq'::regclass);


--
-- Name: parent_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_links ALTER COLUMN id SET DEFAULT nextval('public.parent_links_id_seq'::regclass);


--
-- Name: possible_answers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.possible_answers ALTER COLUMN id SET DEFAULT nextval('public.possible_answers_id_seq'::regclass);


--
-- Name: practice_focus_topics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focus_topics ALTER COLUMN id SET DEFAULT nextval('public.practice_focus_topics_id_seq'::regclass);


--
-- Name: practice_focuses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focuses ALTER COLUMN id SET DEFAULT nextval('public.practice_focuses_id_seq'::regclass);


--
-- Name: push_subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_subscriptions ALTER COLUMN id SET DEFAULT nextval('public.push_subscriptions_id_seq'::regclass);


--
-- Name: question_hints id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_hints ALTER COLUMN id SET DEFAULT nextval('public.question_hints_id_seq'::regclass);


--
-- Name: question_images id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_images ALTER COLUMN id SET DEFAULT nextval('public.question_images_id_seq'::regclass);


--
-- Name: question_report_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_report_messages ALTER COLUMN id SET DEFAULT nextval('public.question_report_messages_id_seq'::regclass);


--
-- Name: question_reports id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_reports ALTER COLUMN id SET DEFAULT nextval('public.question_reports_id_seq'::regclass);


--
-- Name: question_revisions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_revisions ALTER COLUMN id SET DEFAULT nextval('public.question_revisions_id_seq'::regclass);


--
-- Name: question_scripts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_scripts ALTER COLUMN id SET DEFAULT nextval('public.question_scripts_id_seq'::regclass);


--
-- Name: questions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions ALTER COLUMN id SET DEFAULT nextval('public.questions_id_seq'::regclass);


--
-- Name: sign_ins id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sign_ins ALTER COLUMN id SET DEFAULT nextval('public.sign_ins_id_seq'::regclass);


--
-- Name: sitemap_pages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sitemap_pages ALTER COLUMN id SET DEFAULT nextval('public.sitemap_pages_id_seq'::regclass);


--
-- Name: skills id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skills ALTER COLUMN id SET DEFAULT nextval('public.skills_id_seq'::regclass);


--
-- Name: step_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.step_events ALTER COLUMN id SET DEFAULT nextval('public.step_events_id_seq'::regclass);


--
-- Name: topic_prerequisites id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topic_prerequisites ALTER COLUMN id SET DEFAULT nextval('public.topic_prerequisites_id_seq'::regclass);


--
-- Name: topics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topics ALTER COLUMN id SET DEFAULT nextval('public.topics_id_seq'::regclass);


--
-- Name: user_answers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_answers ALTER COLUMN id SET DEFAULT nextval('public.user_answers_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: xp_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.xp_events ALTER COLUMN id SET DEFAULT nextval('public.xp_events_id_seq'::regclass);


--
-- Name: active_storage_attachments active_storage_attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT active_storage_attachments_pkey PRIMARY KEY (id);


--
-- Name: active_storage_blobs active_storage_blobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_blobs
    ADD CONSTRAINT active_storage_blobs_pkey PRIMARY KEY (id);


--
-- Name: active_storage_variant_records active_storage_variant_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT active_storage_variant_records_pkey PRIMARY KEY (id);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: assignment_questions assignment_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignment_questions
    ADD CONSTRAINT assignment_questions_pkey PRIMARY KEY (id);


--
-- Name: assignments assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_pkey PRIMARY KEY (id);


--
-- Name: award_settlements award_settlements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.award_settlements
    ADD CONSTRAINT award_settlements_pkey PRIMARY KEY (id);


--
-- Name: awards awards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awards
    ADD CONSTRAINT awards_pkey PRIMARY KEY (id);


--
-- Name: badge_awards badge_awards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badge_awards
    ADD CONSTRAINT badge_awards_pkey PRIMARY KEY (id);


--
-- Name: challenge_answers challenge_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_answers
    ADD CONSTRAINT challenge_answers_pkey PRIMARY KEY (id);


--
-- Name: challenge_participants challenge_participants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_participants
    ADD CONSTRAINT challenge_participants_pkey PRIMARY KEY (id);


--
-- Name: challenge_questions challenge_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_questions
    ADD CONSTRAINT challenge_questions_pkey PRIMARY KEY (id);


--
-- Name: challenge_topics challenge_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_topics
    ADD CONSTRAINT challenge_topics_pkey PRIMARY KEY (id);


--
-- Name: challenges challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges
    ADD CONSTRAINT challenges_pkey PRIMARY KEY (id);


--
-- Name: competition_editions competition_editions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_editions
    ADD CONSTRAINT competition_editions_pkey PRIMARY KEY (id);


--
-- Name: competition_entries competition_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_entries
    ADD CONSTRAINT competition_entries_pkey PRIMARY KEY (id);


--
-- Name: competition_rounds competition_rounds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_rounds
    ADD CONSTRAINT competition_rounds_pkey PRIMARY KEY (id);


--
-- Name: competitions competitions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competitions
    ADD CONSTRAINT competitions_pkey PRIMARY KEY (id);


--
-- Name: family_invitations family_invitations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.family_invitations
    ADD CONSTRAINT family_invitations_pkey PRIMARY KEY (id);


--
-- Name: friendships friendships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_pkey PRIMARY KEY (id);


--
-- Name: goal_awards goal_awards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goal_awards
    ADD CONSTRAINT goal_awards_pkey PRIMARY KEY (id);


--
-- Name: goals goals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goals
    ADD CONSTRAINT goals_pkey PRIMARY KEY (id);


--
-- Name: league_memberships league_memberships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league_memberships
    ADD CONSTRAINT league_memberships_pkey PRIMARY KEY (id);


--
-- Name: leagues leagues_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leagues
    ADD CONSTRAINT leagues_pkey PRIMARY KEY (id);


--
-- Name: parent_assignments parent_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_assignments
    ADD CONSTRAINT parent_assignments_pkey PRIMARY KEY (id);


--
-- Name: parent_links parent_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_links
    ADD CONSTRAINT parent_links_pkey PRIMARY KEY (id);


--
-- Name: possible_answers possible_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.possible_answers
    ADD CONSTRAINT possible_answers_pkey PRIMARY KEY (id);


--
-- Name: practice_focus_topics practice_focus_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focus_topics
    ADD CONSTRAINT practice_focus_topics_pkey PRIMARY KEY (id);


--
-- Name: practice_focuses practice_focuses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focuses
    ADD CONSTRAINT practice_focuses_pkey PRIMARY KEY (id);


--
-- Name: push_subscriptions push_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: question_hints question_hints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_hints
    ADD CONSTRAINT question_hints_pkey PRIMARY KEY (id);


--
-- Name: question_images question_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_images
    ADD CONSTRAINT question_images_pkey PRIMARY KEY (id);


--
-- Name: question_report_messages question_report_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_report_messages
    ADD CONSTRAINT question_report_messages_pkey PRIMARY KEY (id);


--
-- Name: question_reports question_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_reports
    ADD CONSTRAINT question_reports_pkey PRIMARY KEY (id);


--
-- Name: question_revisions question_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_revisions
    ADD CONSTRAINT question_revisions_pkey PRIMARY KEY (id);


--
-- Name: question_scripts question_scripts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_scripts
    ADD CONSTRAINT question_scripts_pkey PRIMARY KEY (id);


--
-- Name: questions questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT questions_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sign_ins sign_ins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sign_ins
    ADD CONSTRAINT sign_ins_pkey PRIMARY KEY (id);


--
-- Name: sitemap_pages sitemap_pages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sitemap_pages
    ADD CONSTRAINT sitemap_pages_pkey PRIMARY KEY (id);


--
-- Name: skills skills_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skills
    ADD CONSTRAINT skills_pkey PRIMARY KEY (id);


--
-- Name: step_events step_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.step_events
    ADD CONSTRAINT step_events_pkey PRIMARY KEY (id);


--
-- Name: topic_prerequisites topic_prerequisites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topic_prerequisites
    ADD CONSTRAINT topic_prerequisites_pkey PRIMARY KEY (id);


--
-- Name: topics topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topics
    ADD CONSTRAINT topics_pkey PRIMARY KEY (id);


--
-- Name: user_answers user_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_answers
    ADD CONSTRAINT user_answers_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: xp_events xp_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.xp_events
    ADD CONSTRAINT xp_events_pkey PRIMARY KEY (id);


--
-- Name: idx_on_question_report_id_created_at_82c519a6c5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_on_question_report_id_created_at_82c519a6c5 ON public.question_report_messages USING btree (question_report_id, created_at);


--
-- Name: index_active_storage_attachments_on_blob_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_active_storage_attachments_on_blob_id ON public.active_storage_attachments USING btree (blob_id);


--
-- Name: index_active_storage_attachments_uniqueness; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_attachments_uniqueness ON public.active_storage_attachments USING btree (record_type, record_id, name, blob_id);


--
-- Name: index_active_storage_blobs_on_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_blobs_on_key ON public.active_storage_blobs USING btree (key);


--
-- Name: index_active_storage_variant_records_uniqueness; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_variant_records_uniqueness ON public.active_storage_variant_records USING btree (blob_id, variation_digest);


--
-- Name: index_assignment_questions_on_assignment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignment_questions_on_assignment_id ON public.assignment_questions USING btree (assignment_id);


--
-- Name: index_assignment_questions_on_assignment_id_and_position; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_assignment_questions_on_assignment_id_and_position ON public.assignment_questions USING btree (assignment_id, "position");


--
-- Name: index_assignment_questions_on_assignment_id_and_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_assignment_questions_on_assignment_id_and_question_id ON public.assignment_questions USING btree (assignment_id, question_id);


--
-- Name: index_assignment_questions_on_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignment_questions_on_question_id ON public.assignment_questions USING btree (question_id);


--
-- Name: index_assignments_on_parent_assignment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignments_on_parent_assignment_id ON public.assignments USING btree (parent_assignment_id);


--
-- Name: index_assignments_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_assignments_on_user_id ON public.assignments USING btree (user_id);


--
-- Name: index_award_settlements_on_game_and_period_start; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_award_settlements_on_game_and_period_start ON public.award_settlements USING btree (game, period_start);


--
-- Name: index_awards_cup_numbers; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_awards_cup_numbers ON public.awards USING btree (user_id, game, number) WHERE ((kind)::text = 'cup'::text);


--
-- Name: index_awards_on_cup_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_awards_on_cup_id ON public.awards USING btree (cup_id);


--
-- Name: index_awards_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_awards_on_user_id ON public.awards USING btree (user_id);


--
-- Name: index_awards_one_medal_per_period; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_awards_one_medal_per_period ON public.awards USING btree (user_id, game, period_start) WHERE ((kind)::text = 'medal'::text);


--
-- Name: index_badge_awards_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_badge_awards_on_user_id ON public.badge_awards USING btree (user_id);


--
-- Name: index_badge_awards_on_user_id_and_badge_key_and_rung; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_badge_awards_on_user_id_and_badge_key_and_rung ON public.badge_awards USING btree (user_id, badge_key, rung);


--
-- Name: index_challenge_answers_on_challenge_participant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_answers_on_challenge_participant_id ON public.challenge_answers USING btree (challenge_participant_id);


--
-- Name: index_challenge_answers_on_challenge_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_answers_on_challenge_question_id ON public.challenge_answers USING btree (challenge_question_id);


--
-- Name: index_challenge_answers_on_participant_and_question; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_challenge_answers_on_participant_and_question ON public.challenge_answers USING btree (challenge_participant_id, challenge_question_id);


--
-- Name: index_challenge_participants_on_challenge_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_participants_on_challenge_id ON public.challenge_participants USING btree (challenge_id);


--
-- Name: index_challenge_participants_on_challenge_id_and_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_challenge_participants_on_challenge_id_and_user_id ON public.challenge_participants USING btree (challenge_id, user_id);


--
-- Name: index_challenge_participants_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_participants_on_user_id ON public.challenge_participants USING btree (user_id);


--
-- Name: index_challenge_questions_on_challenge_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_questions_on_challenge_id ON public.challenge_questions USING btree (challenge_id);


--
-- Name: index_challenge_questions_on_challenge_id_and_position; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_challenge_questions_on_challenge_id_and_position ON public.challenge_questions USING btree (challenge_id, "position");


--
-- Name: index_challenge_questions_on_challenge_id_and_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_challenge_questions_on_challenge_id_and_question_id ON public.challenge_questions USING btree (challenge_id, question_id);


--
-- Name: index_challenge_questions_on_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_questions_on_question_id ON public.challenge_questions USING btree (question_id);


--
-- Name: index_challenge_topics_on_challenge_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_topics_on_challenge_id ON public.challenge_topics USING btree (challenge_id);


--
-- Name: index_challenge_topics_on_challenge_id_and_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_challenge_topics_on_challenge_id_and_topic_id ON public.challenge_topics USING btree (challenge_id, topic_id);


--
-- Name: index_challenge_topics_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenge_topics_on_topic_id ON public.challenge_topics USING btree (topic_id);


--
-- Name: index_challenges_on_invited_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenges_on_invited_user_id ON public.challenges USING btree (invited_user_id);


--
-- Name: index_challenges_on_status_and_target_elo_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenges_on_status_and_target_elo_and_created_at ON public.challenges USING btree (status, target_elo, created_at);


--
-- Name: index_challenges_on_winner_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_challenges_on_winner_id ON public.challenges USING btree (winner_id);


--
-- Name: index_competition_editions_on_competition_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_competition_editions_on_competition_id ON public.competition_editions USING btree (competition_id);


--
-- Name: index_competition_editions_on_competition_id_and_year; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_competition_editions_on_competition_id_and_year ON public.competition_editions USING btree (competition_id, year);


--
-- Name: index_competition_entries_on_user_competition_season; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_competition_entries_on_user_competition_season ON public.competition_entries USING btree (user_id, competition_slug, season);


--
-- Name: index_competition_entries_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_competition_entries_on_user_id ON public.competition_entries USING btree (user_id);


--
-- Name: index_competition_rounds_on_competition_edition_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_competition_rounds_on_competition_edition_id ON public.competition_rounds USING btree (competition_edition_id);


--
-- Name: index_competitions_on_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_competitions_on_slug ON public.competitions USING btree (slug);


--
-- Name: index_family_invitations_on_accepted_by_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_family_invitations_on_accepted_by_id ON public.family_invitations USING btree (accepted_by_id);


--
-- Name: index_family_invitations_on_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_family_invitations_on_code ON public.family_invitations USING btree (code);


--
-- Name: index_family_invitations_on_inviter_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_family_invitations_on_inviter_id ON public.family_invitations USING btree (inviter_id);


--
-- Name: index_family_invitations_on_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_family_invitations_on_token ON public.family_invitations USING btree (token);


--
-- Name: index_friendships_on_addressee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_friendships_on_addressee_id ON public.friendships USING btree (addressee_id);


--
-- Name: index_friendships_on_addressee_id_and_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_friendships_on_addressee_id_and_status ON public.friendships USING btree (addressee_id, status);


--
-- Name: index_friendships_on_requester_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_friendships_on_requester_id ON public.friendships USING btree (requester_id);


--
-- Name: index_friendships_on_requester_id_and_addressee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_friendships_on_requester_id_and_addressee_id ON public.friendships USING btree (requester_id, addressee_id);


--
-- Name: index_goal_awards_on_goal_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_goal_awards_on_goal_id ON public.goal_awards USING btree (goal_id);


--
-- Name: index_goal_awards_on_goal_id_and_period_start; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_goal_awards_on_goal_id_and_period_start ON public.goal_awards USING btree (goal_id, period_start);


--
-- Name: index_goals_on_child_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_goals_on_child_id ON public.goals USING btree (child_id);


--
-- Name: index_goals_on_parent_assignment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_goals_on_parent_assignment_id ON public.goals USING btree (parent_assignment_id);


--
-- Name: index_goals_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_goals_on_parent_id ON public.goals USING btree (parent_id);


--
-- Name: index_league_memberships_on_league_id_and_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_league_memberships_on_league_id_and_user_id ON public.league_memberships USING btree (league_id, user_id);


--
-- Name: index_league_memberships_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_league_memberships_on_user_id ON public.league_memberships USING btree (user_id);


--
-- Name: index_leagues_on_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_leagues_on_code ON public.leagues USING btree (code);


--
-- Name: index_leagues_on_owner_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_leagues_on_owner_id ON public.leagues USING btree (owner_id);


--
-- Name: index_parent_assignments_active_by_child; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_parent_assignments_active_by_child ON public.parent_assignments USING btree (child_id) WHERE (archived_at IS NULL);


--
-- Name: index_parent_assignments_on_child_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_parent_assignments_on_child_id ON public.parent_assignments USING btree (child_id);


--
-- Name: index_parent_assignments_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_parent_assignments_on_parent_id ON public.parent_assignments USING btree (parent_id);


--
-- Name: index_parent_links_on_child_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_parent_links_on_child_id ON public.parent_links USING btree (child_id);


--
-- Name: index_parent_links_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_parent_links_on_parent_id ON public.parent_links USING btree (parent_id);


--
-- Name: index_parent_links_on_parent_id_and_child_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_parent_links_on_parent_id_and_child_id ON public.parent_links USING btree (parent_id, child_id);


--
-- Name: index_possible_answers_on_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_possible_answers_on_question_id ON public.possible_answers USING btree (question_id);


--
-- Name: index_practice_focus_topics_on_practice_focus_id_and_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_practice_focus_topics_on_practice_focus_id_and_topic_id ON public.practice_focus_topics USING btree (practice_focus_id, topic_id);


--
-- Name: index_practice_focus_topics_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_practice_focus_topics_on_topic_id ON public.practice_focus_topics USING btree (topic_id);


--
-- Name: index_practice_focuses_on_child_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_practice_focuses_on_child_id ON public.practice_focuses USING btree (child_id);


--
-- Name: index_practice_focuses_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_practice_focuses_on_parent_id ON public.practice_focuses USING btree (parent_id);


--
-- Name: index_practice_focuses_one_active_per_child; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_practice_focuses_one_active_per_child ON public.practice_focuses USING btree (child_id) WHERE ((archived_at IS NULL) AND (completed_at IS NULL));


--
-- Name: index_push_subscriptions_on_endpoint; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_push_subscriptions_on_endpoint ON public.push_subscriptions USING btree (endpoint);


--
-- Name: index_push_subscriptions_on_user_id_and_endpoint; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_push_subscriptions_on_user_id_and_endpoint ON public.push_subscriptions USING btree (user_id, endpoint);


--
-- Name: index_question_hints_on_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_question_hints_on_question_id ON public.question_hints USING btree (question_id);


--
-- Name: index_question_report_messages_on_author_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_report_messages_on_author_id ON public.question_report_messages USING btree (author_id);


--
-- Name: index_question_report_messages_on_corrected_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_report_messages_on_corrected_question_id ON public.question_report_messages USING btree (corrected_question_id);


--
-- Name: index_question_report_messages_on_question_report_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_report_messages_on_question_report_id ON public.question_report_messages USING btree (question_report_id);


--
-- Name: index_question_reports_on_kind_and_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_reports_on_kind_and_status ON public.question_reports USING btree (kind, status);


--
-- Name: index_question_reports_on_question_id_and_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_question_reports_on_question_id_and_user_id ON public.question_reports USING btree (question_id, user_id);


--
-- Name: index_question_reports_on_resolver_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_reports_on_resolver_id ON public.question_reports USING btree (resolver_id);


--
-- Name: index_question_reports_on_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_reports_on_status ON public.question_reports USING btree (status);


--
-- Name: index_question_reports_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_reports_on_user_id ON public.question_reports USING btree (user_id);


--
-- Name: index_question_revisions_on_author_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_revisions_on_author_id ON public.question_revisions USING btree (author_id);


--
-- Name: index_question_revisions_on_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_question_revisions_on_question_id ON public.question_revisions USING btree (question_id);


--
-- Name: index_questions_on_author_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_author_id ON public.questions USING btree (author_id);


--
-- Name: index_questions_on_elo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_elo ON public.questions USING btree (elo);


--
-- Name: index_questions_on_family; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_family ON public.questions USING btree (family) WHERE (family IS NOT NULL);


--
-- Name: index_questions_on_problem_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_problem_type ON public.questions USING btree (problem_type) WHERE (problem_type IS NOT NULL);


--
-- Name: index_questions_on_source_competition; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_source_competition ON public.questions USING btree (((source ->> 'competition'::text))) WHERE (source IS NOT NULL);


--
-- Name: index_questions_on_suggested_by_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_on_suggested_by_id ON public.questions USING btree (suggested_by_id);


--
-- Name: index_questions_topics_on_question_id_and_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_questions_topics_on_question_id_and_topic_id ON public.questions_topics USING btree (question_id, topic_id);


--
-- Name: index_questions_topics_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_questions_topics_on_topic_id ON public.questions_topics USING btree (topic_id);


--
-- Name: index_sign_ins_on_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sign_ins_on_created_at ON public.sign_ins USING btree (created_at);


--
-- Name: index_sign_ins_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sign_ins_on_user_id ON public.sign_ins USING btree (user_id);


--
-- Name: index_sitemap_pages_on_path; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_sitemap_pages_on_path ON public.sitemap_pages USING btree (path);


--
-- Name: index_skills_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_skills_on_topic_id ON public.skills USING btree (topic_id);


--
-- Name: index_skills_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_skills_on_user_id ON public.skills USING btree (user_id);


--
-- Name: index_skills_on_user_id_and_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_skills_on_user_id_and_topic_id ON public.skills USING btree (user_id, topic_id);


--
-- Name: index_step_events_on_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_step_events_on_created_at ON public.step_events USING btree (created_at);


--
-- Name: index_step_events_on_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_step_events_on_source ON public.step_events USING btree (source_type, source_id);


--
-- Name: index_step_events_on_user_id_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_step_events_on_user_id_and_created_at ON public.step_events USING btree (user_id, created_at);


--
-- Name: index_topic_prerequisites_on_prerequisite_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_topic_prerequisites_on_prerequisite_id ON public.topic_prerequisites USING btree (prerequisite_id);


--
-- Name: index_topic_prerequisites_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_topic_prerequisites_on_topic_id ON public.topic_prerequisites USING btree (topic_id);


--
-- Name: index_topic_prerequisites_on_topic_id_and_prerequisite_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_topic_prerequisites_on_topic_id_and_prerequisite_id ON public.topic_prerequisites USING btree (topic_id, prerequisite_id);


--
-- Name: index_topics_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_topics_on_parent_id ON public.topics USING btree (parent_id);


--
-- Name: index_topics_on_previous_slugs; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_topics_on_previous_slugs ON public.topics USING gin (previous_slugs);


--
-- Name: index_topics_on_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_topics_on_slug ON public.topics USING btree (slug);


--
-- Name: index_user_answers_on_assignment_question_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_user_answers_on_assignment_question_id ON public.user_answers USING btree (assignment_question_id);


--
-- Name: index_user_answers_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_user_answers_on_user_id ON public.user_answers USING btree (user_id);


--
-- Name: index_users_on_friend_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_friend_code ON public.users USING btree (friend_code);


--
-- Name: index_users_on_last_login_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_users_on_last_login_at ON public.users USING btree (last_login_at);


--
-- Name: index_users_on_last_seen_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_users_on_last_seen_at ON public.users USING btree (last_seen_at);


--
-- Name: index_users_on_link_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_link_code ON public.users USING btree (link_code);


--
-- Name: index_users_on_lower_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_lower_email ON public.users USING btree (lower((email)::text));


--
-- Name: index_users_on_managed_by_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_users_on_managed_by_id ON public.users USING btree (managed_by_id);


--
-- Name: index_xp_events_on_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_xp_events_on_source ON public.xp_events USING btree (source_type, source_id);


--
-- Name: index_xp_events_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_xp_events_on_user_id ON public.xp_events USING btree (user_id);


--
-- Name: index_xp_events_on_user_id_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_xp_events_on_user_id_and_created_at ON public.xp_events USING btree (user_id, created_at);


--
-- Name: parent_assignments fk_rails_033de26980; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_assignments
    ADD CONSTRAINT fk_rails_033de26980 FOREIGN KEY (parent_id) REFERENCES public.users(id);


--
-- Name: badge_awards fk_rails_0434c93bfb; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badge_awards
    ADD CONSTRAINT fk_rails_0434c93bfb FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: goals fk_rails_089e954b72; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goals
    ADD CONSTRAINT fk_rails_089e954b72 FOREIGN KEY (child_id) REFERENCES public.users(id);


--
-- Name: challenge_answers fk_rails_0b83f6ff24; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_answers
    ADD CONSTRAINT fk_rails_0b83f6ff24 FOREIGN KEY (challenge_participant_id) REFERENCES public.challenge_participants(id);


--
-- Name: practice_focus_topics fk_rails_0bb813d09f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focus_topics
    ADD CONSTRAINT fk_rails_0bb813d09f FOREIGN KEY (practice_focus_id) REFERENCES public.practice_focuses(id);


--
-- Name: sign_ins fk_rails_125cb8cf0c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sign_ins
    ADD CONSTRAINT fk_rails_125cb8cf0c FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: challenge_topics fk_rails_2098506dfe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_topics
    ADD CONSTRAINT fk_rails_2098506dfe FOREIGN KEY (challenge_id) REFERENCES public.challenges(id);


--
-- Name: competition_editions fk_rails_21348d421e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_editions
    ADD CONSTRAINT fk_rails_21348d421e FOREIGN KEY (competition_id) REFERENCES public.competitions(id);


--
-- Name: question_report_messages fk_rails_2f80e136cb; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_report_messages
    ADD CONSTRAINT fk_rails_2f80e136cb FOREIGN KEY (question_report_id) REFERENCES public.question_reports(id) ON DELETE CASCADE;


--
-- Name: challenge_participants fk_rails_30dff451a7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_participants
    ADD CONSTRAINT fk_rails_30dff451a7 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: challenges fk_rails_31192d03ea; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges
    ADD CONSTRAINT fk_rails_31192d03ea FOREIGN KEY (invited_user_id) REFERENCES public.users(id);


--
-- Name: awards fk_rails_37369770d2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awards
    ADD CONSTRAINT fk_rails_37369770d2 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: question_hints fk_rails_3a1bbd2110; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_hints
    ADD CONSTRAINT fk_rails_3a1bbd2110 FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: push_subscriptions fk_rails_43d43720fc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT fk_rails_43d43720fc FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: family_invitations fk_rails_46035d74fc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.family_invitations
    ADD CONSTRAINT fk_rails_46035d74fc FOREIGN KEY (accepted_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: competition_rounds fk_rails_4a8b7582f9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_rounds
    ADD CONSTRAINT fk_rails_4a8b7582f9 FOREIGN KEY (competition_edition_id) REFERENCES public.competition_editions(id);


--
-- Name: assignment_questions fk_rails_529fe162b7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignment_questions
    ADD CONSTRAINT fk_rails_529fe162b7 FOREIGN KEY (assignment_id) REFERENCES public.assignments(id);


--
-- Name: assignments fk_rails_5546acbfe8; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT fk_rails_5546acbfe8 FOREIGN KEY (parent_assignment_id) REFERENCES public.parent_assignments(id);


--
-- Name: topics fk_rails_5f3c091f12; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topics
    ADD CONSTRAINT fk_rails_5f3c091f12 FOREIGN KEY (parent_id) REFERENCES public.topics(id);


--
-- Name: xp_events fk_rails_62162c3432; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.xp_events
    ADD CONSTRAINT fk_rails_62162c3432 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: challenge_topics fk_rails_623144cc42; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_topics
    ADD CONSTRAINT fk_rails_623144cc42 FOREIGN KEY (topic_id) REFERENCES public.topics(id);


--
-- Name: skills fk_rails_696734696b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skills
    ADD CONSTRAINT fk_rails_696734696b FOREIGN KEY (topic_id) REFERENCES public.topics(id);


--
-- Name: leagues fk_rails_707c202ed0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leagues
    ADD CONSTRAINT fk_rails_707c202ed0 FOREIGN KEY (owner_id) REFERENCES public.users(id);


--
-- Name: parent_links fk_rails_72f451c9b8; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_links
    ADD CONSTRAINT fk_rails_72f451c9b8 FOREIGN KEY (child_id) REFERENCES public.users(id);


--
-- Name: step_events fk_rails_73508fe5c6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.step_events
    ADD CONSTRAINT fk_rails_73508fe5c6 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: questions fk_rails_78048761b5; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT fk_rails_78048761b5 FOREIGN KEY (suggested_by_id) REFERENCES public.users(id);


--
-- Name: family_invitations fk_rails_781a73a4c7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.family_invitations
    ADD CONSTRAINT fk_rails_781a73a4c7 FOREIGN KEY (inviter_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: question_reports fk_rails_7caf886700; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_reports
    ADD CONSTRAINT fk_rails_7caf886700 FOREIGN KEY (resolver_id) REFERENCES public.users(id);


--
-- Name: parent_links fk_rails_7dbe6246b5; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_links
    ADD CONSTRAINT fk_rails_7dbe6246b5 FOREIGN KEY (parent_id) REFERENCES public.users(id);


--
-- Name: challenge_participants fk_rails_7fd31647c0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_participants
    ADD CONSTRAINT fk_rails_7fd31647c0 FOREIGN KEY (challenge_id) REFERENCES public.challenges(id);


--
-- Name: challenge_questions fk_rails_89a87831d3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_questions
    ADD CONSTRAINT fk_rails_89a87831d3 FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: question_revisions fk_rails_8adef19f17; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_revisions
    ADD CONSTRAINT fk_rails_8adef19f17 FOREIGN KEY (question_id) REFERENCES public.questions(id) ON DELETE CASCADE;


--
-- Name: topic_prerequisites fk_rails_8e54d3337b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topic_prerequisites
    ADD CONSTRAINT fk_rails_8e54d3337b FOREIGN KEY (prerequisite_id) REFERENCES public.topics(id);


--
-- Name: question_report_messages fk_rails_8e9e441ece; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_report_messages
    ADD CONSTRAINT fk_rails_8e9e441ece FOREIGN KEY (corrected_question_id) REFERENCES public.questions(id) ON DELETE SET NULL;


--
-- Name: parent_assignments fk_rails_960b521afc; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.parent_assignments
    ADD CONSTRAINT fk_rails_960b521afc FOREIGN KEY (child_id) REFERENCES public.users(id);


--
-- Name: active_storage_variant_records fk_rails_993965df05; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT fk_rails_993965df05 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: goals fk_rails_99fbbeb765; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goals
    ADD CONSTRAINT fk_rails_99fbbeb765 FOREIGN KEY (parent_id) REFERENCES public.users(id);


--
-- Name: league_memberships fk_rails_9bfeb7530d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league_memberships
    ADD CONSTRAINT fk_rails_9bfeb7530d FOREIGN KEY (league_id) REFERENCES public.leagues(id) ON DELETE CASCADE;


--
-- Name: challenge_answers fk_rails_a3631183be; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_answers
    ADD CONSTRAINT fk_rails_a3631183be FOREIGN KEY (challenge_question_id) REFERENCES public.challenge_questions(id);


--
-- Name: challenges fk_rails_a528afa02b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges
    ADD CONSTRAINT fk_rails_a528afa02b FOREIGN KEY (winner_id) REFERENCES public.users(id);


--
-- Name: awards fk_rails_a606780ad2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.awards
    ADD CONSTRAINT fk_rails_a606780ad2 FOREIGN KEY (cup_id) REFERENCES public.awards(id) ON DELETE SET NULL;


--
-- Name: friendships fk_rails_a87446a2d6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT fk_rails_a87446a2d6 FOREIGN KEY (requester_id) REFERENCES public.users(id);


--
-- Name: question_reports fk_rails_a926ee914d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_reports
    ADD CONSTRAINT fk_rails_a926ee914d FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: assignments fk_rails_aa6b76dac2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT fk_rails_aa6b76dac2 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: users fk_rails_ab9cdad09e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_rails_ab9cdad09e FOREIGN KEY (managed_by_id) REFERENCES public.users(id);


--
-- Name: user_answers fk_rails_b8a843d293; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_answers
    ADD CONSTRAINT fk_rails_b8a843d293 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: question_revisions fk_rails_c339a03f30; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_revisions
    ADD CONSTRAINT fk_rails_c339a03f30 FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: active_storage_attachments fk_rails_c3b3935057; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT fk_rails_c3b3935057 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: practice_focuses fk_rails_c8e7f3742a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focuses
    ADD CONSTRAINT fk_rails_c8e7f3742a FOREIGN KEY (child_id) REFERENCES public.users(id);


--
-- Name: league_memberships fk_rails_d016426bb1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.league_memberships
    ADD CONSTRAINT fk_rails_d016426bb1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: question_reports fk_rails_d3d07540ef; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_reports
    ADD CONSTRAINT fk_rails_d3d07540ef FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: questions fk_rails_d96516e73c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT fk_rails_d96516e73c FOREIGN KEY (author_id) REFERENCES public.users(id);


--
-- Name: practice_focus_topics fk_rails_de20fe17bd; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focus_topics
    ADD CONSTRAINT fk_rails_de20fe17bd FOREIGN KEY (topic_id) REFERENCES public.topics(id);


--
-- Name: goal_awards fk_rails_e083c8e6e9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goal_awards
    ADD CONSTRAINT fk_rails_e083c8e6e9 FOREIGN KEY (goal_id) REFERENCES public.goals(id);


--
-- Name: practice_focuses fk_rails_e1a6166cdf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.practice_focuses
    ADD CONSTRAINT fk_rails_e1a6166cdf FOREIGN KEY (parent_id) REFERENCES public.users(id);


--
-- Name: assignment_questions fk_rails_e28ceafe2a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assignment_questions
    ADD CONSTRAINT fk_rails_e28ceafe2a FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: topic_prerequisites fk_rails_e314c27aa4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.topic_prerequisites
    ADD CONSTRAINT fk_rails_e314c27aa4 FOREIGN KEY (topic_id) REFERENCES public.topics(id);


--
-- Name: skills fk_rails_ee47b87d76; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skills
    ADD CONSTRAINT fk_rails_ee47b87d76 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: challenge_questions fk_rails_ee55edda04; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge_questions
    ADD CONSTRAINT fk_rails_ee55edda04 FOREIGN KEY (challenge_id) REFERENCES public.challenges(id);


--
-- Name: possible_answers fk_rails_f255fee41e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.possible_answers
    ADD CONSTRAINT fk_rails_f255fee41e FOREIGN KEY (question_id) REFERENCES public.questions(id);


--
-- Name: user_answers fk_rails_f2ac802668; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_answers
    ADD CONSTRAINT fk_rails_f2ac802668 FOREIGN KEY (assignment_question_id) REFERENCES public.assignment_questions(id);


--
-- Name: friendships fk_rails_faaf50894c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT fk_rails_faaf50894c FOREIGN KEY (addressee_id) REFERENCES public.users(id);


--
-- Name: goals fk_rails_fc55c61329; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.goals
    ADD CONSTRAINT fk_rails_fc55c61329 FOREIGN KEY (parent_assignment_id) REFERENCES public.parent_assignments(id);


--
-- Name: competition_entries fk_rails_fd41bf4d42; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.competition_entries
    ADD CONSTRAINT fk_rails_fd41bf4d42 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: question_report_messages fk_rails_ff73eff1e2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.question_report_messages
    ADD CONSTRAINT fk_rails_ff73eff1e2 FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20261209190000'),
('20261209120000'),
('20261204120000'),
('20261204100000'),
('20261202200000'),
('20261128150000'),
('20261128120000'),
('20261113100000'),
('20261111090000'),
('20261110220000'),
('20261110130000'),
('20261110120000'),
('20261104200000'),
('20261104190000'),
('20261102090000'),
('20261101120000'),
('20261101090000'),
('20261031120000'),
('20261031100000'),
('20261030190000'),
('20261030180000'),
('20261030170000'),
('20261030160000'),
('20261030150000'),
('20261030120000'),
('20261030110000'),
('20261030100000'),
('20261030090000'),
('20261029180004'),
('20261029180003'),
('20261029180002'),
('20261029180001'),
('20261029160001'),
('20261029140001'),
('20261029120001'),
('20261029100001'),
('20261028100001'),
('20261027120001'),
('20261027100001'),
('20261022100001'),
('20261019090001'),
('20261018120001'),
('20261004240001'),
('20261004230001'),
('20261004220001'),
('20261004140001'),
('20261004120001'),
('20261004000001'),
('20260913000001'),
('20260831000001'),
('20260822160000'),
('20260822152746'),
('20260822000003'),
('20260822000002'),
('20260822000001'),
('20260821000003'),
('20260821000002'),
('20260821000001'),
('20260820000602'),
('20260820000601'),
('20260820000501'),
('20260820000401'),
('20260820000306'),
('20260820000305'),
('20260820000304'),
('20260820000303'),
('20260820000302'),
('20260820000301'),
('20260820000104'),
('20260820000103'),
('20260820000102'),
('20260820000101'),
('20260820000009'),
('20260820000008'),
('20260820000007'),
('20260820000006'),
('20260820000005'),
('20260820000004'),
('20260820000003'),
('20260820000002'),
('20260820000001'),
('20251116160149'),
('20251025064141'),
('20251018063919'),
('20251011063410'),
('20251004084341'),
('20251004083752'),
('20251004083717'),
('20251004083350'),
('20250618070509'),
('20250403090217');

