"""
seed.py — Programmatically registers/seeds the 3 default accounts + sample
teacher availability directly via the Supabase client (bcrypt-hashed passwords).

Usage:
    cd backend
    python seed.py

Requires backend/.env with SUPABASE_URL and SUPABASE_KEY (service role key,
so it can bypass RLS to write to the users table directly).

This script is idempotent: re-running it will skip accounts that already exist.
"""
import sys
import uuid
from datetime import datetime, timezone

from passlib.context import CryptContext

from config import settings
from database import get_supabase, Tables

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

SEED_PASSWORD = "Password123"

SEED_USERS = [
    {
        "name": "Admin",
        "email": "admin@prj188.com",
        "role": "admin",
    },
    {
        "name": "Ms. Patel (Math Specialist)",
        "email": "ms.patel@prj188.com",
        "role": "teacher",
        "subject_expertise": ["Mathematics", "Algebra", "Calculus", "Geometry"],
    },
    {
        "name": "Asiya Eram",
        "email": "asiya@prj188.com",
        "role": "student",
    },
]


def seed():
    if not settings.SUPABASE_URL or not settings.SUPABASE_KEY:
        print("ERROR: SUPABASE_URL / SUPABASE_KEY not set. Copy .env.example to .env first.")
        sys.exit(1)

    supabase = get_supabase()
    print(f"Seeding {settings.APP_NAME} default accounts...\n")

    for u in SEED_USERS:
        existing = supabase.table(Tables.USERS).select("id").eq("email", u["email"]).execute()
        if existing.data:
            print(f"  [skip] {u['email']} already exists")
            continue

        user_id = str(uuid.uuid4())
        password_hash = pwd_context.hash(SEED_PASSWORD)

        supabase.table(Tables.USERS).insert({
            "id": user_id,
            "name": u["name"],
            "email": u["email"],
            "password_hash": password_hash,
            "role": u["role"],
            "created_at": datetime.now(timezone.utc).isoformat(),
        }).execute()

        if u["role"] == "teacher":
            supabase.table(Tables.TEACHER_PROFILES).insert({
                "user_id": user_id,
                "subject_expertise": u.get("subject_expertise", []),
                "rating": 4.8,
                "sessions_completed": 12,
            }).execute()
            supabase.table(Tables.TEACHER_AVAILABILITY).insert([
                {"id": str(uuid.uuid4()), "teacher_id": user_id,
                 "day_of_week": "Monday", "start_time": "16:00", "end_time": "18:00"},
                {"id": str(uuid.uuid4()), "teacher_id": user_id,
                 "day_of_week": "Wednesday", "start_time": "16:00", "end_time": "18:00"},
            ]).execute()
        elif u["role"] == "student":
            supabase.table(Tables.STUDENT_PROFILES).insert({
                "user_id": user_id,
                "streak_days": 3,
            }).execute()

        print(f"  [created] {u['email']} ({u['role']}) — id={user_id}")

    print("\nDone. All seed accounts use the password: Password123")


if __name__ == "__main__":
    seed()
