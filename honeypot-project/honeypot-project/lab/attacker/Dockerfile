# Attacker workstation for manual testing in Weeks 1-3.
# Tools are installed at BUILD time (build has internet). At run time the container is on
# the internal lab network only, so it cannot reach anything outside the lab.
FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      nmap curl netcat-openbsd hydra sqlmap python3 python3-pip openssh-client iputils-ping dnsutils \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root
