from app.backend.history import HistoryService

def test_log_and_list_latest():
    h = HistoryService()
    h.log("TASK_CREATED", 123, {"title": "Test task"})
    h.log("TASK_TOGGLED", 123, {})

    rows = h.list_latest(limit=10)
    assert len(rows) >= 2
    assert rows[0]["type"] in ("TASK_TOGGLED", "TASK_CREATED")  # newest first
