# Rust Anti-Patterns Catalog (AI Slop -> Idiomatic Rust)

Companion reference for [`rust-best-practices`](../SKILL.md). Every entry below represents a recurring production bug or
AI-generated anti-pattern with its idiomatic Rust replacement—useful both as an agent guardrail and as a human study
guide.

---

## 1. UTF-8 Byte-Index Slicing (`&s[..n]`)

`str::len()` returns bytes, not Unicode scalar values. Indexing across a multi-byte character (`é`, `€`, emoji) panics
at runtime.

```rust
// Bad: panics on multi-byte UTF-8 input like "2026-01-éé" or non-JPEG data URLs
let date = if s.len() >= 10 { &s[..10] } else { s };
let payload = &data_url[23..];

// Good: UTF-8 boundary-safe slicing and delimiter helpers
let date = s.get(..10).unwrap_or(s);
let (_, payload) = data_url.split_once(',').ok_or(ParseError::MissingComma)?;
```

---

## 2. Panicking `From<T>` & Untrusted Indexing

`From<T>` is a contract for **infallible** conversions. Parsing external strings or slicing unvalidated splits must
return `Result` via `TryFrom<T>` and use safe combinators.

```rust
// Bad: panics on malformed input
impl From<String> for TrackSpec {
    fn from(raw: String) -> Self {
        let parts: Vec<&str> = raw.split(" - ").collect();
        Self { artist: parts[0].to_owned(), title: parts[1].to_owned() }
    }
}

// Good: explicit fallible conversion with zero intermediate Vec
impl TryFrom<&str> for TrackSpec {
    type Error = ParseTrackError;

    fn try_from(raw: &str) -> Result<Self, Self::Error> {
        let Some((artist, title)) = raw.split_once(" - ") else {
            return Err(ParseTrackError::InvalidFormat);
        };
        Ok(Self { artist: artist.trim().to_owned(), title: title.trim().to_owned() })
    }
}
```

Similarly, iterate pairs with `samples.chunks_exact(2)` instead of `samples[i + 1]`, guard `page - 1` with
`page.saturating_sub(1)` (or `NonZeroU32`), and validate numeric bounds before `as i64`.

---

## 3. Cloning Getters

Returning owned `String`/`Vec` from getters forces full heap clones even for cheap checks like `.picture().is_some()`.

```rust
// Bad: clones an entire base64 JPEG just to test presence
pub fn picture(&self) -> Option<String> {
    self.picture.clone()
}

// Good: zero-copy borrowed view; caller clones only if ownership is needed
#[must_use]
pub fn picture(&self) -> Option<&str> {
    self.picture.as_deref()
}
```

---

## 4. Recompiling Regexes/Selectors & O(n²) String Loops

```rust
// Bad: compiles regex on every call (including inside bulk loops)
fn artist_title_regex() -> Regex {
    Regex::new(r"^(.+) - (.+)$").unwrap()
}

// Bad: O(n²) byte shifting and per-character heap String allocations
while name.starts_with('.') {
    name.remove(0);
}
let encoded: String = url.chars().map(|c| String::from(c)).collect();

// Good: compiled once via std::sync::LazyLock (std since Rust 1.80)
use std::sync::LazyLock;

static ARTIST_TITLE_RE: LazyLock<Regex> = LazyLock::new(|| {
    #[expect(clippy::expect_used, reason = "compile-time constant regex literal")]
    Regex::new(r"^(.+) - (.+)$").expect("static regex literal is valid")
});

// Good: zero-copy trim and single-allocation / crate-backed encoding
let clean = name.trim_start_matches('.');
```

Use `std::io::Write` (`write!(buf, ...)`) directly into `Vec<u8>` instead of building temporary `format!` strings only
to append `.as_bytes()`.

---

## 5. `broadcast::Receiver` Killed on `RecvError::Lagged`

```rust
// Bad: exits permanently on the first burst exceeding channel capacity
while let Ok(event) = receiver.recv().await {
    process(event).await;
}

// Good: log lag and keep consuming until the channel actually closes
loop {
    match receiver.recv().await {
        Ok(event) => process(event).await,
        Err(tokio::sync::broadcast::error::RecvError::Lagged(skipped)) => {
            tracing::warn!(skipped, "broadcast receiver lagged");
        }
        Err(tokio::sync::broadcast::error::RecvError::Closed) => break,
    }
}
```

---

## 6. Blocking I/O Inside `async fn`

```rust
// Bad: stalls a Tokio worker thread
async fn open_in_viewer(path: &Path) -> Result<(), AppError> {
    std::process::Command::new("open").arg(path).status()?;
    Ok(())
}

// Good: async subprocess (or tokio::task::spawn_blocking for sync APIs)
async fn open_in_viewer(path: &Path) -> Result<(), AppError> {
    tokio::process::Command::new("open").arg(path).status().await?;
    Ok(())
}
```

---

## 7. Holding Locks Across `.await` & Split Locks

```rust
// Bad: holds RwLockReadGuard across async DB call and uses two separate locks
let pool_guard = self.pool.read().await;
let user_guard = self.active_user_id.read().await;
query_user(pool_guard.as_ref().unwrap(), *user_guard).await?;

// Good: single lock for co-dependent state; clone Arc-backed pool and drop guard first
let (pool, user_id) = {
    let guard = self.active.read().await;
    let active = guard.as_ref().ok_or(AppError::NotInitialized)?;
    (active.pool.clone(), active.user_id)
};
query_user(&pool, user_id).await?;
```

---

## 8. Stringifying Typed Errors & Swallowing Failures

```rust
// Bad: destroys typed variants & #[source] even when From<DomainError> exists
use_case.execute(cmd).await.map_err(|e| InfraError::Domain(e.to_string()))?;

// Bad: silently drops persistence failure and returns Ok(())
let _ = std::fs::File::create(&path);

// Bad: silently drops configured timeouts/headers if builder fails
let client = reqwest::Client::builder().timeout(dur).build().unwrap_or_default();

// Good: propagate typed errors via ? and From / thiserror
use_case.execute(cmd).await?;
let file = std::fs::File::create(&path)?;
let client = reqwest::Client::builder().timeout(dur).build()?;
```

---

## 9. Primitive Obsession & Parallel Invalid States

```rust
// Bad: allows payment_type == Check with check == None, plus float money
struct ValidatedPayment {
    amount: f64,
    amount_cents: i64,
    payment_type: i64,
    check: Option<BankCheck>,
}

// Good: illegal states are unrepresentable at compile time
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Cents(i64);

#[derive(Debug, Clone)]
pub enum PaymentMethod {
    Check(BankCheck),
    Card,
    Cash,
    Transfer,
}

#[derive(Debug, Clone)]
pub struct ValidatedPayment {
    pub amount: Cents,
    pub method: PaymentMethod,
}
```

---

## 10. Unhardened Serde Input DTOs & Redundant `Deserialize`

```rust
// Bad: frontend typo `patientId` silently deserializes `patient_id` as None
#[derive(Deserialize)]
pub struct PaymentFilter {
    pub patient_id: Option<i64>,
}

// Bad: output-only view unnecessarily derives Deserialize
#[derive(Serialize, Deserialize)]
pub struct PatientView { /* ... */ }

// Good: fail loudly on unknown input fields; derive only Serialize on responses
#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct PaymentFilter {
    pub patient_id: Option<PatientId>,
}

#[derive(Debug, Serialize)]
pub struct PatientView { /* ... */ }
```

---

## 11. Assertion-Less Smoke Tests

```rust
// Bad: always passes even if parse_rfc_date silently falls back to Utc::now()
#[test]
fn test_parse_date() {
    let dt = parse_rfc_date("2026-01-15T10:00:00Z");
    println!("{dt:?}");
}

// Good: asserts exact expected behavior and error/edge cases
#[test]
fn parses_valid_rfc3339_timestamp() {
    let dt = parse_rfc_date("2026-01-15T10:00:00Z").expect("valid RFC3339 date");
    assert_eq!(dt.format("%Y-%m-%d").to_string(), "2026-01-15");
}
```

---

## 12. `#[cfg(test)]` Pollution in Production Types

```rust
// Bad: test hooks leaked into the production struct layout
pub struct AppleMusicProvider {
    cache: Arc<RwLock<Cache>>,
    #[cfg(test)]
    mock_runner: Option<Box<dyn Fn(&str) -> String + Send + Sync>>,
}

// Good: small seam trait (production impl uses real runner; test impl uses fake)
pub trait ScriptRunner: Send + Sync {
    fn run(&self, script: &str) -> Result<String, ScriptError>;
}

pub struct AppleMusicProvider<R = OsascriptRunner> {
    cache: Arc<RwLock<Cache>>,
    runner: R,
}
```
