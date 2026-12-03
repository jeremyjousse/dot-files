# Profile: `swift-apple`

Target stack: **Swift 6** (`SWIFT_STRICT_CONCURRENCY: complete`) + **SwiftUI (`@Observable`)** + **Swift Testing** +
**XcodeGen** (`project.yml` as source of truth) targeting **iOS / iPadOS / macOS**.

---

## 1. XcodeGen & Project Structure (`project.yml`)

- **`project.yml` is the single source of truth** for targets, build settings, schemes, and SPM dependencies.
- **`*.xcodeproj` is a generated artifact**: NEVER edit `project.pbxproj` manually. Run `rtk mise run generate`
  (`xcodegen generate`) whenever files or folders are added, moved, renamed, or deleted.
- Enforce in `project.yml` `settings.base`:
  - `SWIFT_VERSION: "6.2"` (or active Swift 6.x toolchain)
  - `SWIFT_STRICT_CONCURRENCY: complete`
  - `SWIFT_TREAT_WARNINGS_AS_ERRORS: YES`
  - `DEAD_CODE_STRIPPING: YES`
  - `ENABLE_USER_SCRIPT_SANDBOXING: YES` (set `NO` only when build plugins/macros require it, documented in `AGENTS.md`)

---

## 2. Shared Architecture Boundary Script (`scripts/check-architecture.sh`)

Never inline `Sources/**/Domain` globs in POSIX `sh` or negate `grep` exit codes with `! grep` (which treats exit `2`
missing paths as `0` success). Use one shared script invoked by both `mise run lint` and CI:

```bash
#!/usr/bin/env bash
set -euo pipefail

failed=0

while IFS= read -r -d '' domain_dir; do
 if grep -rnE --include='*.swift' '(^|[[:space:]])import[[:space:]]+(SwiftData|UIKit|AppKit|CoreData|SwiftUI|Combine)\b' "$domain_dir"; then
  echo "❌ Forbidden UI/persistence import in Domain: $domain_dir"
  failed=1
 fi
 if grep -rnE --include='*.swift' '@(Model|Attribute|Relationship)\b' "$domain_dir"; then
  echo "❌ Forbidden SwiftData macro in Domain: $domain_dir"
  failed=1
 fi
done < <(find Sources Packages -type d -name Domain -print0 2>/dev/null)

for layer in Domain Data Presentation; do
 while IFS= read -r -d '' layer_dir; do
  if grep -rnE --include='*.swift' 'static[[:space:]]+(let|var)[[:space:]]+shared\b' "$layer_dir"; then
   echo "❌ Singleton outside App/: $layer_dir"
   failed=1
  fi
 done < <(find Sources -type d -name "$layer" -print0 2>/dev/null)
done

while IFS= read -r -d '' pres_dir; do
 if grep -rnE --include='*.swift' '(@Query|ModelContext|SwiftDataPersistenceProvider|import[[:space:]]+SwiftData\b)' "$pres_dir"; then
  echo "❌ Direct persistence reference in Presentation: $pres_dir"
  failed=1
 fi
done < <(find Sources -type d -name Presentation -print0 2>/dev/null)

exit "$failed"
```

*(Also include PascalCase filename and no-completion-handler checks in `scripts/check-architecture.sh` when enforced by
the project.)*

---

## 3. `mise.toml` Template

Derive `<ProjectName>` and scheme names directly from `project.yml`, never hardcoded. Resolve the simulator dynamically
via `xcrun simctl` (with `SIMULATOR_NAME` override) and pass `-skipPackagePluginValidation -skipMacroValidation` when
SwiftPM macros/plugins are present.

```toml
[tools]
rumdl = "latest"

[tasks.generate]
description = "Generate Xcode project from project.yml using XcodeGen"
run = "xcodegen generate"

[tasks."build:ios"]
description = "Build the iOS app for simulator (no code signing)"
depends = ["generate"]
run = """
set -eo pipefail
xcodebuild build \
  -project "<ProjectName>.xcodeproj" \
  -scheme "<iOSScheme>" \
  -destination "generic/platform=iOS Simulator" \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_STYLE=Manual
"""

[tasks."build:macos"]
description = "Build the macOS app"
depends = ["generate"]
run = """
set -eo pipefail
xcodebuild build \
  -project "<ProjectName>.xcodeproj" \
  -scheme "<macOSScheme>" \
  -destination "platform=macOS" \
  -configuration Debug
"""

[tasks.build]
description = "Build all configured targets"
depends = ["build:ios", "build:macos"]

[tasks."test:unit"]
description = "Run unit tests on available iOS Simulator"
depends = ["generate"]
run = """
set -eo pipefail
SIM_NAME="${SIMULATOR_NAME:-$(xcrun simctl list devices available -j | python3 -c 'import json,sys; d=json.load(sys.stdin)["devices"]; print(next((dev["name"] for rt,devs in sorted(d.items(), reverse=True) if "iOS" in rt for dev in devs if dev.get("isAvailable") and "iPhone" in dev["name"]), "iPhone 16"))')}"
xcodebuild test \
  -project "<ProjectName>.xcodeproj" \
  -scheme "<TestScheme>" \
  -destination "platform=iOS Simulator,OS=latest,name=${SIM_NAME}" \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_STYLE=Manual
"""

[tasks."lint:swift"]
description = "Verify Swift architecture boundaries"
run = "bash scripts/check-architecture.sh"

[tasks."lint:md"]
description = "Lint Markdown files with rumdl"
run = "rumdl check ."

[tasks.lint]
description = "Verify Swift architecture boundaries and Markdown files"
depends = ["lint:swift", "lint:md"]

[tasks."format:swift:check"]
description = "Check Swift formatting with built-in xcrun swift-format"
run = "xcrun swift-format lint --recursive Sources Tests"

[tasks."format:md:check"]
description = "Check Markdown formatting with rumdl"
run = "rumdl fmt --check ."

[tasks."format:check"]
description = "Check Swift and Markdown formatting"
depends = ["format:swift:check", "format:md:check"]

[tasks."format:swift"]
description = "Format Swift sources with built-in xcrun swift-format"
run = "xcrun swift-format format --in-place --recursive Sources Tests"

[tasks."format:md"]
description = "Format Markdown files with rumdl"
run = "rumdl fmt ."

[tasks.format]
description = "Format Swift and Markdown sources"
depends = ["format:swift", "format:md"]

[tasks.check]
description = "Generate project and verify build"
alias = "typecheck"
depends = ["build"]

[tasks.verify]
description = "Run full verification suite (format:check, lint, build, test:unit)"
depends = ["format:check", "lint", "build", "test:unit"]
```

If `Packages/Domain` exists as a local Swift Package, add `test:domain` running
`swift test --package-path Packages/Domain` for fast simulator-free TDD; if the project is iOS-only or macOS-only, omit
the unused platform task.

---

## 4. `.rtk/filters.toml` Template (Self-Contained)

Parameterize `<ProjectName>` from `project.yml`:

```toml
schema_version = 1

[filters.xcodegen]
description = "Compact XcodeGen project generation output"
match_command = "^(mise\\s+(run\\s+)?generate|xcodegen(\\s+generate)?)\\b"
strip_ansi = true
match_output = [
  { pattern = "Created project at .*\\.xcodeproj", message = "xcodegen: ok (.xcodeproj generated)" },
]
strip_lines_matching = [
  "^\\s*$",
  "^\\[generate\\]\\s*\\$",
  "^⚙️\\s+(Generating|Writing)",
]
max_lines = 20

[[tests.xcodegen]]
name = "condenses clean generation output"
input = """
[generate] $ xcodegen generate
⚙️  Generating plists...
Created project at /repo/App.xcodeproj
"""
expected = "xcodegen: ok (.xcodeproj generated)"

[filters.xcodebuild-build]
description = "Compact xcodebuild build output — strip compile noise, preserve errors and warnings"
match_command = "^(mise\\s+(run\\s+)?build(:\\w+)?|xcodebuild\\s+.*build)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^\\[build.*?\\]\\s*\\$",
  "^Command line invocation:",
  "^\\s+/Applications/Xcode\\.app/",
  "^(Compute(Package|Target)DependencyGraph|Prepare packages|CreateBuildRequest|SendProjectDescription|CreateBuildOperation|GatherProvisioningInputs|CreateBuildDescription|ExecuteExternalTool|CreateBuildDirectory|ClangStatCache|WriteAuxiliaryFile|MkDir|ProcessProductPackaging)",
  "^(Ld|CpResource|GenerateAssetSymbols|CompileAssetCatalogVariant|CompileSwift|CompileSwiftSources|builtin-)\\s*",
  "^note: (Building targets|Target dependency graph)",
  "^--- xcodebuild: WARNING: Using the first of multiple matching destinations",
  "^\\*\\* BUILD SUCCEEDED \\*\\*$",
]
on_empty = "xcodebuild: build ok (** BUILD SUCCEEDED **)"
max_lines = 40
truncate_lines_at = 140

[[tests.xcodebuild-build]]
name = "condenses clean build output"
input = """
[build:macos] $ xcodebuild build -scheme App
** BUILD SUCCEEDED **
"""
expected = "xcodebuild: build ok (** BUILD SUCCEEDED **)"

[[tests.xcodebuild-build]]
name = "preserves warnings even when build succeeds"
input = """
[build:macos] $ xcodebuild build -scheme App
/repo/Sources/App/MainApp.swift:10:5: warning: immutable value 'x' was never used
** BUILD SUCCEEDED **
"""
expected = "/repo/Sources/App/MainApp.swift:10:5: warning: immutable value 'x' was never used"

[[tests.xcodebuild-build]]
name = "preserves swift compiler error"
input = """
/repo/Sources/App/MainApp.swift:14:5: error: cannot find 'Foo' in scope
** BUILD FAILED **
"""
expected = """/repo/Sources/App/MainApp.swift:14:5: error: cannot find 'Foo' in scope
** BUILD FAILED **"""

[filters.xcodebuild-test]
description = "Compact xcodebuild test output — strip runner noise, preserve failures and warnings"
match_command = "^(mise\\s+(run\\s+)?test(:\\w+)?|xcodebuild\\s+.*test)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^\\[test.*?\\]\\s*\\$",
  "^Command line invocation:",
  "^\\s+/Applications/Xcode\\.app/",
  "^(Compute(Package|Target)DependencyGraph|Prepare packages|CreateBuildRequest|SendProjectDescription|CreateBuildOperation|GatherProvisioningInputs|CreateBuildDescription|ExecuteExternalTool|CreateBuildDirectory|ClangStatCache|WriteAuxiliaryFile|MkDir|ProcessProductPackaging|builtin-)",
  "^note: (Building targets|Target dependency graph)",
  "^\\*\\* TEST SUCCEEDED \\*\\*$",
]
on_empty = "xcodebuild: tests passed (** TEST SUCCEEDED **)"
max_lines = 40
truncate_lines_at = 140

[[tests.xcodebuild-test]]
name = "condenses clean test output"
input = """
[test:unit] $ xcodebuild test -scheme AppTests
** TEST SUCCEEDED **
"""
expected = "xcodebuild: tests passed (** TEST SUCCEEDED **)"

[[tests.xcodebuild-test]]
name = "preserves warnings even when tests succeed"
input = """
[test:unit] $ xcodebuild test -scheme AppTests
/repo/Tests/AppTests/SampleTests.swift:8:9: warning: variable 'unused' was never used
** TEST SUCCEEDED **
"""
expected = "/repo/Tests/AppTests/SampleTests.swift:8:9: warning: variable 'unused' was never used"

[filters.rumdl]
description = "Compact rumdl check and fmt output while preserving diagnostics"
match_command = "^rumdl\\s+(check|fmt)\\b"
strip_ansi = true
strip_lines_matching = [
  "^\\s*$",
  "^Success: No issues found in ",
]
on_empty = "rumdl: ok"
max_lines = 40
truncate_lines_at = 140

[[tests.rumdl]]
name = "condenses clean rumdl output"
input = """

Success: No issues found in 24 files (12ms)
"""
expected = "rumdl: ok"

[[tests.rumdl]]
name = "preserves rumdl violations"
input = """
README.md:10:1: [MD022] Expected 1 blank line below heading [*]

Issues: Found 1 issues in 1 file (8ms)
"""
expected = """README.md:10:1: [MD022] Expected 1 blank line below heading [*]
Issues: Found 1 issues in 1 file (8ms)"""
```

---

## 5. Target Architecture, Concurrency & HIG Rules (for `AGENTS.md`)

### Modular Clean Architecture (Vertical Slices)

- **Compiler-Enforced Domain Purity (Preferred for `bootstrap`)**: Extract pure Domain into a local Swift Package
  (`Packages/Domain`) with zero UI/SwiftData dependencies so the compiler guarantees purity and unit tests run via
  `swift test` without booting an iOS Simulator. For single-target/upgrade repos, enforce vertical slice directories
  (`Sources/Features/<Feature>/{Domain,Data,Presentation}/`) via `scripts/check-architecture.sh`.
- **Layer Rules**:
  - **Domain (`Domain/`)**: Pure Swift (`Foundation` only). **FORBIDDEN**: `SwiftUI`, `SwiftData`, `Combine`, `UIKit`,
    `AppKit`, `@Model`, `@Attribute`, `@Relationship`, `@Observable`, `@State`. Typed `Swift.Error` errors; never mask
    errors with `nil`. Use Cases are for multi-step orchestration/invariants—avoid pass-through CRUD wrapper
    boilerplate.
  - **Data (`Data/`)**: `SwiftData` `@Model` classes, mappers (`*Mapper.swift`), adapters, repository implementations.
    **FORBIDDEN**: `SwiftUI`, `Combine`.
  - **Presentation (`Presentation/`)**: SwiftUI views + `@Observable` ViewModels (never
    `ObservableObject`/`@Published`). **FORBIDDEN**: direct `SwiftData` (`@Query`, `@ModelContext`); inject dependencies
    via Initializer Injection (`Sources/App/` only—no `static let shared` singletons outside `App/`).

### Swift 6 Concurrency, SwiftData Efficiency & Accessibility

- **Actor Isolation & Lifecycle**: Keep ViewModels `@MainActor` and offload heavy SwiftData persistence, imports, or
  parsing to `@ModelActor` / background actors. Bind view async work to `.task(id:)` (automatic cancellation on view
  disappearance) rather than uncancelled `Task {}` inside `onAppear`.
- **Bounded Queries & Deterministic Tests**: Always push filtering/limits into `FetchDescriptor` (`predicate`, `sortBy`,
  `fetchLimit`) instead of loading whole tables into memory. Inject `Clock` / `DateProvider` for time-dependent logic.
- **Accessibility & Localization**: Use String Catalogs (`.xcstrings`) for user-facing strings, respect Dynamic Type,
  and provide VoiceOver labels/hints on icon-only controls.

### Apple Multi-Platform HIG Rules

- **macOS CRUD Forms**: Navigate via `navigationDestination` inside `NavigationSplitView` — **NEVER** use `.sheet` or
  `.popover` for create/edit CRUD forms on macOS. Use `@Environment(\.dismiss)` (never `onDismiss` callbacks).
- **iOS CRUD Forms**: Present modal Add/Edit flows with `.sheet` on compact screens; minimum 44x44pt touch targets.
- **Platform Splitting**: Split diverging views into `<Entity>DetailView.swift`, `<Entity>DetailMacView.swift`
  (`#if os(macOS)`), and `<Entity>DetailIOSView.swift` (`#if os(iOS)`). Guard platform-only modifiers
  (`.navigationBarTitleDisplayMode` -> `#if os(iOS)`, `.windowStyle` -> `#if os(macOS)`) and wrap UIKit/AppKit color &
  pasteboard APIs in shared helpers.

---

## 6. GitHub CI (`.github/`)

- **`workflows/pr-review.yml`**:
  - Top-level `permissions: contents: read`,
    `concurrency: { group: pr-${{ github.head_ref }}, cancel-in-progress: true }`.
  - **Job 1 — `architecture-conformance` (`runs-on: ubuntu-latest`, `timeout-minutes: 10`)**: runs
    `bash scripts/check-architecture.sh` (fast & free).
  - **Job 2 — `build-and-test` (`runs-on: macos-latest`, `timeout-minutes: 30`)**: add
    `paths-ignore: ['**/*.md', 'docs/**']` on workflow triggers/job filters to avoid macOS runner spend on docs-only
    PRs; setup via `jdx/mise-action` + cache `.build/SourcePackages` -> pass
    `-clonedSourcePackagesDirPath .build/SourcePackages` -> `mise run build` -> `mise run test:unit`.
