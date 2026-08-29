# Setup: turning this into a runnable Xcode project

I can't run Xcode myself, so this last part is manual — but it's mostly drag-and-drop and takes a few minutes.

## 1. Create the Xcode project

1. Open Xcode → **File → New → Project**.
2. Choose **iOS → App**, click Next.
3. Product Name: `CountryEntryApp`. Interface: **SwiftUI**. Language: **Swift**.
   Uncheck "Use Core Data" and "Include Tests" (not needed for this MVP).
4. Save location: choose **this folder** (the `CountryEntryApp` folder this file is in).
   Xcode will create a nested `CountryEntryApp/CountryEntryApp/` subfolder plus
   `CountryEntryApp.xcodeproj` — that's normal Xcode behavior, not a mistake.
5. If Xcode offers "Create Git repository on my Mac", you can leave it **unchecked** — a git repo is
   already initialized in this folder.

## 2. Add the provided files

1. In Xcode's Project Navigator, **delete** the auto-generated `ContentView.swift` (Move to Trash).
   Keep the auto-generated `CountryEntryAppApp.swift` file for now — you'll replace its contents next.
2. Drag all five files from this folder's `Sources/` into the Xcode project navigator (into the
   `CountryEntryApp` group), including replacing the app entry point file. Make sure **"Copy items if
   needed"** is checked and the **CountryEntryApp target** is checked.
3. Drag `countries.json` and `requirements.json` from `Resources/` into the same project navigator.
   Again check "Copy items if needed" and the app target. These need to be in "Copy Bundle Resources"
   (Xcode does this automatically when you check the target box).

## 3. Build and run

Press **Cmd+R** with an iOS Simulator selected. You should see "Entry Check" with two rows — tap either
to search and pick a country, then see the result appear once both are set.

## 4. Push to GitHub

A local git repo has already been initialized in this folder with an initial commit. To publish it:

**If you have the `gh` CLI installed and authenticated:**
```bash
cd ~/Claude/Projects/CountryEntryApp
gh repo create CountryEntryApp --private --source=. --push
```

**Otherwise:**
1. Create a new empty repository on [github.com/new](https://github.com/new) named `CountryEntryApp`
   (don't initialize it with a README — this folder already has one).
2. Then run:
```bash
cd ~/Claude/Projects/CountryEntryApp
git remote add origin https://github.com/<your-username>/CountryEntryApp.git
git branch -M main
git push -u origin main
```

## Known limitations of this MVP

- Only passport + destination drive the result — no residency, purpose-of-travel, or length-of-stay logic.
- Data is a static snapshot (17 February 2026) bundled into the app — it does not update itself.
- No error handling beyond a basic "data failed to load" message.
- No app icon, launch screen polish, or accessibility pass yet.
