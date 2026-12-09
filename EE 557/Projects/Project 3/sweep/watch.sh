#!/usr/bin/env bash
# usage: watch.sh <phase>  — exits with a status line when the phase is DONE, CRASHED, STALLED or DIED.
P=$1; LOG=gem5/configs/ee557/project3/sweep/log_$P.txt
last=""; same=0
while true; do
  out=$(timeout 25 ssh -o ConnectTimeout=8 -o BatchMode=yes ee-557-linux-vm "echo LAST=\$(tail -1 ~/$LOG 2>/dev/null); echo TB=\$(grep -c Traceback ~/$LOG 2>/dev/null || true); echo ALIVE=\$(pgrep -fc 'vm_sweep[.]py designs_$P[.]' || true)" < /dev/null 2>/dev/null)
  if ! echo "$out" | grep -q '^ALIVE='; then same=$((same+1)); [ $same -ge 10 ] && { echo "STALLED: VM unreachable ~5min"; exit 3; }; sleep 30; continue; fi
  line=$(echo "$out" | sed -n 's/^LAST=//p'); tb=$(echo "$out" | sed -n 's/^TB=//p'); alive=$(echo "$out" | sed -n 's/^ALIVE=//p')
  if echo "$line" | grep -q '^DONE'; then echo "DONE: $P"; exit 0; fi
  if [ "${tb:-0}" != "0" ]; then echo "CRASHED: runner traceback in log_$P"; exit 1; fi
  if [ "${alive:-0}" = "0" ]; then echo "DIED: runner not running and no DONE (last: $line)"; exit 2; fi
  if [ "$line" = "$last" ]; then same=$((same+1)); else same=0; last=$line; fi
  [ $same -ge 10 ] && { echo "STALLED: no progress for ~5 min (last: $line)"; exit 3; }
  sleep 30
done
