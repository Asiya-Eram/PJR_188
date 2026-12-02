-- =============================================================================
-- PRJ_188 — AI-Powered Personalized Learning & Tutor-Matching Platform
-- Supabase / PostgreSQL schema + seed data
--
-- Run this in the Supabase SQL editor (or via `psql`) on a fresh project.
-- All 3 default accounts use the password: "Password123"
-- (bcrypt hash below was generated with bcrypt/passlib — cost factor 12)
-- =============================================================================

create extension if not exists "uuid-ossp";
create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- USERS  (shared table for student / teacher / admin roles)
-- ---------------------------------------------------------------------------
create table if not exists users (
    id              uuid primary key default uuid_generate_v4(),
    name            text not null,
    email           text not null unique,
    password_hash   text not null,
    role            text not null check (role in ('student', 'teacher', 'admin')),
    is_active       boolean not null default true,
    created_at      timestamptz not null default now()
);

create index if not exists idx_users_role on users(role);

-- ---------------------------------------------------------------------------
-- STUDENT PROFILES
-- ---------------------------------------------------------------------------
create table if not exists student_profiles (
    user_id         uuid primary key references users(id) on delete cascade,
    streak_days     int not null default 0,
    last_active_at  timestamptz default now(),
    goals           text[] default '{}'
);

-- ---------------------------------------------------------------------------
-- TEACHER PROFILES
-- ---------------------------------------------------------------------------
create table if not exists teacher_profiles (
    user_id             uuid primary key references users(id) on delete cascade,
    subject_expertise   text[] default '{}',
    rating              numeric(3,2) not null default 0,
    sessions_completed  int not null default 0,
    bio                 text
);

-- explicit FK name used by the FastAPI service (users!teacher_profiles_user_id_fkey)
alter table teacher_profiles
    drop constraint if exists teacher_profiles_user_id_fkey,
    add constraint teacher_profiles_user_id_fkey foreign key (user_id) references users(id) on delete cascade;

-- ---------------------------------------------------------------------------
-- TEACHER AVAILABILITY
-- ---------------------------------------------------------------------------
create table if not exists teacher_availability (
    id           uuid primary key default uuid_generate_v4(),
    teacher_id   uuid not null references users(id) on delete cascade,
    day_of_week  text not null,
    start_time   text not null,
    end_time     text not null
);

create index if not exists idx_availability_teacher on teacher_availability(teacher_id);

-- ---------------------------------------------------------------------------
-- DIAGNOSTIC QUIZZES
-- ---------------------------------------------------------------------------
create table if not exists quizzes (
    id                  uuid primary key default uuid_generate_v4(),
    student_id          uuid not null references users(id) on delete cascade,
    topic               text not null,
    status              text not null default 'in_progress' check (status in ('in_progress', 'completed')),
    estimated_level     text check (estimated_level in ('beginner', 'intermediate', 'advanced')),
    weak_sub_topics     text[] default '{}',
    strong_sub_topics   text[] default '{}',
    created_at          timestamptz not null default now()
);

create table if not exists quiz_questions (
    id                  uuid primary key default uuid_generate_v4(),
    quiz_id             uuid not null references quizzes(id) on delete cascade,
    question_number     int not null,
    question_text       text not null,
    options             jsonb not null,
    correct_option      text not null,
    sub_topic           text not null,
    difficulty          text not null,
    confidence          numeric(4,3) default 0,
    provisional_level   text
);

create table if not exists quiz_responses (
    id               uuid primary key default uuid_generate_v4(),
    quiz_id          uuid not null references quizzes(id) on delete cascade,
    question_id      uuid not null references quiz_questions(id) on delete cascade,
    selected_option  text not null,
    was_correct      boolean not null,
    answered_at      timestamptz not null default now()
);

create table if not exists weak_topics (
    id           uuid primary key default uuid_generate_v4(),
    student_id   uuid not null references users(id) on delete cascade,
    topic        text not null,
    sub_topic    text not null,
    created_at   timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- CONTENT CURATION (RAG-style) + CACHE
-- ---------------------------------------------------------------------------
create table if not exists content_cache (
    id          uuid primary key default uuid_generate_v4(),
    cache_key   text not null unique,
    topic       text not null,
    level       text not null,
    payload     jsonb not null,
    created_at  timestamptz not null default now()
);

create table if not exists resources (
    id            uuid primary key default uuid_generate_v4(),
    title         text not null,
    url           text not null,
    resource_type text not null,
    sub_topic     text not null,
    reason_tag    text,
    rank_score    numeric(4,3) default 0
);

create table if not exists learning_paths (
    id           uuid primary key default uuid_generate_v4(),
    student_id   uuid not null references users(id) on delete cascade,
    topic        text not null,
    level        text not null,
    created_at   timestamptz not null default now()
);

create table if not exists learning_path_items (
    id                  uuid primary key default uuid_generate_v4(),
    learning_path_id    uuid not null references learning_paths(id) on delete cascade,
    sub_topic           text not null,
    resource_title      text not null,
    resource_url        text not null,
    completed           boolean not null default false
);

-- ---------------------------------------------------------------------------
-- TUTOR SESSIONS (teacher-matching bookings)
-- ---------------------------------------------------------------------------
create table if not exists tutor_sessions (
    id               uuid primary key default uuid_generate_v4(),
    student_id       uuid not null references users(id) on delete cascade,
    teacher_id       uuid not null references users(id) on delete cascade,
    topic            text not null,
    requested_time   timestamptz not null,
    notes            text,
    status           text not null default 'pending' check (status in ('pending','accepted','declined','completed')),
    created_at       timestamptz not null default now()
);

alter table tutor_sessions
    drop constraint if exists tutor_sessions_student_id_fkey,
    add constraint tutor_sessions_student_id_fkey foreign key (student_id) references users(id) on delete cascade;

-- ---------------------------------------------------------------------------
-- ADMIN: CONTENT TAGS / PLATFORM ANALYTICS
-- ---------------------------------------------------------------------------
create table if not exists content_tags (
    id           uuid primary key default uuid_generate_v4(),
    name         text not null unique,
    description  text
);

-- ---------------------------------------------------------------------------
-- SEED DATA — 3 default accounts (password for all: "Password123")
-- Hash generated via: bcrypt.hashpw(b"Password123", bcrypt.gensalt())
-- ---------------------------------------------------------------------------
insert into users (id, name, email, password_hash, role)
values
    ('11111111-1111-1111-1111-111111111111', 'Admin', 'admin@prj188.com',
     '$2b$12$66vudmzaIz9IaKB8lFDRpuJBuLqtD3vU//Bxim00W0Q5e8Mo8kc5u', 'admin'),
    ('22222222-2222-2222-2222-222222222222', 'Ms. Patel (Math Specialist)', 'ms.patel@prj188.com',
     '$2b$12$66vudmzaIz9IaKB8lFDRpuJBuLqtD3vU//Bxim00W0Q5e8Mo8kc5u', 'teacher'),
    ('33333333-3333-3333-3333-333333333333', 'Asiya Eram', 'asiya@prj188.com',
     '$2b$12$66vudmzaIz9IaKB8lFDRpuJBuLqtD3vU//Bxim00W0Q5e8Mo8kc5u', 'student')
on conflict (email) do nothing;

insert into teacher_profiles (user_id, subject_expertise, rating, sessions_completed, bio)
values
    ('22222222-2222-2222-2222-222222222222',
     array['Mathematics', 'Algebra', 'Calculus', 'Geometry'],
     4.8, 12, 'Math specialist with 8 years of tutoring experience.')
on conflict (user_id) do nothing;

insert into teacher_availability (teacher_id, day_of_week, start_time, end_time)
values
    ('22222222-2222-2222-2222-222222222222', 'Monday', '16:00', '18:00'),
    ('22222222-2222-2222-2222-222222222222', 'Wednesday', '16:00', '18:00');

insert into student_profiles (user_id, streak_days, goals)
values
    ('33333333-3333-3333-3333-333333333333', 3, array['Master Algebra basics'])
on conflict (user_id) do nothing;

insert into content_tags (name, description)
values
    ('Mathematics', 'All math-related learning content'),
    ('Beginner Friendly', 'Content suitable for beginners'),
    ('Video', 'Video-based learning resources')
on conflict (name) do nothing;

-- =============================================================================
-- End of schema.sql
-- =============================================================================
