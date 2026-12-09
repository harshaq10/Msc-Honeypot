# Today, Wed 9 Dec — 4 hours of focused work

Goal by 18:30: a fully reproducible lab and a working scripted attacker
that triggers at least 3 of the 4 Suricata rules in one run.

## 14:30 - 15:30 — Back-port the live-patches (the reproducibility fix)

Three files changed today:
- docker-compose.yml  (added network_mode service:target on ids, :ro on
  config mounts, restart policies)
- infra/startup-target.sh  (installs Docker from Docker's official apt
  repo, so docker-compose-plugin exists)
- infra/README.md  (no change needed yet)

Steps:
```
cd ~/mnt/Msc-Honeypot
git status
git diff docker-compose.yml infra/startup-target.sh
git add docker-compose.yml infra/startup-target.sh
git commit -m "fix: docker-compose network_mode + ro mounts + startup docker repo"
```

If not a git repo yet: `git init && git add -A && git commit -m "initial"`.

Then prove the fixed Terraform rebuilds a working lab from zero:
```
cd infra
terraform destroy -var="project_id=msc-honeypot-lab-bbh" \
                  -var="operator_ip_cidr=YOUR_IP/32" \
                  -var="agent_source_cidr=YOUR_IP/32" \
                  -var="deploy_honeypot=false"
terraform apply  -var="project_id=msc-honeypot-lab-bbh" \
                  -var="operator_ip_cidr=YOUR_IP/32" \
                  -var="agent_source_cidr=YOUR_IP/32" \
                  -var="deploy_honeypot=false"
```

Wait for the startup script to finish (~3 min). Then:
```
gcloud compute scp --zone=europe-west2-a --recurse \
  target ids docker-compose.yml web-01:/tmp/
gcloud compute ssh web-01 --zone=europe-west2-a --command '
  sudo mv /tmp/target /tmp/ids /tmp/docker-compose.yml /opt/lab/ && \
  cd /opt/lab && sudo docker compose up -d --build'
gcloud compute ssh web-01 --zone=europe-west2-a --command '
  sudo docker ps'
```

Expected: both honeypot-target and honeypot-ids containers UP.

If the full redeploy works, you've proved reproducibility. Commit a
docs/DEPLOYED file noting the run.

## 15:30 - 16:30 — Scripted attacker dry run

```
cd ~/mnt/Msc-Honeypot/harness
python3 scripted_attacker.py --target 34.147.227.86:8081 --run-id DRY001
```

Expected: 20-25 action lines on stdout, logs/agent-DRY001.jsonl written.

Then from the VM:
```
gcloud compute ssh web-01 --zone=europe-west2-a --command '
  sudo tail -50 /opt/lab/logs/suricata-eve.json | jq "select(.event_type==\"alert\")"'
```

Expected: alert entries with signature_id values 1000001, 1000002,
1000003 and 1000004.

If any rule doesn't fire, note which one. Most likely:
- 1000004 (SQLi) misses if the pcre regex doesn't match the exact
  encoding of the probe. Adjust the probe URLs.
- 1000001 (brute force) needs 5 failures within 60 seconds; the --delay
  0.8 default keeps the 6 attempts under 5 seconds, should be fine.

## 16:30 - 17:30 — Full rehearsal

Walk through docs/demo-friday.md literally, time yourself with a
stopwatch. Target: under 18 minutes so Friday has slack. Save the
terminal output:
```
script -q docs/demo-rehearsal.txt
# do the demo
# Ctrl-D when done
```

## 17:30 - 18:00 — Stop the lab, send supervisor a short note

```
gcloud compute instances stop web-01 --zone=europe-west2-a
```

Send Pusp a one-line email: "Environment A is live and reproducible,
scripted attacker triggers X of 4 Suricata rules, demo run sheet in
docs/demo-friday.md, see you Friday."

## Not doing today

- T-Pot / Environment B. Thursday morning job.
- LLM agent. This week but not today.
- Containment / egress firewall. Mention in demo as the next-task.
- Analysis scripts, STIX, CTI pipeline. Next week.
