```python
from html import escape
from time import monotonic

from fastapi.responses import HTMLResponse

last_seen = {}


@app.get("/players")
async def players(request: Request):
    visitor = me(request)
    now = monotonic()
    last_seen[visitor["id"]] = (visitor["username"], now)
    for uid, (_, seen) in list(last_seen.items()):
        if now - seen >= 20:
            del last_seen[uid]

    names = sorted(name for name, _ in last_seen.values())
    rows = "".join(f"<li>{escape(name)}</li>" for name in names)
    return HTMLResponse(
        f'<meta http-equiv="refresh" content="5"><ul>{rows}</ul>',
        headers={"Cache-Control": "no-store"},
    )
```
