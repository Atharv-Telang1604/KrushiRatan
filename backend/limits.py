"""Simple in-memory limits so a public server can't run up the Anthropic bill.

Per worker process, reset on restart: enough for a pilot. Over the limit, /api/rishi
still answers, with the free search model instead of Claude.
"""
from __future__ import annotations

import threading
import time
from collections import defaultdict, deque


class RishiLimits:
    def __init__(self, per_ip_per_hour: int = 20, per_day: int = 500, clock=time.time):
        self.per_ip, self.per_day, self.clock = per_ip_per_hour, per_day, clock
        self._ip: dict[str, deque] = defaultdict(deque)
        self._day = ("", 0)
        self._lock = threading.Lock()

    def allow(self, ip: str) -> str | None:
        """None if allowed (and counted), else the reason it was refused."""
        now = self.clock()
        today = time.strftime("%Y-%m-%d", time.gmtime(now))
        with self._lock:
            day, n = self._day if self._day[0] == today else (today, 0)
            if n >= self.per_day:
                return "daily_limit"
            q = self._ip[ip]
            while q and q[0] <= now - 3600:
                q.popleft()
            if len(q) >= self.per_ip:
                return "ip_limit"
            q.append(now)
            self._day = (day, n + 1)
            return None
