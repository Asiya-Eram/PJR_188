

DEMO DATA EXPLORER (presentation feature)
========================================

This version adds an admin-only, read-only Demo Data Explorer. It reads the eight demo_* tables already imported into Supabase. It does not replace the existing student, teacher, quiz, Gemini, or learning-path workflows.

New backend route: backend/routes/demo_data_routes.py
- GET /api/demo-data/summary (admin role required)
- GET /api/demo-data/{dataset_key}?page=1&page_size=10&search=... (admin role required)

New frontend page: /admin/demo-data
Visible in the navbar to admin users only.

Run locally:
1. Restore your own backend/.env from your secure local backup; this ZIP intentionally excludes .env files and secrets.
2. In backend: pip install -r requirements.txt, then python3 -m uvicorn main:app --reload --port 8000
3. In frontend_8: npm install, then npm run dev
4. Sign in with an existing account whose users.role is 'admin'.
5. Open Demo data from the navbar.

Security: the backend endpoint enforces require_admin; hiding the navigation link is not the security boundary. Keep SUPABASE_KEY server-side only. The demo datasets contain synthetic student/tutor data; tutor profiles are fictional, MCQ answers are unverified, and resource URLs are placeholders.
