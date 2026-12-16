# PocketCRM Architecture Decision Records

## ADR-001: Flutter

Status: Accepted

Decision: Use Flutter and Dart.

Reason:
- Android-first development.
- Cross-platform expansion.
- Single application codebase.

## ADR-002: Local-first application

Status: Accepted

Decision: Start with local data storage.

Reason:
- Offline functionality.
- No initial backend complexity.
- Faster MVP development.

## ADR-003: Relational database

Status: Accepted

Decision: Use SQLite through Drift.

Reason:
- Structured business data.
- Relationships between customers, leads and sales.
- Database migration support.

## ADR-004: Feature-first architecture

Status: Accepted

Decision: Organize application code by business feature.

Reason:
- Clear responsibilities.
- Easier maintenance.
- Future expansion.

## ADR-005: Version control

Status: Accepted

Decision: Use Git with main as the default branch.

Reason:
- Change history.
- Rollback capability.
- Collaboration through GitHub.

## ADR-006: Development workspace

Status: Accepted

Decision: Use C:\dev\_46_pocket_crm.

Reason:
- Keep active development outside cloud synchronization.
- Reduce file-locking and synchronization conflicts.
