#!/bin/bash

set -e

/docker-entrypoint-common.sh

unset LLDAP_DEFAULT_AUTH_TOKEN

touch /var/log/slurm/accounting.log
chown slurm:slurm /var/log/slurm/accounting.log
chmod a+r /var/log/slurm/accounting.log

service mariadb start

mariadb <<EOF
grant all on *.* to slurm@localhost identified via unix_socket;
EOF

service slurmdbd start

nodesfile=/etc/slurm/nodes/nodes.conf
echo "Waiting for $nodesfile to be created"

while [ ! -f "$nodesfile" ]; do
    sleep 1
done

service slurmctld start

while [ ! -r "/var/log/syslog" ]; do
    sleep 1
done

tail -f -n 10000 /var/log/syslog
