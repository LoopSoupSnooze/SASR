# Debian packaging baseline (unreleased)

The development builder creates a local architecture-independent Debian archive.
This is not an official Debian package or hosted APT repository. No network
downloads or privileged actions occur during the build. Requires dpkg-deb
with --root-owner-group support plus Bash and standard core utilities.

```sh
bash scripts/build-deb.sh ./dist
dpkg-deb --info ./dist/sasr-recovery_0.1.1~dev1_all.deb
dpkg-deb --contents ./dist/sasr-recovery_0.1.1~dev1_all.deb
```

On a disposable Debian-compatible system only, after reviewing the package:

```sh
sudo apt install ./dist/sasr-recovery_0.1.1~dev1_all.deb
sudo sasr configure --container sasr-lab --mount /data --source //nas.invalid/share
sudo sasr doctor
sudo sasr resume
sudo sasr pause
sudo apt remove sasr-recovery
```

Use a real CIFS source, not the placeholder. Never run alongside a manual
installation of the managed CLI. Avoid upgrading while the supervisor is active:
pause first, review the new code and resume after validation. The package
does not enable recovery on install. Removal retains operator-created
configuration and workload data even on purge. Package maintainer contact is
a placeholder and must be replaced before distribution. Dependency compatibility,
live install/remove/upgrade, Debian policy checks, signed repository metadata,
release automation and Windows distribution are future work.
