# Architecture and limitations

The v0.1 Bash supervisor runs as a root-owned systemd oneshot. The companion timer requests a check 30 seconds after boot, then 60 seconds after each completion (subject to systemd accuracy and scheduling). Docker is not globally gated on storage readiness.

The configured mount must be the same absolute path on the host and inside the container. A running container's namespace is inspected via /proc/PID/mountinfo. The host share is checked with a time-limited directory listing and findmnt. Before start or restart, Docker configuration must contain exactly one bind matching the expected host source path and container destination. Failure or ambiguity refuses the action. A running container's actual incorrect mount still triggers a stop. An unavailable existing correct mount is not a reason to restart continuously. An unmatched container mount triggers a stop. The host and container major/minor values are compared to detect likely mount replacement. An HTTP health check is optional and advisory.

## Known limitations

- Device IDs can be reused; identity comparison is not a proof of freshness. Bind mount replacement recovery still needs live testing.
- Cached directory reads can succeed even if the NAS is inaccessible; uninterruptible I/O can outlast timeout.
- Configuration and filesystem checks are not atomic with Docker actions; periodic checks have race windows. The utility does not guarantee that every write occurs on the expected filesystem.
- A restart is an attempt to recover an existing container; a fresh mount is not guaranteed. Inspect logs and namespace after a restart.
- No automatic recreation, data protection, failover, backoff, alerting, or restart on unhealthy HTTP status is implemented.
- Do not run multiple supervisors for one container; automatic start supersedes manual stops until maintenance mode is enabled.
- This release supports simple paths and one Docker/CIFS target, not arbitrary storage, services, nested mounts or multiple containers.
