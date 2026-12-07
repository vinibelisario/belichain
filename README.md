# belichain

Local crypto (ETH) transfer platform built in Go, for study purposes.

## Getting started

```bash
cp .env.example .env
make up
make chain-info
```

## Kafka topics

Created automatically by `make up` (script: `deploy/local/redpanda/create-topics.sh`).
Every topic has 3 partitions and a matching dead-letter queue (`<topic>.dlq`).

| Topic | Producer | Consumer | Key | Retention |
|---|---|---|---|---|
| `accounts.wallet-created.v1` | account-service | crypto-engine | `account_id` | 7 days |
| `crypto.withdrawals.requested.v1` | account-service | crypto-engine | `account_id` | 7 days |
| `crypto.withdrawals.processed.v1` | crypto-engine | account-service | `account_id` | 7 days |
| `crypto.deposits.detected.v1` | crypto-engine | account-service | `account_id` | 7 days |
| `<topic>.dlq` | consumer of `<topic>` | manual inspection | same as `<topic>` | 30 days |

Using `account_id` as the key keeps every event of one account in the same partition, so they are consumed in order.