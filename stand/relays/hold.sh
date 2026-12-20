#!/bin/sh
# держит реле, перезапуская упавшие
UP=172.18.0.8
VAULT=172.18.0.37
R=/opt/ispsystem/license/tmp/relays/relay.pl
run() {
  while :; do
    rm -f /tmp/glue_proxy/$1.sock
    perl $R /tmp/glue_proxy/$1.sock $2 $3 $4
    sleep 2
  done
}
run up $UP 3200 &
run updv3 $UP 3200 &
run vault $VAULT 1500 /vault/v4 &
wait
