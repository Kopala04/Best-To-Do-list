from datetime import datetime
from .db import get_connection
from .models import Task


class TaskRepository:
    def create(self, title: str, priority: int = 1) -> Task:
        now = datetime.utcnow().isoformat()
        conn = get_connection()
        cur = conn.cursor()

        cur.execute("""
        INSERT INTO tasks (title, completed, priority, order_index, created_at, updated_at)
        VALUES (?, 0, ?, (SELECT COALESCE(MAX(order_index), 0) + 1 FROM tasks), ?, ?)
        """, (title, priority, now, now))

        task_id = cur.lastrowid
        conn.commit()
        conn.close()

        return Task(task_id, title, False, priority, 0, now, now)

    def list_all(self) -> list[Task]:
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("SELECT * FROM tasks ORDER BY order_index")
        rows = cur.fetchall()
        conn.close()

        return [
            Task(
                r["id"],
                r["title"],
                bool(r["completed"]),
                r["priority"],
                r["order_index"],
                r["created_at"],
                r["updated_at"]
            )
            for r in rows
        ]

    def toggle(self, task_id: int):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("""
        UPDATE tasks
        SET completed = NOT completed,
            updated_at = ?
        WHERE id = ?
        """, (datetime.utcnow().isoformat(), task_id))
        conn.commit()
        conn.close()
