# Contributing

Start with an issue for significant changes to recovery behavior, supported platforms or interfaces. Small fixes, clear docs and reproducible tests are welcome.

- Keep the tool lightweight. Avoid unnecessary dependencies and global service changes.
- Test failure paths offline and describe real-environment test coverage separately.
- Never include live credentials, private hostnames, private network details or raw logs containing personal data.
- Explain safety assumptions, rollback and limitations in pull requests.
- Submit only code you have the right to contribute under GPL-3.0-only. Preserve applicable third-party notices; ask before importing code with unclear licensing.

Run `bash -n scripts/sasr-cifs-recovery` and `bash tests/test-recovery.sh` before opening a pull request. The project is an experimental preview; no response-time commitment is made.
