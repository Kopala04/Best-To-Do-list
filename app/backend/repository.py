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

        # order_index will be fetched on refresh
        return Task(task_id, title, False, priority, 0, now, now)

    def create_from_snapshot(self, snapshot: dict) -> int:
        """
        Recreate a deleted task for Undo. Returns new task id.
        """
        now = datetime.utcnow().isoformat()
        title = snapshot["title"]
        completed = int(bool(snapshot.get("completed", False)))
        priority = int(snapshot.get("priority", 1))

        conn = get_connection()
        cur = conn.cursor()
        cur.execute("""
        INSERT INTO tasks (title, completed, priority, order_index, created_at, updated_at)
        VALUES (?, ?, ?, (SELECT COALESCE(MAX(order_index), 0) + 1 FROM tasks), ?, ?)
        """, (title, completed, priority, now, now))
        new_id = cur.lastrowid
        conn.commit()
        conn.close()
        return new_id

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

    def get(self, task_id: int) -> Task | None:
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("SELECT * FROM tasks WHERE id = ?", (task_id,))
        r = cur.fetchone()
        conn.close()
        if not r:
            return None
        return Task(
            r["id"], r["title"], bool(r["completed"]), r["priority"],
            r["order_index"], r["created_at"], r["updated_at"]
        )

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

    def update_title(self, task_id: int, new_title: str):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("""
        UPDATE tasks
        SET title = ?, updated_at = ?
        WHERE id = ?
        """, (new_title, datetime.utcnow().isoformat(), task_id))
        conn.commit()
        conn.close()

    def delete(self, task_id: int):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("DELETE FROM tasks WHERE id = ?", (task_id,))
        conn.commit()
        conn.close()
