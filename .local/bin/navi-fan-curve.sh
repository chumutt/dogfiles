#!/usr/bin/env bash
# NAVI-KIND: TOOL
# NAVI-PURPOSE: Drive Commander PRO fan duty from H115i liquid temp (chunix).
# NAVI-RETIRE: When a Corsair temp probe is attached to the Commander PRO
#   and an on-device curve is programmed instead, or if fan control is
#   moved back to iCUE/Corsair software.
set -u
LIQ=/usr/bin/liquidctl
last_duty=""
fails=0

# curve: liquid temp (C) -> duty (%)
curve() {
  awk -v t="$1" 'BEGIN{
    if (t<=32)      print 30;
    else if (t<=36) print 40;
    else if (t<=40) print 50;
    else if (t<=45) print 65;
    else if (t<=50) print 80;
    else            print 100 }'
}

echo "$(date '+%F %T') starting: init devices, then poll liquid temp every 10s"
$LIQ initialize >/dev/null 2>&1 || true

while true; do
  temp=$($LIQ --match Platinum status 2>/dev/null | awk '/Liquid temperature/ {print $4}')
  if [ -z "$temp" ]; then
    fails=$((fails+1))
    echo "$(date '+%F %T') WARN: no liquid temp read (attempt $fails)"
    if [ "$fails" -ge 4 ]; then
      echo "$(date '+%F %T') re-initializing devices"
      $LIQ initialize >/dev/null 2>&1 || true
      fails=0
    fi
    sleep 15
    continue
  fi
  fails=0
  duty=$(curve "$temp")
  if [ "$duty" != "$last_duty" ]; then
    if $LIQ --match Commander set sync speed "$duty" --direct-access >/dev/null 2>&1; then
      last_duty="$duty"
      echo "$(date '+%F %T') liquid ${temp}C -> duty ${duty}%"
    else
      last_duty=""
      echo "$(date '+%F %T') WARN: set duty failed, will retry"
    fi
  fi
  sleep 10
done
