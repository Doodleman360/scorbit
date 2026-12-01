FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py ./
COPY utils/ utils/
COPY templates/ templates/
COPY static/ static/

# creds.json and data/ are mounted at runtime.
RUN useradd --uid 1000 --create-home app && chown app /app
USER app

EXPOSE 8003

# One worker: websocket clients and the score update thread live in process
# memory. Each open websocket holds a thread, so allow plenty of them.
CMD ["gunicorn", "--workers", "1", "--threads", "32", "--timeout", "120", \
     "--bind", "0.0.0.0:8003", "--access-logfile", "-", "app:app"]
