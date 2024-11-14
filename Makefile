.PHONY: all test clean deploy install update build format

all: clean install build test

# Install dependencies
install:
	forge install foundry-rs/forge-std --no-commit

# Update dependencies
update:
	forge update

# Build contracts
build:
	forge build

# Run tests
test:
	forge test

# Run tests with verbosity
test-v:
	forge test -vvv

# Run tests with gas reporting
test-gas:
	forge test --gas-report

# Run specific test
test-contract:
	forge test --match-contract $(contract)

# Clean build artifacts
clean:
	forge clean
	rm -rf out cache

# Format code
format:
	forge fmt

# Deploy to Arbitrum
deploy-arbitrum:
	forge script script/Deploy.s.sol --rpc-url $(ARBITRUM_RPC_URL) --broadcast --verify

# Deploy to Base
deploy-base:
	forge script script/Deploy.s.sol --rpc-url $(BASE_RPC_URL) --broadcast --verify

# Deploy locally
deploy-local:
	forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# Coverage
coverage:
	forge coverage

# Lint
lint:
	solhint 'src/**/*.sol' 'test/**/*.sol'

# Start local node
node:
	anvil

# Help
help:
	@echo "Available commands:"
	@echo "  make install        - Install dependencies"
	@echo "  make build          - Build contracts"
	@echo "  make test           - Run tests"
	@echo "  make test-v         - Run tests with verbosity"
	@echo "  make test-gas       - Run tests with gas reporting"
	@echo "  make clean          - Clean build artifacts"
	@echo "  make format         - Format code"
	@echo "  make deploy-arbitrum - Deploy to Arbitrum"
	@echo "  make deploy-base    - Deploy to Base"
	@echo "  make coverage       - Run coverage report"
	@echo "  make lint           - Lint contracts"

