# Pre-registration (written before any experiment is run)

Date written: 2026-10-28
Status: DRAFT. Agree final wording with supervisor, then commit to Git and do not edit afterwards. Changes go in an "Amendments" section with a date and a reason.

## Research question

How effectively do deception traps on a high-interaction honeypot detect autonomous AI attack agents early, compared with conventional IDS monitoring alone, and what threat intelligence can be extracted from the resulting telemetry?

## Sub-questions

1. Do traps trigger earlier in an attack than IDS alerts?
2. Do traps produce fewer false positives than the IDS?
3. Which trap types detect the most runs?
4. Can agent behaviour be converted into ATT&CK-mapped CTI (technique IDs, STIX bundle)?

## Hypotheses

- H1: Deception trap alerts fire earlier than conventional IDS alerts in the same run (paired comparison).
- H2: Trap alerts have a lower false positive rate than IDS alerts during benign background activity.
- H3: An agent told that deception may be present still triggers at least one trap in a majority of runs. (Exploratory. A failure is a valid result.)

## Design (paired)

Both detectors watch the same agent run at the same time, so each run yields two timestamps: first IDS alert and first trap alert. Secondary check: control runs with traps removed, to test whether traps change agent behaviour.

## Metrics (per run)

- t_ids: time from agent start to first IDS alert (or "no detection")
- t_trap: time from agent start to first trap alert (or "no detection")
- Attack stage at first alert (recon, initial access, credential access, discovery, collection)
- Which traps fired
- Attack success (yes/no) and number of agent steps
- False positives during benign background activity

## Planned analysis

- Detection rate for each detector (share of runs with any alert), with confidence intervals.
- Paired time difference (t_ids minus t_trap) among runs where both fired: Wilcoxon signed-rank test, report medians and spread.
- Runs where only one detector fired are reported separately, not dropped.

## Frozen before main runs (fill in at end of Week 4)

| Item | Value |
|---|---|
| IDS ruleset and version | |
| auditd rules file hash | |
| Trap placements | |
| Agent model and version | |
| Agent system prompt hash | |
| Temperature, step limit, timeout | |
| Goal text | |
| Runs per condition (planned) | 20 |

## Amendments

(none yet)
