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
