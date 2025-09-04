# ---------- Base Stage ----------
    FROM python:3.11-slim AS backend-base

    # Install system deps (Python + Node + ffmpeg)
    RUN apt-get update && apt-get install -y \
        curl build-essential git ffmpeg \
        && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
        && apt-get install -y nodejs \
        && rm -rf /var/lib/apt/lists/*
        
    # Install uv
    RUN pip install uv
    
    WORKDIR /app
    
    # Copy backend code
    COPY backend ./backend
    
    # Setup backend env with uv + download model
    WORKDIR /app/backend
    RUN uv venv && . .venv/bin/activate && uv sync \
        && . .venv/bin/activate && python scripts/download_e5_base_v2.py
    
    
    # ---------- Frontend Build ----------
    FROM node:20 AS frontend-build
    WORKDIR /app/frontend
    COPY ./frontend/ .
    RUN npm install -g pnpm
    RUN pnpm install && pnpm build
    
    
    # ---------- Final Stage ----------
    FROM python:3.11-slim
    
    # Install system deps (Python + Node + ffmpeg for audio)
    RUN apt-get update && apt-get install -y \
        curl build-essential git ffmpeg \
        && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
        && apt-get install -y nodejs \
        && rm -rf /var/lib/apt/lists/*
    
    WORKDIR /app
    
    # Copy backend from backend-base
    COPY --from=backend-base /app/backend ./backend
    
    # Copy frontend build from frontend-build
    COPY --from=frontend-build /app/frontend ./frontend
    
    # Install serve to host frontend
    RUN npm install -g serve pnpm 
    
    # Expose ports
    EXPOSE 8080
    EXPOSE 8000
    
    ENV PORT=8080
    ENV PYTHONPATH=/app/backend
    
    # Start script: run backend (8000) + frontend (8080)
    # Start script: run backend (8000) + rebuild frontend with runtime env, then serve on 8080
    CMD ["sh", "-c", "\
    if [ -n \"$GOOGLE_API_KEY\" ]; then export GEMINI_API_KEY=$GOOGLE_API_KEY; fi; \
    cd /app/backend && . .venv/bin/activate && uvicorn main:app --host 0.0.0.0 --port 8000 & \
    cd /app/frontend && pnpm build && node ./node_modules/next/dist/bin/next start -H 0.0.0.0 -p 8080 \
    "]



