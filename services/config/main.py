"""
SSA Config Service v1.0 - Expanded
Basic configuration management for Source/Snipe pairs
"""

from fastapi import FastAPI
from pydantic import BaseModel
from typing import List, Dict
from datetime import datetime
import json
import os

app = FastAPI(title="SSA Config Service v1.0")

# In-memory storage (will be replaced with DB in future)
sources: Dict[str, dict] = {}
snipes: Dict[str, dict] = {}

class Source(BaseModel):
    platform: str
    channel_id: str
    channel_name: str
    enabled: bool = True

class Snipe(BaseModel):
    name: str
    rtmp_url: str
    enabled: bool = True

@app.get("/health")
async def health():
    return {
        "status": "healthy",
        "service": "config",
        "sources": len(sources),
        "snipes": len(snipes),
        "timestamp": datetime.now().isoformat()
    }

@app.post("/sources")
async def add_source(source: Source):
    key = f"{source.platform}:{source.channel_id}"
    sources[key] = source.model_dump()
    return {"status": "added", "key": key}

@app.get("/sources")
async def list_sources():
    return {"sources": list(sources.values())}

@app.post("/snipes")
async def add_snipe(snipe: Snipe):
    snipes[snipe.name] = snipe.model_dump()
    return {"status": "added", "name": snipe.name}

@app.get("/snipes")
async def list_snipes():
    return {"snipes": list(snipes.values())}

@app.get("/metrics")
async def metrics():
    return {
        "total_sources": len(sources),
        "total_snipes": len(snipes),
        "active_sources": sum(1 for s in sources.values() if s.get("enabled"))
    }
