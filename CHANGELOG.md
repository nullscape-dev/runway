# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/).

# Changelog

All notable changes to Nullscape are documented here.

> **Historical releases:** Releases prior to version 0.5.3 do not have documented changelogs.

## [Unreleased]

### Changed

- No sign-in or subscription is required. Multiple accounts, bill categories and filters, and personalized color palettes are now available to everyone; the Runway+ screen has been removed.
- Support FAQs are bundled for offline access, and support remains available by email.
- Versioning will transition from SemVer to CalVer (`YYYY.MM.MICRO`).

### Fixed

- Account cards now show Target Income or Estimated Margin like the home screen.
- Unclearing a bill that would create an overdue bill, no longer clears the original.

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
