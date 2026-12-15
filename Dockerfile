FROM ubuntu:24.04 AS base

ARG DEBIAN_FRONTEND=noninteractive

RUN yes | unminimize

RUN apt-get update && apt-get install -y \
    man \
    curl \
    less syslog-ng-core \
    mailutils \
    nano pwgen \
    openssh-client \
    openssh-server \
    slurm-client \
    slurm-wlm-doc \
    slurm-wlm-doc \
    sssd-ldap \
    sssd-tools \
    emacs-nox \
    bsdmainutils \
    python3-venv \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY etc/slurm.conf /etc/slurm/
COPY etc/profile_slurm.sh /etc/profile.d/profile_slurm.sh
COPY etc/sssd.conf /etc/sssd/sssd.conf
COPY etc/defaults_sssd /etc/default/sssd
COPY examples /usr/share/slurm-examples
COPY etc/sshd_hostkeys.conf /etc/ssh/sshd_config.d/hostkeys.conf
RUN mkdir /etc/ssh/keys
RUN chmod u=rw,g=,o= /etc/sssd/sssd.conf
RUN useradd -ms /bin/bash user
RUN pam-auth-update --enable mkhomedir

RUN chmod -x /etc/update-motd.d/*

RUN mkdir /scratch
RUN mkdir /scratch/user
RUN chown user:user /scratch/user

RUN ln -fs /usr/share/zoneinfo/Europe/London /etc/localtime

FROM base AS compute
COPY etc/cgroup.conf /etc/slurm/cgroup.conf

RUN apt-get update && apt-get install -y \
    slurmd \
    && rm -rf /var/lib/apt/lists/*
CMD ["/docker-entrypoint-compute.sh"]


FROM base AS login
RUN apt-get update && apt-get install -y \
    rsync \
    feh \
    && rm -rf /var/lib/apt/lists/*
CMD ["/docker-entrypoint-login.sh"]


FROM base AS slurm
RUN apt-get update && apt-get install -y \
    slurmctld \
    slurmdbd \
    mariadb-server \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

COPY etc/slurmdbd.conf /etc/slurm/slurmdbd.conf
RUN chmod 600 /etc/slurm/slurmdbd.conf
RUN chown slurm:slurm /etc/slurm/slurmdbd.conf

RUN mkdir /state
RUN chown slurm:slurm /state

RUN if [ ! -r /var/lib/mysql/mysql ]; then mysql_install_db --user=mysql --ldata=/var/lib/mysql/; fi

CMD ["/docker-entrypoint-slurm.sh"]
