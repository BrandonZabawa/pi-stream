#!/usr/bin/env python3
import asyncio, os, shlex
from aiohttp import web

TOKEN = os.environ.get("STREAM_TOKEN", "CHANGE_ME")
SERVICE = os.environ.get("STREAM_SERVICE", "stream-picam.service")

async def _run(cmd):
    proc = await asyncio.create_subprocess_exec(*shlex.split(cmd))
    await proc.wait()
    return proc.returncode

def _auth(req): return req.headers.get("X-Stream-Token") == TOKEN

async def start_stream(req):
    if not _auth(req): return web.json_response({"ok": False}, status=401)
    await _run(f"sudo systemctl start {SERVICE}")
    return web.json_response({"ok": True})

async def stop_stream(req):
    if not _auth(req): return web.json_response({"ok": False}, status=401)
    await _run(f"sudo systemctl stop {SERVICE}")
    return web.json_response({"ok": True})

async def status(req):
    rc = await _run(f"systemctl is-active --quiet {SERVICE}")
    return web.json_response({"state": "running" if rc == 0 else "stopped"})

app = web.Application()
app.router.add_post("/stream/start", start_stream)
app.router.add_post("/stream/stop",  stop_stream)
app.router.add_get ("/stream/status", status)

if __name__ == "__main__":
    web.run_app(app, host="0.0.0.0", port=8080)
