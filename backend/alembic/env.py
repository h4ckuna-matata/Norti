from alembic import context

import app.models  # noqa: F401  registers models on Base.metadata
from app.core.db import Base, engine

with engine.connect() as connection:
    context.configure(connection=connection, target_metadata=Base.metadata, render_as_batch=True)
    with context.begin_transaction():
        context.run_migrations()
