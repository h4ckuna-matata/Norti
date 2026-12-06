import uuid

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query, WebSocket, WebSocketDisconnect
from sqlalchemy import and_, case, func, or_, select
from sqlalchemy.orm import Session, selectinload

from app.core.auth import get_current_profile, profile_for_token
from app.core.db import get_db
from app.models import Artwork, ArtworkStatus, Message, MessageKind, Profile
from app.schemas.message import BuyRequestStatus, ConversationOut, MessageCreate, MessageOut
from app.services import chat_hub

router = APIRouter(prefix="/chats", tags=["chats"])


def involves(profile_id: uuid.UUID):
    return or_(Message.sender_id == profile_id, Message.recipient_id == profile_id)


def between(a: uuid.UUID, b: uuid.UUID):
    return or_(
        and_(Message.sender_id == a, Message.recipient_id == b),
        and_(Message.sender_id == b, Message.recipient_id == a),
    )


@router.get("", operation_id="listConversations")
def list_conversations(
    me: Profile = Depends(get_current_profile), db: Session = Depends(get_db)
) -> list[ConversationOut]:
    other = case((Message.sender_id == me.id, Message.recipient_id), else_=Message.sender_id)
    last_ids = select(func.max(Message.id)).where(involves(me.id)).group_by(other)
    messages = db.scalars(
        select(Message)
        .options(selectinload(Message.sender), selectinload(Message.recipient), selectinload(Message.artwork))
        .where(Message.id.in_(last_ids))
        .order_by(Message.id.desc())
    ).all()
    return [
        ConversationOut(profile=m.recipient if m.sender_id == me.id else m.sender, last_message=m)
        for m in messages
    ]


@router.get("/{profile_id}/messages", operation_id="listMessages")
def list_messages(
    profile_id: uuid.UUID,
    before_id: int | None = None,
    limit: int = Query(50, ge=1, le=100),
    me: Profile = Depends(get_current_profile),
    db: Session = Depends(get_db),
) -> list[MessageOut]:
    query = (
        select(Message)
        .options(selectinload(Message.artwork))
        .where(between(me.id, profile_id))
        .order_by(Message.id.desc())
        .limit(limit)
    )
    if before_id is not None:
        query = query.where(Message.id < before_id)
    return db.scalars(query).all()


@router.post("/{profile_id}/messages", operation_id="sendMessage", status_code=201)
def send_message(
    profile_id: uuid.UUID,
    body: MessageCreate,
    background: BackgroundTasks,
    me: Profile = Depends(get_current_profile),
    db: Session = Depends(get_db),
) -> MessageOut:
    if profile_id == me.id:
        raise HTTPException(400, "Cannot message yourself")
    if db.get(Profile, profile_id) is None:
        raise HTTPException(404, "Profile not found")
    artwork = db.get(Artwork, body.artwork_id) if body.artwork_id else None
    if body.artwork_id and artwork is None:
        raise HTTPException(404, "Artwork not found")
    if body.kind == MessageKind.buy_request:
        check_buy_request(db, artwork, me.id, profile_id)
    if body.kind == MessageKind.like:
        check_like(db, artwork, me.id, profile_id)
    message = Message(sender_id=me.id, recipient_id=profile_id, **body.model_dump())
    db.add(message)
    db.commit()
    out = MessageOut.model_validate(message)
    # Sender too: their other devices should see the message.
    background.add_task(chat_hub.push, [profile_id, me.id], out.model_dump(mode="json"))
    return out


def check_buy_request(db: Session, artwork: Artwork, buyer_id: uuid.UUID, recipient_id: uuid.UUID) -> None:
    if artwork.artist_id != recipient_id:
        raise HTTPException(400, "Buy requests go to the artwork's artist")
    if artwork.status != ArtworkStatus.available:
        raise HTTPException(400, "Artwork is not available")
    if kind_sent(db, MessageKind.buy_request, buyer_id, artwork.id):
        raise HTTPException(409, "Buy request already sent")


def check_like(db: Session, artwork: Artwork, sender_id: uuid.UUID, recipient_id: uuid.UUID) -> None:
    if artwork.artist_id != recipient_id:
        raise HTTPException(400, "Likes go to the artwork's artist")
    if kind_sent(db, MessageKind.like, sender_id, artwork.id):
        raise HTTPException(409, "Artwork already liked")


def kind_sent(db: Session, kind: MessageKind, sender_id: uuid.UUID, artwork_id: uuid.UUID) -> bool:
    query = select(Message.id).where(
        Message.kind == kind, Message.sender_id == sender_id, Message.artwork_id == artwork_id
    )
    return db.scalar(query.limit(1)) is not None


@router.get("/buy-requests/{artwork_id}", operation_id="getBuyRequestStatus")
def get_buy_request_status(
    artwork_id: uuid.UUID,
    kind: MessageKind = MessageKind.buy_request,
    me: Profile = Depends(get_current_profile),
    db: Session = Depends(get_db),
) -> BuyRequestStatus:
    return BuyRequestStatus(sent=kind_sent(db, kind, me.id, artwork_id))


@router.websocket("/ws")
async def chat_socket(websocket: WebSocket, token: str, db: Session = Depends(get_db)) -> None:
    profile = profile_for_token(db, token)
    # Release the SQLite read lock now; the socket stays open for a long time.
    db.close()
    if profile is None:
        await websocket.close(code=1008)
        return
    await websocket.accept()
    chat_hub.connect(profile.id, websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        chat_hub.disconnect(profile.id, websocket)
