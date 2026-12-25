#!/bin/bash
# runs from cron every minute; clears disablesleep once battery <= threshold
set -uo pipefail

DIR="$HOME/.local/share/nosleep4u"
. "$DIR/config"

pct="$(pmset -g batt | awk 'match($0, /[0-9]+%/) { print substr($0, RSTART, RLENGTH - 1); exit }')"
[ -n "$pct" ] || exit 0
[ "$pct" -le "$THRESHOLD" ] || exit 0

dis="$(pmset -g | awk '$1 == "SleepDisabled" { print $2; exit }')"
[ "${dis:-0}" = "1" ] || exit 0

if sudo -n /usr/bin/pmset -a disablesleep 0; then
    printf 'He who locked the Hormuz\n' >"$DIR/he_who_locked_the_hormuz.txt"
fi
