# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Product

LifeFlow lets users compose long-term **Life Goals** from five categories of **Micro Goals** they create first:

- **Places** — destinations to visit or live in
- **Career** — roles, companies, milestones
- **Financial** — income, savings, investments targets
- **Goods** — assets to acquire (premium)
- **Skills** — things to learn (premium)

Each micro goal has a target date. A `LifeGoal` is a parent record that links one of each (and arrays for goods/skills), and its `startDate`/`endDate` are derived from the min/max of its children's `dueDate`. The "Micro Goals" tab is the per-category CRUD entry; the "Life Goals" tab is where users build composites via `SaveLifeGoalScreen`.

## Build & Run

This project is opened inside Xcode. Prefer the `xcode-tools` MCP commands:

- **Build:** `mcp__xcode-tools__BuildProject`
- **Per-file diagnostics (fast):** `mcp__xcode-tools__XcodeRefreshCodeIssuesInFile`
- **REPL-style probing:** `mcp__xcode-tools__ExecuteSnippet`

There is **no test target** in the project right now. Per the repo style guidelines, new tests should use the Swift Testing framework (`import Testing`) and XCUIAutomation for UI tests — not XCTest. The deployment target is **iOS 26.0+** and Swift language version is 5.0.

## Architecture

### Persistence — SwiftData + CloudKit

`LifeFlowApp.swift` constructs a single `ModelContainer` over the six `@Model` types (`PlaceGoal`, `CareerGoal`, `FinancialGoal`, `GoodGoal`, `SkillGoal`, `LifeGoal`) with `cloudKitDatabase: .automatic` and `autosaveEnabled = true`. The entitlements file declares the `iCloud.br.com.pedroschwarz.LifeFlow` container.

**CloudKit constraint:** every stored property on every `@Model` has a default value and relationships use `.nullify`. Do not add non-optional properties without defaults, and do not change delete rules to `.cascade` without verifying CloudKit compatibility. Image data uses `@Attribute(.externalStorage)`.

**Linking model:** each micro goal has an optional `lifeGoal: LifeGoal?` back-reference. `LifeGoal` declares the inverse via `@Relationship(deleteRule: .nullify, inverse: \PlaceGoal.lifeGoal)` etc. The computed `isLinked` on each micro goal is the canonical "is this already part of a Life Goal?" check, and `SaveLifeGoalScreen` uses `#Predicate { $0.lifeGoal == nil }` queries to show only unlinked items (with the currently selected ones added back in edit mode).

### UI — SwiftUI, MVVM, no Combine

- State is managed with `@Observable` classes (e.g. `AppViewModel`) and SwiftUI property wrappers. Do **not** introduce Combine — use `async`/`await`.
- `HomeScreen` is the root `TabView` after the auth gate, with three tabs driven by `AppViewModel.selectedTab` (a `Hashable` enum). Cross-tab navigation goes through `viewModel.goToSettings()` rather than direct binding manipulation.
- Each tab owns its own `NavigationStack` + `NavigationPath` plus a local `Routes` enum (`LifeGoalsRoutes`, `MicroGoalsRoutes`). Add new destinations by extending the enum and the `navigationDestination` switch.
- `View+Extensions.swift` provides a custom `.if(_:transform:)` modifier used widely for premium-gated styling.

### Auth Gate

`LifeFlowApp` shows `SplashScreen` → `UnlockAppScreen` → `HomeScreen` based on `AppViewModel.isAuthenticated`. `LocalAuthService` wraps `LAContext` with `deviceOwnerAuthentication` (biometrics + passcode fallback) and is called on every launch via `.task`.

### Premium / Subscriptions

`SubscriptionsService` is a StoreKit 2 singleton (`.shared`). **`isPremium` is currently hardcoded to `true` and most of the StoreKit body is commented out** — the paywall was removed (see commit `c5c3c4f`). Premium gating logic still exists throughout the UI (3-goal limit on `LifeGoalsScreen`, locked Goods/Skills tiles in `MicroGoalsScreen`, AI button enabled state). Keep the gating code intact when editing — it will be re-enabled. Do not delete the `.if(isNotPremium)` branches.

### On-Device AI — FoundationModels

This project uses Apple's `FoundationModels` framework (on-device LLM via the Apple Intelligence stack). The patterns:

- **Generable types** (`GeneratedSuggestion`, `Itinerary`, `DayPlan`, `Activity`) declared with `@Generable` + `@Guide` annotations describe the structured output schema.
- **Sessions** are `LanguageModelSession(instructions:)` constructed once with a long natural-language prompt that includes `.example` static values from the Generable types to anchor the schema. `session.prewarm()` is called eagerly.
- **Streaming generation:** `AIItineraryGeneratorService` uses `session.streamResponse(to:generating:)` and reads `Itinerary.PartiallyGenerated` updates — the `.PartiallyGenerated` types are auto-synthesized by `@Generable`, and the `toItinerary()` extensions handle partial-to-full conversion.
- **One-shot generation:** `AISuggestionsService` and `AIRelevantPlaceService` use `session.respond(to:generating:)`.
- All AI prompts append `localeInstructions()` (see `String+Helpers.swift`) so output language follows the user's locale.

The three AI services have distinct roles: `AISuggestionsService` (shared, mutating `resetSession()` per new flow) generates micro-goal suggestions; `AIRelevantPlaceService` resolves a place-goal name into a `"Country, City"` string for MapKit geocoding; `AIItineraryGeneratorService` streams trip itineraries (instantiated per-place, `@MainActor`).

### Localization

UI strings use `String(localized: ".key", defaultValue: "…")` against `Resources/Localizable.xcstrings`. The catalog supports en, de, es, fr, pt-BR (also reflected in `Resources/InfoPlist.strings/`). When adding user-facing copy, use the localized form even if the catalog entry doesn't exist yet — Xcode will pick it up.

## Style Conventions Specific to This Repo

- Custom currency-aware display via `@AppStorage("financialCurrency")` (default `"USD"`) and `CurrencyText` component — read this rather than formatting `Decimal` ad-hoc.
- Tab and category coloring uses asset catalog colors named after the categories (`.places`, `.career`, `.financial`, `.goods`, `.skills`). Reuse these instead of hardcoding hex.
- `@AppStorage` flags drive onboarding flow: `appCycle`, `showTutorial`, `showPremiumTutorial`, `showClearFlowPromo`. The 10th app launch triggers `requestReview()` in `HomeScreen.updateAppCycleAndRequestReview()`.
