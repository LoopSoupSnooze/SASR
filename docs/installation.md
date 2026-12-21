# Installation (manual, preview)

Prerequisites: Linux with systemd, Bash, Docker, util-linux findmnt, GNU coreutils timeout, awk, and an existing working CIFS/automount bind-mounted at the same path in a single container. Use a noncritical test instance first. Back up the service and Compose configuration. Review all source and unit files before installing; the supervisor runs with root privileges.

From the repository root:

```sh
bash -n scripts/sasr-cifs-recovery
bash tests/test-recovery.sh
findmnt -M /data -t cifs
sudo install -d -m 0755 /etc/sasr
sudo install -m 0755 scripts/sasr-cifs-recovery /usr/local/sbin/sasr-cifs-recovery
sudo install -m 0600 examples/jellyfin/sasr.env.example /etc/sasr/jellyfin.env
sudoedit /etc/sasr/jellyfin.env
sudo install -m 0644 systemd/sasr-jellyfin.service systemd/sasr-jellyfin.timer /etc/systemd/system/
sudo systemctl daemon-reload
```

Do not overwrite an existing configuration or enabled supervisor; inspect first. Configure the exact source. Disable any previous recovery timer for this container and stop its in-progress unit. Check real storage access and reconcile the live Docker settings with the source Compose file before recreating anything. Change the supervised service's Compose restart policy to `restart: "no"` (not other containers); follow your reviewed deployment workflow while the NAS is mounted. Confirm with `docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' jellyfin`.

Enable only after reviewing the configuration, verifying the container and storage, and ensuring no other supervisor conflicts:

```sh
sudo systemctl enable --now sasr-jellyfin.timer
sudo systemctl start sasr-jellyfin.service
journalctl -u sasr-jellyfin.service -n 30 --no-pager
systemctl list-timers sasr-jellyfin.timer
```

## Maintenance and rollback

```sh
sudo systemctl disable --now sasr-jellyfin.timer
sudo systemctl stop sasr-jellyfin.service
docker stop jellyfin
```

Resume after verifying storage: enable the timer and start the service. To roll back, keep SASR disabled and stopped, verify the NAS, restore the earlier Compose restart policy and deploy it. Remove only the SASR-specific files when no longer needed and run daemon-reload. Do not remove the NAS share or application data. If using the previous locally installed prototype, coordinate disabling its timer as well.

A oneshot unit reporting inactive after success is normal. See [troubleshooting](troubleshooting.md).
