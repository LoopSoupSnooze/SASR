# Configuration

Copy the example into /etc/sasr/jellyfin.env with root-only write access (0600 recommended). This is a systemd EnvironmentFile, not a script. Do not put NAS credentials into it.

| Variable | Default | Meaning |
| --- | --- | --- |
| SASR_CONTAINER | jellyfin | Existing Docker container name; restart policy must be no |
| SASR_MOUNT | /data | Absolute host and container mount path; the example unit assumes data.automount |
| SASR_EXPECTED_SOURCE | none | Exact CIFS source as reported by findmnt, required |

The example uses a reserved .invalid domain. Replace it with the actual source shown by `findmnt -M /data -t cifs -o SOURCE,FSTYPE,MAJ:MIN`. Avoid paths or sources containing whitespace/backslashes; mountinfo escaping is not supported by this preview. Adjust the systemd unit dependency if using a different automount. Never expose passwords or private hostnames in bug reports.

The host mount and container must already be provisioned. SASR does not create them, modify /etc/fstab, or change Docker configuration. The operator is responsible for mount authorization, permissions and keeping credentials private.
