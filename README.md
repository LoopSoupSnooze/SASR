# SASR — Storage-Aware Service Recovery

A lightweight, dependency-aware recovery tool for storage-backed services.

**v0.1.0 preview · Linux · GPL-3.0-only**

SASR addresses a common failure mode: a service starts while its remote storage is missing, or continues to use an obsolete bind mount after storage returns. The first reference implementation supervises a single existing Docker container using Linux CIFS and a systemd timer. It is intended for controlled homelab experimentation, not production-critical use.

## How it works

1. Inspect the configured container and its storage mount.
2. Stop a running container if its expected CIFS mount is absent or wrong.
3. Probe the host mount and verify its exact source and filesystem type, plus the container's configured bind mount, before starting a stopped container.
4. If the existing correct mount is temporarily unavailable, wait for recovery instead of repeatedly restarting.
5. Compare host and container device identifiers; attempt a restart if they differ only after validating the configured bind.
6. Log unhealthy Docker health checks rather than blindly restarting during an application migration.

## Get started

For the published preview, read [installation](docs/installation.md) and [configuration](docs/configuration.md) before enabling the timer. A Jellyfin example is included in [examples/jellyfin](examples/jellyfin/). No existing service or mount configuration is altered automatically. Do not run this against a production-critical system without testing and backups.

## Status

The original prototype was exercised on a Linux VM running Jellyfin over CIFS: deliberate container stop, maintenance pause/resume, absent share start guard, restored share, SMB interruption with no unnecessary restart, and guest reboot passed. This repository packages an adapted version with explicit configuration and an additional restart-policy guard. The first repository build was piloted on a disposable read-only container and reproduced an incorrect-bind startup bug. A preflight guard and regression tests address it; live revalidation passed, including refusal of a wrong configured bind, recovery of the correct container, temporary systemd timer scheduling, and maintenance pause/resume. The 16 offline checks are mocked; the live pilot is limited to the documented Linux/Docker/CIFS setup. Patched-build cold boot, real NAS outages and broader failure coverage remain pending. See [validation](docs/validation.md) and [limitations](docs/architecture.md).

## Development

Run the offline mock suite from the repository root: `bash tests/test-recovery.sh`.

SASR aims to stay accessible, lightweight, self-hostable and extensible. Future work is listed in [ROADMAP.md](ROADMAP.md); The unreleased branch adds an opt-in [managed CLI and installer](docs/managed-installation.md), a local [Debian packaging baseline](docs/packaging.md), and an isolated [Go policy scaffold](engine/README.md). These are not yet live-validated release features. Windows support and a hosted APT repository are not implemented. Contributions and issue reports are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

GNU General Public License v3.0 only (SPDX: GPL-3.0-only). See [LICENSE](LICENSE).
