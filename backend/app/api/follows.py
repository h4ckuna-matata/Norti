import uuid

from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy.orm import Session

from app.core.auth import get_current_profile
from app.core.db import get_db, get_or_404
from app.models import Follow, Profile

router = APIRouter(prefix="/profiles", tags=["follows"])


@router.put("/{profile_id}/follow", operation_id="followProfile", status_code=204)
def follow_profile(
    profile_id: uuid.UUID, me: Profile = Depends(get_current_profile), db: Session = Depends(get_db)
) -> Response:
    """Idempotent: following twice keeps one follow."""
    if profile_id == me.id:
        raise HTTPException(400, "Cannot follow yourself")
    get_or_404(db, Profile, profile_id, "Profile")
    if db.get(Follow, (me.id, profile_id)) is None:
        db.add(Follow(follower_id=me.id, followee_id=profile_id))
        db.commit()
    return Response(status_code=204)


@router.delete("/{profile_id}/follow", operation_id="unfollowProfile", status_code=204)
def unfollow_profile(
    profile_id: uuid.UUID, me: Profile = Depends(get_current_profile), db: Session = Depends(get_db)
) -> Response:
    follow = db.get(Follow, (me.id, profile_id))
    if follow is not None:
        db.delete(follow)
        db.commit()
    return Response(status_code=204)
