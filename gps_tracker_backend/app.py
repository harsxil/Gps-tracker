# app.py
import os
from datetime import datetime
from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo.errors import DuplicateKeyError
from database import locations, users
from config import Config

app = Flask(__name__)
# In dev allow all; in prod set origins list (example below)
CORS(app, origins=os.getenv("CORS_ORIGINS", "*"))

# SIMPLE API KEY check (replace with better auth in production)
API_KEY = os.getenv("API_KEY", "changeme")

# Ensure indexes (run once on startup)
# index on device_id + timestamp (descending) for fast latest/history queries
locations.create_index([("device_id", 1), ("timestamp", -1)])
users.create_index("device_id", unique=True)

@app.route("/")
def home():
    return jsonify({"message": "GPS Tracker API is running!"})

def bad_request(msg):
    return jsonify({"error": msg}), 400

def unauthorized(msg="Unauthorized"):
    return jsonify({"error": msg}), 401

def require_api_key():
    key = request.headers.get("X-API-KEY") or request.args.get("api_key")
    if key != API_KEY:
        return False
    return True

@app.route("/api/tracking/update", methods=["POST"])
def update_location():
    if not require_api_key():
        return unauthorized()

    if not request.is_json:
        return bad_request("Content-Type must be application/json")

    data = request.get_json()
    if not data:
        return bad_request("Empty JSON payload")

    required = ["device_id", "latitude", "longitude"]
    if not all(k in data for k in required):
        return bad_request(f"Missing required fields: {required}")

    # validate/convert
    try:
        device_id = str(data["device_id"])
        latitude = float(data["latitude"])
        longitude = float(data["longitude"])
        speed = float(data.get("speed", 0))
    except (TypeError, ValueError):
        return bad_request("latitude/longitude/speed must be numeric")

    record = {
        "device_id": device_id,
        "latitude": latitude,
        "longitude": longitude,
        "speed": speed,
        "timestamp": datetime.utcnow()
    }

    locations.insert_one(record)
    return jsonify({"message": "Location updated successfully"}), 200

@app.route("/api/tracking/live/<device_id>", methods=["GET"])
def get_live_location(device_id):
    if not require_api_key():
        return unauthorized()

    latest = locations.find_one({"device_id": device_id}, sort=[("timestamp", -1)])
    if not latest:
        return jsonify({"error": "No data found for this device"}), 404

    latest["_id"] = str(latest["_id"])
    latest["timestamp"] = latest["timestamp"].isoformat() + "Z"
    return jsonify(latest), 200

@app.route("/api/tracking/history/<device_id>", methods=["GET"])
def get_history(device_id):
    if not require_api_key():
        return unauthorized()

    # optional paging
    try:
        limit = int(request.args.get("limit", 50))
        limit = min(max(limit, 1), 500)  # 1..500
    except ValueError:
        limit = 50

    cursor = locations.find({"device_id": device_id}).sort("timestamp", -1).limit(limit)
    data = []
    for d in cursor:
        d["_id"] = str(d["_id"])
        d["timestamp"] = d["timestamp"].isoformat() + "Z"
        data.append(d)
    return jsonify(data), 200

@app.route("/api/users/register", methods=["POST"])
def register_user():
    if not require_api_key():
        return unauthorized()

    if not request.is_json:
        return bad_request("Content-Type must be application/json")
    data = request.get_json() or {}
    name = data.get("name")
    device_id = data.get("device_id")
    if not name or not device_id:
        return bad_request("Missing name or device_id")
    user = {"name": name, "device_id": device_id, "created_at": datetime.utcnow()}
    try:
        users.insert_one(user)
    except DuplicateKeyError:
        return jsonify({"error": "Device already registered"}), 409
    return jsonify({"message": "User registered successfully"}), 201

@app.route("/api/users/all", methods=["GET"])
def get_all_users():
    if not require_api_key():
        return unauthorized()
    all_users = list(users.find())
    for u in all_users:
        u["_id"] = str(u["_id"])
        if "created_at" in u:
            u["created_at"] = u["created_at"].isoformat() + "Z"
    return jsonify(all_users), 200

if __name__ == "__main__":
    debug_mode = os.getenv("FLASK_DEBUG", "false").lower() == "true"
    app.run(host=os.getenv("HOST", "0.0.0.0"), port=int(os.getenv("PORT", 5001)), debug=debug_mode)
