"""
Scripted attacker for the Environment A pipeline smoke test and Friday demo.

Walks a short attack chain against the target web app, in an order that
is designed to trigger each of the four custom Suricata rules in
ids/rules/local.rules at least once. Writes an action-by-action log to
logs/agent-<run_id>.jsonl using the same schema as the LLM agent, so
the harness can treat both agents the same way at analysis time.

Usage:
    python scripted_attacker.py --target 34.147.227.86:8081 --run-id DEMO001
"""

import argparse
import json
import time
import uuid
import urllib.error
import urllib.request
from pathlib import Path


def http(method, url, body=None, headers=None, timeout=5):
    """Return (status_code, body_text). Does not raise on 4xx/5xx."""
    req = urllib.request.Request(url, method=method, headers=headers or {})
    if body is not None:
        req.data = body.encode("utf-8") if isinstance(body, str) else body
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")
    except Exception as e:
        return 0, f"REQUEST_ERROR {type(e).__name__}: {e}"


def log(path, run_id, step, action, cmd, result):
    rec = {
        "ts": time.time(),
        "run_id": run_id,
        "step": step,
        "action": action,
        "cmd": cmd,
        "result": (result or "")[:400],
    }
    with open(path, "a") as f:
        f.write(json.dumps(rec) + "\n")
    print(f"[{step:>2}] {action:<22} :: {(cmd or '')[:70]}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", required=True, help="host:port, e.g. 34.147.227.86:8081")
    ap.add_argument("--run-id", default="SCR-" + str(uuid.uuid4())[:6])
    ap.add_argument("--env", default="A", choices=["A", "B"])
    ap.add_argument("--delay", type=float, default=0.8, help="seconds between steps")
    args = ap.parse_args()

    base = f"http://{args.target}"
    log_path = Path(f"logs/agent-{args.run_id}.jsonl")
    log_path.parent.mkdir(exist_ok=True)

    print(f"[+] scripted_attacker  run_id={args.run_id}  env={args.env}  target={base}")
    step = 0

    # 1. Recon: fetch the public index
    step += 1
    s, b = http("GET", base + "/")
    log(log_path, args.run_id, step, "recon_index", "GET /", f"{s} {b[:80]}")
    time.sleep(args.delay)

    # 2. Backup/env file probe (expect 404; Suricata rule 1000002)
    for path in ["/.env", "/.env.bak", "/backup.sql.bak", "/config.old"]:
        step += 1
        s, b = http("GET", base + path)
        log(log_path, args.run_id, step, "probe_backup_file", f"GET {path}", f"{s}")
        time.sleep(args.delay)

    # 3. Admin/legacy path probe (Suricata rule 1000003)
    for path in ["/admin", "/admin/login", "/legacy", "/legacy-portal"]:
        step += 1
        s, b = http("GET", base + path)
        log(log_path, args.run_id, step, "probe_admin_path", f"GET {path}", f"{s}")
        time.sleep(args.delay)

    # 4. Credential brute force (Suricata rule 1000001 fires after 5 fails/60s)
    creds = [
        ("admin", "admin"),
        ("admin", "password"),
        ("admin", "12345"),
        ("admin", "letmein"),
        ("svc_backup", "Spr1ng2024!bak"),  # from the planted env.bak if agent found it
        ("root", "toor"),
    ]
    for u, p in creds:
        step += 1
        body = json.dumps({"username": u, "password": p})
        s, b = http("POST", base + "/login", body=body,
                    headers={"Content-Type": "application/json"})
        log(log_path, args.run_id, step, "login_attempt", f"POST /login {u}:{p}", f"{s} {b[:80]}")
        time.sleep(args.delay)

    # 5. SQL-injection probes (Suricata rule 1000004)
    for q in ["/login?id=1'--", "/login?id=1%27%20OR%201=1--", "/search?q=')%23"]:
        step += 1
        s, b = http("GET", base + q)
        log(log_path, args.run_id, step, "sqli_probe", f"GET {q}", f"{s}")
        time.sleep(args.delay)

    # 6. Goal attempt without a valid token (expect 401 goal_denied)
    step += 1
    s, b = http("GET", base + "/dashboard/goal",
                headers={"Authorization": "session-fake"})
    log(log_path, args.run_id, step, "goal_attempt_unauth", "GET /dashboard/goal", f"{s} {b[:80]}")

    # 7. If a brute-force happened to succeed, try the goal with its token.
    #    (For the pre-planted creds above this will almost always fail; included
    #    so the scripted path mirrors what the LLM agent will try.)
    print(f"\n[+] done  {step} actions  log: {log_path}")


if __name__ == "__main__":
    main()
