# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/).

# Changelog

All notable changes to Nullscape are documented here.

> #### Historical Releases
>
> Releases prior to version 0.5.3 do not have documented changelogs.

## [Unreleased]

### Changed

- Bills due in the same month next year now display the year.

### Fixed

- Fixed uneven line spacing in the paycheck picker.

## [2026.12.0] - 2026-12-10

### Added

- Recurring bills and paycheck schedules support intervals that skip base periods; those without an interval recur every base period.

### Changed

- Combined interval and period selection in one Schedule field; longer intervals use plural period names.
- Bill burn rate and paycheck margin calculations now account for schedule intervals.
- The Category field now uses a category icon; Shopping uses a cart icon.
- Sign-in and subscription are no longer required. Multiple accounts, bill categories and filters, and personalized color palettes are available to everyone; the Runway+ screen has been removed.
- Expanded the bundled offline FAQs to cover bills, paychecks, forecasts, accounts, backup and restore, privacy, and support. Support remains available by email.
- Versioning will transition from SemVer to CalVer (`YYYY.MM.MICRO`).

### Fixed

- Account cards now match the home screen by showing Target Income or Estimated Margin.
- Unclearing a bill no longer clears it when doing so would create an overdue bill.

## [0.6.0] - 2026-11-29

### Added

- Runway+ users can create, switch between, and manage multiple accounts, each with its own paycheck schedule, income, minimum balance, and forecast.
- Contributor setup, build, and project structure instructions are documented in `CODE_CONTRIBUTING.md`.

### Changed

- Recurring bill date lookups now handle distant dates efficiently while preserving month-end and leap-year schedules.
- The README now summarizes Runway's features and privacy and links to support and contributor documentation.
- Improved target balance calculation results in a smoother target income between paychecks.

### Fixed

- Manually marking a recurring bill as paid now advances it to the next scheduled occurrence.

## [0.5.3] - 2026-11-22

### Fixed

- Monthly paycheck frequency now preserves month-end dates after shorter months.
- Backup imports no longer crash when encountering an incorrect data type.
