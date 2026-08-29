# CountryEntryApp — project context for Claude Code

This file is a full handoff of everything worked out in a prior Cowork (claude.ai) session, before the
project moved here to Claude Code. Read this before doing anything else in this repo.

## Product vision

An iOS app that tells a traveler what they need to enter a country, personalized to their exact
situation: citizenship, passport, residency status, purpose of travel, and length of stay. The
differentiator versus existing apps is depth of personalization and being upsell-free — most competitors
(iVisa, Atlys, VisaHQ) are visa-processing businesses using a "checker" as lead-gen for paid applications;
none do residency- or purpose-of-travel-aware personalization. Sherpa is the closest match in spirit but
is mostly B2B/embedded in airline booking flows, not a standalone consumer app.

## Data architecture — RESOLVED, two-tier strategy

**Tier 1 (built, this MVP):** a free, MIT-licensed, offline bilateral lookup table — passport ×
destination → requirement. Source: [`imorte/passport-index-data`](https://github.com/imorte/passport-index-data)
(2026-active successor to `ilyankou/passport-index-dataset`), built from passportindex.org data.
MIT license explicitly permits caching/redistribution, which is what makes bundling this data directly
in the app (and in this git repo) legally clean — unlike scraping a paid API's data, which would likely
violate its ToS. Caveat: this dataset updates infrequently (no fixed schedule; last commit used was
2026-03-01, upstream's own "last updated" line says 17 February 2026) — good for "should I be worried
about a visa," not authoritative enough to be the sole source of truth long-term.

**Tier 2 (future, not built):** a paid, high-frequency live-verification layer (Sherpa's Requirements
API or IATA Timatic) queried only on a "Verify now" action at the moment of actual booking/travel
decision — not on every browse. Because it only fires on low-volume, high-intent moments, even
per-transaction pricing (Timatic ~€0.1364/transaction) stays affordable. This is what buys real
freshness (Timatic updates up to 200x/day) that no free dataset can match. Pair with a visible
"last verified" timestamp in the UI so the app is honest about data provenance/age — no competitor
reviewed does this well, and it's a real differentiation opportunity.

**Structural finding that applies to ANY future work here:** every visa-data source reviewed (free and
paid) is a bilateral table only — passport × destination → one rule. None have residency or
purpose-of-travel as first-class dimensions. The app's personalization angle requires a rules/override
layer built on top of the base table — it cannot come from any API or dataset alone. This is the core
unbuilt piece of the product.

Full research detail (API pricing comparisons, ToS considerations, licensing analysis) lives in the
Claude Project "Country_ENTRY_App" (`claude/data-source-research.md`) if deeper history is ever needed —
but the summary above is what actually matters going forward.

## Current state of this repo

A Tier 1-only MVP was built and committed here by the prior Cowork session:

```
CountryEntryApp/
├── CLAUDE.md               # this file
├── README.md                # product/data overview
├── SETUP.md                 # (now partially superseded — see "What Claude Code should do differently" below)
├── .gitignore
├── Sources/
│   ├── CountryEntryAppApp.swift   # @main app entry point
│   ├── ContentView.swift          # two country-picker rows + result card
│   ├── CountryPickerView.swift    # searchable sheet-based country picker
│   ├── Models.swift                # Country, RequirementEntry, RequirementCategory (label/color/summary)
│   └── DataStore.swift             # loads bundled JSON, offline lookup, exposes DataStore.dataAsOf
└── Resources/
    ├── countries.json          # 199 {code, name} entries
    └── requirements.json       # nested passport→destination→{status, days}, 39,402 pairs
```

Local git repo: initialized, branch `main`, one commit so far. **Not yet pushed to GitHub** — the prior
session had no way to authenticate to GitHub (see below).

The Swift code has been carefully written and reviewed but **never actually compiled** — the prior
session had no access to a real Swift toolchain to verify it. Treat it as a strong first draft, not a
verified build. First priority is getting it building and running in Simulator.

App behavior implemented: pick a passport country, pick a destination, see the requirement category
(Visa Free / Visa on Arrival / eTA / e-Visa / Visa Required / No Admission), allowed stay duration, and
a disclaimer showing the data snapshot date + "confirm with an embassy" note. Entirely offline, no
network calls, no residency/purpose/duration inputs yet (intentionally out of scope for this MVP).

## Why this moved from Cowork to Claude Code

The prior session ran in Cowork (claude.ai), which bridges to the local Mac through a sandboxed Linux VM
(`device_bash`) — it could read/write files in connected folders, but had **no access to the real macOS
toolchain**: no Xcode, no `xcodebuild`, no `swift`, no `gh` CLI, and no general network egress. It could
generate files but never compile or run anything, and could never authenticate to GitHub (no connector
was reachable from that session despite the user configuring one in Claude.ai settings — likely a
session-boundary/propagation issue, never fully resolved).

Claude Code runs natively in this actual Mac terminal, so **both blockers should just disappear**:
- Real `xcodebuild` / Swift toolchain access — can actually compile and catch errors, not just write
  code and hope.
- Real `git`/`gh` — whatever auth is already set up in this Terminal (SSH keys, `gh auth status`, macOS
  keychain credentials) should just work for pushing to GitHub, no token workaround needed.

## What Claude Code should do differently from the old SETUP.md plan

The old `SETUP.md` assumed a human has to manually create the Xcode project via the GUI wizard, because
the Cowork session couldn't safely hand-author a `.xcodeproj` file or run Xcode itself. That constraint
is gone here. Recommended approach instead:

1. Check what's actually available: `xcodebuild -version`, `swift --version`, `which xcodegen`,
   `git status`, `gh auth status`.
2. If `xcodegen` isn't installed, consider `brew install xcodegen` — it can generate a valid
   `.xcodeproj` non-interactively from a YAML spec, avoiding both manual GUI steps and the risk of a
   hand-written `project.pbxproj` being subtly wrong. Write a `project.yml` targeting iOS, SwiftUI,
   pointing at `Sources/` and `Resources/`, then `xcodegen generate`.
3. Build it: `xcodebuild -scheme CountryEntryApp -destination 'platform=iOS Simulator,name=iPhone 15'
   build` (adjust simulator name to what's installed) — actually catch compile errors this time.
4. Fix whatever doesn't compile (again: the Swift source has never been verified against a real
   compiler).
5. Push the existing local commit to a new GitHub repo — `gh repo create CountryEntryApp --private
   --source=. --push` if `gh` is authenticated, otherwise create the repo via `gh repo create` after
   `gh auth login`.
6. Add a GitHub Actions workflow (`.github/workflows/ios.yml`) that runs on a macOS runner and does
   `xcodebuild build` (and ideally a basic test target) on every push — this was planned but never
   built in the prior session.
7. Only after the MVP actually builds and runs: move on to the unbuilt product work — the
   residency/purpose-of-travel rules layer, and eventually the Tier 2 "Verify now" integration.

## Open questions / future work (carried over, still unresolved)

- Which Tier 2 provider to pursue (Sherpa vs. Timatic) once ready to talk to sales — pricing wasn't
  finalized, only researched.
- Design of the personalization rules/override layer (citizenship + passport + residency + purpose +
  length of stay → requirement), since no data source provides this directly.
- The "last verified" / data-provenance UX in the actual product, not just conceptually.
- App icon, launch screen, accessibility pass — none done yet.
