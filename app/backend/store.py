from PySide6.QtCore import QObject, Signal, Slot, Property
from .repository import TaskRepository
from .history import HistoryService
from .task_model import TaskModel


class TaskStore(QObject):
    tasksChanged = Signal()

    def __init__(self):
        super().__init__()
        self._repo = TaskRepository()
        self._history = HistoryService()
        self._model = TaskModel([])
        self.refresh()

    def refresh(self):
        tasks = self._repo.list_all()
        self._model.set_tasks(tasks)
        self.tasksChanged.emit()

    @Property(QObject, notify=tasksChanged)
    def tasksModel(self):
        return self._model

    @Slot(str)
    def addTask(self, title: str):
        title = (title or "").strip()
        if not title:
            return
        t = self._repo.create(title=title, priority=1)
        self._history.log("TASK_CREATED", t.id, f'{{"title":"{title}"}}')
        self.refresh()

    @Slot(int)
    def toggleTask(self, taskId: int):
        self._repo.toggle(taskId)
        self._history.log("TASK_TOGGLED", taskId, "{}")
        self.refresh()
