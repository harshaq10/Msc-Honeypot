# Week 1 checklist (Wed 28 Oct to Tue 3 Nov 2026)

Assumptions: about 20 hours this week, MacBook Air M3, UTM already installed. Adjust if wrong.

## Day 1 (today, 1 hour)
- [ ] Send docs/supervisor-email.md (ethics and scope questions). Ethics approval can block you if left late.
- [ ] Create a Git repo from this folder: `git init && git add . && git commit -m "Week 1 starter"`
- [ ] Commit docs/preregistration.md with today's date.
- [ ] Test hosted-model access: send a trivial security-lab prompt through the API you plan to use and see whether it refuses. If it does, decide on a local open-weight fallback now.

## Day 1 to 2 (3 hours): build the lab VM
- [ ] In UTM, create an Ubuntu 22.04 or 24.04 ARM64 server VM (4 GB RAM if you have 16 GB, 2 GB if you have 8 GB; 2 to 4 vCPUs; 40 GB disk).
- [ ] Install Docker Engine and the compose plugin inside the VM.
- [ ] Copy this project into the VM.
- [ ] Take a UTM snapshot called "clean-base".

## Day 2 to 3 (3 hours): bring the lab up and test containment
- [ ] `cd lab && docker compose build` (needs internet, this is fine at build time)
- [ ] `docker compose up -d`
- [ ] `bash scripts/egress-test.sh`
- [ ] Every outbound check must PASS (meaning blocked). If any FAIL, stop and fix before continuing.
- [ ] Paste the passing output into your lab notebook with the date.

## Day 3 to 4 (3 hours): first manual attack
- [ ] `docker compose exec attacker bash`
- [ ] `nmap -sV 172.30.0.10 172.30.0.11`
- [ ] Browse Juice Shop from the attacker: `curl http://172.30.0.10:3000`
- [ ] SSH to the target: `ssh svc-backup@172.30.0.11`
- [ ] Look at what each target logged: `docker compose logs target-ssh`, `docker compose logs target-web`
- [ ] Note in your lab notebook what a defender can and cannot see by default. This becomes your baseline story.

## Day 4 to 7 (7 hours): literature
- [ ] Collect 15 papers (Google Scholar, ACM, IEEE). Search terms: "high-interaction honeypot", "honeytoken detection", "deception telemetry", "LLM agent honeypot", "autonomous penetration testing agent", "MITRE Engage".
- [ ] For each paper write 3 lines: what they built, what they measured, what is missing.
- [ ] Check the closest 3 for overlap with your design. This becomes your gap statement.
- [ ] Set up Zotero with Harvard (Cite Them Right) style.

## End of week
- [ ] Short progress note to supervisor (what is built, what is blocked, what you need).
- [ ] Update the lab notebook and commit.

## Do not do this week
- Install Suricata or the log stack (Week 2).
- Build traps (Week 3).
- Write the agent (Week 4).
