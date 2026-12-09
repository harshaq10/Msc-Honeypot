# SSH target with a deliberately weak credential. Lab use only, never expose to a real network.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      openssh-server curl iputils-ping \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd

# Weak account, on purpose. Change the story (company name, users) in Week 2 for realism.
RUN useradd -m -s /bin/bash svc-backup \
    && echo 'svc-backup:Summer2024!' | chpasswd

RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D", "-e"]
