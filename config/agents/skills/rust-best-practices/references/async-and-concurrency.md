# Rust Async, Concurrency & SQLite Reference

Companion reference for [`rust-best-practices`](../SKILL.md), covering real-world Tokio runtime pitfalls, lock
discipline, broadcast channels, cancellation safety, and SQLite transaction boundaries.

---

## 1. Never Block Async Worker Threads

Calling blocking APIs directly inside `async fn` stalls Tokio worker threads, starves unrelated tasks, and causes
tail-latency spikes or deadlocks.

- **Offload blocking work**:
  - Replace `std::fs::*` with `tokio::fs::*` (or `spawn_blocking` for multi-step file operations like DB copies).
  - Replace `std::process::Command::status()` / `.output()` with `tokio::process::Command` or `spawn_blocking`.
  - Offload synchronous OS IPC (`keyring`, `osascript`, mDNS shutdown) and CPU-heavy loops (audio decoding, PDF
    rendering, image thumbnailing, CSV parsing) via `tokio::task::spawn_blocking`.
- **Never fall back to synchronous CPU work on the async thread**: If `spawn_blocking(...).await` fails (`JoinError`),
  propagate or log the error—never call the synchronous fallback inside `.unwrap_or_else(...)` on the async worker.
- **Never mark a non-awaiting function `async`**: Functions with zero `.await` points (such as `pub async fn new(...)`)
  add unnecessary state-machine overhead and mislead callers.

---

## 2. Lock Scoping & State Consolidation

### Never Hold Locks Across `.await` (or Blocking I/O)

- Enable Clippy's `await_holding_lock = "deny"`.

- Clone cheap `Arc`-backed handles (`SqlitePool`, `reqwest::Client`, `Arc<Config>`) inside a short lexical scope and
  **drop the lock guard before awaiting**:

  ```rust
  // Bad: holds RwLockReadGuard across VACUUM INTO and file I/O
  let guard = self.pool.read().await;
  let pool = guard.as_ref().ok_or(AppError::NotInitialized)?;
  sqlx::query("VACUUM INTO ?").bind(&dest).execute(pool).await?;

  // Good: clone the Arc-backed pool and release the guard immediately
  let pool = {
      let guard = self.state.read().await;
      guard.as_ref().ok_or(AppError::NotInitialized)?.pool.clone()
  };
  sqlx::query("VACUUM INTO ?").bind(&dest).execute(&pool).await?;
  ```

- **Never perform `std::fs` or network/keyring I/O while holding a `std::sync::RwLock`/`Mutex`**.

### Consolidate Co-Dependent State Under One Lock

- When two values must transition atomically (such as `pool: Option<SqlitePool>` and `active_user_id: Option<i64>`),
  store them together in a single `RwLock<Option<ActiveDb>>` instead of two separate `RwLock` fields. This eliminates
  inconsistent intermediate states and lock-ordering deadlocks.

### Choose the Right Synchronization Primitive

| Scenario | Preferred Primitive | Avoid |
| --- | --- | --- |
| Short critical section, never held across `.await` | `std::sync::Mutex` / `std::sync::RwLock` (or `parking_lot`) | `tokio::sync::Mutex` (unnecessary async overhead) |
| Lock genuinely held across `.await` | `tokio::sync::Mutex` / `tokio::sync::RwLock` | `std::sync::Mutex` (can deadlock the runtime) |
| Immutable shared handle (`Arc<dyn Provider>`) | Plain `Arc<T>` directly in app state | `Mutex<AppState>` wrapping immutable `Arc` fields |
| Production lock acquisition on `std::sync` locks | Explicit poison handling or `parking_lot` | Scattered `.read().unwrap()` / `.write().unwrap()` |

### Protect In-Progress Sets with RAII Guards

When tracking active jobs (`in_progress: HashSet<TrackId>`) across async tasks, bind removal to a `Drop` guard rather
than calling `.remove(&id)` manually before every `return`. Manual cleanup leaks the entry forever if the task panics or
is cancelled at an `.await` point:

```rust
struct InProgressGuard {
    set: Arc<std::sync::Mutex<HashSet<String>>>,
    id: String,
}

impl Drop for InProgressGuard {
    fn drop(&mut self) {
        if let Ok(mut guard) = self.set.lock() {
            guard.remove(&self.id);
        }
    }
}
```

---

## 3. Handle `broadcast::RecvError::Lagged` Explicitly

Using `while let Ok(event) = receiver.recv().await` on a `tokio::sync::broadcast::Receiver` **permanently terminates the
consumer loop** the first time a burst exceeds channel capacity (`RecvError::Lagged(skipped)`):

```rust
use tokio::sync::broadcast::error::RecvError;

loop {
    match receiver.recv().await {
        Ok(event) => handle_event(event).await,
        Err(RecvError::Lagged(skipped)) => {
            tracing::warn!(skipped, "event consumer lagged; continuing");
        }
        Err(RecvError::Closed) => break,
    }
}
```

---

## 4. SQLite Transaction & Query Discipline

- **Never hold a SQLite write transaction open across disk or network I/O**: SQLite allows a single writer at a time.
  Perform file copies, image decoding, and thumbnail generation outside the transaction (or commit metadata first and
  clean up deterministically on failure).
- **Always wrap check-then-mutate flows in a transaction**: Checking reference counts, verifying ownership/deposit
  state, or summing payments before `UPDATE`/`DELETE` outside a transaction creates TOCTOU race conditions.
- **Avoid N+1 loops and redundant queries**:
  - Wrap bulk inserts/updates in a single transaction and batch lookups (`IN (...)` or preloaded maps) instead of
    issuing 2–4 queries per item.
  - Use `SELECT EXISTS(SELECT 1 FROM ... WHERE ...)` instead of `SELECT COUNT(*)` for boolean existence checks.
  - Skip duplicate filtered/unfiltered `COUNT(*)` queries when no filter is active, and check `rows_affected() == 0` on
    updates instead of running an extra existence `SELECT` before `UPDATE`.
  - Use `sqlx::QueryBuilder` instead of hand-concatenated SQL strings + `AssertSqlSafe`.

---

## 5. Cancellation Safety & `Send` / `Sync` Discipline

- **Cancellation safety (`tokio::select!`)**: Remember that dropping a future at an `.await` point cancels it
  immediately. Only place cancellation-safe futures directly in `select!` branches (for example, `channel.recv()` is
  cancellation-safe; partially reading framed buffers or mutating shared state across two `.await` points without a
  guard is not).
- **`Send` & `Sync` in public async APIs**:
  - Prefer `async fn` over manual `-> impl Future` in inherent methods (`M-ASYNC-FN`).
  - Avoid public `async fn` inside traits when downstream callers need `Send` bounds (use explicit
    `fn foo(&self) -> impl Future<Output = ...> + Send` or `trait-variant` when `Send` futures are required).
  - Never leave a non-`Send` local (such as `Rc<T>` or `std::sync::MutexGuard`) live across an `.await` point.
- **Monotonic timers for expirations**: Measure token TTLs and cache expirations with `tokio::time::Instant` /
  `std::time::Instant` instead of wall-clock `SystemTime` epoch integers (`u128`), which jump on NTP or clock changes.
