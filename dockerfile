FROM python:3.11-slim

WORKDIR /app

# Install system dependencies (add ffmpeg, libpq-dev, etc. if needed)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt gunicorn

COPY . .

# Hugging Face Spaces requires port 7860
EXPOSE 7860

# Run Gunicorn on port 7860 (use 2 workers + threads so internal/webhook calls don't block)
CMD ["gunicorn", "--bind", "0.0.0.0:7860", "--workers", "2", "--threads", "4", "--timeout", "120", "app:app"]
