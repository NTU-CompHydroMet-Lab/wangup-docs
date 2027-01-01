```python
from fastapi import FastAPI, HTTPException, Request

app = FastAPI()


@app.get("/")
@app.get("/me")
def me(request: Request):
    member_id = request.headers.get("X-WangUp-User-ID")
    username = request.headers.get("X-WangUp-Username")
    if not member_id or not username:
        raise HTTPException(status_code=401)
    return {"id": member_id, "username": username}
```
