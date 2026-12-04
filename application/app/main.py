"""Minimal service with health and version endpoints."""
import json
import logging
import os
from fastapi import FastAPI

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("sample")
app = FastAPI()
VERSION = os.getenv("APP_VERSION", "dev")

@app.get("/")
def index():
    logger.info(json.dumps({"event": "request", "path": "/", "version": VERSION}))
    return {"service": "sample-app", "version": VERSION}

@app.get("/healthz")
def health(): return {"status": "ok"}

@app.get("/readyz")
def ready(): return {"status": "ready"}

@app.get("/version")
def version(): return {"version": VERSION}
