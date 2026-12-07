COMPOSE = docker compose
CAST    = $(COMPOSE) exec anvil cast
PSQL    = $(COMPOSE) exec postgres psql -U $${POSTGRES_USER:-postgres}
N ?= 1

.PHONY: up down logs reset chain-info chain-automine-off chain-automine-on chain-mine db-info db-account db-engine kafka-info redis-ping topics

up: ## Start the environment and wait until it is healthy
	$(COMPOSE) up -d --wait
	@$(MAKE) --no-print-directory topics

down: ## Stop the environment (data volumes are kept)
	$(COMPOSE) down

logs: ## Follow the logs
	$(COMPOSE) logs -f

reset: ## Stop and delete volumes (blockchain and databases start from scratch)
	$(COMPOSE) down -v

chain-info: ## Show chain ID, current block and balance of account 0
	@echo "chain id:   $$($(CAST) chain-id)"
	@echo "block:      $$($(CAST) block-number)"
	@echo "balance #0: $$($(CAST) balance 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --ether) ETH"

chain-automine-off: ## Manual mining: transactions stay pending
	$(CAST) rpc evm_setAutomine false

chain-automine-on: ## Back to one block per transaction
	$(CAST) rpc evm_setAutomine true

chain-mine: ## Mine N blocks (e.g. make chain-mine N=6)
	$(CAST) rpc anvil_mine $$(printf '0x%x' $(N))

db-info: ## List databases and their owners
	$(PSQL) -d postgres -c '\l'

db-account: ## Open a psql shell on account_db as the account service role
	$(COMPOSE) exec postgres sh -c 'psql -U "$$ACCOUNT_DB_USER" -d "$$ACCOUNT_DB_NAME"'

db-engine: ## Open a psql shell on engine_db as the crypto engine role
	$(COMPOSE) exec postgres sh -c 'psql -U "$$ENGINE_DB_USER" -d "$$ENGINE_DB_NAME"'

kafka-info: ## Show Redpanda cluster health and topics
	$(COMPOSE) exec redpanda rpk cluster health
	$(COMPOSE) exec redpanda rpk topic list

redis-ping: ## Check that Redis answers
	$(COMPOSE) exec redis redis-cli ping

topics: ## Create Kafka topics and DLQs (idempotent)
	$(COMPOSE) exec -T redpanda bash < deploy/local/redpanda/create-topics.sh