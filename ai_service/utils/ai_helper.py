import os
import google.generativeai as genai
from openai import OpenAI

PREFERRED_AI = os.getenv("PREFERRED_AI", "gemini")


def get_gemini_response(prompt: str) -> str:
    genai.configure(api_key=os.getenv("GEMINI_API_KEY"))
    model = genai.GenerativeModel("gemini-1.5-flash")
    response = model.generate_content(prompt)
    return response.text


def get_openai_response(prompt: str) -> str:
    client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
    response = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "user", "content": prompt}],
        max_tokens=1000,
    )
    return response.choices[0].message.content or ""


def get_ai_response(prompt: str) -> str:
    """Use preferred AI provider with fallback."""
    try:
        if PREFERRED_AI == "gemini":
            return get_gemini_response(prompt)
        else:
            return get_openai_response(prompt)
    except Exception as e:
        print(f"Primary AI failed ({PREFERRED_AI}): {e}. Trying fallback...")
        try:
            if PREFERRED_AI == "gemini":
                return get_openai_response(prompt)
            else:
                return get_gemini_response(prompt)
        except Exception as e2:
            raise RuntimeError(f"Both AI providers failed: {e2}")
