# netkit

Shared Go plumbing for network-data services: NATS connections with mTLS,
health and metrics endpoints, logging, credential handling and build info.
[Vantage](https://github.com/jp2195/vantage) and flowsvc both import it, so
they connect, log and report health the same way.

| Package | What it does |
|---|---|
| `natstls` | TLS material for NATS as file paths; certificates rotate on reconnect |
| `natsutil` | `Connect`: dial NATS from a `secret.NatsURL` with a `natstls.Config` |
| `natsutil/natstest` | embedded JetStream servers, clusters and TLS fixtures for tests |
| `health` | `/metrics`, `/healthz`, `/readyz` and the readiness checks behind them |
| `logging` | one `slog.Logger` from `log_level` and `log_format` |
| `secret` | credential types that redact themselves when printed, logged or marshalled |
| `redact` | strip credentials from connection strings and the errors that carry them |
| `buildinfo` | version, revision and a `<namespace>_build_info` gauge |

```go
import "github.com/jp2195/netkit/health"

mux, err := health.MetricsMux("flowsvc", "collector", health.NATS(nc))
```

Set the version at link time:

```
go build -ldflags "-X github.com/jp2195/netkit/buildinfo.Version=v1.2.3"
```

## Origin

These packages were extracted from Vantage. Many comments still use Vantage's
daemons, streams and config fields as examples; they describe the first
consumer, not a requirement.

## Development

```
make check   # build, vet, gofmt, unit tests
make test    # the same tests with the race detector, as CI runs them
```

## Versioning

Semantic versioning, released by Release Please from Conventional Commits.
Before v1, a breaking change to an exported identifier bumps the minor version
(v0.1.0 to v0.2.0), as a new feature does. From v1, it needs a new major
version.

## License

Apache-2.0. See [LICENSE](LICENSE).
