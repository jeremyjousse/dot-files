---
name: python-best-practices
description: "Must be loaded before creating, editing, or reviewing Python files (*.py, pyproject.toml, uv.lock) to enforce strict typing, domain-driven architecture, uv package management, async hygiene, ruff/mypy/pytest verification, and deslop-please alignment."
---

# Python Best Practices Skill

Idiomatic conventions, architecture standards, and reliability guardrails for modern Python (3.12+) applications,
synthesizing PEP 621 / `uv`, strict typing, Domain-Driven Design / Hexagonal Architecture, `asyncio` structured
concurrency, `ruff`, `pytest`, and `deslop-please` structural hygiene.

## Progressive Disclosure References

Load only the reference file relevant to the active task:

| Reference | When to Read |
| --- | --- |
| [`references/typing-and-domain.md`](./references/typing-and-domain.md) | Strict `mypy` config, `Protocol` ports, `pydantic`/`msgspec` boundaries, DDD/Hexagonal layers, exceptions, or `deslop-please` fixes. |
| [`references/async-and-uv.md`](./references/async-and-uv.md) | `uv` project/lockfile setup, PEP 621 `pyproject.toml`, `asyncio.TaskGroup`, `to_thread`, timeouts, or cancellation. |
| [`references/testing-and-tooling.md`](./references/testing-and-tooling.md) | `mise.toml` task templates, `ruff` config, `TYPE_CHECKING`, `pytest`/`testcontainers`/`hypothesis`, or `deslop-please --lang py`. |

---

## 0. Project, Runtime & Precedence Gate

- **Inspect project manifests first**: Read `pyproject.toml`, `.python-version`, `uv.lock`, and `mise.toml` before
  writing or refactoring Python code.
- **`AGENTS.md` Precedence & Reconciliation**: Follow explicit repository conventions in root `AGENTS.md` (e.g., package
  layout, exemptions from Hexagonal/DDD layering, or project-specific linters). When `AGENTS.md` diverges from this
  skill, honor `AGENTS.md` in edits and briefly flag the divergence during review or handoff.

---

## 1. Environment & Dependency Management (`uv`)

Consult [`references/async-and-uv.md`](./references/async-and-uv.md) for `pyproject.toml` and deployment details:

### Rule 1: Exclusively Standardize on `uv`

- Use `uv` exclusively (`uv init`, `uv add`, `uv remove`, `uv sync`, `uv run`, `uvx`).
- **Strictly prohibited**: Do **NOT** use `pip`, `poetry`, `pipenv`, `conda`, `virtualenv`, or manual `source .venv/...`
  activation.

### Rule 2: PEP 621 Manifests & Locked Reproducibility

- Pin `requires-python` in `pyproject.toml` and `.python-version`; keep metadata, `[dependency-groups]`, `ruff`, `mypy`,
  and `pytest` config in `pyproject.toml`.
- Commit `uv.lock` for applications/services and deploy CI/containers with `uv sync --frozen --no-dev`.

---

## 2. Strict Type Safety & Boundary Validation

Consult [`references/typing-and-domain.md`](./references/typing-and-domain.md) for strict `mypy` and schema examples:

### Rule 3: Strict Typing & Modern Python 3.12+ Syntax

- Run `mypy` (or `pyright`) in `strict = true` mode with explicit parameter and return types on all public functions,
  methods, and properties.
- **Ban `Any` in domain logic**: Use `object`, bounded `TypeVar`, `Generic`, or `typing.Protocol`.
- Use native generics (`list[str]`, `dict[str, int]`), union `|` (never `Optional`/`Union`), and `typing.Self` for
  fluent/builder return types.

### Rule 4: `Protocol` Ports & Boundary Parsing

- Prefer structural `typing.Protocol` over `abc.ABC` for ports and collaborators.
- Validate untrusted external payloads (HTTP, queues, config, DB rows) at system boundaries with `pydantic` v2 or
  `msgspec`; **never pass raw unvalidated `dict` values into domain logic**.

---

## 3. Domain Modeling, Errors & Module Integrity

Consult [`references/typing-and-domain.md`](./references/typing-and-domain.md) for domain and error templates:

### Rule 5: Dependency Direction & Encapsulated Domain Models

- Keep dependencies pointing inward (Infrastructure -> Application -> Pure Domain Core); domain entities and value
  objects must not import FastAPI, SQLAlchemy, Redis, Boto3, or HTTP clients (unless `AGENTS.md` exempts layering).
- Encapsulate invariants and state transitions in rich entities; replace primitive obsession with immutable
  `@dataclass(frozen=True, slots=True)` value objects, `NewType` IDs, and `enum.StrEnum`.
- Manage transactions via an async Unit of Work (`async with uow:`); never commit inside individual repository methods.

### Rule 6: Domain Exceptions, Error Chains & `Result`

- Inherit business rule failures from `DomainError(Exception)` and chain low-level adapter exceptions with `from err`.
- **Never swallow exceptions** (`except:` or `except Exception: pass`); use explicit `Result[T, E]` unions for expected
  validation/business outcomes.

### Rule 7: `deslop-please` Structural Hygiene

- Keep package graphs acyclic (`module-cycle`), preserve layer boundaries (`tangle`), keep internal state private behind
  behavior methods (`field-leak`), and avoid single-use pass-through wrapper modules (`shallow-module`).

---

## 4. Async Concurrency, Ruff & Testing

Consult [`references/async-and-uv.md`](./references/async-and-uv.md) and
[`references/testing-and-tooling.md`](./references/testing-and-tooling.md) for full configs and examples:

### Rule 8: Structured `asyncio` & Non-Blocking Event Loops

- Use `asyncio.TaskGroup` (Python 3.11+) instead of unmanaged `create_task()` / `gather()`.
- Never run sync I/O (`open`, sync DB drivers, `requests`) inside `async def`; offload sync/CPU work via
  `asyncio.to_thread()` and bound external I/O with `asyncio.timeout(...)`.
- Manage pools/locks with `async with` and let `asyncio.CancelledError` propagate cleanly.

### Rule 9: `ruff`, `TYPE_CHECKING` & Targeted Testing

- Standardize on `ruff check .` and `ruff format` (replaces `flake8`, `black`, `isort`, `pylint`, `pyupgrade`); guard
  type-only imports under `if TYPE_CHECKING:`.
- Test pure domain logic in unit tests without mocks, test adapters against real services via `testcontainers-python`
  (never SQLite surrogates for Postgres), use `@pytest.mark.parametrize`, and cover invariants with `hypothesis`.

### Rule 10: Mandatory `mise.toml` & Raw Verification

- Define `lint`, `format:check`, `format`, `typecheck`, `test`, and `verify` in `mise.toml` delegating to `uv run`.
- During SDLC Stage 4, execute **raw `mise run verify` without `rtk`** plus `deslop-please --lang py` (with
  `--allow .deslop-please.allow` if present, unless exempted by `AGENTS.md`).

---

## 5. Pre-Commit & Code Review Checklist

- [ ] **Verification**: Passes raw `mise run verify` (`ruff check`, `ruff format --check`, `mypy`, `pytest`) with zero
      errors or unhandled warnings.
- [ ] **Structural Slop**: Passes `deslop-please --lang py` with zero new `module-cycle`, `tangle`, `field-leak`, or
      `shallow-module` findings in touched modules.
- [ ] **Packaging**: Standardized on `uv` (`pyproject.toml` + `uv.lock`); zero `pip`/`poetry`/`conda` usage.
- [ ] **Types & Boundaries**: `mypy` strict passes, zero `Any` in domain logic, `Protocol` ports, boundary validation
      via `pydantic`/`msgspec`.
- [ ] **Domain & Errors**: Rich immutable/encapsulated domain types, Unit of Work transactions, `DomainError` hierarchy,
      exceptions chained with `from err`, zero empty `except`.
- [ ] **Concurrency & Tests**: `asyncio.TaskGroup`, `asyncio.timeout`, `to_thread()` for sync/CPU work, `CancelledError`
      preserved, real assertions in parametrized unit and `testcontainers` integration tests.
