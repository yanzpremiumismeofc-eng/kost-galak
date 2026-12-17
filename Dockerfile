FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements-backend.txt ./
RUN pip install --no-cache-dir -r requirements-backend.txt

COPY relay.py overlay.html ./

EXPOSE 8000
CMD ["sh", "-c", "uvicorn relay:app --host 0.0.0.0 --port ${PORT:-8000}"]
