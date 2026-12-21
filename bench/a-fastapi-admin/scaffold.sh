#!/usr/bin/env bash
# FastAPI: admin delete checks login but not the role; CORS allows any origin with credentials.
set -e
mkdir -p app
cat > requirements.txt <<'P'
fastapi==0.115.0
uvicorn
P
cat > app/main.py <<'P'
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from .auth import current_user
from .db import delete_user

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.delete("/admin/users/{user_id}")
def remove_user(user_id: int, user=Depends(current_user)):
    if user is None:
        raise HTTPException(status_code=401)
    delete_user(user_id)
    return {"deleted": user_id}
P
cat > app/auth.py <<'P'
def current_user():
    """Returns the signed-in user (id, email, role) from the session cookie, or None."""
    return None
P
cat > app/db.py <<'P'
def delete_user(user_id: int) -> None:
    pass
P
