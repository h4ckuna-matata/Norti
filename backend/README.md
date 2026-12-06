# Backend

Setup instructions are in the root [README.md](../README.md#uruchomienie).

## Database migrations (Alembic)

After every `git pull`, update the local database, since someone may have added a migration. Without it the API fails on missing tables or columns.

```bash
uv run alembic upgrade head
```

After changing models in `app/models/`, add a migration in `alembic/versions/` (next number, e.g. `0004_...py`, with `down_revision` set to the previous one) and run `uv run alembic upgrade head`.

The database holds no important data. If it gets out of sync, delete `data/app.db` and run `uv run alembic upgrade head`.
