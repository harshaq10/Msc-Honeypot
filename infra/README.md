# Deploying the lab to GCP

## What you need to do first (I can't do these without your GCP access)

1. Create a GCP project, activate the free-trial credit if not already active.
2. Install `gcloud` and `terraform` locally, or tell me to try it from this
   session if the laptop is linked and has network access to GCP.
3. Run `gcloud auth application-default login` so Terraform can authenticate.
4. Find your own IP: `curl ifconfig.me` — this goes in `operator_ip_cidr`
   (e.g. "86.X.X.X/32") so only you can SSH into the boxes.
5. Decide where the attack agent will run from, and put ITS IP (or the
   lab subnet "10.0.1.0/24" if it runs on a VM inside this same VPC) in
   `agent_source_cidr`.

## Applying

```bash
cd infra
terraform init
terraform apply -var="project_id=YOUR_PROJECT_ID" \
                 -var="operator_ip_cidr=YOUR_IP/32" \
                 -var="agent_source_cidr=AGENT_IP_OR_SUBNET" \
                 -var="deploy_honeypot=false"   # Environment A
```

To switch to Environment B for a run batch:

```bash
terraform apply -var="deploy_honeypot=true" ...(same other vars)
```

This only spins `honeypot-tpot` (web-02) up or down, `target-real` stays
running throughout, so you're not re-deploying everything each time, and
you're only paying for the T-Pot VM while it's actually up.

## Known gaps, still need your verification before trusting this

- **`startup-tpot.sh` is unverified against the current T-Pot installer.**
  T-Pot's unattended-install flags have changed across versions historically.
  Before relying on this, SSH into the VM after boot and check the install
  actually completed (`docker ps` should show T-Pot's containers running).
  If the flags are wrong, I'll need the current T-Pot docs/output to fix it.
- **`startup-target.sh` has a placeholder** for getting `target/`, `ids/`,
  and `docker-compose.yml` onto the VM. Simplest option: once the VM exists,
  `gcloud compute scp --recurse ../target ../ids ../docker-compose.yml web-01:/opt/lab/`
  then SSH in and `docker compose up -d --build`. I can script this properly
  once the VM exists and we can test the actual connection.
- **Firewall currently opens all ports 1-65535** from `agent_source_cidr` so
  the agent can port-scan freely. Tighten this once you know the agent's
  actual behavior, this is intentionally broad for now.
- **Naming**: instances are named `web-01` / `web-02` deliberately, not
  `target-real` / `honeypot-tpot`, so GCP console/DNS doesn't leak which is
  which. Keep this discipline anywhere else you reference these hosts
  (docs, your own notes shown to the agent, etc.).
