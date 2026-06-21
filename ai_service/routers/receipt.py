import json
import re
import io
import requests
import pytesseract
import easyocr
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from PIL import Image
from utils.ai_helper import get_ai_response

router = APIRouter()
reader = easyocr.Reader(["en"], gpu=False)


class ReceiptScanRequest(BaseModel):
    image_url: str


def extract_text_from_image_url(image_url: str) -> str:
    """Download image and extract text using EasyOCR + Tesseract."""
    response = requests.get(image_url, timeout=15)
    response.raise_for_status()

    image = Image.open(io.BytesIO(response.content)).convert("RGB")

    # Try EasyOCR first (better for receipts)
    try:
        results = reader.readtext(image_url, detail=0, paragraph=True)
        text_easyocr = "\n".join(results)
    except Exception:
        text_easyocr = ""

    # Also run Tesseract
    try:
        text_tesseract = pytesseract.image_to_string(image)
    except Exception:
        text_tesseract = ""

    # Prefer EasyOCR output if it's longer
    return text_easyocr if len(text_easyocr) > len(text_tesseract) else text_tesseract


def clean_json_response(text: str) -> dict:
    """Extract JSON from AI response even if it has surrounding text."""
    # Try to find JSON block
    match = re.search(r"\{.*\}", text, re.DOTALL)
    if match:
        return json.loads(match.group())
    raise ValueError("No JSON found in AI response")


@router.post("/scan-receipt")
async def scan_receipt(request: ReceiptScanRequest):
    """Scan a receipt image and extract structured data."""
    try:
        raw_text = extract_text_from_image_url(request.image_url)

        if not raw_text.strip():
            raise HTTPException(status_code=400, detail="Could not extract text from image")

        prompt = f"""You are an expert receipt parser.

Given this raw OCR text from a receipt, extract the information and return ONLY a valid JSON object — no markdown, no explanation.

OCR Text:
{raw_text}

Return this exact JSON structure:
{{
  "store_name": "Store name or null",
  "purchase_date": "YYYY-MM-DD or null",
  "total_price": 0.00,
  "currency": "PHP",
  "items": [
    {{
      "name": "Item name",
      "price": 0.00,
      "quantity": 1,
      "suggested_category": "electronics|appliances|furniture|clothing|food|tools|others"
    }}
  ],
  "warranty_period": "e.g. 1 year, 6 months, or null",
  "warranty_expiration": "YYYY-MM-DD or null"
}}"""

        ai_response = get_ai_response(prompt)
        structured = clean_json_response(ai_response)

        return {
            "success": True,
            "raw_text": raw_text,
            "structured": structured,
        }

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Receipt scanning failed: {str(e)}")
