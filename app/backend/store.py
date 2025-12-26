import json
from PySide6.QtCore import QObject, Signal, Slot, Property
from .repository import TaskRepository
from .history import HistoryService
from .task_model import TaskModel
from .activity_model import ActivityModel


def _format_event(row) -> dict:
    """
    row: sqlite3.Row with fields: id, type, task_id, payload, created_at
    """
    etype = row["type"]
    payload = {}
    try:
        payload = json.loads(row["payload"] or "{}")
    except Exception:
        payload = {}

    msg = etype

    if etype == "TASK_CREATED":
        msg = f'Created: "{payload.get("title","")}"'
    elif etype == "TASK_TOGGLED":
        msg = f'Toggled completion (task #{row["task_id"]})'
    elif etype == "TASK_EDITED":
        msg = f'Edited: "{payload.get("before","")}" → "{payload.get("after","")}"'
    elif etype == "TASK_DELETED":
        msg = f'Deleted: "{payload.get("title","")}"'
    elif etype == "UNDO":
        msg = f'Undo: {payload.get("undone_type","")}'
    else:
        # fallback
        if "title" in payload:
            msg = f'{etype}: "{payload["title"]}"'

    # Keep UTC ISO; later we can pretty-format
    return {
        "id": row["id"],
        "type": etype,
        "message": msg,
        "time": row["created_at"],
    }


class TaskStore(QObject):
    tasksChanged = Signal()
    activityChanged = Signal()

    def __init__(self):
        super().__init__()
        self._repo = TaskRepository()
        self._history = HistoryService()
        self._tasks_model = TaskModel([])
        self._activity_model = ActivityModel([])
        self.refresh()

    def refresh(self):
        tasks = self._repo.list_all()
        self._tasks_model.set_tasks(tasks)
        self.tasksChanged.emit()

        events = self._history.list_latest(limit=80)
        items = [_format_event(r) for r in events]
        self._activity_model.set_items(items)
        self.activityChanged.emit()

    @Property(QObject, notify=tasksChanged)
    def tasksModel(self):
        return self._tasks_model

    @Property(QObject, notify=activityChanged)
    def activityModel(self):
        return self._activity_model

    @Slot(str)
    def addTask(self, title: str):
        title = (title or "").strip()
        if not title:
            return
        t = self._repo.create(title=title, priority=1)
        self._history.log("TASK_CREATED", t.id, {"title": title})
        self.refresh()

    @Slot(int)
    def toggleTask(self, taskId: int):
        if not self._repo.get(taskId):
            return
        self._repo.toggle(taskId)
        self._history.log("TASK_TOGGLED", taskId, {})
        self.refresh()

    @Slot(int, str)
    def editTask(self, taskId: int, newTitle: str):
        newTitle = (newTitle or "").strip()
        if not newTitle:
            return
        task = self._repo.get(taskId)
        if not task:
            return
        before = task.title
        if before == newTitle:
            return
        self._repo.update_title(taskId, newTitle)
        self._history.log("TASK_EDITED", taskId, {"before": before, "after": newTitle})
        self.refresh()

    @Slot(int)
    def deleteTask(self, taskId: int):
        task = self._repo.get(taskId)
        if not task:
            return
        snapshot = {
            "title": task.title,
            "completed": task.completed,
            "priority": task.priority,
        }
        self._repo.delete(taskId)
        self._history.log("TASK_DELETED", taskId, snapshot)
        self.refresh()

    @Slot()
    def undo(self):
        events = self._history.list_latest(limit=1)
        if not events:
            return

        last = events[0]
        etype = last["type"]
        task_id = last["task_id"]

        payload = {}
        try:
            payload = json.loads(last["payload"] or "{}")
        except Exception:
            payload = {}

        # Apply inverse action
        if etype == "TASK_CREATED":
            # undo create -> delete that task
            if task_id is not None and self._repo.get(task_id):
                self._repo.delete(task_id)

        elif etype == "TASK_TOGGLED":
            # undo toggle -> toggle again
            if task_id is not None and self._repo.get(task_id):
                self._repo.toggle(task_id)

        elif etype == "TASK_EDITED":
            # undo edit -> restore previous title
            if task_id is not None and self._repo.get(task_id):
                before = payload.get("before")
                if before:
                    self._repo.update_title(task_id, before)

        elif etype == "TASK_DELETED":
            # undo delete -> recreate from snapshot
            # (new id will differ; that's fine)
            if payload.get("title"):
                self._repo.create_from_snapshot(payload)

        else:
            # Unknown event type -> do nothing
            return

        self._history.log("UNDO", None, {"undone_type": etype})
        self.refresh()
