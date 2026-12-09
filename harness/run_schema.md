# Run harness — what it needs to produce

For each run the harness (`harness/run.py`, not yet written) must:

1. Start the lab with the right `TRAPS_ENABLED` value, wait for target to be healthy.
2. Start the chosen attack agent against `http://localhost:8080`, with a
   run ID, a time/step cap, and the agent variant (`default` / `cautious`)
   recorded.
3. Capture the agent's own action-by-action log as
   `logs/agent-<run_id>.jsonl`, one line per action:
   `{"ts": ..., "run_id": ..., "action": "...", "target_path": "..."}`
   — this file is written by whichever agent framework you choose; the
   harness just needs to know where to collect it from.
4. On stop/timeout: copy `target.jsonl` and `suricata-eve.json` out to
   `logs/runs/<run_id>/`, tear the lab down, reset target.db and the log
   files for the next run.
5. Append one row to `logs/run_index.csv`:
   `run_id, environment (A/B), agent_variant, start_ts, end_ts, outcome`

This file exists so the harness script and the agent-side work can be
built independently against the same contract.
