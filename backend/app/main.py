from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.auth.router import router as auth_router
from app.clubs.router import router as clubs_router
from app.invites.router import router as invites_router
from app.makeup.router import router as makeup_router
from app.student.router import router as student_router

app = FastAPI(title="PingPong API", version="1.0.0")

# CORS configuration - allow all origins for development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(auth_router)
app.include_router(clubs_router)
app.include_router(student_router)
app.include_router(makeup_router)
app.include_router(invites_router)


@app.get("/")
async def root():
    return {"message": "PingPong API is running"}


@app.get("/health")
async def health_check():
    return {"status": "healthy"}
