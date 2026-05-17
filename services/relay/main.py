"""
SSA Relay Service - Phase 2
Dynamic FFmpeg container orchestration for live stream restreaming
"""

import asyncio
import os
import json
import docker
from fastapi import FastAPI
from pydantic import BaseModel
from datetime import datetime
import redis.asyncio as redis
from typing import Dict

app = FastAPI(title="SSA Relay Service", version="1.0")

# Basic security
from fastapi.middleware.cors import CORSMiddleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Docker client
docker_client = docker.from_env()

REDIS_URL = os.getenv("REDIS_URL", "redis://redis:6379")
redis_client = redis.from_url(REDIS_URL, decode_responses=True)

# In-memory registry of active relays
active_relays: Dict[str, str] = {}  # channel_id -> container_id

class RelayRequest(BaseModel):
    platform: str
    channel_id: str
    channel_name: str
    source_url: str          # HLS or RTMP input URL
    target_rtmp: str         # Full RTMP URL including stream key
    quality: str = "copy"    # copy, 720p, 1080p, etc.
    encoder: str = "software"  # software, qsv (Intel Linux), or videotoolbox (macOS)

async def start_relay(request: RelayRequest):
    """Start a new FFmpeg relay container"""
    container_name = f"ssa-relay-{request.channel_id}"
    
    # Stop existing relay if any
    if request.channel_id in active_relays:
        await stop_relay(request.channel_id)

    try:
        # Build FFmpeg command based on encoder type
        if request.encoder == "qsv":
            # Intel QuickSync (Linux)
            ffmpeg_cmd = [
                "ffmpeg",
                "-hwaccel", "qsv",
                "-hwaccel_device", "/dev/dri/renderD128",
                "-re",
                "-i", request.source_url,
                "-c:v", "h264_qsv",
                "-preset", "veryfast",
                "-global_quality", "23",
                "-c:a", "copy",
                "-f", "flv",
                request.target_rtmp
            ]
        elif request.encoder == "videotoolbox":
            # Apple VideoToolbox (macOS - optimized for Apple Silicon & Intel Macs)
            ffmpeg_cmd = [
                "ffmpeg",
                "-hwaccel", "videotoolbox",
                "-re",
                "-i", request.source_url,
                "-c:v", "h264_videotoolbox",
                "-q:v", "65",                    # Quality (lower = better)
                "-c:a", "copy",
                "-f", "flv",
                request.target_rtmp
            ]
        else:
            # Software encoding (optimized for low CPU)
            ffmpeg_cmd = [
                "ffmpeg",
                "-re",
                "-i", request.source_url,
                "-c:v", "libx264",
                "-preset", "ultrafast",
                "-tune", "zerolatency",
                "-crf", "28",
                "-threads", "2",
                "-c:a", "copy",
                "-f", "flv",
                request.target_rtmp
            ]

        container = docker_client.containers.run(
            image="jrottenberg/ffmpeg:4.4-alpine",
            command=ffmpeg_cmd,
            name=container_name,
            detach=True,
            restart_policy={"Name": "on-failure", "MaximumRetryCount": 5},
            mem_limit="512m",            # Further reduced memory
            cpu_shares=512,              # Lower CPU priority (nice-like)
            network="ssa-network",
            environment={
                "FFMPEG_LOGLEVEL": "error",   # Less logging = less CPU
                "OMP_NUM_THREADS": "1"
            }
        )

        active_relays[request.channel_id] = container.id
        print(f"[{datetime.now()}] Started relay for {request.channel_name} ({request.platform})")
        return {"status": "started", "container": container.id}

    except Exception as e:
        print(f"Failed to start relay: {e}")
        return {"status": "error", "message": str(e)}

async def stop_relay(channel_id: str):
    """Gracefully stop a relay"""
    if channel_id not in active_relays:
        return {"status": "not_found"}

    try:
        container = docker_client.containers.get(active_relays[channel_id])
        container.stop(timeout=10)
        container.remove()
        del active_relays[channel_id]
        print(f"[{datetime.now()}] Stopped relay for channel {channel_id}")
        return {"status": "stopped"}
    except Exception as e:
        print(f"Error stopping relay: {e}")
        return {"status": "error", "message": str(e)}

# ==================== REDIS EVENT LISTENER ====================
async def listen_for_events():
    """Listen to Redis for live/offline events from Monitoring service"""
    pubsub = redis_client.pubsub()
    await pubsub.subscribe("stream_events")
    
    print("Relay service listening for stream events...")
    
    async for message in pubsub.listen():
        if message["type"] == "message":
            try:
                event = json.loads(message["data"])
                
                if event.get("is_live"):
                    # TODO: In real implementation, fetch fresh source_url from platform API
                    # For Phase 2 we use placeholder logic
                    request = RelayRequest(
                        platform=event["platform"],
                        channel_id=event["channel_id"],
                        channel_name=event["channel_name"],
                        source_url=f"https://example.com/{event['channel_id']}.m3u8",  # Placeholder
                        target_rtmp=os.getenv("DEFAULT_TARGET_RTMP", "rtmp://localhost/live/test")
                    )
                    await start_relay(request)
                else:
                    await stop_relay(event["channel_id"])
                    
            except Exception as e:
                print(f"Error processing event: {e}")

@app.on_event("startup")
async def startup():
    print("SSA Relay Service starting...")
    asyncio.create_task(listen_for_events())

@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "service": "relay",
        "active_relays": len(active_relays),
        "timestamp": datetime.now().isoformat()
    }

@app.post("/relay/start")
async def manual_start(request: RelayRequest):
    """Manual relay start (for testing)"""
    return await start_relay(request)

@app.post("/relay/stop/{channel_id}")
async def manual_stop(channel_id: str):
    return await stop_relay(channel_id)

@app.get("/metrics")
async def metrics():
    return {
        "active_relays": len(active_relays),
        "total_started_24h": 12  # Placeholder
    }
