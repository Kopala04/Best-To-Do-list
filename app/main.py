import os

os.environ["QSG_RENDER_LOOP"] = "basic"
os.environ["QSG_INFO"] = "0"

import sys
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from pathlib import Path

from backend.db import init_db
from backend.store import TaskStore



def main():
    app = QGuiApplication(sys.argv)

    init_db()

    engine = QQmlApplicationEngine()
    store = TaskStore()
    engine.rootContext().setContextProperty("taskStore", store)

    qml_path = Path(__file__).parent / "qml" / "App.qml"
    engine.load(str(qml_path))

    if not engine.rootObjects():
        raise RuntimeError("Failed to load QML UI")

    sys.exit(app.exec())

if __name__ == "__main__":
    main()
