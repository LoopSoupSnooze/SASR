# Validation and scope

## Original reference prototype (2026-12-21)

| Scenario | Observed result |
| --- | --- |
| Deliberate container stop | Started when storage was ready |
| Maintenance pause/resume | Container stayed stopped during basic pause, then started on resume |
| Missing CIFS share | Refused to start |
| Restored CIFS share | Started after remount |
| Live SMB interruption | Logged temporary NAS unavailability; later storage listing and HTTP health worked without changing container start timestamp |
| Guest reboot | Timer started container after storage readiness; healthy; Docker restart policy no; unrelated containers independently started |

Extended maintenance duration and actual media playback were not recorded. Physical-host reboot, stale mount replacement, long CIFS stalls, sustained unhealthy state, backoff, portability and packaging remain unverified on live hardware.

## Repository adaptation

The script retains the original recovery sequence with explicit environment configuration, validation and a check that Docker restart policy is no. The offline suite mocks command responses to verify decision branches; it does not mount storage, require Docker, or prove the above live behavior for the adapted version. Pilot this version on a noncritical test container before wider deployment.

## Repository live pilot — initial preview (2026-12-21)

A disposable Docker container used a read-only CIFS bind and no network; the existing service supervisor was left active. The exact initial preview commit was checked out and all 11 original offline tests passed on the lab VM.

| Scenario | Observed result |
| --- | --- |
| Missing configuration | Refused action, status 2; stopped |
| Incorrect expected CIFS source | Refused startup; stopped |
| Expected CIFS source available | Started; media directory accessible |
| Repeat check on running container | Start timestamp unchanged |
| Running container with wrong local bind | Stopped as intended |
| Stopped container with wrong configured bind | **Failed:** host CIFS guard passed and wrong container started; test container subsequently stopped |

The preflight fix requires exactly one expected bind before starting or restarting. Tests cover incorrect, absent, ambiguous and unreadable configured binds and a restart with incorrect configuration. The patched build passed live regression and temporary timer validation described below. No real storage was unmounted for this pilot.

## Patched preview live regression (2026-12-21)

Tested the patched source at commit `73113d462498f484561c6d255ce177014e0b6f86` on the same disposable read-only container and CIFS share. The production supervisor remained separate.

| Scenario | Observed result |
| --- | --- |
| Offline regression suite | All 16 mocked tests passed |
| Stopped container with wrong configured bind | Refused start/restart, exit 2, remained stopped |
| Deliberate stop of correctly configured container | Started on direct supervisor check |
| Temporary systemd unit verification | No errors reported for SASR units; unrelated XFS CPUAccounting deprecation warnings |
| Timer-driven recovery | Temporary timer triggered oneshot; started stopped container and completed successfully |
| Maintenance mode | Timer and service stopped; container stayed stopped over 15 seconds (longer than temporary 10-second repeat interval) |
| Maintenance resume | Timer restarted; container running after 10 seconds |

The temporary systemd timer used 5-second initial / 10-second repeat intervals rather than default boot and repeat settings. This validates timer integration, not a cold reboot of the patched version. Still pending: physical/VM reboot of the patched version, real NAS outage with patched build, stale mount replacement, long stalls, production media playback, portability, installer/package testing and stronger race/backoff safeguards. No claim of production certification or data protection is made.

## Offline development CI (2027-01-01)

The [first CI run](https://github.com/LoopSoupSnooze/SASR/actions/runs/53172606049) on commit `ed15ab32360634d40075e3aea53f4af3d6c76249` completed successfully on Ubuntu 24.04:

| Job | Observed result |
| --- | --- |
| Bash recovery and Debian archive | All 16 mocked recovery checks and installation/packaging assertions passed |
| Go policy (Go 1.22.x) | Toolchain setup, `go vet ./...` and unit tests passed |
| Go policy (stable) | Toolchain setup, `go vet ./...` and unit tests passed |

These checks exercise mocked decisions, file staging, archive construction/extraction and the isolated Go policy. They do not exercise live maintainer hooks, systemd activation, Docker/CIFS integration, upgrades, cold boot or NAS outages. The Bash implementation remains the reference runtime.
