"""API tests against a real PostgreSQL database.

Skipped unless TEST_DATABASE_URL is set, e.g.:
    TEST_DATABASE_URL=postgresql+psycopg://taskuser:change-me@localhost:5432/taskdb
CI runs them against a PostgreSQL service container.

Isolation: each test runs in its own temporary schema (test_<random hex>), selected
via the connection's search_path. Only that schema is created and dropped, so
existing tables in the target database (e.g. public.tasks) are never touched.
"""
import os
import uuid

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select, text
from sqlalchemy.orm import sessionmaker

from app.database import Base, get_db
from app.main import app
from app.models import Task

TEST_DATABASE_URL = os.getenv("TEST_DATABASE_URL")

pytestmark = pytest.mark.skipif(
    not TEST_DATABASE_URL, reason="TEST_DATABASE_URL not set (PostgreSQL tests)"
)


def _schema_engine(schema):
    """Engine whose connections only see the given schema."""
    return create_engine(
        TEST_DATABASE_URL,
        pool_pre_ping=True,
        connect_args={"options": f"-csearch_path={schema}"},
    )


@pytest.fixture
def pg_schema():
    schema = f"test_{uuid.uuid4().hex}"
    admin = create_engine(TEST_DATABASE_URL)
    with admin.begin() as conn:
        conn.execute(text(f'CREATE SCHEMA "{schema}"'))
    try:
        yield schema
    finally:
        with admin.begin() as conn:
            conn.execute(text(f'DROP SCHEMA IF EXISTS "{schema}" CASCADE'))
        admin.dispose()


@pytest.fixture
def pg_engine(pg_schema):
    engine = _schema_engine(pg_schema)
    try:
        Base.metadata.create_all(bind=engine)
        yield engine
    finally:
        engine.dispose()


@pytest.fixture
def pg_client(pg_engine, monkeypatch):
    monkeypatch.setattr("app.main.engine", pg_engine)
    session_factory = sessionmaker(bind=pg_engine, expire_on_commit=False)

    def override_get_db():
        with session_factory() as session:
            yield session

    app.dependency_overrides[get_db] = override_get_db
    try:
        with TestClient(app) as client:
            yield client
    finally:
        app.dependency_overrides.clear()


def test_postgres_dialect_in_use(pg_engine, pg_schema):
    assert pg_engine.dialect.name == "postgresql"
    with pg_engine.connect() as conn:
        assert conn.execute(text("SELECT current_schema()")).scalar() == pg_schema


def test_crud_round_trip_on_postgres(pg_client):
    created = pg_client.post("/tasks", json={"title": "Postgres task"})
    assert created.status_code == 201
    task = created.json()
    assert task["status"] == "todo"

    updated = pg_client.patch(f"/tasks/{task['id']}", json={"status": "in_progress"})
    assert updated.status_code == 200
    assert updated.json()["status"] == "in_progress"

    assert pg_client.delete(f"/tasks/{task['id']}").status_code == 204
    assert pg_client.get("/tasks").json() == []


def test_committed_data_visible_from_new_connection(pg_client, pg_schema):
    """Data written through the API is committed to PostgreSQL, not held in memory."""
    pg_client.post("/tasks", json={"title": "Persist me"})

    fresh_engine = _schema_engine(pg_schema)
    try:
        with sessionmaker(bind=fresh_engine)() as session:
            titles = session.scalars(select(Task.title)).all()
    finally:
        fresh_engine.dispose()
    assert titles == ["Persist me"]


def test_rejects_invalid_status_on_postgres(pg_client):
    task = pg_client.post("/tasks", json={"title": "Bad status"}).json()
    response = pg_client.patch(f"/tasks/{task['id']}", json={"status": "archived"})
    assert response.status_code == 422
    assert pg_client.get("/tasks").json()[0]["status"] == "todo"
