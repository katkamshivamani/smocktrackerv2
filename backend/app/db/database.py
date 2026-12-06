"""SQLite + SQLAlchemy engine and session management."""
from __future__ import annotations

from contextlib import contextmanager
from typing import Generator

from sqlalchemy import create_engine, event
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.config import settings


class Base(DeclarativeBase):
    """Declarative base for all SmokeTrace AI tables."""


_db_url = settings.DATABASE_URL
if _db_url.startswith("postgres://"):
    _db_url = _db_url.replace("postgres://", "postgresql+psycopg2://", 1)
elif _db_url.startswith("postgresql+psycopg://"):
    _db_url = _db_url.replace(
        "postgresql+psycopg://", "postgresql+psycopg2://", 1
    )
elif _db_url.startswith("postgresql://"):
    _db_url = _db_url.replace("postgresql://", "postgresql+psycopg2://", 1)

connect_args = {"check_same_thread": False} if _db_url.startswith("sqlite") else {}
engine = create_engine(
    _db_url,
    connect_args=connect_args,
    pool_pre_ping=True,
    echo=False,
    future=True,
)

if _db_url.startswith("sqlite"):
    @event.listens_for(engine, "connect")
    def _set_sqlite_pragma(dbapi_connection, _connection_record):
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.execute("PRAGMA journal_mode=WAL")
        cursor.close()


SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine, future=True)


def get_db() -> Generator[Session, None, None]:
    """FastAPI dependency yielding a database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


@contextmanager
def session_scope() -> Generator[Session, None, None]:
    """Transactional context manager for background simulation ticks."""
    db = SessionLocal()
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


def init_db() -> None:
    """Create all database tables if they do not exist."""
    import app.db.models  # noqa: F401
    Base.metadata.create_all(bind=engine)

    # Exposed public-schema tables are never read directly by browser roles.
    # The FastAPI service connects with the database owner role and continues
    # to serve the app's existing API routes.
    if engine.dialect.name == "postgresql":
        quote = engine.dialect.identifier_preparer.quote
        with engine.begin() as connection:
            for table_name in Base.metadata.tables:
                table = quote(table_name)
                connection.exec_driver_sql(
                    f"ALTER TABLE public.{table} ENABLE ROW LEVEL SECURITY"
                )
                connection.exec_driver_sql(
                    f"REVOKE ALL PRIVILEGES ON TABLE public.{table} "
                    "FROM PUBLIC, anon, authenticated"
                )
