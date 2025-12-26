from datetime import datetime
from .db import get_connection


class HistoryService:
    def log(self, event_type: str, task_id: int | None, payload: str):
        conn = get_connection()
        cur = conn.cursor()

        cur.execute("""
        INSERT INTO activity_events (type, task_id, payload, created_at)
        VALUES (?, ?, ?, ?)
        """, (event_type, task_id, payload, datetime.utcnow().isoformat()))

        conn.commit()
        conn.close()
