# Jellyfin example

This is a configuration example for an existing Docker Compose deployment, not a complete Compose stack. Preserve all existing volumes, devices, branding and other settings. The relevant service settings are:

```yaml
services:
  jellyfin:
    restart: "no"
    healthcheck:
      test: ["CMD", "curl", "-fsS", "--max-time", "5", "http://127.0.0.1:8096/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 5m
```

Check that curl exists in the running image. The health check is advisory; it does not prove media readability. The example expects the actual CIFS share bound at /data on both sides. See [installation](../../docs/installation.md). Do not apply a partial Compose file as a replacement for your real deployment.
