from __future__ import annotations

import os
import sys
from typing import Dict, List, Optional

import cv2
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from main import (  # noqa: E402
    CANONICAL_H,
    CANONICAL_W,
    MARKER_CENTERS,
    OPTION_LABELS_5,
    SET_LABELS,
    evaluate_omr_image,
    get_grid_geometry,
)


def _render_synthetic_omr_sheet(
    question_count: int = 50,
    option_count: int = 4,
    pin_digits: int = 10,
    pin_str: str = "2103100501",
    set_code: str = "A",
    answers: Optional[Dict[int, List[str]]] = None,
    ghost_marks: Optional[Dict[int, str]] = None,
) -> np.ndarray:
    """Renders a realistic synthetic Catalyst OMR sheet in canonical pixel coordinates."""
    canvas = np.full((CANONICAL_H, CANONICAL_W), 255, dtype=np.uint8)
    geom = get_grid_geometry(question_count, option_count, pin_digits)

    # 1. Draw 4 solid black corner fiducial markers (48x48 centered at MARKER_CENTERS)
    for cx, cy in MARKER_CENTERS:
        x0, y0 = int(cx - 24), int(cy - 24)
        cv2.rectangle(canvas, (x0, y0), (x0 + 48, y0 + 48), 0, -1)

    # 2. Draw PIN grid bubbles
    pin_ox, pin_oy = geom["pin_origin"]
    for col in range(pin_digits):
        cx = pin_ox + col * geom["pin_col_step"]
        ch = pin_str[col] if col < len(pin_str) else "?"
        for row in range(10):
            cy = pin_oy + row * geom["pin_row_step"]
            cv2.circle(canvas, (cx, cy), geom["pin_radius"], 60, 2)
            if ch == str(row):
                cv2.circle(canvas, (cx, cy), geom["pin_radius"] - 1, 20, -1)

    # 3. Draw Set code bubbles (A/B/C/D)
    set_ox, set_oy = geom["set_origin"]
    for idx, label in enumerate(SET_LABELS):
        cx = set_ox + idx * geom["set_step"]
        cv2.circle(canvas, (cx, set_oy), geom["set_radius"], 60, 2)
        if set_code == label:
            cv2.circle(canvas, (cx, set_oy), geom["set_radius"] - 1, 20, -1)

    # 4. Draw Question bubbles
    ans_map = answers or {}
    ghost_map = ghost_marks or {}
    opt_labels = OPTION_LABELS_5[:option_count]
    for q_idx in range(question_count):
        q_num = q_idx + 1
        col_i = q_idx // geom["q_rows_per_col"]
        row_i = q_idx % geom["q_rows_per_col"]
        qx = geom["q_col_xs"][col_i]
        qy = geom["q_y_start"] + row_i * geom["q_row_step"]
        marked = ans_map.get(q_num, [])
        ghost = ghost_map.get(q_num)
        for opt_i, lbl in enumerate(opt_labels):
            bx = qx + opt_i * geom["q_opt_step"]
            cv2.circle(canvas, (bx, qy), geom["q_radius"], 60, 2)
            if lbl in marked:
                cv2.circle(canvas, (bx, qy), geom["q_radius"] - 1, 20, -1)
            elif ghost == lbl:
                # Partial faint erasure (light gray ring/smudge)
                cv2.circle(canvas, (bx, qy), int(geom["q_radius"] * 0.5), 180, -1)

    return canvas


def _encode_png(img: np.ndarray) -> bytes:
    ok, buf = cv2.imencode(".png", img)
    assert ok
    return buf.tobytes()


def test_clean_50q_omr_sheet():
    key = {str(i): OPTION_LABELS_5[(i - 1) % 4] for i in range(1, 51)}
    answers = {i: [OPTION_LABELS_5[(i - 1) % 4]] for i in range(1, 51)}
    sheet = _render_synthetic_omr_sheet(
        question_count=50,
        pin_str="2103100599",
        set_code="B",
        answers=answers,
    )
    res = evaluate_omr_image(
        _encode_png(sheet),
        question_count=50,
        option_count=4,
        pin_digits=10,
        answer_keys={"B": key},
    )
    assert res.status == "matched_ready"
    assert res.detected_pin == "2103100599"
    assert res.detected_set == "B"
    assert res.score == 50.0
    assert res.correct_count == 50
    assert res.flags == []


def test_rotated_and_skewed_20q_sheet():
    key = {str(i): "A" for i in range(1, 21)}
    answers = {i: ["A"] if i <= 15 else ["C"] for i in range(1, 21)}
    sheet = _render_synthetic_omr_sheet(
        question_count=20,
        pin_digits=6,
        pin_str="240105",
        set_code="C",
        answers=answers,
    )
    # Pad white border and rotate 9 degrees + scale down
    padded = cv2.copyMakeBorder(sheet, 140, 140, 140, 140, cv2.BORDER_CONSTANT, value=255)
    h, w = padded.shape
    rot = cv2.getRotationMatrix2D((w / 2, h / 2), 9.0, 0.9)
    skewed = cv2.warpAffine(padded, rot, (w, h), borderValue=245)

    res = evaluate_omr_image(
        _encode_png(skewed),
        question_count=20,
        option_count=4,
        pin_digits=6,
        answer_keys={"C": key},
        marking_scheme={"correct": 2.0, "wrong": -0.5, "blank": 0.0},
    )
    assert res.detected_pin == "240105"
    assert res.detected_set == "C"
    assert res.correct_count == 15
    assert res.incorrect_count == 5
    assert res.score == 27.5


def test_low_light_shadow_and_partial_erasure():
    key = {str(i): "B" for i in range(1, 21)}
    answers = {i: ["B"] for i in range(1, 21)}
    sheet = _render_synthetic_omr_sheet(
        question_count=20,
        pin_digits=6,
        pin_str="112233",
        set_code="A",
        answers=answers,
        ghost_marks={3: "A", 7: "D"},
    )
    # Apply diagonal illumination shadow gradient
    grad = np.linspace(0.45, 1.0, CANONICAL_W, dtype=np.float32)
    shadowed = np.clip(sheet.astype(np.float32) * grad[None, :], 0, 255).astype(np.uint8)

    res = evaluate_omr_image(
        _encode_png(shadowed),
        question_count=20,
        option_count=4,
        pin_digits=6,
        answer_keys={"A": key},
    )
    assert res.detected_pin == "112233"
    assert res.correct_count == 20
    assert res.score == 20.0


def test_missing_pin_digit_and_multi_marked_question_flagged():
    key = {str(i): "A" for i in range(1, 21)}
    answers = {i: ["A"] for i in range(1, 21)}
    answers[4] = ["A", "C"]  # Double-marked Q4
    sheet = _render_synthetic_omr_sheet(
        question_count=20,
        pin_digits=6,
        pin_str="21?456",  # Blank PIN digit at index 2
        set_code="D",
        answers=answers,
    )
    res = evaluate_omr_image(
        _encode_png(sheet),
        question_count=20,
        option_count=4,
        pin_digits=6,
        answer_keys={"D": key},
    )
    assert res.status == "flagged"
    assert res.detected_pin == "21?456"
    assert 2 in res.pin_uncertain_indices
    assert "BLANK_PIN_DIGIT" in res.flags
    assert "MULTI_MARK_Q4" in res.flags
    assert res.multi_count == 1
    assert res.responses["4"].status == "multi"


def test_unreadable_blank_image_rejected():
    blank = np.full((800, 600), 255, dtype=np.uint8)
    res = evaluate_omr_image(_encode_png(blank), question_count=20)
    assert res.status == "unreadable"
    assert "MARKERS_NOT_FOUND" in res.flags


def test_clean_100q_5_options_sheet():
    key = {str(i): OPTION_LABELS_5[(i - 1) % 5] for i in range(1, 101)}
    answers = {i: [OPTION_LABELS_5[(i - 1) % 5]] for i in range(1, 101)}
    sheet = _render_synthetic_omr_sheet(
        question_count=100,
        option_count=5,
        pin_digits=10,
        pin_str="23011A0501"[:10].replace("A", "4"),
        set_code="D",
        answers=answers,
    )
    res = evaluate_omr_image(
        _encode_png(sheet),
        question_count=100,
        option_count=5,
        pin_digits=10,
        answer_keys={"D": key},
    )
    assert res.status == "matched_ready"
    assert res.detected_pin == "2301140501"
    assert res.detected_set == "D"
    assert res.correct_count == 100
    assert res.score == 100.0


def test_blank_pin_and_missing_corner_markers_still_calculates_score():
    key = {str(i): OPTION_LABELS_5[(i - 1) % 4] for i in range(1, 19)}
    answers = {i: [OPTION_LABELS_5[(i - 1) % 4]] if i <= 15 else ["D"] for i in range(1, 19)}
    sheet = _render_synthetic_omr_sheet(
        question_count=20,
        pin_digits=6,
        pin_str="??????",
        set_code="A",
        answers=answers,
    )
    # Remove top-left & bottom-right corner squares so alignment falls back cleanly
    cv2.rectangle(sheet, (20, 20), (100, 100), 255, -1)
    cv2.rectangle(sheet, (CANONICAL_W - 100, CANONICAL_H - 100), (CANONICAL_W - 20, CANONICAL_H - 20), 255, -1)

    res = evaluate_omr_image(
        _encode_png(sheet),
        question_count=20,
        option_count=4,
        pin_digits=6,
        answer_keys={"A": key},
        marking_scheme={"correct": 2.0, "wrong": -0.5, "active_question_count": 18},
    )
    assert res.detected_pin is None
    assert res.correct_count == 16  # Q1-15 + Q16 ('D' matches key)
    assert res.incorrect_count == 2  # Q17 & Q18
    assert res.unmarked_count == 0
    assert res.score == 31.0
    assert "ALIGNED_WITHOUT_MARKERS" in res.flags or "RECONSTRUCTED_4TH_MARKER" in res.flags

