from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.models import City
from app.schemas.city import CityOut

router = APIRouter(prefix="/cities", tags=["cities"])


@router.get("", operation_id="listCities")
def list_cities(db: Session = Depends(get_db)) -> list[CityOut]:
    return db.scalars(select(City).order_by(City.name)).all()
