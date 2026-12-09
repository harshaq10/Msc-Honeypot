# Suricata config note

We use the official `jasonish/suricata` image with its default suricata.yaml,
overriding only:
- HOME_NET to the docker-compose subnet
- rule-files to include local.rules
- eve-log output path to the shared logs volume (JSON, so it's easy to merge
  with the app's own JSONL log for analysis)

This is set via environment/volume mounts in docker-compose.yml rather than
hand-editing the full suricata.yaml, to keep the config diffable and small.
