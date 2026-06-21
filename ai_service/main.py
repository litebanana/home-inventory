from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv

load_dotenv()

from routers import receipt, categorize, warranty, value

app = FastAPI(
    title="HomeInventory AI Service",
    description="OCR + AI features for HomeInventory app",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(receipt.router, tags=["Receipt Scanner"])
app.include_router(categorize.router, tags=["Item Categorization"])
app.include_router(warranty.router, tags=["Warranty Assistant"])
app.include_router(value.router, tags=["Value Estimator"])


@app.get("/health")
def health_check():
    return {"status": "ok", "service": "HomeInventory AI"}
