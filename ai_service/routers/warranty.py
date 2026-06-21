from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import List, Optional, Any
from utils.ai_helper import get_ai_response

router = APIRouter()


class WarrantyContext(BaseModel):
    item: Optional[str]
    brand: Optional[str]
    expirationDate: Any
    daysLeft: int


class WarrantyAssistantRequest(BaseModel):
    query: str
    context: List[WarrantyContext]


@router.post("/warranty-assistant")
async def warranty_assistant(request: WarrantyAssistantRequest):
    """Answer natural language questions about warranties."""
    if not request.query.strip():
        raise HTTPException(status_code=400, detail="Query cannot be empty")

    # Build context string
    warranty_list = []
    for w in request.context:
        status = "EXPIRED" if w.daysLeft < 0 else f"expires in {w.daysLeft} days"
        warranty_list.append(
            f"- {w.item or 'Unknown item'} ({w.brand or 'Unknown brand'}): {status} [{w.expirationDate}]"
        )

    context_text = "\n".join(warranty_list) if warranty_list else "No warranties found."

    prompt = f"""You are a helpful home inventory warranty assistant.

The user's current warranties:
{context_text}

User's question: {request.query}

Answer conversationally and helpfully. Be specific with dates and item names. 
If no warranties match, say so clearly. Keep the response concise (2-4 sentences max)."""

    try:
        answer = get_ai_response(prompt)
        return {"success": True, "answer": answer.strip()}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Assistant failed: {str(e)}")
