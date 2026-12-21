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

The preflight fix requires exactly one expected bind before starting or restarting. Tests cover incorrect, absent, ambiguous and unreadable configured binds and a restart with incorrect configuration. Live regression and timer validation of the patched build remain pending. No real storage was unmounted for this pilot.
