"""
====================================================================================
LOGIN TOKEN CHECK FOR THE INFERENCE SERVER
====================================================================================
On a LAN the server needs no login. Once it sits on a public host next to the
Therayu backend, anyone who finds the URL could stream frames into it or read
patient records through /api, so both are gated on the same JWT the Therayu
apps already send to the signaling server.

The Spring services sign tokens with `Keys.hmacShaKeyFor(Base64.decode(secret))`
(jjwt picks HS256/384/512 from the key length) and put the user id in `sub`.
This module verifies exactly that, with the same base64 secret passed in as
THERAYU_JWT_SECRET.

THERAYU_JWT_SECRET unset  -> auth disabled (local / LAN use, the old behaviour).
THERAYU_JWT_SECRET set    -> every /ws connection and every /api request must
                             carry a valid, unexpired token.
THERAYU_REQUIRE_AUTH=1    -> refuse to start without THERAYU_JWT_SECRET, so a
                             deployment with a missing secret fails closed
                             instead of running open.
====================================================================================
"""

import base64
import binascii
import os
from typing import Any, Dict, Optional

import jwt

_ALGORITHMS = ["HS256", "HS384", "HS512"]


def _load_key() -> Optional[bytes]:
    raw = os.environ.get("THERAYU_JWT_SECRET", "").strip()
    if not raw:
        if os.environ.get("THERAYU_REQUIRE_AUTH", "").strip().lower() in ("1", "true", "yes"):
            raise RuntimeError("THERAYU_REQUIRE_AUTH is set but THERAYU_JWT_SECRET is empty")
        return None
    try:
        return base64.b64decode(raw, validate=True)
    except (binascii.Error, ValueError):
        # Spring decodes the secret as base64; a value that is not base64 there
        # would fail at boot, so failing loudly here keeps the two in step.
        raise RuntimeError("THERAYU_JWT_SECRET must be the same base64 string as jwt.secret")


_KEY = _load_key()


def auth_enabled() -> bool:
    return _KEY is not None


def verify_token(token: Optional[str]) -> Optional[Dict[str, Any]]:
    """Returns the token's claims, or None if it is missing, forged or expired."""
    if not token or _KEY is None:
        return None
    try:
        claims = jwt.decode(token, _KEY, algorithms=_ALGORITHMS,
                            options={"require": ["sub"]})
    except jwt.PyJWTError:
        return None
    return claims


def bearer_token(header_value: Optional[str]) -> Optional[str]:
    if not header_value:
        return None
    scheme, _, value = header_value.partition(" ")
    return value.strip() if scheme.lower() == "bearer" and value.strip() else None
