#!/bin/bash
# one-time setup for lazy-man-machine-otg (macOS)
set -uo pipefail

DIR="$HOME/.local/share/nosleep4u"
HERE="$(cd "$(dirname "$0")" && pwd)"
LOG="$HOME/Library/Logs/nosleep4u.log"

[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 1; }

read -r -p "Stop at what battery %? [35]: " ans
THRESHOLD="${ans:-35}"
case "$THRESHOLD" in
    ''|*[!0-9]*) echo "not a number: $THRESHOLD" >&2; exit 1 ;;
esac
if [ "$THRESHOLD" -lt 1 ] || [ "$THRESHOLD" -gt 100 ]; then
    echo "pick 1-100" >&2
    exit 1
fi

read -r -p "Install 'nosleep4u' command in ~/bin? [Y/n]: " ans
case "${ans:-y}" in
    n|N) INSTALL_CMD=0 ;;
    *) INSTALL_CMD=1 ;;
esac

tmp="$(mktemp)"
printf '%s ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1\n' "$(id -un)" >"$tmp"
if ! /usr/sbin/visudo -cf "$tmp" >/dev/null; then
    rm -f "$tmp"
    echo "sudoers syntax check failed" >&2
    exit 1
fi
sudo /usr/bin/install -m 0440 -o root -g wheel "$tmp" /etc/sudoers.d/nosleep4u || { rm -f "$tmp"; exit 1; }
rm -f "$tmp"

mkdir -p "$DIR" "$(dirname "$LOG")"
cp "$HERE/guard.sh" "$DIR/guard.sh"
chmod 755 "$DIR/guard.sh"
printf 'THRESHOLD=%s\n' "$THRESHOLD" >"$DIR/config"

(crontab -l 2>/dev/null | grep -v 'nosleep4u/guard.sh'
 echo "* * * * * /bin/bash \"$DIR/guard.sh\" >> \"$LOG\" 2>&1") | crontab -

if [ "$INSTALL_CMD" = 1 ]; then
    mkdir -p "$HOME/bin"
    cp "$HERE/nosleep4u" "$HOME/bin/nosleep4u"
    chmod 755 "$HOME/bin/nosleep4u"
    case ":$PATH:" in
        *":$HOME/bin:"*) ;;
        *) echo "note: ~/bin is not in PATH, run ~/bin/nosleep4u or add it" ;;
    esac
fi

echo "done. guard checks every minute and sleeps at ${THRESHOLD}%."
echo "to uninstall later (not a setup step):"
echo "  crontab -l | grep -v 'nosleep4u/guard.sh' | crontab -"
echo "  sudo rm /etc/sudoers.d/nosleep4u"
if [ "$INSTALL_CMD" = 1 ]; then
    echo "you can delete this folder now."
else
    echo "keep this folder, ./nosleep4u runs from here."
fi
