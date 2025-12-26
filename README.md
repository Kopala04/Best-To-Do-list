# Todo Pro Desktop

A **desktop task management application** built with **Python**, **PySide6 (Qt/QML)**, and **SQLite**, focused on clean architecture, real persistence, and user-friendly interactions.

This project was designed as a **portfolio / CV-ready application**, following patterns commonly used in production desktop software: separation of concerns, model–view architecture, event history, undo support, and automated tests.

---

## ✨ Key Features

### 📝 Task Management
- Create new tasks
- Mark tasks as completed / active
- Inline editing of task titles
- Delete tasks with smooth UI transitions
- Persistent ordering via SQLite

### ⏱️ History & Undo System
- Every user action is logged as an **activity event**
- Activity timeline stored in SQLite (`activity_events` table)
- **Undo** support for:
  - Task creation
  - Completion toggle
  - Title edits
  - Task deletion (restores from snapshot)

This design mimics **event-sourcing concepts** in a simplified, practical form.

### 🧭 User Interface & UX
- Desktop UI built with **Qt Quick (QML)**
- Component-based layout (Dashboard + Pages)
- Sidebar navigation:
  - Tasks
  - History
  - Stats
- Animated list transitions (add/remove)
- Dark Material-style theme
- Keyboard-friendly and responsive layout

### 🔍 Filtering & Search
- Search tasks by title
- Filter by status:
  - All
  - Active
  - Completed
- Filter by priority level

### 📊 Stats
- Total tasks
- Active tasks
- Completed tasks
- Designed to be extended with charts or streak tracking

---

## 🧠 Tech Stack

- **Python 3**
- **PySide6** (Qt for Python)
- **Qt Quick / QML**
- **SQLite** (local persistence)
- **pytest** (automated testing)

---

## 🏗️ Architecture Overview

app/
├─ main.py # App bootstrap, QML engine, DI
├─ backend/
│ ├─ db.py # SQLite connection + schema
│ ├─ models.py # Domain models
│ ├─ repository.py # TaskRepository (CRUD)
│ ├─ history.py # HistoryService (event log)
│ ├─ task_model.py # QAbstractListModel (tasks)
│ ├─ activity_model.py # QAbstractListModel (history)
│ └─ store.py # TaskStore (QObject API for QML)
│
├─ qml/
│ ├─ App.qml # Application window + theme
│ ├─ layout/
│ │ └─ Dashboard.qml # Sidebar + navigation
│ └─ components/
│ ├─ TaskList.qml # Tasks UI
│ ├─ HistoryView.qml # Timeline UI
│ └─ StatsView.qml # Stats UI
│
tests/
├─ conftest.py # Isolated temp DB fixture
├─ test_repository.py # CRUD tests
└─ test_history.py # Event log tests


### Architectural Principles
- **Separation of concerns**
  - UI (QML) contains no business logic
  - All logic flows through `TaskStore`
- **Model–View pattern**
  - QAbstractListModel used for efficient UI binding
- **Persistence-first**
  - No in-memory-only demo state
- **Testable backend**
  - SQLite is abstracted and injectable for tests

---

## 🧪 Testing

Automated tests validate:
- Task creation, update, deletion
- Completion toggling
- History event logging

### Test Isolation
Tests run against a **temporary SQLite database**, never touching the real app database.

```bash
pytest -q


python -m venv .venv

# Windows
.\.venv\Scripts\activate


pip install -U pip
pip install pyside6 pytest


python app/main.py
