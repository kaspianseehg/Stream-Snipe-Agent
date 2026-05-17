"""
SSA Alert Service - Phase 3 (Skeleton)
Sends notifications when relays start/stop
"""

from fastapi import FastAPI
from datetime import datetime

app = FastAPI(title="SSA Alert Service")

@app.post("/alert/relay_started")
async def relay_started(data: dict):
    print(f"ALERT: Relay started for {data.get('channel_name')}")
    # TODO: Send to Discord/TG/Slack/Email
    return {"status": "alert_sent"}

@app.get("/health")
async def health():
    return {"status": "healthy", "service": "alerts", "timestamp": datetime.now().isoformat()}
