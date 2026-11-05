# Therayu AI inference server (therayutech).
#
#   docker build -t therayu-ai upper_body_ai
#   docker run -p 8765:8765 -e THERAYU_JWT_SECRET=<same base64 as jwt.secret> therayu-ai
#
# Python 3.12 on purpose: mediapipe 0.10.21 (the version this code is verified
# against) has no wheels for 3.13.
FROM python:3.12-slim

# OpenCV and MediaPipe need these shared libraries even when headless.
RUN apt-get update \
 && apt-get install -y --no-install-recommends libgl1 libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt server/requirements-server.txt ./
RUN pip install --no-cache-dir -r requirements.txt -r requirements-server.txt

COPY . .

# Patient records (SQLite) and recordings live here; mount a volume to keep them.
VOLUME ["/app/data", "/app/output"]
EXPOSE 8765

CMD ["python", "server/ws_server.py", "--host", "0.0.0.0", "--port", "8765"]
