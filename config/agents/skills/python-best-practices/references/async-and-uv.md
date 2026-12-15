# Python `uv` Environments & Async Concurrency

Companion reference for [`python-best-practices`](../SKILL.md), covering hermetic `uv` project management and
structured `asyncio` concurrency.

---

## 1. Project & Dependency Management with `uv`

### Exclusively Standardize on `uv`

- **Single Tool Standard**: `uv` is mandatory for Python environment management, dependency resolution, lockfile
  synchronization, and tool execution.
- **Strictly Prohibited**: Do **NOT** use `pip`, `poetry`, `pipenv`, `conda`, `virtualenv`, or manual activation scripts
  (`source .venv/bin/activate`).
- **Core Commands**:
  - Initialize project: `uv init --app <name>` or `uv init --lib <name>`
  - Add dependencies: `uv add <package>`
  - Add development dependencies: `uv add --dev <package>`
  - Remove dependencies: `uv remove <package>`
  - Synchronize environment: `uv sync`
  - Execute project scripts/tools: `uv run <command>` (e.g. `uv run pytest`, `uv run ruff check`)
  - Run standalone ephemeral tools: `uvx <tool>` (e.g. `uvx ruff check .`)

### PEP 621 Standards & Declarative `pyproject.toml`

Keep `pyproject.toml` as the single source of truth for metadata, dependencies, `hatchling` build config, and tool
settings, and pin the minimum Python version in `.python-version` and `requires-python`:

```toml
[project]
name = "billing-service"
version = "0.1.0"
description = "Reliable subscription and billing engine"
readme = "README.md"
requires-python = ">=3.12"
dependencies = [
    "pydantic>=2.7.0",
    "sqlalchemy[asyncio]>=2.0.30",
]

[dependency-groups]
dev = [
    "mypy>=1.10.0",
    "pytest>=8.2.0",
    "pytest-asyncio>=0.23.0",
    "ruff>=0.4.0",
    "testcontainers>=4.4.0",
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
```

### Deterministic Lockfiles & Hermetic Deployments

- **Always Commit `uv.lock`**: Track `uv.lock` in source control for reproducible builds across workstations and CI.

- **CI/CD and Production Containers**: Install frozen dependencies without dev groups:

  ```bash
  uv sync --frozen --no-dev
  ```

- **Virtual Environment Hygiene**: Always invoke project tools via `uv run` rather than mutating shell `PATH`.

---

## 2. Asynchronous Concurrency & Resilience

### Structured Concurrency with `asyncio.TaskGroup`

Use `asyncio.TaskGroup` (Python 3.11+) instead of unmanaged `asyncio.create_task()` or `asyncio.gather()` so sibling
tasks cancel automatically if any child fails:

```python
# Bad: Unhandled task failure leaves tasks dangling
tasks = [asyncio.create_task(fetch_a()), asyncio.create_task(fetch_b())]
results = await asyncio.gather(*tasks)

# Good: Structured concurrency with automatic cleanup on failure
async with asyncio.TaskGroup() as tg:
    task1 = tg.create_task(fetch_a())
    task2 = tg.create_task(fetch_b())

result1 = task1.result()
result2 = task2.result()
```

### Non-Blocking Event Loop Hygiene

- **Never run blocking I/O inside async functions**: Synchronous file I/O, sync DB drivers, or sync HTTP clients
  (`requests`) freeze the event loop.

- Offload unavoidable sync or CPU-intensive work with `asyncio.to_thread()`:

  ```python
  result = await asyncio.to_thread(cpu_intensive_hashing, password)
  ```

- Bound every external async I/O operation with an explicit timeout:

  ```python
  async with asyncio.timeout(5.0):
      response = await client.get(url)
  ```

### Resource Lifecycle & Cancellation Safety

- Acquire and release connections, pools, and locks exclusively through `async with` context managers.
- Allow `asyncio.CancelledError` to propagate cleanly; perform cleanup in `finally:` blocks or context managers instead
  of catching and suppressing cancellation.
