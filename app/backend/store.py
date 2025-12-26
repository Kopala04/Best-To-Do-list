import json
from PySide6.QtCore import QObject, Signal, Slot, Property

from .repository import TaskRepository
from .history import HistoryService
from .task_model import TaskModel
from .activity_model import ActivityModel


def _format_event(row) -> dict:
    etype = row["type"]
    payload = {}
    try:
        payload = json.loads(row["payload"] or "{}")
    except Exception:
        payload = {}

    if etype == "TASK_CREATED":
        msg = f'Created: "{payload.get("title", "")}"'
    elif etype == "TASK_TOGGLED":
        msg = f'Toggled completion (task #{row["task_id"]})'
    elif etype == "TASK_EDITED":
        msg = f'Edited: "{payload.get("before", "")}" → "{payload.get("after", "")}"'
    elif etype == "TASK_DELETED":
        msg = f'Deleted: "{payload.get("title", "")}"'
    elif etype == "UNDO":
        msg = f'Undo: {payload.get("undone_type", "")}'
    else:
        msg = etype

    return {
        "id": row["id"],
        "type": etype,
        "message": msg,
        "time": row["created_at"],
    }


class TaskStore(QObject):
    tasksChanged = Signal()
    activityChanged = Signal()
    filtersChanged = Signal()
    statsChanged = Signal()

    def __init__(self):
        super().__init__()
        self._repo = TaskRepository()
        self._history = HistoryService()

        self._tasks_model = TaskModel([])
        self._activity_model = ActivityModel([])

        # filter state
        self._search = ""
        self._status = "all"      # all | active | completed
        self._priority = "all"    # all | 1 | 2 | 3

        # stats
        self._stats = {"total": 0, "completed": 0, "active": 0}

        self.refresh()

    # ---------- Models exposed to QML ----------
    @Property(QObject, notify=tasksChanged)
    def tasksModel(self):
        return self._tasks_model

    @Property(QObject, notify=activityChanged)
    def activityModel(self):
        return self._activity_model

    # ---------- Filter properties ----------
    @Property(str, notify=filtersChanged)
    def search(self):
        return self._search

    @Property(str, notify=filtersChanged)
    def status(self):
        return self._status

    @Property(str, notify=filtersChanged)
    def priority(self):
        return self._priority

    @Slot(str)
    def setSearch(self, value: str):
        self._search = value or ""
        self.filtersChanged.emit()
        self.refresh()

    @Slot(str)
    def setStatus(self, value: str):
        self._status = value if value in ("all", "active", "completed") else "all"
        self.filtersChanged.emit()
        self.refresh()

    @Slot(str)
    def setPriority(self, value: str):
        self._priority = value if value in ("all", "1", "2", "3") else "all"
        self.filtersChanged.emit()
        self.refresh()

    # ---------- Stats ----------
    @Property("QVariantMap", notify=statsChanged)
    def stats(self):
        return self._stats

    # ---------- Core ----------
    def refresh(self):
        tasks = self._repo.list_all()

        s = (self._search or "").strip().lower()
        status = self._status
        pr = self._priority

        filtered = []
        done = 0

        for t in tasks:
            if t.completed:
                done += 1

            if s and s not in t.title.lower():
                continue

            if status == "active" and t.completed:
                continue
            if status == "completed" and not t.completed:
                continue

            if pr != "all" and int(pr) != int(t.priority):
                continue

            filtered.append(t)

        self._tasks_model.set_tasks(filtered)
        self.tasksChanged.emit()

        events = self._history.list_latest(limit=80)
        items = [_format_event(r) for r in events]
        self._activity_model.set_items(items)
        self.activityChanged.emit()

        total = len(tasks)
        self._stats = {"total": total, "completed": done, "active": total - done}
        self.statsChanged.emit()

    # ---------- Actions called by QML ----------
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

        if etype == "TASK_CREATED":
            if task_id is not None and self._repo.get(task_id):
                self._repo.delete(task_id)

        elif etype == "TASK_TOGGLED":
            if task_id is not None and self._repo.get(task_id):
                self._repo.toggle(task_id)

        elif etype == "TASK_EDITED":
            if task_id is not None and self._repo.get(task_id):
                before = payload.get("before")
                if before:
                    self._repo.update_title(task_id, before)

        elif etype == "TASK_DELETED":
            if payload.get("title"):
                self._repo.create_from_snapshot(payload)
        else:
            return

        self._history.log("UNDO", None, {"undone_type": etype})
        self.refresh()
