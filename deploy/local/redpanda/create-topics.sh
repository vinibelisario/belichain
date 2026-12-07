#!/usr/bin/env bash
# Creates the Kafka topics and their dead-letter queues (DLQs).
# Idempotent: topics that already exist are skipped, so it is safe to run on every `make up`.
# Runs inside the redpanda container: docker compose exec -T redpanda bash < this-file
set -euo pipefail

PARTITIONS=3
REPLICAS=1                      # single local broker
RETENTION_MS=604800000          # 7 days for regular topics
DLQ_RETENTION_MS=2592000000     # 30 days for DLQs, to give time to investigate failures

TOPICS=(
  accounts.wallet-created.v1
  crypto.withdrawals.requested.v1
  crypto.withdrawals.processed.v1
  crypto.deposits.detected.v1
)

existing="$(rpk topic list | awk 'NR > 1 { print $1 }')"

create_topic() {
  local name="$1" retention="$2"
  if grep -qx "$name" <<< "$existing"; then
    echo "exists:  $name"
  else
    rpk topic create "$name" -p "$PARTITIONS" -r "$REPLICAS" \
      -c retention.ms="$retention" -c cleanup.policy=delete > /dev/null
    echo "created: $name"
  fi
}

for topic in "${TOPICS[@]}"; do
  create_topic "$topic" "$RETENTION_MS"
  create_topic "$topic.dlq" "$DLQ_RETENTION_MS"
done