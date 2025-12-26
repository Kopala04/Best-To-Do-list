from dataclasses import dataclass
from datetime import datetime
from typing import Optional


@dataclass
class Task:
    id: Optional[int]
    title: str
    completed: bool
    priority: int
    order_index: int
    created_at: datetime
    updated_at: datetime


@dataclass
class ActivityEvent:
    id: Optional[int]
    type: str
    task_id: Optional[int]
    payload: str
    created_at: datetime
