import math
import time
from threading import Lock

from fastapi import HTTPException, Request


class RateLimiter:

    def __init__(self, limit, window=60):
        self.limit = limit
        self.window = window
        self.entries = {}
        self.lock = Lock()

    def check(self, key):
        now = time.monotonic()

        with self.lock:

            expired = [
                k for k, (_, end) in self.entries.items()
                if end <= now
            ]

            for k in expired:
                del self.entries[k]

            if key not in self.entries:
                if len(self.entries) >= 4096:
                    self.reject(self.window)

                self.entries[key] = (0, now + self.window)

            count, end = self.entries[key]

            if count >= self.limit:
                self.reject(math.ceil(end - now))

            self.entries[key] = (count + 1, end)

    @staticmethod
    def reject(retry_after):
        raise HTTPException(
            status_code=429,
            detail="Terlalu banyak percobaan. Coba lagi nanti.",
            headers={
                "Retry-After": str(max(1, retry_after))
            },
        )


ip_limiter = RateLimiter(limit=30)
account_limiter = RateLimiter(limit=5)


def limit_auth_ip(request: Request):
    ip = request.client.host if request.client else "unknown"
    ip_limiter.check(ip)


def limit_login_account(email: str):
    account_limiter.check(email.strip().lower())
