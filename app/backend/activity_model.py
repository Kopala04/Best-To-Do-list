from PySide6.QtCore import QAbstractListModel, Qt, QModelIndex, QByteArray


class ActivityModel(QAbstractListModel):
    ID_ROLE = Qt.UserRole + 1
    TYPE_ROLE = Qt.UserRole + 2
    MESSAGE_ROLE = Qt.UserRole + 3
    TIME_ROLE = Qt.UserRole + 4

    def __init__(self, items=None):
        super().__init__()
        self._items = items or []

    def rowCount(self, parent=QModelIndex()):
        return len(self._items)

    def data(self, index, role):
        if not index.isValid():
            return None
        item = self._items[index.row()]

        if role == self.ID_ROLE:
            return item["id"]
        if role == self.TYPE_ROLE:
            return item["type"]
        if role == self.MESSAGE_ROLE:
            return item["message"]
        if role == self.TIME_ROLE:
            return item["time"]
        return None

    def roleNames(self):
        return {
            self.ID_ROLE: QByteArray(b"id"),
            self.TYPE_ROLE: QByteArray(b"type"),
            self.MESSAGE_ROLE: QByteArray(b"message"),
            self.TIME_ROLE: QByteArray(b"time"),
        }

    def set_items(self, items):
        self.beginResetModel()
        self._items = items
        self.endResetModel()
