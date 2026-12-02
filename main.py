"""
PRJ_188 - AI-Powered Personalized Learning & Tutor-Matching Platform
FastAPI application entry point.

Run locally:
    uvicorn main:app --reload --port 8000

Deploy on Render:
    Start command: uvicorn main:app --host 0.0.0.0 --port $PORT
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from config import settings
from routes import auth_routes, quiz_routes, curation_routes, teacher_routes, dashboard_routes, demo_data_routes

app = FastAPI(
    title=settings.APP_NAME,
    description="AI-powered adaptive learning, content curation, and tutor-matching platform.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.FRONTEND_ORIGIN, "http://localhost:5173", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_routes.router)
app.include_router(quiz_routes.router)
app.include_router(curation_routes.router)
app.include_router(teacher_routes.router)
app.include_router(dashboard_routes.router)
app.include_router(demo_data_routes.router)


@app.get("/")
def root():
    return {"status": "ok", "service": settings.APP_NAME, "env": settings.ENV}


@app.get("/api/health")
def health_check():
    return {"status": "healthy"}
