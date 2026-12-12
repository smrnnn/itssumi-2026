import secrets
import unittest
from datetime import datetime, timedelta, timezone

import jwt

from app.security import (
    create_access_token,
    decode_access_token,
    SECRET_KEY,
    ALGORITHM,
)


class SecurityTest(unittest.TestCase):

    def test_valid_token(self):
        token = create_access_token(123)
        payload = decode_access_token(token)

        self.assertEqual(payload["sub"], "123")
        self.assertEqual(payload["type"], "access")

    def test_expired_token(self):
        payload = decode_access_token(
            create_access_token(123)
        )

        payload["exp"] = (
            datetime.now(timezone.utc)
            - timedelta(seconds=60)
        )

        token = jwt.encode(
            payload,
            SECRET_KEY,
            algorithm=ALGORITHM,
        )

        with self.assertRaises(jwt.ExpiredSignatureError):
            decode_access_token(token)

    def test_invalid_signature(self):
        payload = decode_access_token(
            create_access_token(123)
        )

        token = jwt.encode(
            payload,
            secrets.token_bytes(32),
            algorithm=ALGORITHM,
        )

        with self.assertRaises(jwt.InvalidSignatureError):
            decode_access_token(token)

    def test_invalid_audience(self):
        payload = decode_access_token(
            create_access_token(123)
        )

        payload["aud"] = "another-application"

        token = jwt.encode(
            payload,
            SECRET_KEY,
            algorithm=ALGORITHM,
        )

        with self.assertRaises(jwt.InvalidAudienceError):
            decode_access_token(token)

    def test_missing_expiration(self):
        payload = decode_access_token(
            create_access_token(123)
        )

        del payload["exp"]

        token = jwt.encode(
            payload,
            SECRET_KEY,
            algorithm=ALGORITHM,
        )

        with self.assertRaises(jwt.MissingRequiredClaimError):
            decode_access_token(token)


if __name__ == "__main__":
    unittest.main(verbosity=2)
