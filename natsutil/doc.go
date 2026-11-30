// Package natsutil connects to NATS with credentials kept in a secret.NatsURL
// and TLS from a natstls.Config, so every caller handles both the same way.
//
// Stream provisioning and publishing stay with each service: their streams,
// subjects and event types differ, and this package holds only what they
// share.
package natsutil
