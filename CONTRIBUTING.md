# Contributing to NovaIntent

Thank you for your interest in contributing to NovaIntent! This document provides guidelines and instructions for contributing.

## Development Setup

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Node.js](https://nodejs.org/) >= 16.x
- [Git](https://git-scm.com/)

### Installation

```bash
# Clone the repository
git clone https://github.com/nhffgjrsfgh/NovaIntent.git
cd NovaIntent

# Install dependencies
forge install

# Build contracts
forge build

# Run tests
forge test
```

## Development Workflow

### 1. Create a Branch

```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes

- Write clean, well-documented code
- Follow Solidity style guidelines
- Add tests for new functionality
- Update documentation as needed

### 3. Test Your Changes

```bash
# Run all tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run tests with verbosity
forge test -vvv
```

### 4. Format Code

```bash
forge fmt
```

### 5. Commit Changes

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```bash
git commit -m "feat: add new feature"
git commit -m "fix: resolve bug in contract"
git commit -m "docs: update README"
git commit -m "test: add integration tests"
```

### 6. Submit Pull Request

- Push your branch to GitHub
- Create a pull request with a clear description
- Wait for review and address feedback

## Coding Standards

### Solidity

- Use Solidity 0.8.20
- Follow [Solidity Style Guide](https://docs.soliditylang.org/en/latest/style-guide.html)
- Maximum line length: 120 characters
- Use explicit function visibility
- Document all public functions with NatSpec
- Prefer custom errors over require strings (where appropriate)

### Testing

- Aim for >90% code coverage
- Test both success and failure cases
- Include edge case tests
- Use descriptive test names
- Group related tests in contracts

### Documentation

- Update README.md for user-facing changes
- Update API.md for interface changes
- Update ARCHITECTURE.md for design changes
- Include inline comments for complex logic

## Pull Request Guidelines

### Title

Use conventional commit format:
- `feat: description` - New features
- `fix: description` - Bug fixes
- `docs: description` - Documentation changes
- `test: description` - Test additions/changes
- `refactor: description` - Code refactoring
- `chore: description` - Maintenance tasks

### Description

Include:
- Summary of changes
- Motivation and context
- Related issues
- Testing performed
- Screenshots (if applicable)

### Checklist

- [ ] Code compiles without errors
- [ ] All tests pass
- [ ] Added tests for new functionality
- [ ] Updated documentation
- [ ] Followed coding standards
- [ ] No console.log statements
- [ ] Gas optimization considered

## Issue Guidelines

### Bug Reports

Include:
- Clear description of the bug
- Steps to reproduce
- Expected vs actual behavior
- Environment details
- Code samples (if applicable)

### Feature Requests

Include:
- Clear description of the feature
- Use case and motivation
- Proposed implementation (optional)
- Alternative solutions considered

## Security

### Reporting Vulnerabilities

**DO NOT** create public issues for security vulnerabilities.

Instead:
1. Email security details to the maintainers
2. Include detailed description
3. Provide proof of concept (if possible)
4. Allow time for fix before disclosure

### Security Best Practices

- Never commit private keys or secrets
- Use `.env` for sensitive configuration
- Review dependencies for vulnerabilities
- Follow secure coding guidelines
- Consider economic attack vectors

## Code Review Process

1. Automated checks must pass
2. At least one maintainer approval required
3. All comments must be resolved
4. CI/CD pipeline must succeed
5. Documentation must be updated

## Gas Optimization

- Consider gas costs in implementation
- Use appropriate data types
- Minimize storage operations
- Batch operations where possible
- Profile with `forge test --gas-report`

## Testing Checklist

- [ ] Unit tests for all functions
- [ ] Integration tests for workflows
- [ ] Edge case coverage
- [ ] Gas benchmarks
- [ ] Fuzz testing (where applicable)
- [ ] Invariant testing (where applicable)

## Documentation Requirements

### Contract Documentation

```solidity
/**
 * @title ContractName
 * @notice Brief description
 * @dev Implementation details
 */

/**
 * @notice Function description
 * @param paramName Parameter description
 * @return returnName Return value description
 */
```

### Test Documentation

```solidity
/// @notice Test that function reverts with invalid input
function testFunctionRevertsInvalidInput() public {
    // Test implementation
}
```

## Community

- Be respectful and constructive
- Help others learn and grow
- Share knowledge and best practices
- Follow the code of conduct

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

- Open a discussion on GitHub
- Check existing issues and PRs
- Review documentation
- Ask in community channels

Thank you for contributing to NovaIntent!

