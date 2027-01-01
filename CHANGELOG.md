# Changelog

## Unreleased — 0.1.1 development
- Add CI for offline recovery, Debian archive checks, and Go policy validation; extend archive assertions.
- Add opt-in managed CLI, manual install/uninstall and offline staging checks.
- Add local Debian archive builder; no automatic enablement or hosted repository.
- Begin isolated Go decision policy; CI vet and unit tests pass on Go 1.22 and stable; adapter tests and actual installation lifecycle remain pending.

## 0.1.0 — experimental preview
- Publish Linux/Docker/CIFS recovery reference based on the original tested Jellyfin prototype.
- Introduce explicit environment configuration and restart-policy guard.
- Include systemd example, maintenance and troubleshooting docs, and offline mock tests.
- Document untested failure cases and planned generalized engine.
- During live preview testing, a stopped container with an incorrect configured bind could start against a healthy host share. Require an exact bind type/source/destination match before start and restart; add regression coverage. Live regression and temporary timer/maintenance tests passed on the patched preview; see docs/validation.md. This is not a production-certified release.
