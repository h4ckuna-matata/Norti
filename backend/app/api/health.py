from fastapi import APIRouter

from app.schemas.health import HealthOut

router = APIRouter(tags=["health"])


@router.get("/health", operation_id="getHealth")
def get_health() -> HealthOut:
    return HealthOut(status="ok")
