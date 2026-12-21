# Managed installation (unreleased development preview)

This is a new optional single-container management layer, not a replacement for
an existing v0.1.0 deployment until tested. Use a disposable instance. Review
the code before running anything as root. Docker, systemd, Bash, util-linux,
coreutils, awk and preconfigured CIFS storage are required. The container must
already exist, bind the same absolute path on host and guest, and have Docker's
restart policy set to `no`. Avoid simultaneous supervisors for the same target.

From a reviewed checkout:

```sh
bash tests/test-recovery.sh
bash tests/test-installation.sh
sudo bash scripts/install.sh
sudo sasr configure --container sasr-lab --mount /data --source //nas.invalid/share
sudo sasr doctor
sudo sasr resume
sudo sasr status
journalctl -u sasr-managed.service -n 30 --no-pager
```

Replace the example source with the exact real CIFS source. Installation copies
files only and refuses existing managed installation paths. Configuration is
root-owned, mode 0600 at /etc/sasr/managed.env; existing config is preserved.
The CLI accepts simple paths and sources without whitespace. A successful doctor
check does not establish network reliability or detect competing supervisors.
The storage read may trigger an existing automount; it changes no service
configuration. The service checks on boot and approximately every 60 seconds
after the prior check exits.

## Maintenance and removal

```sh
sudo sasr pause
# Stop the target separately if desired.
sudo sasr resume
# Or remove the manual management installation:
sudo bash scripts/uninstall.sh
```

Uninstall stops and disables only the managed recovery units. It retains the
configuration, existing container, mount, application data and restart policy.
If reinstalling, reuse the preserved config and run doctor; do not call
configure again unless the old configuration has been intentionally removed.
For package installation/removal see [packaging](packaging.md).
If installation fails partway, inspect the reported paths and remove only files
confirmed to belong to that failed attempt before retrying. Never remove an
existing legacy supervisor or change the target's restart policy blindly.

## Validation

Offline staging, syntax checks, CLI smoke checks and Debian archive construction
have passed. Actual systemd installation, activation, removal and upgrade
on a disposable host remain unvalidated for this management layer. The 16 mock
recovery checks still pass; the published preview's live pilot is documented
separately in [validation](validation.md).
