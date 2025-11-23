# Contributing to ZORA Platform

Thank you for your interest in contributing to ZORA! This document provides guidelines and instructions for contributing.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Coding Standards](#coding-standards)
- [Commit Guidelines](#commit-guidelines)
- [Pull Request Process](#pull-request-process)
- [Testing](#testing)

## 🤝 Code of Conduct

We are committed to providing a welcoming and inclusive environment. Please be respectful and considerate in all interactions.

## 🚀 Getting Started

### Prerequisites

- Node.js >= 18.0.0
- pnpm >= 8.0.0
- Docker & Docker Compose
- PostgreSQL 15+
- Redis 7+

### Setup Development Environment

1. Fork and clone the repository:
```bash
git clone https://github.com/your-username/zora.git
cd zora
```

2. Install dependencies:
```bash
pnpm install
```

3. Copy environment variables:
```bash
cp .env.example .env
# Edit .env with your local configuration
```

4. Start infrastructure services:
```bash
docker-compose up -d postgres redis rabbitmq
```

5. Run database migrations:
```bash
pnpm run migrate
```

6. Start development servers:
```bash
pnpm run dev
```

## 💻 Development Workflow

### Branch Naming Convention

- `feature/` - New features
- `fix/` - Bug fixes
- `refactor/` - Code refactoring
- `docs/` - Documentation updates
- `test/` - Test additions or modifications
- `chore/` - Maintenance tasks

Examples:
- `feature/add-usage-billing`
- `fix/invoice-calculation-bug`
- `refactor/subscription-service`

### Development Process

1. Create a new branch from `develop`:
```bash
git checkout develop
git pull origin develop
git checkout -b feature/your-feature-name
```

2. Make your changes following our coding standards

3. Write or update tests for your changes

4. Ensure all tests pass:
```bash
pnpm run test
pnpm run lint
pnpm run typecheck
```

5. Commit your changes following commit guidelines

6. Push your branch and create a pull request

## 📝 Coding Standards

### TypeScript

- Use TypeScript for all new code
- Enable strict mode
- Provide proper type annotations
- Avoid `any` type unless absolutely necessary
- Use interfaces over types for object shapes

### Code Style

- Follow the ESLint and Prettier configurations
- Use meaningful variable and function names
- Keep functions small and focused (< 50 lines)
- Write self-documenting code with clear naming
- Add comments only when necessary to explain "why", not "what"

### NestJS Best Practices

- Use dependency injection
- Follow modular architecture
- Implement proper error handling
- Use DTOs for data validation
- Implement proper logging
- Write comprehensive API documentation with Swagger

### Database

- Use migrations for all schema changes
- Never modify existing migrations
- Write both up and down migrations
- Use transactions for data consistency
- Index frequently queried columns

## 📋 Commit Guidelines

We follow [Conventional Commits](https://www.conventionalcommits.org/):

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- `feat` - New feature
- `fix` - Bug fix
- `docs` - Documentation changes
- `style` - Code style changes (formatting, etc.)
- `refactor` - Code refactoring
- `test` - Adding or updating tests
- `chore` - Maintenance tasks
- `perf` - Performance improvements

### Examples

```
feat(subscription): add trial period support

Implement trial period functionality for subscriptions:
- Add trial_start_date and trial_end_date fields
- Automatically transition from trial to active status
- Send notifications before trial expiration

Closes #123
```

```
fix(billing): correct proration calculation

Fix incorrect proration when upgrading mid-cycle.
Previously, the calculation didn't account for partial days.

Fixes #456
```

## 🔍 Pull Request Process

### Before Submitting

- [ ] Code follows the project's coding standards
- [ ] All tests pass (`pnpm run test`)
- [ ] Linting passes (`pnpm run lint`)
- [ ] Type checking passes (`pnpm run typecheck`)
- [ ] Changes are documented in code comments
- [ ] API changes are documented in Swagger
- [ ] Updated relevant documentation files
- [ ] Added or updated tests for changes
- [ ] Commit messages follow guidelines

### PR Title

Use the same format as commit messages:
```
feat(scope): brief description
```

### PR Description Template

```markdown
## Description
Brief description of the changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Changes Made
- Change 1
- Change 2
- Change 3

## Testing
How has this been tested?
- [ ] Unit tests
- [ ] Integration tests
- [ ] Manual testing

## Screenshots (if applicable)

## Related Issues
Closes #issue_number

## Checklist
- [ ] My code follows the project's coding standards
- [ ] I have performed a self-review
- [ ] I have commented my code where necessary
- [ ] I have updated the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix/feature works
- [ ] New and existing unit tests pass locally
```

### Review Process

1. At least one maintainer must approve
2. All CI checks must pass
3. No merge conflicts with base branch
4. Changes must be squashed before merging

## 🧪 Testing

### Running Tests

```bash
# Run all tests
pnpm run test

# Run tests in watch mode
pnpm run test:watch

# Run tests with coverage
pnpm run test:coverage

# Run e2e tests
pnpm run test:e2e

# Run tests for specific service
pnpm run test --filter=subscription-service
```

### Writing Tests

- Write tests for all new features
- Maintain test coverage > 80%
- Use descriptive test names
- Follow AAA pattern (Arrange, Act, Assert)
- Mock external dependencies
- Test edge cases and error scenarios

### Test Structure

```typescript
describe('SubscriptionService', () => {
  describe('createSubscription', () => {
    it('should create a new subscription with valid data', async () => {
      // Arrange
      const createDto = { /* ... */ };

      // Act
      const result = await service.createSubscription(createDto);

      // Assert
      expect(result).toBeDefined();
      expect(result.status).toBe(SubscriptionStatus.ACTIVE);
    });

    it('should throw error when customer not found', async () => {
      // Arrange
      const createDto = { customerId: 'invalid-id' };

      // Act & Assert
      await expect(
        service.createSubscription(createDto)
      ).rejects.toThrow('Customer not found');
    });
  });
});
```

## 📚 Documentation

### Code Documentation

- Use JSDoc comments for public APIs
- Document complex algorithms
- Explain non-obvious business logic
- Include examples where helpful

### API Documentation

- Use Swagger decorators for all endpoints
- Provide request/response examples
- Document all error cases
- Include authentication requirements

### README Updates

- Update relevant README files for significant changes
- Keep examples current and working
- Update screenshots if UI changes

## 🐛 Reporting Bugs

### Before Reporting

- Check if the bug has already been reported
- Verify it's a bug and not a feature
- Test with the latest version

### Bug Report Template

```markdown
**Describe the bug**
A clear description of what the bug is.

**To Reproduce**
Steps to reproduce:
1. Go to '...'
2. Click on '...'
3. See error

**Expected behavior**
What you expected to happen.

**Screenshots**
If applicable.

**Environment:**
- OS: [e.g. Ubuntu 22.04]
- Node version: [e.g. 18.0.0]
- Browser: [e.g. Chrome 120]

**Additional context**
Any other relevant information.
```

## 💡 Feature Requests

### Feature Request Template

```markdown
**Is your feature request related to a problem?**
A clear description of the problem.

**Describe the solution you'd like**
What you want to happen.

**Describe alternatives you've considered**
Other solutions you've thought about.

**Additional context**
Any other relevant information.
```

## 🎯 Priority Labels

- `priority: critical` - Security issues, data loss, system down
- `priority: high` - Major features, significant bugs
- `priority: medium` - Normal features and bugs
- `priority: low` - Nice to have, minor improvements

## 📞 Getting Help

- **Documentation:** [docs.zora-platform.com](https://docs.zora-platform.com)
- **Discord:** [discord.gg/zora](https://discord.gg/zora)
- **Email:** dev@zora-platform.com

## 🙏 Thank You!

Your contributions make ZORA better for everyone. We appreciate your time and effort!
