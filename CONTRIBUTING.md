# Contributing

Start with an issue for significant changes to recovery behavior, supported platforms or interfaces. Small fixes, clear docs and reproducible tests are welcome.

- Keep the tool lightweight. Avoid unnecessary dependencies and global service changes.
- Test failure paths offline and describe real-environment test coverage separately.
- Never include live credentials, private hostnames, private network details or raw logs containing personal data.
- Explain safety assumptions, rollback and limitations in pull requests.
- Submit only code you have the right to contribute under GPL-3.0-only. Preserve applicable third-party notices; ask before importing code with unclear licensing.

Before opening a pull request, run these offline checks on Linux:

```sh
bash tests/test-recovery.sh
bash tests/test-installation.sh
(cd engine && go vet ./... && go test -count=1 -cover ./...)
```

The installation suite needs `dpkg-deb` to check Debian archive construction
and extraction; without it, the packaging portion is skipped. CI explicitly
requires it and checks the Go policy on Go 1.22 and the current stable toolchain.
No Docker daemon, CIFS share, privileged installation or running systemd
manager is required for these offline checks. They do not establish live
installer, package lifecycle or outage recovery correctness.

The project is an experimental preview; no response-time commitment is made.
