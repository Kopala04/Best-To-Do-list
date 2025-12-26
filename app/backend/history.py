import json
from datetime import datetime
from .db import get_connection


class HistoryService:
    def log(self, event_type: str, task_id: int | None, payload: dict):
        conn = get_connection()
        cur = conn.cursor()

        cur.execute("""
        INSERT INTO activity_events (type, task_id, payload, created_at)
        VALUES (?, ?, ?, ?)
        """, (
            event_type,
            task_id,
            json.dumps(payload, ensure_ascii=False),
            datetime.utcnow().isoformat()
        ))

        conn.commit()
        conn.close()

    def list_latest(self, limit: int = 50):
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("""
        SELECT id, type, task_id, payload, created_at
        FROM activity_events
        ORDER BY id DESC
        LIMIT ?
        """, (limit,))
        rows = cur.fetchall()
        conn.close()
        return rows
