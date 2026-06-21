from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional
from utils.ai_helper import get_ai_response
import json, re

router = APIRouter()

CATEGORIES = [
    "electronics", "appliances", "furniture", "vehicles",
    "clothing", "jewelry", "watches", "collectibles",
    "sports", "tools", "documents", "others"
]


class CategorizeRequest(BaseModel):
    item_name: Optional[str] = None
    image_url: Optional[str] = None
    description: Optional[str] = None


@router.post("/categorize")
async def categorize_item(request: CategorizeRequest):
    """Categorize an item based on name, description, or image."""
    if not request.item_name and not request.image_url and not request.description:
        raise HTTPException(status_code=400, detail="Provide at least item_name, description, or image_url")

    context_parts = []
    if request.item_name:
        context_parts.append(f"Item name: {request.item_name}")
    if request.description:
        context_parts.append(f"Description: {request.description}")
    if request.image_url:
        context_parts.append(f"Image URL: {request.image_url}")

    context = "\n".join(context_parts)

    prompt = f"""You are a home inventory categorization expert.

Given this item information:
{context}

Categorize the item. Return ONLY a valid JSON object with no markdown or explanation:
{{
  "category": "one of: {', '.join(CATEGORIES)}",
  "confidence": 0.95,
  "reasoning": "Brief reason for this category",
  "suggested_tags": ["tag1", "tag2"],
  "estimated_lifespan_years": 5
}}"""

    try:
        response = get_ai_response(prompt)
        match = re.search(r"\{.*\}", response, re.DOTALL)
        if not match:
            raise ValueError("No JSON in response")
        result = json.loads(match.group())

        # Validate category
        if result.get("category") not in CATEGORIES:
            result["category"] = "others"

        return {"success": True, "data": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Categorization failed: {str(e)}")
