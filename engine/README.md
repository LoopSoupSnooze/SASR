# Recovery policy prototype

This Go module is an isolated development scaffold, not the installed runtime.
The decision policy takes normalized observations and returns a proposed action.
It performs no probes, calls no Docker APIs, starts no services, and imports no
third-party dependencies. Unknown or unsafe observations do not request mutation.
A known incorrect live mount can request a stop; an unhealthy service merely
requests inspection.

Run `go test ./...` from this directory with Go 1.22 or newer. These tests were
authored but not run in the initial development environment (no Go compiler).
The [first CI run](https://github.com/LoopSoupSnooze/SASR/actions/runs/53172606049) passed `go vet ./...` and unit tests on Go 1.22.x and stable (2027-01-01).
Next steps: adapter contracts, bounded I/O, identity checks, transition
revalidation, concurrency control and integration tests. The Bash recovery
script remains the reference implementation until equivalence is demonstrated.
