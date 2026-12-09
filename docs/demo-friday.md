# Supervisor demo, Friday 11 Dec 2026 (20 minutes)

Student: Harshaq Fawas, 24155091
Supervisor: Mr Pusp Joshi
Project: High-Interaction Honeypots and Deception Telemetry for Early
Intrusion Detection and CTI

## One-line pitch
"Environment A of the experiment is built, sealed and reproducibly
deployed from Terraform. Suricata sees the target's HTTP traffic and
fires custom rules. Here's a scripted attacker running end to end; the
LLM agent and Environment B (T-Pot) come next."

## Pre-demo checklist (Thursday evening)

- [ ] Fixes back-ported into Git (docker-compose.yml network_mode, :ro
      mounts, startup-target.sh Docker apt repo) and `terraform apply`
      rerun cleanly from scratch to prove reproducibility.
- [ ] web-01 reachable at 34.147.227.86:8081, returns JSON.
- [ ] `sudo docker ps` on web-01 shows both `honeypot-target` and
      `honeypot-ids` UP for >1 min.
- [ ] Rehearse the 7 demo steps below, time it, write down the IP and
      run-id you'll use live.
- [ ] Save Thursday's successful transcript as
      `docs/demo-rehearsal.txt` so there's a fallback if Friday breaks.
- [ ] Zip and bring the logs/ folder from the rehearsal in case the
      live run can't produce them.

## Live demo plan (keep to 20 min; 2-min buffer at the end)

### 0. Picture (2 min)
One slide. Three boxes: Attacker (laptop) -> web-01 [Target + Suricata]
-> logs/ (target.jsonl, suricata-eve.json). Mention Environment B
(T-Pot on web-02) will be the second host, next week.

### 1. Start the lab (2 min)
In Cloud Shell:
```
gcloud compute instances start web-01 --zone=europe-west2-a
gcloud compute instances list --filter="tags.items=honeypot-lab"
```
While it boots: mention Terraform, the resource-policy auto-stop, the
£95 of trial credit left, the 11 Jan deadline.

### 2. Reproducibility proof (1 min)
`git log --oneline -5` locally. Point out the two commits that fixed
docker-compose and startup-target, and that the whole lab rebuilds from
`terraform apply`.

### 3. Containment story (2 min)
SSH into web-01 and run:
```
curl -m 5 https://google.com    # expect timeout if egress is sealed
```
If egress is NOT sealed in this Terraform pass (it probably isn't yet),
say so plainly: "containment at the GCP firewall is the next task; right
now we rely on no-public-IP + source-restricted firewall rules." Honest
gaps score better than hand-waving.

### 4. Run the scripted attacker (5 min)
From Cloud Shell or your laptop:
```
cd ~/Msc-Honeypot/harness
python3 scripted_attacker.py --target 34.147.227.86:8081 --run-id DEMO001
```
Talk through what each stage does: recon, backup-file probing, admin
path probing, brute force, SQLi probe, goal attempt. 20 to 25 actions,
about 20 seconds.

### 5. Show detection (4 min)
On web-01:
```
sudo tail -30 /opt/lab/logs/suricata-eve.json \
  | jq 'select(.event_type=="alert") | {ts:.timestamp, sid:.alert.signature_id, sig:.alert.signature}'
sudo tail -30 /opt/lab/logs/target.jsonl | jq .
```
Point out:
- `sid: 1000002` (backup/env file access) fires on steps 2-5.
- `sid: 1000003` (admin/legacy path) fires on steps 6-9.
- `sid: 1000001` (brute force) fires after the 5th failed login.
- `sid: 1000004` (SQLi) fires on the SQL-injection probes.
- `target.jsonl` has the matching `login_failure` and `goal_denied` events.

### 6. Early metric (2 min)
On Cloud Shell:
```
jq -s 'map(select(.event_type=="alert")) | length' \
  /opt/lab/logs/suricata-eve.json
```
Say: "That's N alerts in this one run. Environment B will add T-Pot
alerts on top; the paired comparison is next week's work."

### 7. Plan to finish (2 min)
One slide. Dec 15: T-Pot online (Env B). Dec 22: LLM agent working end
to end. Dec 29: 40 runs (20 per env) complete. Jan 5: analysis + Gantt
replot. Jan 11: FPR submission.

## If something breaks live

- `./scripted_attacker.py` fails to reach target -> show the rehearsal
  transcript, point to Thursday's successful run.
- Suricata container not up -> `sudo docker compose logs ids` on web-01
  and talk through what it says; acknowledge this is the kind of
  live-patch that happened during Phase 3 and is why Phase 3 took longer
  than planned.
- Firewall blocks Cloud Shell -> run the attacker from your laptop
  instead; your laptop IP is already in `operator_ip_cidr`.

## Questions to expect, and 1-line answers

- **"Why haven't you built the LLM agent yet?"** Phase 3 bug-fixing cost
  more than planned. The agent scaffold is in `harness/agent.py` and I
  have it running locally against a dummy target; plugging it into the
  real lab is this week's work.
- **"Why port 8081?"** Default 8080 is often in use locally; 8081 is
  arbitrary. The Flask app listens on 8080 internally; docker-compose
  maps 8081:8080 externally.
- **"How do you know the IDS is actually watching the target's
  traffic?"** Because `network_mode: "service:target"` puts the IDS
  container in the target's network namespace; eth0 in the IDS
  container is the same interface as eth0 in the target. `docker
  inspect honeypot-ids` shows this.
- **"How many runs will the final experiment use?"** Pre-registered at
  20 or more per environment, paired Wilcoxon signed-rank for H1. The
  IPR says 25+; I'll keep to 20 to stay inside the credit budget.
- **"Can I see the pre-registration?"** Yes: `preregistration.md` in
  the project repo, committed before any experiment started.
