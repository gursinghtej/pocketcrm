# PocketCRM Architecture

## Architectural Style
Feature-first architecture with separation of concerns.

## Main Features
- Dashboard
- Customers
- Leads
- Follow-ups
- Sales

## Core Infrastructure
- Database
- Navigation
- Error handling
- Shared utilities
- Application theme

## Planned Technologies
- Flutter and Dart
- Riverpod for state management
- GoRouter for navigation
- SQLite through Drift for persistence

## Feature Structure

Each feature may contain:

- data/
- domain/
- presentation/

## Engineering Principles

1. Keep business logic outside UI widgets.
2. Separate database access from presentation.
3. Avoid unnecessary dependencies.
4. Preserve customer data across upgrades.
5. Test important business rules.
6. Document significant architectural changes.
