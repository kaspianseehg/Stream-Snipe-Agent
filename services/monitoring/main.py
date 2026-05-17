"""
SSA Monitoring Service - Phase 1
Core live status detection for YouTube, Twitch, Rumble, etc.
"""

import asyncio
import os
import httpx
from fastapi import FastAPI, Request, HTTPException
from pydantic import BaseModel
import redis.asyncio as redis
from datetime import datetime
import hashlib
import hmac
import json

app = FastAPI(title="SSA Monitoring Service", version="1.0")

# Basic security
from fastapi.middleware.cors import CORSMiddleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

REDIS_URL = os.getenv("REDIS_URL", "redis://redis:6379")
redis_client = redis.from_url(REDIS_URL, decode_responses=True)

TWITCH_CLIENT_ID = os.getenv("TWITCH_CLIENT_ID", "")
TWITCH_CLIENT_SECRET = os.getenv("TWITCH_CLIENT_SECRET", "")
YOUTUBE_API_KEY = os.getenv("YOUTUBE_API_KEY", "")

class StreamEvent(BaseModel):
    platform: str
    channel_id: str
    channel_name: str
    is_live: bool
    title: str = ""
    timestamp: str

async def publish_event(event: StreamEvent):
    """Publish stream event to Redis for Relay service"""
    await redis_client.publish("stream_events", event.model_dump_json())
    print(f"[{datetime.now()}] Published event: {event.platform} - {event.channel_id} live={event.is_live}")

# ==================== TWITCH EVENTSUB ====================
TWITCH_WEBHOOK_SECRET = os.getenv("TWITCH_WEBHOOK_SECRET", "change_this_secret")

@app.post("/webhooks/twitch")
async def twitch_webhook(request: Request):
    """Handle Twitch EventSub webhooks"""
    body = await request.body()
    signature = request.headers.get("Twitch-Eventsub-Message-Signature", "")
    message_id = request.headers.get("Twitch-Eventsub-Message-Id", "")
    timestamp = request.headers.get("Twitch-Eventsub-Message-Timestamp", "")

    # Verify signature
    expected = hmac.new(
        TWITCH_WEBHOOK_SECRET.encode(),
        f"{message_id}{timestamp}{body.decode()}".encode(),
        hashlib.sha256
    ).hexdigest()
    
    if not hmac.compare_digest(f"sha256={expected}", signature):
        raise HTTPException(status_code=403, detail="Invalid signature")

    data = json.loads(body)
    event_type = request.headers.get("Twitch-Eventsub-Message-Type")

    if event_type == "webhook_callback_verification":
        return {"challenge": data.get("challenge")}

    if event_type == "notification":
        event = data.get("event", {})
        is_live = data.get("subscription", {}).get("type") == "stream.online"
        
        stream_event = StreamEvent(
            platform="twitch",
            channel_id=event.get("broadcaster_user_id", ""),
            channel_name=event.get("broadcaster_user_name", ""),
            is_live=is_live,
            title=event.get("title", ""),
            timestamp=datetime.now().isoformat()
        )
        await publish_event(stream_event)

    return {"status": "ok"}

# ==================== YOUTUBE POLLING ====================
YOUTUBE_POLL_INTERVAL = 45  # seconds

async def poll_youtube():
    """Optimized periodic polling for YouTube live status"""
    while True:
        try:
            print("[Monitoring] Polling YouTube channels (optimized interval)...")
            # TODO: Replace with real YouTube Data API call + caching
            await asyncio.sleep(YOUTUBE_POLL_INTERVAL)
        except Exception as e:
            print(f"YouTube polling error: {e}")
            await asyncio.sleep(90)  # Backoff on error

@app.on_event("startup")
async def startup_event():
    print("SSA Monitoring Service starting...")
    # Start background polling tasks
    asyncio.create_task(poll_youtube())
    print("Background polling tasks started.")

@app.get("/health")
async def health():
    return {"status": "healthy", "service": "monitoring", "timestamp": datetime.now().isoformat()}

@app.get("/metrics")
async def metrics():
    # Placeholder for Prometheus metrics
    return {"active_monitors": 3, "events_published_24h": 47}
