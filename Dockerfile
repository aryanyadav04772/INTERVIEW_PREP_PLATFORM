FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOME=/home/user \
    HF_HOME=/home/user/.cache/huggingface

# System dependencies (ffmpeg for audio/Whisper)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Hugging Face Spaces runs containers as non-root UID 1000
RUN useradd -m -u 1000 user

WORKDIR /app

# Install Python dependencies first for better layer caching
COPY --chown=user:user requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

# Copy project with ownership for non-root user
COPY --chown=user:user . .

# Ensure runtime writable directories exist for UID 1000
RUN mkdir -p /app/uploads/audio /app/uploads/resumes /app/backend/uploads/audio /app/backend/uploads/resumes /home/user/.cache/huggingface \
    && chown -R user:user /app /home/user

USER user

# Run from backend directory so 'app.main:app' resolves cleanly
WORKDIR /app/backend

EXPOSE 7860

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-7860}"]
