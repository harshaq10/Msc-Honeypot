# Week 1 plan (Tue 10 Nov to Mon 16 Nov 2026): cloud lab, containment, literature

Goal for the week: a sealed three-VM lab on GCP that has PASSED the containment test, plus a first literature table. No attacks, no T-Pot install, no agent yet.

Where to run the scripts: **Google Cloud Shell** (the `>_` button at the top right of the GCP console). It already has gcloud logged in, so you install nothing on your laptop.

## Day 1 (today, about 1.5 hours)

1. Billing: console, Billing, Credits. Write down the credit amount and expiry date in docs/lab-notebook.md. [Certain] The whole plan depends on the expiry date being after your demo.
2. Billing: Budgets and alerts. Create a budget for the credit amount with alerts at 50%, 75% and 90%.
3. Create a new project called `honeypot-msc` and link the billing account. Keep this project for the lab only.
4. Email your supervisor (docs/supervisor-email.md, already updated for the cloud lab). Ethics approval is the item that can block you.
5. Commit docs/preregistration.md to Git with today's date.
6. LLM check: send one harmless security-lab prompt through the API you plan to use. If it refuses, note it now and plan a local open-weight fallback.

## Day 1 to 2 (about 1.5 hours): build the lab

In Cloud Shell:

```bash
# get the project folder in (zip upload via the Cloud Shell menu, or git clone your private repo)
cd honeypot-project/gcp
gcloud config set project YOUR_PROJECT_ID

DRY_RUN=1 bash 01-create-network.sh     # read the commands first, nothing is created
bash 01-create-network.sh
bash 02-create-vms.sh
bash 03-lockdown.sh
bash 05-containment-test.sh
```

The last line must be `ALL CHECKS PASSED`. If anything says FAIL or ERROR, stop and send me the output.

If the very first `gcloud compute ssh` asks to create an SSH key, accept the defaults.

## Day 2 to 3 (about 1 hour): prove the test can fail

A test that cannot fail proves nothing.

1. Run `bash 04-unlock.sh`, then `bash 05-containment-test.sh`. It MUST fail now (internet is open). 
2. Run `bash 03-lockdown.sh`, then the test again. It must pass.
3. Save both outputs in docs/lab-notebook.md. This pair of results is the evidence for your containment claim in the method chapter.

## Day 3 to 7 (about 8 hours): literature

- Collect 15 papers. Search terms: "high-interaction honeypot", "honeytoken detection", "deception telemetry", "LLM agent honeypot", "autonomous penetration testing agent", "MITRE Engage", "T-Pot".
- For each paper write 3 lines: what they built, what they measured, what is missing.
- Pick the 3 closest papers to your design and write one sentence each on what they do not do. That is your gap statement.
- Set up Zotero with Harvard (Cite Them Right) style.

## Cost control

- When you stop for the day: `bash 06-power-and-teardown.sh stop`
- Next session: `bash 06-power-and-teardown.sh start`, wait a minute.
- Check `bash 06-power-and-teardown.sh status` before you close the tab.

## End of week

- [ ] Containment test passed (and failed correctly when unlocked), outputs saved
- [ ] Budget alert set, credit expiry noted
- [ ] Supervisor emailed, ethics question raised
- [ ] 15 papers with 3-line notes, gap statement draft
- [ ] Repo pushed to a private GitHub repository
- [ ] Short progress note sent to supervisor

## Not this week

Suricata, T-Pot install, Juice Shop, traps, the agent. Those are Weeks 2 to 4. When they need packages, use 04-unlock.sh, install, then 03-lockdown.sh and the containment test again.
