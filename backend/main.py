import asyncio
import json
from contextlib import asynccontextmanager

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
#CORS = Cross-Origin Resource Sharing, allows Flutter web app to call this API without CORS issues
from simulation import TurbineSimulator, THRESHOLDS

# --- Globals ---
simulator = TurbineSimulator()
connected_clients: list[WebSocket] = []


# runs code before the server starts accepting requests and after it shuts down
@asynccontextmanager
async def lifespan(app: FastAPI):
    task = asyncio.create_task(broadcast_loop())
    yield
    task.cancel()


async def broadcast_loop():
    """Tick simulator every second and push data to all WebSocket clients."""
    while True:
        await asyncio.sleep(1.0)
        reading = simulator.tick()
        data = json.dumps(reading.to_dict())

        # Send to all connected clients, remove disconnected ones
        disconnected = []
        for client in connected_clients:
            try:
                await client.send_text(data)
            except Exception:
                disconnected.append(client)
        for client in disconnected:
            connected_clients.remove(client)


# --- App ---
app = FastAPI(
    title="IoT Digital Twin API",
    description="Simulates wind turbine sensor data for a Digital Twin dashboard",
    version="1.0.0",
    lifespan=lifespan,
)

# Allow Flutter web app to call this API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], #simplification over specific domain URLs
    allow_methods=["*"], 
    allow_headers=["*"],
)


# --- REST Endpoints ---

@app.get("/")
def root():
    return {
        "message": "IoT Digital Twin API running",
        "endpoints": [
            "GET  /data/latest  — most recent sensor reading",
            "GET  /data/history — last 100 readings",
            "GET  /thresholds   — alert threshold values",
            "WS   /ws           — live WebSocket stream (1s interval)",
        ]
    }


@app.get("/data/latest")
def get_latest():
    """
    Returns the most recent sensor reading.
    Called by Flutter on app startup to get initial values immediately.
    """
    reading = simulator.tick()
    return reading.to_dict()


@app.get("/data/history")
def get_history():
    """
    Returns the last 100 sensor readings.
    Used by Flutter to populate historical charts on startup.
    """
    return {
        "count": len(simulator.get_history()),
        "readings": simulator.get_history(),
    }


@app.get("/thresholds")
def get_thresholds():
    """ 
    Returns the alert threshold values for each sensor.
    Flutter uses these to draw threshold lines on charts.
    """
    return THRESHOLDS


# --- WebSocket Endpoint ---

@app.websocket("/ws")
async def websocket_endpoint(ws: WebSocket):
    """
    Persistent WebSocket connection.
    Flutter receives a new reading every second.
    """
    await ws.accept()
    connected_clients.append(ws)
    try:
        # Send history immediately on connect so charts fill up instantly
        history = simulator.get_history()
        await ws.send_text(json.dumps({
            "type": "history",
            "readings": history
        }))
        # Keep connection alive — broadcast_loop handles sending data
        while True:
            await ws.receive_text()  # wait for client messages (ping/pong)
    except WebSocketDisconnect:
        connected_clients.remove(ws)