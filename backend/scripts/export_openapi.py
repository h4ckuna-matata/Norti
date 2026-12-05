import json

from app.core.config import BACKEND_DIR
from app.main import app

out = BACKEND_DIR / "openapi.json"
out.write_text(json.dumps(app.openapi(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(f"Saved {out}")
