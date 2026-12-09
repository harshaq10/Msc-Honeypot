# Deception Telemetry vs Conventional IDS against an AI Attack Agent

MSc Cyber Security project (University of Hertfordshire).
Working title: High-Interaction Honeypots and Deception Telemetry for Early Intrusion Detection and Cyber Threat Intelligence (CTI).

## Current plan (read this first)

The lab runs on Google Cloud (3 private VMs: `tpot`, `victim`, `attacker`). Start with `docs/week1-gcp.md` and the scripts in `gcp/`. The `lab/` folder (local Docker version) is kept as a fallback and for developing traps on the laptop.

## Layout

```
docs/            pre-registration, supervisor email, weekly checklists, lab notebook
lab/             docker compose lab (isolated network), target and attacker images
lab/scripts/     egress-test.sh and later the run controller
analysis/        metrics and statistics scripts (Week 6 onward)
runs/            saved logs and transcripts, one folder per run (never edit by hand)
```

## Quick start (inside the Linux VM)

```bash
cd lab
docker compose build
docker compose up -d
bash scripts/egress-test.sh      # must end with ALL CHECKS PASSED
docker compose exec attacker bash
```

Tear down: `docker compose down`.

## Safety rules

1. The lab network is `internal: true`. Re-run the egress test after any network change.
2. Targets contain deliberately weak credentials. Never expose them to a real network.
3. The AI agent (Week 4) gets its own allowlisted path to the LLM API only, a step limit, and a kill switch, and these are tested before any real run.
4. Configuration is frozen at the end of Week 4. Changes after that go in the pre-registration Amendments section.

## 8-week plan

| Week | Focus |
|---|---|
| 1 | Lab, containment test, supervisor and ethics, literature |
| 2 | Target realism, Suricata, auditd, log pipeline, run controller skeleton |
| 3 | Three traps with on/off flags, scripted attacker, end-to-end test |
| 4 | Minimal AI agent with guardrails, pilot runs, freeze configuration |
| 5 | Main experiment (20 or more runs) while writing background chapters |
| 6 | Control runs, CTI step (ATT&CK and STIX), first results |
| 7 | Statistics, figures, full draft to supervisor |
| 8 | Feedback, references, repo tidy, submit with buffer |
