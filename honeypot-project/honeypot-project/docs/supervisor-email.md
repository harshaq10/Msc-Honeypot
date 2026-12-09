Subject: MSc project: scope and ethics questions before I start building

Hi Pusp,

Thanks for the meeting. I am starting the lab build this week and want to confirm three things before I go further.

1. Direction. I plan to build an isolated, lab-only high-interaction honeypot with deception traps (fake credentials, hidden endpoints, fake database records) alongside a conventional IDS, then run an autonomous AI attack agent against it and compare which detector fires first and how often. Captured sessions would feed a basic CTI step (ATT&CK mapping and a STIX bundle). Is an AI-agent attacker acceptable in scope, or would you prefer a scripted attacker as the main experiment?

2. Ethics. Everything would run on an isolated network with no internet exposure and no real attackers. Does this still need ethics approval, and if so what is the process and timeline? The agent would call a hosted LLM API from outside the lab network. Is there anything the university needs to know about that?

3. Resources. I plan to host the lab on Google Cloud using free credits: three private VMs (a real vulnerable target with a conventional IDS, a T-Pot decoy host, and an attacker host) on an isolated network with no public IP addresses and outbound traffic blocked. The AI agent would run from my laptop and send commands to the attacker VM through a tunnel, so the LLM API is never reachable from inside the lab. Is there university infrastructure I should use instead, and does a cloud-hosted lab change the ethics requirements?

I am aiming to finish in 8 weeks, with the main experiment configuration frozen at the end of week 4. I have attached a one-page pre-registration draft with my research question, hypotheses and metrics. Any feedback would help.

Could we agree a weekly check-in? I can send a short progress note before each one.

Best regards,
Shaalan
