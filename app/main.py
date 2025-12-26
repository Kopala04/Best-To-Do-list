import sys
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from pathlib import Path

def main():
    app = QGuiApplication(sys.argv)

    engine = QQmlApplicationEngine()
    qml_path = Path(__file__).parent / "qml" / "App.qml"
    engine.load(str(qml_path))

    if not engine.rootObjects():
        raise RuntimeError("Failed to load QML UI")

    sys.exit(app.exec())

if __name__ == "__main__":
    main()
