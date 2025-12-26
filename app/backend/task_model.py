from PySide6.QtCore import QAbstractListModel, Qt, QModelIndex, QByteArray


class TaskModel(QAbstractListModel):
    ID_ROLE = Qt.UserRole + 1
    TITLE_ROLE = Qt.UserRole + 2
    COMPLETED_ROLE = Qt.UserRole + 3
    PRIORITY_ROLE = Qt.UserRole + 4

    def __init__(self, tasks=None):
        super().__init__()
        self._tasks = tasks or []

    def rowCount(self, parent=QModelIndex()):
        return len(self._tasks)

    def data(self, index, role):
        if not index.isValid():
            return None
        task = self._tasks[index.row()]

        if role == self.ID_ROLE:
            return task.id
        if role == self.TITLE_ROLE:
            return task.title
        if role == self.COMPLETED_ROLE:
            return task.completed
        if role == self.PRIORITY_ROLE:
            return task.priority
        return None

    def roleNames(self):
        return {
            self.ID_ROLE: QByteArray(b"taskId"),
            self.TITLE_ROLE: QByteArray(b"title"),
            self.COMPLETED_ROLE: QByteArray(b"completed"),
            self.PRIORITY_ROLE: QByteArray(b"priority"),
        }
    def set_tasks(self, tasks):
        self.beginResetModel()
        self._tasks = tasks
        self.endResetModel()

    def task_at(self, row: int):
        return self._tasks[row]
