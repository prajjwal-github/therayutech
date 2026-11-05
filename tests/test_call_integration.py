# Run from upper_body_ai/:  python ../tests/test_call_integration.py
# Needs test frames containing a person at /tmp/tf_*.png (see test_records_websocket.py).
"""
Checks the two things the Therayu video-call integration adds to the server:

  1. Login: with THERAYU_JWT_SECRET set, /ws and /api refuse anyone without a
     valid Therayu JWT, and /health stays open for load-balancer checks.
  2. Call format: ?format=call returns the same schema the Dart PoseFrame
     parser reads, minus depth and engine bookkeeping, with hand tracking off.
"""
import asyncio, base64, glob, json, os, secrets, struct, sys, threading, time
import cv2, jwt, uvicorn, websockets, urllib.request, urllib.error

SECRET = base64.b64encode(secrets.token_bytes(48)).decode()
os.environ["THERAYU_JWT_SECRET"] = SECRET
os.environ.setdefault("THERAYU_TEST", "1")
sys.path.insert(0, os.path.abspath("."))

import server.ws_server as W

PORT = 8798
FAIL = []


def check(label, ok, detail=""):
    print(f"  [{'ok  ' if ok else 'FAIL'}] {label}" + (f"   {detail}" if detail else ""))
    if not ok:
        FAIL.append(label)


def token(sub="42", exp_in=3600, key=None):
    k = key or base64.b64decode(SECRET)
    return jwt.encode({"sub": sub, "exp": int(time.time()) + exp_in}, k, algorithm="HS384")


def http(path, tok=None):
    req = urllib.request.Request(f"http://127.0.0.1:{PORT}{path}")
    if tok:
        req.add_header("Authorization", f"Bearer {tok}")
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return r.status
    except urllib.error.HTTPError as e:
        return e.code


def frame_msg(img, seq):
    ok, buf = cv2.imencode(".jpg", img, [cv2.IMWRITE_JPEG_QUALITY, 70])
    h = json.dumps({"w": img.shape[1], "h": img.shape[0], "fmt": "jpeg", "rot": 0,
                    "mirror": False, "mode": "UPPER_BODY", "seq": seq}).encode()
    return struct.pack("<I", len(h)) + h + buf.tobytes()


async def rejected(url):
    try:
        async with websockets.connect(url) as ws:
            await asyncio.wait_for(ws.recv(), 3)
            return False
    except Exception:  # noqa: BLE001 - any refusal counts
        return True


async def main():
    imgs = [cv2.imread(f) for f in sorted(glob.glob("/tmp/tf_*.png"))]
    imgs = [cv2.resize(i, (640, 480)) for i in imgs if i is not None]

    print("\n1. LOGIN")
    base = f"ws://127.0.0.1:{PORT}/ws"
    check("socket without token refused", await rejected(base))
    check("socket with forged token refused", await rejected(f"{base}?token={token(key=b'x' * 48)}"))
    check("socket with expired token refused", await rejected(f"{base}?token={token(exp_in=-10)}"))
    check("/api without token -> 401", http("/api/health") == 401, str(http("/api/health")))
    check("/api with token -> 200", http("/api/health", token()) == 200)
    check("/health stays open", http("/health") == 200)

    print("\n2. CALL FORMAT")
    async with websockets.connect(f"{base}?token={token()}&format=call", max_size=None) as ws:
        hello = json.loads(await ws.recv())
        check("valid token gets hello", hello.get("type") == "hello")
        pose = None
        for i, img in enumerate(imgs * 2):
            await ws.send(frame_msg(img, i))
            while True:
                m = json.loads(await asyncio.wait_for(ws.recv(), 10))
                if m.get("type") == "pose":
                    break
            if m["landmarks"]:
                pose = m
        check("person found in call format", pose is not None)
        if pose:
            lm = next(iter(pose["landmarks"].values()))
            check("landmarks are x/y/v only", set(lm) == {"x", "y", "v"}, str(lm))
            check("engine conf keys dropped", "l_sh_conf" not in pose["angles"])
            check("clinical angles still present", "shoulder_abduction_left" in pose["angles"])
            check("guidance still present", "guidance_message" in pose["telemetry"])
            check("hand tracking off by default", pose["hands_enabled"] is False)
            check("payload under 6 KB", len(json.dumps(pose)) < 6000, f"{len(json.dumps(pose))} bytes")


def serve():
    uvicorn.run(W.app, host="127.0.0.1", port=PORT, log_level="error", ws_ping_interval=None)


threading.Thread(target=serve, daemon=True).start()
time.sleep(3)
asyncio.run(main())
print("\n" + "=" * 72)
print("RESULT: ALL CALL-INTEGRATION CHECKS PASS" if not FAIL else f"RESULT: {len(FAIL)} FAILURE(S)")
for f in FAIL:
    print("   -", f)
sys.exit(1 if FAIL else 0)
