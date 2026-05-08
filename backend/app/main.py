from fastapi import FastAPI

app = FastAPI(title="AI Office OS API")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
