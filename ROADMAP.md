# Roadmap

## v0.1 preview
- Bash reference for one Linux/Docker/CIFS workload.
- Configurable target and guarded installation, offline mock checks, documented maintenance and limits.
- Live pilot of repository adaptation and broader controlled fault testing.

## Unreleased development
- Managed CLI, installer/uninstaller and local Debian archive builder: offline staging/build verified; live lifecycle pending.
- Dependency-free Go policy scaffold: authored, compiler and adapter tests pending.

## Future work (not implemented or committed dates)
- Reliable mount identity and health probes; bounded retry/backoff and observability.
- Generalized lightweight engine with configurable storage and service providers.
- Explore Go, CLI, Linux systemd/Docker Compose adapters, CIFS/NFS/local storage and Windows service support.
- Live installer/uninstaller and package lifecycle tests, signed APT distribution and Windows executable.
- Stable and preview release channels after reliability criteria are defined.

Accessibility, resource efficiency and recovery safety come first. Core self-hosting should remain accessible; evaluate optional funding, support and managed services as demand grows. Governance begins with a maintainer and may evolve as contributors join.
