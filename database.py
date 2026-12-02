"""
Supabase client singleton.

All DB access in this project goes through the Supabase Python client
(wraps PostgREST over the Supabase Postgres instance). Row Level Security
should be configured in Supabase; the backend uses the service role key
so it can bypass RLS safely from within trusted server-side code.
"""
from functools import lru_cache
from supabase import create_client, Client
from config import settings


@lru_cache
def get_supabase() -> Client:
    if not settings.SUPABASE_URL or not settings.SUPABASE_KEY:
        raise RuntimeError(
            "SUPABASE_URL / SUPABASE_KEY are not set. "
            "Copy backend/.env.example to backend/.env and fill in your project values."
        )
    return create_client(settings.SUPABASE_URL, settings.SUPABASE_KEY)


# Convenience table name constants so route/service files don't hardcode strings everywhere
class Tables:
    USERS = "users"
    STUDENT_PROFILES = "student_profiles"
    TEACHER_PROFILES = "teacher_profiles"
    TEACHER_AVAILABILITY = "teacher_availability"
    QUIZZES = "quizzes"
    QUIZ_QUESTIONS = "quiz_questions"
    QUIZ_RESPONSES = "quiz_responses"
    WEAK_TOPICS = "weak_topics"
    LEARNING_PATHS = "learning_paths"
    LEARNING_PATH_ITEMS = "learning_path_items"
    CONTENT_CACHE = "content_cache"
    RESOURCES = "resources"
    TUTOR_SESSIONS = "tutor_sessions"
    CONTENT_TAGS = "content_tags"
    STREAKS = "streaks"
