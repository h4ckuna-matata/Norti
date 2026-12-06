from fastapi import HTTPException
from sqlalchemy import create_engine, event
from sqlalchemy.engine import Engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.core.config import DATABASE_URL

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(engine)


# SQLite's lower() only folds ASCII; py_lower() also folds "Ł" to "ł" for search.
@event.listens_for(Engine, "connect")
def add_py_lower(dbapi_connection, _record) -> None:
    dbapi_connection.create_function("py_lower", 1, lambda s: s if s is None else s.lower(), deterministic=True)


class Base(DeclarativeBase):
    pass


def get_db():
    with SessionLocal() as db:
        yield db


def get_or_404(db: Session, model, obj_id, name: str):
    obj = db.get(model, obj_id)
    if obj is None:
        raise HTTPException(404, f"{name} not found")
    return obj
