#!/bin/sh
mkdir -p /tmp/glue_proxy
D=/opt/ispsystem/license/tmp/relays/relay.pl
start() {
  rm -f /tmp/glue_proxy/$1.sock
  perl $D /tmp/glue_proxy/$1.sock $2 $3 $4 >/dev/null 2>&1 &
}
start up 172.18.0.8 3200 ""
start updv3 172.18.0.8 3200 ""
start vault 172.18.0.37 1500 /vault/v4
