# lazy-man-machine-otg

macOS only.

Mac sleeps when you close the lid -> network cuts out. This keeps it awake with the lid closed until the battery hits a % you pick, then lets it sleep again.

## Use

```bash
chmod +x nosleep4u.sh
./nosleep4u.sh
```

It asks what battery % to stop at, sets up a passwordless sudo rule for `pmset -a disablesleep 0/1`, installs a once-a-minute cron guard, and optionally puts a `nosleep4u` command in `~/bin`:

- `nosleep4u` or `nosleep4u on` — keep awake (lid closed too)
- `nosleep4u off` — allow sleep
- `nosleep4u status` — show current state

When the battery hits your %, the guard allows sleep again and writes something. It stays installed, so it works every time you turn `nosleep4u` on. Setup script can be deleted after running once.

## Uninstall

```bash
crontab -l | grep -v 'nosleep4u/guard.sh' | crontab -
sudo rm /etc/sudoers.d/nosleep4u
rm -rf ~/.local/share/nosleep4u ~/bin/nosleep4u
```
