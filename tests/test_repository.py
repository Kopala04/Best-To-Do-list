from app.backend.repository import TaskRepository

def test_create_and_list_tasks():
    repo = TaskRepository()
    repo.create("Buy milk", priority=2)
    repo.create("Study Python", priority=1)

    tasks = repo.list_all()
    assert len(tasks) == 2
    assert tasks[0].title == "Buy milk"
    assert tasks[1].title == "Study Python"

def test_toggle_task():
    repo = TaskRepository()
    t = repo.create("Toggle me", priority=1)

    before = repo.get(t.id)
    assert before is not None
    assert before.completed is False

    repo.toggle(t.id)

    after = repo.get(t.id)
    assert after is not None
    assert after.completed is True

def test_update_title():
    repo = TaskRepository()
    t = repo.create("Old", priority=1)

    repo.update_title(t.id, "New")
    updated = repo.get(t.id)
    assert updated is not None
    assert updated.title == "New"

def test_delete_task():
    repo = TaskRepository()
    t = repo.create("Delete me", priority=1)

    repo.delete(t.id)
    assert repo.get(t.id) is None
