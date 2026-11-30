"""Populate a fresh integration database through the loopback API."""
import json
import subprocess
import sys
from datetime import date
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, ProxyHandler, Request, build_opener


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


base_url, postgres = sys.argv[1:]
url = urlsplit(base_url)
if (url.scheme, url.hostname, url.path) not in {
    ("http", "127.0.0.1", "/api"), ("http", "localhost", "/api")
} or url.username or url.query or url.fragment:
    sys.exit("API URL must be http://127.0.0.1:<port>/api or localhost")
opener = build_opener(ProxyHandler({}), NoRedirect())
password = "LocalOnly!2026"

def request(method, path, body=None, token=None):
    headers = {"Content-Type": "application/json", "X-Forwarded-For": "127.0.0.2"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    data = None if body is None else json.dumps(body).encode()
    with opener.open(Request(base_url + path, data, headers, method=method), timeout=15) as response:
        raw = response.read()
        return json.loads(raw) if raw else None


credentials = {role: {"email": f"worshiplog-e2e-{role}@example.test", "password": password}
               for role in "abcd"}
for role, account in credentials.items():
    request("POST", "/auth/register", {**account, "name": f"E2E {role.upper()}"})
subprocess.run(["docker", "exec", postgres, "psql", "-U", "worship", "-d", "worship",
                "-v", "ON_ERROR_STOP=1", "-c",
                "UPDATE users SET email_verified=true, email_verified_at=now() "
                "WHERE email LIKE 'worshiplog-e2e-_@example.test'"], check=True)
sessions = {role: request("POST", "/auth/login", account) for role, account in credentials.items()}
token = sessions["a"]["accessToken"]
team = request("POST", "/organizations", {"name": "E2E 예배팀"}, token)["id"]
invite = request("POST", f"/organizations/{team}/invite", token=token)["token"]
for role in "bc":
    request("POST", f"/organizations/join/{invite}", token=sessions[role]["accessToken"])
member = sessions["b"]["user"]["id"]
request("PATCH", f"/organizations/{team}/members/{member}/sub-leader", {"isSubLeader": True}, token)
request("POST", "/rooms", {"orgId": team, "name": "E2E 채팅방"}, token)
verse = request("GET", "/bible/today", token=token)
reference = f'{verse["book"]} {verse["chapter"]}:{verse["verse"]}'
song = request("POST", "/songs", {"title": "E2E 오늘의 찬양", "scriptureRef": reference}, token)
request("POST", "/songs", {"title": "E2E 일반 찬양", "artist": "E2E"}, token)
day = date.today().isoformat()
conti = request("POST", "/contis", {"title": "E2E 예배 콘티", "worshipDate": day}, token)["id"]
request("POST", f"/contis/{conti}/songs", {"songId": song["id"], "key": "D"}, token)
request("POST", "/history", {"contiId": conti, "worshipDate": day}, token)
request("PATCH", f'/bible/meditations/{verse["meditationId"]}', {"note": "E2E 기존 묵상"}, token)
request("POST", "/posts", {"title": "E2E 기존 글", "content": "예배 나눔", "category": "free"}, token)
