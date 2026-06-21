from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from utils.ai_helper import get_ai_response
import json, re
from datetime import datetime

router = APIRouter()


class ValueEstimateRequest(BaseModel):
    name: str
    brand: Optional[str] = None
    model: Optional[str] = None
    category: Optional[str] = None
    purchaseDate: Optional[str] = None
    purchasePrice: Optional[float] = None
    condition: Optional[str] = "good"


@router.post("/estimate-value")
async def estimate_value(request: ValueEstimateRequest):
    """Estimate current market value using AI."""

    # Calculate age
    age_text = "unknown age"
    if request.purchaseDate:
        try:
            purchase = datetime.fromisoformat(request.purchaseDate[:10])
            years = (datetime.now() - purchase).days / 365
            age_text = f"{years:.1f} years old"
        except Exception:
            pass

    prompt = f"""You are a home item value estimation expert.

Item details:
- Name: {request.name}
- Brand: {request.brand or "Unknown"}
- Model: {request.model or "Unknown"}
- Category: {request.category or "Unknown"}
- Age: {age_text}
- Original purchase price: {f"₱{request.purchasePrice:,.2f}" if request.purchasePrice else "Unknown"}
- Current condition: {request.condition}

Estimate the current market value in Philippine Peso (PHP).
Return ONLY a valid JSON object with no markdown:
{{
  "estimated_current_value": 5000.00,
  "depreciation_percentage": 40.0,
  "depreciation_rate": "20% per year",
  "value_trend": "declining|stable|appreciating",
  "reasoning": "Brief explanation",
  "replacement_cost": 12000.00,
  "recommended_action": "keep|repair|replace|sell"
}}"""

    try:
        response = get_ai_response(prompt)
        match = re.search(r"\{.*\}", response, re.DOTALL)
        if not match:
            raise ValueError("No JSON in response")
        result = json.loads(match.group())
        return {"success": True, "data": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Value estimation failed: {str(e)}")
