---
name: sqlalchemy-alembic-patterns
description: "SQLAlchemy 2.0 async session patterns and Alembic migration safety for the FastAPI backend. Use when writing/editing backend/app/db models, sessions, or alembic/versions migrations."
when_to_use: "async session, AsyncSession, alembic revision, autogenerate, migration, SQLAlchemy 2.0 model, backend/app/db"
---

# SQLAlchemy 2.0 + Alembic Patterns

## Async session

- One `async_sessionmaker(engine, expire_on_commit=False)` per app, created at startup.
- Never share a session across requests/tasks — one session per request scope
  (FastAPI dependency yielding `async with sessionmaker() as session: yield session`).
- Use `select()` + `await session.execute()`, never the legacy `Query` API.
- Wrap writes in `async with session.begin():` for explicit transaction boundaries.

## Autogenerate pitfalls

Alembic's `--autogenerate` misses or mis-detects:

- Column type changes on some backends (SQLite has weak type affinity — always
  read the generated migration before applying).
- Table/column renames — always show up as drop+add. Manually rewrite as
  `op.rename_table` / `op.alter_column` to avoid data loss.
- Server-side defaults added after data exists — backfill existing rows in the
  same migration (`op.execute(...)`) before making a column `nullable=False`.
- Index/constraint name drift when naming conventions differ from `MetaData.naming_convention`.

## Workflow

1. Edit the model in `backend/app/db/models.py`.
2. `alembic revision --autogenerate -m "<message>"`.
3. Open the generated file — verify every `op.*` call matches the intended change.
4. `alembic upgrade head` locally, confirm no errors, then commit model + migration together.

## Common pitfalls (reject in review)

- Migration file committed without running it locally at least once.
- Model change committed without a matching migration in the same commit.
- Renamed column expressed as drop+add instead of `alter_column`.
