# Python Testing, Ruff, `mise.toml` & `deslop-please` Baseline

Companion reference for [`python-best-practices`](../SKILL.md), covering `mise.toml` verification tasks, `ruff`
configuration, testing strategy, and `deslop-please` alignment.

---

## 1. Mandatory `mise.toml` Verification Tasks

Configure standard verification tasks in `mise.toml` delegating directly to `uv`:

```toml
[tasks.lint]
description = "Lint Python code with ruff"
run = "uv run ruff check ."

[tasks."format:check"]
description = "Check Python formatting with ruff"
run = "uv run ruff format --check ."

[tasks.format]
description = "Format Python code with ruff"
run = "uv run ruff format ."

[tasks.typecheck]
description = "Typecheck Python code with mypy"
run = "uv run mypy ."

[tasks.test]
description = "Run Python test suite with pytest"
run = "uv run pytest"

[tasks.verify]
description = "Run all verification checks (lint, format:check, typecheck, test)"
depends = ["lint", "format:check", "typecheck", "test"]
```

During SDLC Stage 4 verification, run **raw `mise run verify` without `rtk`** (or raw `uv run ruff check .`,
`uv run ruff format --check .`, `uv run mypy .`, `uv run pytest` if `mise.toml` is absent) and inspect full stdout and
stderr for exit-0 warnings.

---

## 2. Code Quality, Tooling & Formatting (`ruff`)

### Standard `ruff` Configuration (`pyproject.toml`)

Use `ruff` exclusively in place of `flake8`, `black`, `isort`, `pylint`, and `pyupgrade`:

```toml
[tool.ruff]
target-version = "py312"
line-length = 120

[tool.ruff.lint]
select = [
    "E",   # pycodestyle errors
    "W",   # pycodestyle warnings
    "F",   # pyflakes
    "I",   # isort (import ordering)
    "B",   # flake8-bugbear (common bug patterns)
    "N",   # pep8-naming
    "UP",  # pyupgrade (modern python syntax)
    "SIM", # flake8-simplify
    "TCH", # flake8-type-checking (imports in TYPE_CHECKING)
    "RUF", # ruff-specific rules
]
ignore = ["E501"] # Line length handled by formatter

[tool.ruff.format]
quote-style = "double"
indent-style = "space"
```

### Import Organization & Type Guarding

Place type-only imports inside `if TYPE_CHECKING:` guards to avoid circular imports and speed up module imports:

```python
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from billing.domain.models import Invoice
```

---

## 3. Testing Strategy for Business-Critical Systems

### Testing Pyramid

- **Pure Domain Unit Tests**: Test entities, value objects, and business rules without mocks, databases, or network
  calls under `uv run pytest`.
- **Integration Tests**: Test repository and adapter implementations against real backing services (PostgreSQL, Redis)
  using `testcontainers-python`. Avoid SQLite as a surrogate for PostgreSQL to prevent dialect drift.
- **End-to-End / API Contract Tests**: Exercise full use cases through HTTP test clients with rolled-back transactions.

### Table-Driven & Property-Based Testing

Use `@pytest.mark.parametrize` for edge-case matrices and `hypothesis` for financial/invariant formulas:

```python
@pytest.mark.parametrize(
    ("amount", "rate", "expected"),
    [
        (1000, Decimal("0.20"), 200),
        (0, Decimal("0.20"), 0),
        (1500, Decimal("0.05"), 75),
    ],
)
def test_calculate_tax(amount: int, rate: Decimal, expected: int) -> None:
    tax = calculate_tax(Money(amount, "EUR"), rate)
    assert tax.amount_cents == expected
```

---

## 4. `deslop-please` Structural Verification

When `deslop-please` is installed and `AGENTS.md` does not exempt architectural layering checks:

```bash
deslop-please --lang py
```

*(Append `--allow .deslop-please.allow` when `.deslop-please.allow` exists in the repository root.)*

- Fix `module-cycle`, `tangle`, `field-leak`, and `shallow-module` findings introduced or worsened in touched modules
  from first principles (cohesive deep modules, narrow `Protocol` seams, private state) rather than suppressing
  findings.
- Unrelated legacy findings on unmodified modules do not block Stage 4 unless worsened by the diff.
