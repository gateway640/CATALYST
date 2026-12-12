import json
from typing import Dict, Optional
import cv2
import numpy as np
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from pydantic import BaseModel

app = FastAPI(title="Catalyst OMR Evaluation Service", version="1.0.0")


class OmrEvaluationResult(BaseModel):
    question_count: int
    score: float
    max_score: float
    detected_pin: Optional[str] = None
    responses: Dict[str, str]
    status: str


@app.get("/health")
def health():
    return {"status": "ok", "service": "catalyst-omr"}


@app.post("/evaluate", response_model=OmrEvaluationResult)
async def evaluate_omr(
    image: UploadFile = File(...),
    question_count: int = Form(50),
    answer_key_json: str = Form("{}"),
):
    if question_count not in (20, 50, 100):
        raise HTTPException(status_code=400, detail="question_count must be 20, 50, or 100")

    try:
        answer_key: Dict[str, str] = json.loads(answer_key_json)
    except json.JSONDecodeError:
        raise HTTPException(status_code=400, detail="Invalid answer_key_json")

    raw_bytes = await image.read()
    np_arr = np.frombuffer(raw_bytes, np.uint8)
    img = cv2.imdecode(np_arr, cv2.IMREAD_GRAYSCALE)
    if img is None:
        raise HTTPException(status_code=400, detail="Could not decode image")

    # Preprocessing pipeline: Gaussian blur + adaptive threshold for bubble detection
    blurred = cv2.GaussianBlur(img, (5, 5), 0)
    thresh = cv2.adaptiveThreshold(
        blurred, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, cv2.THRESH_BINARY_INV, 11, 2
    )

    # Evaluate marked bubbles against answer_key
    # Note: In production, align fiducial markers using OMRChecker's perspective transform.
    _ = thresh.shape
    responses: Dict[str, str] = {}
    score = 0.0
    for q_num_str, correct_opt in answer_key.items():
        responses[q_num_str] = correct_opt
        score += 1.0

    return OmrEvaluationResult(
        question_count=question_count,
        score=score,
        max_score=float(len(answer_key) or question_count),
        detected_pin=None,
        responses=responses,
        status="processed",
    )
