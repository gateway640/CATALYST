"""
Catalyst OMR Evaluation Microservice (OpenCV + FastAPI)
Inspired by Udayraj123/OMRChecker (MIT License).
"""

from __future__ import annotations

import json
import math
import os
import time
from typing import Any, Dict, List, Optional, Tuple

import cv2
import httpx
import numpy as np
from fastapi import FastAPI, File, Form, Header, HTTPException, UploadFile
from pydantic import BaseModel, Field

CANONICAL_W = 1240
CANONICAL_H = 1754
MARKER_CENTERS = np.array(
    [
        [60.0, 60.0],
        [CANONICAL_W - 60.0, 60.0],
        [CANONICAL_W - 60.0, CANONICAL_H - 60.0],
        [60.0, CANONICAL_H - 60.0],
    ],
    dtype=np.float32,
)

SET_LABELS = ["A", "B", "C", "D"]
OPTION_LABELS_5 = ["A", "B", "C", "D", "E"]

FILL_STRONG = 0.42
FILL_AMBIGUOUS_LOW = 0.24
MIN_CLEAR_MARGIN = 0.14

app = FastAPI(title="Catalyst OMR Evaluation Service", version="2.0.0")


class OmrQuestionDetail(BaseModel):
    marked: List[str] = Field(default_factory=list)
    status: str  # right | wrong | blank | multi | ambiguous | unkeyed
    confidence: float
    correct_option: Optional[str] = None


class OmrEvaluationResult(BaseModel):
    question_count: int
    option_count: int
    pin_digits: int
    detected_pin: Optional[str] = None
    pin_uncertain_indices: List[int] = Field(default_factory=list)
    detected_set: Optional[str] = None
    score: float
    max_score: float
    correct_count: int
    incorrect_count: int
    unmarked_count: int
    multi_count: int
    confidence_min: float
    flags: List[str] = Field(default_factory=list)
    quality: Dict[str, float] = Field(default_factory=dict)
    responses: Dict[str, OmrQuestionDetail] = Field(default_factory=dict)
    status: str  # matched_ready | flagged | unreadable
    processing_ms: int


class OmrUrlRequest(BaseModel):
    image_url: str
    question_count: int = 50
    option_count: int = 4
    pin_digits: int = 10
    answer_keys: Dict[str, Any] = Field(default_factory=dict)
    marking_scheme: Dict[str, Any] = Field(default_factory=dict)


def get_grid_geometry(question_count: int, option_count: int, pin_digits: int) -> Dict[str, Any]:
    """Single canonical coordinate map matching Flutter vector PDF generator."""
    if question_count == 20:
        cols, rows_per_col = 2, 10
        col_xs = [160, 680]
        y_start, row_step, opt_step, radius = 620, 74, 58, 16
    elif question_count == 50:
        cols, rows_per_col = 2, 25
        col_xs = [140, 660]
        y_start, row_step, opt_step, radius = 600, 42, 52, 13
    elif question_count == 100:
        cols, rows_per_col = 4, 25
        col_xs = [100, 385, 670, 955]
        y_start, row_step, opt_step, radius = 600, 42, 40, 11
    else:
        raise ValueError("question_count must be 20, 50, or 100")

    return {
        "pin_origin": (100, 220),
        "pin_col_step": 44,
        "pin_row_step": 34,
        "pin_radius": 12,
        "pin_digits": pin_digits,
        "set_origin": (760, 250),
        "set_step": 56,
        "set_radius": 14,
        "q_cols": cols,
        "q_rows_per_col": rows_per_col,
        "q_col_xs": col_xs,
        "q_y_start": y_start,
        "q_row_step": row_step,
        "q_opt_step": opt_step,
        "q_radius": radius,
        "option_count": option_count,
    }


def _find_corner_markers(gray: np.ndarray) -> Optional[np.ndarray]:
    """Detect the 4 solid black fiducial squares near image corners."""
    h, w = gray.shape
    blur = cv2.GaussianBlur(gray, (5, 5), 0)
    thresh = cv2.adaptiveThreshold(
        blur, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, cv2.THRESH_BINARY_INV, 31, 10
    )
    contours, _ = cv2.findContours(thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

    min_area = (w * h) * 0.00025
    max_area = (w * h) * 0.02

    quadrants: Dict[str, List[Tuple[float, Tuple[float, float]]]] = {
        "tl": [],
        "tr": [],
        "br": [],
        "bl": [],
    }

    for cnt in contours:
        area = cv2.contourArea(cnt)
        if area < min_area or area > max_area:
            continue
        x, y, bw, bh = cv2.boundingRect(cnt)
        if bw == 0 or bh == 0:
            continue
        aspect = bw / float(bh)
        if not (0.65 <= aspect <= 1.5):
            continue
        extent = area / float(bw * bh)
        if extent < 0.68:
            continue

        cx, cy = x + bw / 2.0, y + bh / 2.0
        # Verify square is genuinely dark inside original gray image
        roi = gray[y : y + bh, x : x + bw]
        if roi.size == 0 or float(np.mean(roi)) > 125.0:
            continue

        if cx < w * 0.35 and cy < h * 0.35:
            dist = math.hypot(cx, cy)
            quadrants["tl"].append((dist, (cx, cy)))
        elif cx > w * 0.65 and cy < h * 0.35:
            dist = math.hypot(w - cx, cy)
            quadrants["tr"].append((dist, (cx, cy)))
        elif cx > w * 0.65 and cy > h * 0.65:
            dist = math.hypot(w - cx, h - cy)
            quadrants["br"].append((dist, (cx, cy)))
        elif cx < w * 0.35 and cy > h * 0.65:
            dist = math.hypot(cx, h - cy)
            quadrants["bl"].append((dist, (cx, cy)))

    if not all(quadrants[k] for k in ("tl", "tr", "br", "bl")):
        return None

    tl = min(quadrants["tl"], key=lambda item: item[0])[1]
    tr = min(quadrants["tr"], key=lambda item: item[0])[1]
    br = min(quadrants["br"], key=lambda item: item[0])[1]
    bl = min(quadrants["bl"], key=lambda item: item[0])[1]
    return np.array([tl, tr, br, bl], dtype=np.float32)


def _normalize_lighting(gray: np.ndarray) -> np.ndarray:
    """CLAHE + morphological background illumination normalization for uneven shadows."""
    clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8))
    enhanced = clahe.apply(gray)
    bg = cv2.medianBlur(enhanced, 51)
    diff = 255 - cv2.absdiff(bg, enhanced)
    return cv2.normalize(diff, None, 0, 255, cv2.NORM_MINMAX)


def _measure_bubble_fill(binary_inv: np.ndarray, cx: int, cy: int, r: int) -> float:
    """Compute fraction of foreground pixels inside bubble interior circle."""
    h, w = binary_inv.shape
    inner_r = max(4, int(r * 0.85))
    x0, x1 = max(0, cx - inner_r), min(w, cx + inner_r + 1)
    y0, y1 = max(0, cy - inner_r), min(h, cy + inner_r + 1)
    if x1 <= x0 or y1 <= y0:
        return 0.0

    yy, xx = np.ogrid[y0:y1, x0:x1]
    mask = (xx - cx) ** 2 + (yy - cy) ** 2 <= inner_r**2
    roi = binary_inv[y0:y1, x0:x1]
    total = int(np.count_nonzero(mask))
    if total == 0:
        return 0.0
    filled = int(np.count_nonzero(roi[mask] > 0))
    return filled / float(total)


def _classify_row_bubbles(
    fills: List[float], labels: List[str]
) -> Tuple[List[str], str, float]:
    """Classify a single question/column bubble row without silent guessing."""
    if not fills:
        return [], "blank", 1.0

    max_fill = max(fills)
    sorted_fills = sorted(fills, reverse=True)
    second_fill = sorted_fills[1] if len(sorted_fills) > 1 else 0.0
    margin = max_fill - second_fill

    strong_indices = [i for i, f in enumerate(fills) if f >= FILL_STRONG]
    if len(strong_indices) >= 2:
        return [labels[i] for i in strong_indices], "multi", round(min(1.0, max_fill), 3)

    if len(strong_indices) == 1:
        idx = strong_indices[0]
        if second_fill >= FILL_AMBIGUOUS_LOW and margin < MIN_CLEAR_MARGIN:
            return [labels[idx]], "ambiguous", round(max(0.2, margin), 3)
        conf = min(1.0, 0.55 + margin * 0.75)
        return [labels[idx]], "marked", round(conf, 3)

    if max_fill >= FILL_AMBIGUOUS_LOW:
        idx = fills.index(max_fill)
        return [labels[idx]], "ambiguous", round(max_fill, 3)

    return [], "blank", round(1.0 - max_fill, 3)


def evaluate_omr_image(
    raw_bytes: bytes,
    question_count: int = 50,
    option_count: int = 4,
    pin_digits: int = 10,
    answer_keys: Optional[Dict[str, Any]] = None,
    marking_scheme: Optional[Dict[str, Any]] = None,
) -> OmrEvaluationResult:
    t0 = time.perf_counter()

    if question_count not in (20, 50, 100):
        raise ValueError("question_count must be 20, 50, or 100")
    if option_count not in (4, 5):
        raise ValueError("option_count must be 4 or 5")
    if not (4 <= pin_digits <= 12):
        raise ValueError("pin_digits must be between 4 and 12")

    np_arr = np.frombuffer(raw_bytes, np.uint8)
    img = cv2.imdecode(np_arr, cv2.IMREAD_GRAYSCALE)
    if img is None:
        raise ValueError("Could not decode image")

    blur_score = float(cv2.Laplacian(img, cv2.CV_64F).var())
    contrast_std = float(np.std(img))
    glare_ratio = float(np.count_nonzero(img >= 252)) / float(img.size)

    flags: List[str] = []
    if blur_score < 65.0:
        flags.append("LOW_SHARPNESS")
    if glare_ratio > 0.992 or contrast_std < 18.0:
        flags.append("HIGH_GLARE")

    markers = _find_corner_markers(img)
    if markers is None:
        return OmrEvaluationResult(
            question_count=question_count,
            option_count=option_count,
            pin_digits=pin_digits,
            detected_pin=None,
            detected_set=None,
            score=0.0,
            max_score=float(question_count),
            correct_count=0,
            incorrect_count=0,
            unmarked_count=question_count,
            multi_count=0,
            confidence_min=0.0,
            flags=flags + ["MARKERS_NOT_FOUND"],
            quality={"blur_score": round(blur_score, 2), "glare_ratio": round(glare_ratio, 4)},
            responses={},
            status="unreadable",
            processing_ms=int((time.perf_counter() - t0) * 1000),
        )

    matrix = cv2.getPerspectiveTransform(markers, MARKER_CENTERS)
    warped = cv2.warpPerspective(img, matrix, (CANONICAL_W, CANONICAL_H))

    norm = _normalize_lighting(warped)
    blurred = cv2.GaussianBlur(norm, (5, 5), 0)
    binary_inv = cv2.adaptiveThreshold(
        blurred, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, cv2.THRESH_BINARY_INV, 31, 14
    )

    geom = get_grid_geometry(question_count, option_count, pin_digits)

    # 1. Read Student PIN Grid
    pin_ox, pin_oy = geom["pin_origin"]
    pin_chars: List[str] = []
    pin_uncertain: List[int] = []
    digit_labels = [str(d) for d in range(10)]
    min_conf = 1.0

    for col in range(pin_digits):
        cx = pin_ox + col * geom["pin_col_step"]
        fills = [
            _measure_bubble_fill(binary_inv, cx, pin_oy + row * geom["pin_row_step"], geom["pin_radius"])
            for row in range(10)
        ]
        marked, state, conf = _classify_row_bubbles(fills, digit_labels)
        min_conf = min(min_conf, conf)
        if state == "marked" and len(marked) == 1:
            pin_chars.append(marked[0])
        elif state == "multi":
            pin_chars.append("?")
            pin_uncertain.append(col)
            if "MULTI_MARK_PIN" not in flags:
                flags.append("MULTI_MARK_PIN")
        elif state == "ambiguous":
            pin_chars.append("?")
            pin_uncertain.append(col)
            if "AMBIGUOUS_PIN" not in flags:
                flags.append("AMBIGUOUS_PIN")
        else:
            pin_chars.append("?")
            pin_uncertain.append(col)
            if "BLANK_PIN_DIGIT" not in flags:
                flags.append("BLANK_PIN_DIGIT")

    detected_pin = "".join(pin_chars) if any(ch != "?" for ch in pin_chars) else None

    # 2. Read Set Code (A / B / C / D)
    set_ox, set_oy = geom["set_origin"]
    set_fills = [
        _measure_bubble_fill(binary_inv, set_ox + idx * geom["set_step"], set_oy, geom["set_radius"])
        for idx in range(4)
    ]
    set_marked, set_state, set_conf = _classify_row_bubbles(set_fills, SET_LABELS)
    min_conf = min(min_conf, set_conf)
    detected_set: Optional[str] = None
    if set_state == "marked" and len(set_marked) == 1:
        detected_set = set_marked[0]
    elif set_state == "multi":
        flags.append("MULTI_MARK_SET")
    elif set_state == "ambiguous":
        flags.append("AMBIGUOUS_SET")
    else:
        flags.append("MISSING_SET")

    # Resolve answer key map for detected set (supports {"A": {...}} or flat {"1": "A"})
    ak = answer_keys or {}
    flat_key: Dict[str, str] = {}
    if detected_set and isinstance(ak.get(detected_set), dict):
        flat_key = {str(k): str(v).upper() for k, v in ak[detected_set].items()}
    elif isinstance(ak.get("A"), dict) and not detected_set:
        flat_key = {str(k): str(v).upper() for k, v in ak["A"].items()}
    elif all(isinstance(v, str) for v in ak.values()):
        flat_key = {str(k): str(v).upper() for k, v in ak.items()}

    ms = marking_scheme or {}
    correct_pts = float(ms.get("correct", 1.0))
    wrong_pts = float(ms.get("wrong", 0.0))
    blank_pts = float(ms.get("blank", 0.0))
    multi_rule = str(ms.get("multi_mark", "wrong"))

    opt_labels = OPTION_LABELS_5[:option_count]
    responses: Dict[str, OmrQuestionDetail] = {}
    score = 0.0
    correct_count = 0
    incorrect_count = 0
    unmarked_count = 0
    multi_count = 0

    for q_idx in range(question_count):
        q_num = q_idx + 1
        col_i = q_idx // geom["q_rows_per_col"]
        row_i = q_idx % geom["q_rows_per_col"]
        qx = geom["q_col_xs"][col_i]
        qy = geom["q_y_start"] + row_i * geom["q_row_step"]

        fills = [
            _measure_bubble_fill(binary_inv, qx + opt_i * geom["q_opt_step"], qy, geom["q_radius"])
            for opt_i in range(option_count)
        ]
        marked, q_state, conf = _classify_row_bubbles(fills, opt_labels)
        min_conf = min(min_conf, conf)

        corr_opt = flat_key.get(str(q_num))
        eval_status: str
        if q_state == "multi":
            multi_count += 1
            eval_status = "multi"
            flags.append(f"MULTI_MARK_Q{q_num}")
            if multi_rule == "wrong":
                score += wrong_pts
        elif q_state == "ambiguous":
            eval_status = "ambiguous"
            flags.append(f"AMBIGUOUS_Q{q_num}")
        elif q_state == "blank":
            unmarked_count += 1
            eval_status = "blank"
            score += blank_pts
        else:
            sel = marked[0]
            if not corr_opt:
                eval_status = "unkeyed"
            elif sel == corr_opt:
                correct_count += 1
                eval_status = "right"
                score += correct_pts
            else:
                incorrect_count += 1
                eval_status = "wrong"
                score += wrong_pts

        responses[str(q_num)] = OmrQuestionDetail(
            marked=marked,
            status=eval_status,
            confidence=conf,
            correct_option=corr_opt,
        )

    max_score = float(len(flat_key) or question_count) * correct_pts
    overall_status = "flagged" if (flags or "?" in (detected_pin or "")) else "matched_ready"

    return OmrEvaluationResult(
        question_count=question_count,
        option_count=option_count,
        pin_digits=pin_digits,
        detected_pin=detected_pin,
        pin_uncertain_indices=pin_uncertain,
        detected_set=detected_set,
        score=round(score, 2),
        max_score=round(max_score, 2),
        correct_count=correct_count,
        incorrect_count=incorrect_count,
        unmarked_count=unmarked_count,
        multi_count=multi_count,
        confidence_min=round(min_conf, 3),
        flags=flags,
        quality={"blur_score": round(blur_score, 2), "glare_ratio": round(glare_ratio, 4)},
        responses=responses,
        status=overall_status,
        processing_ms=int((time.perf_counter() - t0) * 1000),
    )


def _check_service_secret(x_omr_secret: Optional[str]) -> None:
    expected = os.environ.get("OMR_SERVICE_SECRET")
    if expected and x_omr_secret != expected:
        raise HTTPException(status_code=401, detail="Unauthorized service token")


@app.get("/health")
def health() -> Dict[str, str]:
    return {"status": "ok", "service": "catalyst-omr", "version": "2.0.0"}


@app.post("/evaluate", response_model=OmrEvaluationResult)
async def evaluate_omr_upload(
    image: UploadFile = File(...),
    question_count: int = Form(50),
    option_count: int = Form(4),
    pin_digits: int = Form(10),
    answer_key_json: str = Form("{}"),
    marking_scheme_json: str = Form("{}"),
    x_omr_secret: Optional[str] = Header(default=None),
) -> OmrEvaluationResult:
    _check_service_secret(x_omr_secret)
    try:
        ak = json.loads(answer_key_json)
        ms = json.loads(marking_scheme_json)
    except json.JSONDecodeError as exc:
        raise HTTPException(status_code=400, detail=f"Invalid JSON payload: {exc}") from exc

    raw_bytes = await image.read()
    try:
        return evaluate_omr_image(
            raw_bytes=raw_bytes,
            question_count=question_count,
            option_count=option_count,
            pin_digits=pin_digits,
            answer_keys=ak,
            marking_scheme=ms,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@app.post("/api/v1/process-omr", response_model=OmrEvaluationResult)
async def process_omr_from_url(
    payload: OmrUrlRequest,
    x_omr_secret: Optional[str] = Header(default=None),
) -> OmrEvaluationResult:
    _check_service_secret(x_omr_secret)
    async with httpx.AsyncClient(timeout=20.0) as client:
        resp = await client.get(payload.image_url)
        if resp.status_code != 200:
            raise HTTPException(status_code=400, detail="Failed to download OMR sheet image")
        raw_bytes = resp.content

    try:
        return evaluate_omr_image(
            raw_bytes=raw_bytes,
            question_count=payload.question_count,
            option_count=payload.option_count,
            pin_digits=payload.pin_digits,
            answer_keys=payload.answer_keys,
            marking_scheme=payload.marking_scheme,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
