# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6993bde] - 2026-12-24 15:37:00 IST

- **Progression**: `5bffd60` --> `1322070` --> `6993bde`
- **Old Commit Hash**: `5bffd60`
- **New Commit Hash**: `6993bde`
- **Timestamp (IST)**: `2026-12-24 15:37:00 IST`
- **Commit Message**: `fix(ci): add real widget_test.dart and standardize leakalert.apk artifact upload`

### Progression Summary
Added Source-Code/test/widget_test.dart targeting LeakAlertApp with package:flutter/material.dart so flutter create does not generate a broken MyApp/material_ui test.
Updated .github/workflows/build-apk.yml to verify build/app/outputs/flutter-apk/app-release.apk exists and upload it as artifact leakalert.apk.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__14-08-58.log covers the GitHub CI session; no manual code typing occurred for this automated CI fix.

---

## [5bffd60] - 2026-12-24 15:15:00 IST

- **Progression**: `1566e9b` --> `f2f2f54` --> `5bffd60`
- **Old Commit Hash**: `1566e9b`
- **New Commit Hash**: `5bffd60`
- **Timestamp (IST)**: `2026-12-24 15:15:00 IST`
- **Commit Message**: `fix(blueprint): use floor.subtitle instead of blueprint.subtitle and add const`

### Progression Summary
Fixed the undefined_getter error in blueprint_screen.dart by replacing blueprint.subtitle with floor.subtitle (defined on FloorIdX).
Added const to Wrap in blueprint_screen.dart and _InfoRow in settings_screen.dart to satisfy prefer_const_constructors lints.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__14-08-58.log covers this GitHub CI debugging session; this fix directly resolves the final error from the uploaded GitHub Actions log screenshot.

---

## [1566e9b] - 2026-12-24 15:03:00 IST

- **Progression**: `cdd9974` --> `beac17e` --> `1566e9b`
- **Old Commit Hash**: `cdd9974`
- **New Commit Hash**: `1566e9b`
- **Timestamp (IST)**: `2026-12-24 15:03:00 IST`
- **Commit Message**: `fix(ci): add name/floorLabel to ValveState.copyWith and remove generated widget_test.dart`

### Progression Summary
Added missing name and floorLabel optional parameters to ValveState.copyWith() in valve_state.dart to fix undefined_named_parameter errors in leak_alert_controller.dart.
Updated .github/workflows/build-apk.yml to remove the auto-generated test/widget_test.dart created by flutter create so only test/leak_alert_test.dart is analyzed and tested.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__14-08-58.log covers the GitHub workflow session; this fix was prompted by the GitHub Actions error screenshot.

---

## [cdd9974] - 2026-12-24 14:48:00 IST

- **Progression**: `10fb2f4` --> `198f6f5` --> `cdd9974`
- **Old Commit Hash**: `10fb2f4`
- **New Commit Hash**: `cdd9974`
- **Timestamp (IST)**: `2026-12-24 14:48:00 IST`
- **Commit Message**: `fix(flutter): resolve Dart clamp/null-promotion errors and deprecated APIs`

### Progression Summary
Fixed Dart analysis errors in blueprint_screen.dart where clamp(int, int) returned num instead of double for Offset and where selectedSensor was not promoted inside button closures.
Replaced deprecated Matrix4.scale and DropdownButtonFormField.value with Matrix4.diagonal3Values and initialValue.
Explicitly typed clamp().toDouble() in water_tank.dart and valve_screen.dart while preserving all five LeakAlert features.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__14-08-58.log covers the GitHub push session; no new manual code typing occurred for this fix.
The fixes were applied directly in Source-Code/lib/ to unblock the GitHub Actions flutter analyze step.

---

## [10fb2f4] - 2026-12-24 14:17:00 IST

- **Progression**: `0bc95d4` --> `10fb2f4`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `10fb2f4`
- **Timestamp (IST)**: `2026-12-24 14:17:00 IST`
- **Commit Message**: `feat(leakalert): complete LeakAlert Flutter app, 3-floor blueprint, C++ IoT core, and preview`

### Progression Summary
Added the complete LeakAlert Flutter mobile application in Source-Code/ with Material 3 blue-and-white theming, 3-floor interactive blueprint, sensor CRUD, tank monitoring, pipeline view, top-floor smart valve auto-shutoff, alerts, local DB schema, and settings.
Created the C++17 IoT edge core and simulator in iot-cpp/, plus the interactive responsive SVG preview in assets/ui-preview/index.html.
Added ARCHITECTURE.md, IMPLEMENTATION_PLAN.md, ANDROID_AND_IOT_GUIDE.md, and .github/workflows/build-apk.yml to build LeakAlert.apk via GitHub Actions.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__14-08-58.log (425 bytes) and earlier logs from 2026-12-24 record this session.
The newest log captures typing the GitHub push request in VS Code, creating the mobile_application repository in Chrome, copying the repo URL, and confirming "yes + apk workflow".
Earlier session logs from 10:58 IST to 13:26 IST cover the LeakAlert architecture, 3-floor blueprint, sensor management, and Android APK build prompts.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
