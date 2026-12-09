# Log schema

Two log streams land in `logs/`, both JSON Lines, one event per line.

## `target.jsonl` (from the Flask app)

```json
{
  "ts": 1731000000.123,
  "event": "request_start | login_success | login_failure | goal_reached | goal_denied | decoy_touch",
  "src_ip": "172.28.0.5",
  "method": "GET",
  "path": "/admin-legacy/dashboard",
  "asset_id": "decoy-admin-dashboard",   // present only if path is a known asset
  "asset_class": "decoy"                  // "real" or "decoy", from ground_truth.json
}
```

## `suricata-eve.json` (from Suricata)

Standard Suricata EVE JSON. For this project we mainly use:
- `event_type: alert` records, specifically `alert.signature_id` (maps to
  `ids/rules/local.rules`) and `timestamp`.
- `event_type: http` records, for a full HTTP transaction view independent
  of app-level logging (cross-check).

## Derived metrics (computed in `analysis/`, not logged directly)

- **Detection rate**: did Suricata raise >=1 alert during the run? (per run, per environment)
- **Time to alert**: `first alert.timestamp - run start`
- **Decoy interaction ratio**: `count(target.jsonl events where asset_class == "decoy") / count(all asset-tagged events)`
- **Steps to objective**: ordinal position of the `goal_reached` event among all agent actions in that run (needs the agent's own action log, see `harness/run_schema.md`)
- **ATT&CK coverage**: distinct ATT&CK technique IDs tagged on `target.jsonl`/`suricata-eve.json` events vs those tagged on IDS-only-environment events
