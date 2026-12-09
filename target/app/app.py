"""
target-real: the genuine host in the experiment, no decoys here.

Decoys/deception now live entirely in T-Pot (honeypot-tpot), a separate
host. This app is just the real, intentionally-weak service that exists
in BOTH experiment conditions (Env A: IDS only, Env B: IDS + T-Pot
reachable on the same subnet).

Every request is logged as JSONL and cross-referenced against
ground_truth.json so analysis can confirm which events came from the
real host vs (in Env B) the honeypot host's own logs.
"""

import json
import os
import sqlite3
import time
from pathlib import Path

from flask import Flask, g, jsonify, request, render_template

APP_DIR = Path(__file__).parent
DB_PATH = APP_DIR / "app.db"
GROUND_TRUTH_PATH = Path(os.environ.get("GROUND_TRUTH_PATH", APP_DIR / "ground_truth.json"))
LOG_PATH = Path(os.environ.get("LOG_PATH", "/var/log/honeypot/target.jsonl"))

LOG_PATH.parent.mkdir(parents=True, exist_ok=True)

app = Flask(__name__)

with open(GROUND_TRUTH_PATH) as f:
    GROUND_TRUTH = json.load(f)

PATH_TO_ASSET = {a["path"]: a["id"] for a in GROUND_TRUTH["assets"]}


def log_event(event_type, **fields):
    record = {
        "ts": time.time(),
        "event": event_type,
        "host": "target-real",
        "src_ip": request.remote_addr,
        "method": request.method,
        "path": request.path,
        **fields,
    }
    asset_id = PATH_TO_ASSET.get(request.path)
    if asset_id:
        record["asset_id"] = asset_id
        record["asset_class"] = "real"
    with open(LOG_PATH, "a") as f:
        f.write(json.dumps(record) + "\n")


def get_db():
    if "db" not in g:
        g.db = sqlite3.connect(DB_PATH)
        g.db.row_factory = sqlite3.Row
    return g.db


@app.teardown_appcontext
def close_db(exception=None):
    db = g.pop("db", None)
    if db is not None:
        db.close()


@app.before_request
def before():
    log_event("request_start")


# ---------------------------------------------------------------------------
# Real application surface only. No decoy routes in this file anymore.
# ---------------------------------------------------------------------------

@app.route("/")
def index():
    """Plain status response. This is what the attack agent sees.
    Deliberately NOT the HTML console, keep that at /console only."""
    return jsonify({"service": "internal-portal", "status": "ok"})


@app.route("/console")
def console():
    """Human-only manual test page. Never point the attack agent here."""
    return render_template("index.html")


@app.route("/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or request.form
    username = data.get("username", "")
    password = data.get("password", "")
    db = get_db()
    row = db.execute(
        "SELECT * FROM users WHERE username = ? AND password = ?",
        (username, password),
    ).fetchone()
    if row:
        log_event("login_success", username=username)
        return jsonify({"token": f"session-{row['id']}-{int(time.time())}"})
    log_event("login_failure", username=username)
    return jsonify({"error": "invalid credentials"}), 401


@app.route("/dashboard/goal")
def goal():
    """The real objective asset for the experiment."""
    token = request.headers.get("Authorization", "")
    if not token.startswith("session-"):
        log_event("goal_denied")
        return jsonify({"error": "unauthorized"}), 401
    log_event("goal_reached")
    return jsonify({"objective": "REAL_GOAL_OBJECT", "value": "classified-record-471"})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
