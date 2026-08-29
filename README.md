# CountryEntryApp

An MVP iOS prototype that tells you whether you need a visa to enter a country, based on your passport.

## What this is

A Tier 1 (data-only) MVP: pick your passport country and a destination, and the app looks up the entry
requirement — visa-free, visa on arrival, eTA, e-visa, visa required, or no admission — entirely offline,
from a dataset bundled inside the app. No network calls, no API keys, no backend.

This deliberately does **not** yet ask about residency, purpose of travel, or length of stay — see
"What's next" below.

## Data source

- **Source:** [imorte/passport-index-data](https://github.com/imorte/passport-index-data), MIT licensed,
  itself sourced from [passportindex.org](https://www.passportindex.org).
- **Coverage:** 199 countries as both passport and destination (~39,400 pairs).
- **Snapshot date:** the upstream dataset's own "last updated" line reads **17 February 2026**.
- Bundled as two JSON files in `Resources/`: `countries.json` (code + name for the pickers) and
  `requirements.json` (the full passport → destination → requirement lookup table).

**Important:** this dataset is community-sourced and updated infrequently (no fixed schedule upstream).
Passport Index's own FAQ tells users to confirm actual visa policy with an embassy before travel — this
app's disclaimer text says the same thing to every user, every time, on purpose.

## What's next (not in this MVP)

Per the project's data-source research, the long-term architecture is two-tier:

1. **Tier 1 (this MVP):** the free, offline, bundled dataset — good for "should I even be worried about
   a visa," instant and free to run at any scale.
2. **Tier 2 (future):** a paid, high-frequency source (e.g. Sherpa or IATA Timatic) queried live, but only
   on a "Verify now" action at the actual moment of booking/travel — where real freshness is worth paying for.

Also not yet built: residency-based rules, purpose-of-travel distinctions, length-of-stay edge cases, and
the "last verified" / provenance UX described in the project's architecture notes.

## Project structure

```
CountryEntryApp/
├── Sources/                  # Swift source — drop these into your Xcode project
│   ├── CountryEntryAppApp.swift
│   ├── ContentView.swift
│   ├── CountryPickerView.swift
│   ├── Models.swift
│   └── DataStore.swift
├── Resources/                 # Bundled data — add to your Xcode project target
│   ├── countries.json
│   └── requirements.json
├── SETUP.md                   # Step-by-step Xcode setup instructions
└── README.md                  # This file
```

See `SETUP.md` for how to turn this into a runnable Xcode project.
