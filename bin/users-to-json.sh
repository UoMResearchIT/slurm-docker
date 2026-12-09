#!/bin/bash

# Take a CSV file and convert it to JSON. All fields are typed as string,
# which might not be sufficient for LLDAP's user-configs JSON file, which
# may insist on ints for int attributes like uidnumber.
cat "$1" | python -c 'import csv, json, sys; print(json.dumps([dict(r) for r in csv.DictReader(sys.stdin)]))' | jq 'map(.unixshell = "/bin/bash") | map(.homedirectory = "/home/"+.id)[]'
