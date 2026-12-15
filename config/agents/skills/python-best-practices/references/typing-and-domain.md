# Python Typing, Domain Modeling & Structural Hygiene

Companion reference for [`python-best-practices`](../SKILL.md), covering strict static typing, boundary validation,
domain-driven design, error chains, and `deslop-please` module integrity.

---

## 1. Strict Type Safety & Static Analysis

### Strict `mypy` Baseline (`pyproject.toml`)

Configure static type checking (`mypy` or `pyright`) in strict mode and require explicit parameter and return
annotations on all public functions, methods, and domain properties:

```toml
[tool.mypy]
python_version = "3.12"
strict = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
check_untyped_defs = true
disallow_any_generics = true
no_implicit_optional = true
warn_redundant_casts = true
warn_unused_ignores = true
warn_return_any = true
```

- **Ban `Any` in Domain Logic**: Replace `Any` with `object`, bounded `TypeVar`, `typing.Generic`, or structural
  `typing.Protocol`. Parse unvalidated data at system boundaries before entering domain logic.

### Modern Python Type Syntax (3.10+)

Use native collection generics (`list[str]`, `dict[str, int]`, `tuple[int, ...]`, `set[UUID]`), union `|` instead of
`Optional`/`Union`, and `typing.Self` for fluent/builder methods:

```python
# Bad
from typing import Dict, List, Optional, Union

def find_accounts(query: Optional[str]) -> Union[List[str], Dict[str, str]]: ...

# Good
from typing import Self

def find_accounts(query: str | None) -> list[str] | dict[str, str]: ...

class AccountBuilder:
    def with_limit(self, limit: int) -> Self:
        self._limit = limit
        return self
```

### Structural Subtyping with `typing.Protocol`

Prefer `typing.Protocol` over nominal `abc.ABC` inheritance for ports and collaborators; mark
`@typing.runtime_checkable` only when runtime `isinstance` checks are strictly required:

```python
from typing import Protocol

class PaymentGateway(Protocol):
    async def charge(self, account_id: str, amount_cents: int) -> str: ...
```

### Runtime Boundary Validation vs. Static Types

- Validate untrusted boundaries (HTTP payloads, broker events, config files, external adapter rows) with `pydantic` v2
  or `msgspec`.
- **Never pass unvalidated raw `dict` objects into domain entities or business logic functions.**

---

## 2. Domain Modeling & Architecture

### Clean / Hexagonal Architecture (Ports & Adapters)

Follow explicit repository architecture in root `AGENTS.md` when present. Otherwise, keep dependencies pointing inward:

```text
┌────────────────────────────────────────────────────────┐
│ Infrastructure (FastAPI, SQLAlchemy, Redis, CLI)       │
│   ┌──────────────────────────────────────────────────┐ │
│   │ Application Services / Use Cases                 │ │
│   │   ┌────────────────────────────────────────────┐ │ │
│   │   │ Pure Domain Core (Entities, Value Objects) │ │ │
│   │   └────────────────────────────────────────────┘ │ │
│   └──────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────┘
```

- **Domain Core**: Pure entities, value objects, domain events, domain exceptions, and `Protocol` ports—zero imports of
  FastAPI, SQLAlchemy, Redis, Boto3, or HTTP clients.
- **Application / Use Case Layer**: Orchestrates domain entities and ports (e.g., `RegisterUserUseCase`).
- **Infrastructure Adapters**: Concrete implementations of domain ports (`PostgresOrderRepository`, `FastAPIRouter`).

### Rich Domain Models vs. Anemic Data Models

Encapsulate invariants and state transitions inside entities instead of procedural service functions:

```python
# Bad: Anemic model with external logic
class Order:
    status: str
    items: list[Item]

def cancel_order(order: Order) -> None:
    if order.status == "shipped":
        raise ValueError("Cannot cancel shipped order")
    order.status = "cancelled"

# Good: Rich domain model encapsulating invariants
class Order:
    def __init__(self, order_id: OrderId, items: list[OrderItem]) -> None:
        if not items:
            raise EmptyOrderError("An order must contain at least one item")
        self._id = order_id
        self._items = list(items)
        self._status = OrderStatus.PENDING

    def cancel(self, reason: str) -> None:
        if self._status is OrderStatus.SHIPPED:
            raise OrderCancellationError(f"Cannot cancel order {self._id} because it is already shipped")
        self._status = OrderStatus.CANCELLED
```

### Value Objects, `NewType` & `StrEnum`

Prevent primitive obsession using immutable `@dataclass(frozen=True, slots=True)` value objects, `typing.NewType` IDs,
and `enum.StrEnum`:

```python
from dataclasses import dataclass
from typing import NewType
from uuid import UUID

UserId = NewType("UserId", UUID)
OrderId = NewType("OrderId", UUID)

@dataclass(frozen=True, slots=True)
class Money:
    amount_cents: int
    currency: str

    def __post_init__(self) -> None:
        if self.amount_cents < 0:
            raise NegativeAmountError("Amount cannot be negative")

    def add(self, other: "Money") -> "Money":
        if self.currency != other.currency:
            raise CurrencyMismatchError(f"Cannot add {self.currency} and {other.currency}")
        return Money(self.amount_cents + other.amount_cents, self.currency)
```

### Unit of Work & Transactional Boundaries

Manage database transactions via an async Unit of Work (`async with uow:`); never commit inside individual repository
methods:

```python
from typing import Protocol, Self

class UnitOfWork(Protocol):
    orders: OrderRepository
    customers: CustomerRepository

    async def __aenter__(self) -> Self: ...
    async def __aexit__(self, exc_type: object, exc_val: object, exc_tb: object) -> None: ...
    async def commit(self) -> None: ...
    async def rollback(self) -> None: ...
```

---

## 3. Error Handling & `deslop-please` Module Integrity

### Explicit Domain Exceptions & Traceback Preservation

- Inherit business invariant errors from a base `DomainError(Exception)`:

  ```python
  class DomainError(Exception):
      """Base error for all domain rule violations."""

  class EntityNotFoundError(DomainError):
      """Raised when an aggregate root is not found."""

  class InsufficientFundsError(DomainError):
      def __init__(self, required_cents: int, available_cents: int) -> None:
          super().__init__(
              f"Insufficient funds: required {required_cents} cents, but only {available_cents} available"
          )
          self.required_cents = required_cents
          self.available_cents = available_cents
  ```

- Translate adapter exceptions with `from err` and never swallow exceptions (`except Exception: pass`):

  ```python
  # Bad: Drops context and original stack trace
  try:
      await db.execute(...)
  except DatabaseConnectionError:
      raise RepositoryUnavailableError("Database unavailable")

  # Good: Preserves root cause and diagnostic traceback
  try:
      await db.execute(...)
  except DatabaseConnectionError as err:
      raise RepositoryUnavailableError("Failed to persist order") from err
  ```

- Use explicit `Result[T, E]` types for expected business branching rather than raising exceptions for normal control
  flow.

### `deslop-please` Structural Design Alignment

Design Python packages cleanly to prevent structural slop flagged by `deslop-please --lang py`:

- **`module-cycle`**: Keep package imports acyclic; inject collaborator abstractions via `Protocol` or place shared
  value types in a lower-level module rather than adding circular runtime or `TYPE_CHECKING` tangles.
- **`tangle`**: Keep module boundaries cohesive; avoid cross-layer imports that bypass application or port boundaries.
- **`field-leak`**: Keep internal fields (`_status`, `_items`, DB handles) private and expose narrow behavior methods.
- **`shallow-module`**: Avoid single-function pass-through wrapper modules or ceremonial service classes that add
  indirection without hiding complexity.
