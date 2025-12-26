import os
import pytest
from app.backend.db import init_db

@pytest.fixture(autouse=True)
def temp_db(tmp_path, monkeypatch):
    db_file = tmp_path / "test_todo.db"
    monkeypatch.setenv("TODO_DB_PATH", str(db_file))
    init_db()
    yield
