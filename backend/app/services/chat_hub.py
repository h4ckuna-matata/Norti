import uuid
from collections import defaultdict

from fastapi import WebSocket

# In memory, so the backend must run as a single process.
connections: dict[uuid.UUID, set[WebSocket]] = defaultdict(set)


def connect(profile_id: uuid.UUID, websocket: WebSocket) -> None:
    connections[profile_id].add(websocket)


def disconnect(profile_id: uuid.UUID, websocket: WebSocket) -> None:
    connections[profile_id].discard(websocket)


async def push(profile_ids: list[uuid.UUID], payload: dict) -> None:
    for profile_id in profile_ids:
        for websocket in list(connections[profile_id]):
            try:
                await websocket.send_json(payload)
            except Exception:
                disconnect(profile_id, websocket)
