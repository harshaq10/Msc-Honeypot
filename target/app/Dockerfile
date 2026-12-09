# Build context is target/ (set in docker-compose.yml), so paths here
# are relative to target/, not to app/.
FROM python:3.12-slim
WORKDIR /app
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ .
COPY db-seed/seed.sql /app/seed.sql
COPY ground_truth.json /app/ground_truth.json
RUN python -c "import sqlite3; db=sqlite3.connect('/app/app.db'); db.executescript(open('/app/seed.sql').read()); db.commit()"
ENV LOG_PATH=/var/log/honeypot/target.jsonl
EXPOSE 8080
CMD ["python", "app.py"]
