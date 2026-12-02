# PRJ_188 — AI-Powered Personalized Learning & Tutor-Matching Platform

An adaptive learning platform that:
1. Diagnoses a student's level in any topic via an AI-adaptive quiz (Gemini).
2. Curates ranked learning resources with "reason tags" (Gemini + caching).
3. Matches students with the best-fit tutors (expertise + rating + availability).
4. Gives Students, Teachers, and Admins dedicated dashboards.

```
PRJ_188/
├── backend/            FastAPI + Supabase + Gemini
├── frontend/           React + Vite + Tailwind
└── schema.sql          Full Postgres schema + seed data (Supabase)
```

## 1. Supabase Setup

1. Create a new project at https://supabase.com.
2. Open the SQL editor and run the contents of `schema.sql`. This creates all
   tables **and** seeds the 3 default accounts (bcrypt-hashed `Password123`).
3. Copy your **Project URL** and **service_role key** (Settings → API) — you'll
   need these for `backend/.env`.

## 2. Backend Setup (FastAPI)

```bash
cd backend
python -m venv venv && source venv/bin/activate   # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env: SUPABASE_URL, SUPABASE_KEY, JWT_SECRET, GEMINI_API_KEY
```

Optional — re-seed the 3 demo accounts programmatically (idempotent, skips if
they already exist from `schema.sql`):

```bash
python seed.py
```

Run the API:

```bash
uvicorn main:app --reload --port 8000
```

Visit http://localhost:8000/docs for interactive Swagger API docs.

> **No Gemini key?** The AI Quiz and Curation services automatically fall back
> to a deterministic offline generator so the whole platform is still runnable
> and demoable without any API keys configured.

### Deploying to Render

- New Web Service → connect repo, root directory `backend/`
- Build command: `pip install -r requirements.txt`
- Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- Add the same environment variables as `.env.example`.

## 3. Frontend Setup (React + Vite)

```bash
cd frontend
npm install
cp .env.example .env
# Edit .env: VITE_API_BASE_URL=http://localhost:8000 (or your Render URL)
npm run dev
```

Visit http://localhost:5173.

### Deploying to Vercel

- Import the repo, set root directory to `frontend/`.
- Framework preset: Vite.
- Add env var `VITE_API_BASE_URL` pointing at your deployed backend.
- `vercel.json` is already included for SPA route rewrites.

## 4. Default Seed Accounts

All seed accounts share the password **`Password123`**.

| Role    | Email                  | Notes                        |
|---------|-------------------------|-------------------------------|
| Admin   | admin@prj188.com        | Full platform access          |
| Teacher | ms.patel@prj188.com     | Math Specialist, sample availability seeded |
| Student | asiya@prj188.com        | Sample streak seeded          |

## 5. Feature Map

| Feature                         | Backend                                   | Frontend                          |
|----------------------------------|--------------------------------------------|-------------------------------------|
| Auth (JWT + bcrypt)              | `auth.py`, `routes/auth_routes.py`         | `context/AuthContext.jsx`, `pages/Login.jsx`, `pages/Register.jsx` |
| Topic Search & Level Gate        | —                                            | `pages/TopicSearch.jsx`, `pages/LevelSelect.jsx` |
| AI Diagnostic Quiz (adaptive)    | `services/ai_quiz.py`, `routes/quiz_routes.py` | `pages/DiagnosticQuiz.jsx`, `components/QuizQuestionCard.jsx` |
| AI Content Curation + caching    | `services/curation.py`, `routes/curation_routes.py` | `pages/LearningPath.jsx`, `components/ResourceCard.jsx` |
| Teacher Matching                 | `services/teacher_match.py`, `routes/teacher_routes.py` | `components/TeacherCard.jsx` |
| Student Dashboard                | `routes/dashboard_routes.py` (`/api/dashboard/student`) | `pages/StudentDashboard.jsx` |
| Teacher Dashboard                | `routes/dashboard_routes.py` (`/api/dashboard/teacher`) | `pages/TeacherDashboard.jsx` |
| Admin Dashboard                  | `routes/dashboard_routes.py` (`/api/dashboard/admin`) | `pages/AdminDashboard.jsx` |

## 6. Adaptive Quiz Logic (Summary)

- Each question is generated one at a time by Gemini, conditioned on the full
  answer history so far (`services/ai_quiz.py::generate_next_question`).
- Stopping rule: stop after **5 questions max**, or as soon as Gemini reports
  **confidence ≥ 0.8** in the estimated level — whichever comes first.
- On completion, a final Gemini call (`summarize_result`) returns the
  estimated level plus **weak/strong sub-topics**, which feed directly into
  both the Content Curation engine and the Teacher Matching engine.

## 7. Content Curation Caching

Every curation request is hashed (`topic + level + goal + weak_sub_topics`)
into a `cache_key` stored in the `content_cache` Postgres table. Repeated
requests for the same combination are served instantly from cache instead of
re-calling Gemini — visible in the UI as "⚡ Served from cache".
