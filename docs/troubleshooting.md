# Troubleshooting

| Symptom | Check |
| --- | --- |
| Missing configuration | Check the root-owned EnvironmentFile and exact share source |
| Restart policy must be no | Review and reconcile the authoritative Compose service before enabling |
| NAS unavailable | Check NAS connectivity, automount and real storage access; do not force app startup |
| Expected CIFS share is not mounted | Inspect findmnt and compare exact source |
| Incorrect container storage mount | Inspect the container namespace and verify its intended bind mount |
| Incorrect configured container bind mount / cannot inspect | Review Docker inspect .Mounts: exactly one bind from the expected host path to the matching container path is required before start or restart. Named volumes and alternate source paths are not supported. |
| Storage mount changed | Verify the new mount is actually visible inside the container; stop supervisor if repeatedly restarting |
| Unhealthy | Inspect application logs and health endpoint; do not automatically restart during migrations |
| Container does not exist | Review configuration and restore the container manually |

Use `journalctl -u sasr-jellyfin.service`, `systemctl list-timers sasr-jellyfin.timer`, and `findmnt -M /data`. Pause the timer and service before maintenance. Keep private addresses, mount credentials and account details out of public reports.
