# Catalyst: OMR Scanning & Evaluation Engine Specification

This document details the architecture, computer vision pipeline, template generator, mobile scanning UX, and evaluation logic for Catalyst's Optical Mark Recognition (OMR) system, based on the **OMRChecker** engine.

---

## 1. Open Source License Verification & Legal Review

- **Repository:** `https://github.com/Udayraj123/OMRChecker.git`
- **License Type:** **MIT License** (Copyright 2024-present Udayraj Deshmukh and contributors).
- **Commercial & Closed-Source Impact:**  
  Contrary to common assumptions of copyleft (GPL) licensing in academic tools, the upstream OMRChecker repository is licensed under the permissive **MIT License**.
  - **Permitted:** Commercial use, modification, distribution, private hosting, and closed-source integration.
  - **Requirements:** Retain the original copyright notice and MIT permission notice in the containerized service source files.
  - **Conclusion:** Catalyst can safely wrap, containerize, and sell this service as part of its commercial SaaS platform without risking copyleft contagion or forced open-sourcing of Catalyst's proprietary Flutter and backend code.

---

## 2. System Architecture & Topology

```mermaid
flowchart LR
    A["Flutter Mobile Scanner / Web Upload"] -->|"1. Image Upload (HTTPS)"| B["Supabase Storage (omr-scans private bucket)"]
    A -->|"2. POST /scan-omr (Bearer JWT)"| C["Supabase Edge Function (scan-omr)"]
    C -->|"3. Auth & Quota Check"| D["Postgres DB (college_settings.omr_enabled)"]
    C -->|"4. Process Scan (Signed URL + Template JSON)"| E["Google Cloud Run (Python FastAPI + OMRChecker)"]
    E -->|"5. Corner Warp + Thresholding"| E
    E -->|"6. Structured Detections JSON"| C
    C -->|"7. Match PIN in Class Roster"| D
    C -->|"8. Persist omr_scans & Audit Log"| D
    C -->|"9. Return Evaluation & Confidence"| A
```

### 2.1 Component Breakdown
1. **Google Cloud Run Microservice (`catalyst-omr-service`):**
   - Stateless Python 3.11 container running FastAPI + OpenCV (Headless) + NumPy.
   - Exposes `POST /api/v1/process-omr`: Accepts image payload / signed URL and canonical `template.json`.
   - Executes image normalization, marker detection (`CropOnMarkers`), homography perspective warp, bubble luminance thresholding, and returns raw marked bubble indices with confidence scores.
   - Scales to zero instances when idle; auto-scales up during peak exam evaluation sessions.
2. **Supabase Edge Function (`scan-omr`):**
   - Authenticates the calling faculty member.
   - Enforces institutional feature flags (`college_settings.omr_enabled = true`).
   - Generates short-lived signed URLs for the uploaded sheet image.
   - Dispatches evaluation to Cloud Run with internal secret token.
   - Translates detected PIN into student record within the specific exam's class roster.
   - Flags anomalies (unmatched PIN, multi-marking, duplicate student scans).
3. **Flutter Client:**
   - Real-time mobile viewfinder with live corner alignment guides.
   - Web multi-file batch uploader.
   - Instant visual grading dashboard with manual review overrides.

---

## 3. Sheet Template Specifications (`template.json`)

To eliminate dimensional mismatch between printed paper and computer vision coordinates, Catalyst defines sheet templates using a single shared vector geometry schema in Dart. The same definition compiles directly to:
1. High-resolution **Printable Vector PDF** (with corner registration black squares, student PIN grid, question bubbles, and Set code).
2. Machine-readable **`template.json`** consumed by the Cloud Run evaluation service.

### 3.1 Standard Template Formats
| Layout Code | Questions | Options | PIN Digits | Sets | Typical Academic Use |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `CATALYST_OMR_20` | 20 | 4 (A-D) or 5 (A-E) | 4 to 6 | A, B, C, D | Weekly Class Quizzes, Topic Tests |
| `CATALYST_OMR_50` | 50 | 4 (A-D) or 5 (A-E) | 6 to 8 | A, B, C, D | Midterm Exams, Internal Assessments |
| `CATALYST_OMR_100` | 100 | 4 (A-D) or 5 (A-E) | 8 to 10 | A, B, C, D | Final Semester Exams, Mock Entrance Tests |

### 3.2 Canonical `template.json` Structure
```json
{
  "pageDimensions": [2480, 1754],
  "bubbleDimensions": [36, 36],
  "preProcessors": [
    {
      "name": "CropOnMarkers",
      "options": {
        "relativePath": "markers/corner_box.png",
        "min_matching_threshold": 0.35,
        "max_matching_variation": 0.40,
        "marker_rescale_range": [30, 90]
      }
    }
  ],
  "fieldBlocks": {
    "SetCode": {
      "fieldType": "QTYPE_MCQ4",
      "fieldLabels": ["SET"],
      "bubbleValues": ["A", "B", "C", "D"],
      "direction": "horizontal",
      "origin": [1420, 220],
      "bubblesGap": 48,
      "labelsGap": 0
    },
    "StudentPIN": {
      "fieldType": "QTYPE_INT",
      "fieldLabels": ["PIN_D1", "PIN_D2", "PIN_D3", "PIN_D4", "PIN_D5", "PIN_D6"],
      "direction": "vertical",
      "origin": [220, 220],
      "bubblesGap": 38,
      "labelsGap": 44
    },
    "MCQ_Block_Q1_25": {
      "fieldType": "QTYPE_MCQ4",
      "fieldLabels": ["q1..25"],
      "direction": "horizontal",
      "origin": [220, 680],
      "bubblesGap": 42,
      "labelsGap": 36
    }
  }
}
```

---

## 4. Mobile & Web Scanning User Experience

### 4.1 Mobile Camera Scanner (Flutter Mobile)
- **Live Guide Overlay:** Viewfinder displays semi-transparent bounding quad with 4 corner targets aligned to the OMR sheet markers.
- **Edge & Stability Detection:** Camera frame stream evaluates:
  1. Sheet alignment inside bounding box.
  2. Perspective trapezoid deviation (must be $< 10^\circ$ skew).
  3. Image sharpness / blur variance (Laplacian variance $> 120$).
  4. Glare detection (white saturation clipped area $< 3\%$).
- **Auto-Capture:** When the camera stabilizes for 400ms within acceptable skew and blur thresholds, the photo is captured automatically with haptic feedback.
- **Batch Burst Mode:** Faculty can scan 50+ sheets consecutively without exiting the camera screen. A bottom thumbnail ticker updates live showing: `Scanned: 24 | Matched: 23 | Flagged: 1`.

### 4.2 Web Multi-Sheet Upload (Flutter Web)
- Drag-and-drop zone accepting single/multiple JPEGs, PNGs, TIFFs, or multi-page PDFs.
- Parallel background upload with progress bar per sheet.

---

## 5. Evaluation, Verification & Exception States

### 5.1 Card States in Verification Screen
1. **Green (Matched & Clear):**
   - Student PIN matched in roster.
   - Set detected without ambiguity.
   - All questions scored; preview shows Student Name, Roll No, Class, and Score.
2. **Red (Student Not Found):**
   - Occurs when the detected PIN does not exist in the assigned class enrollment.
   - Card displays full red border: `"Student Not Found (Detected PIN: 21CS999)"`.
   - **Action:** Manual override modal allows typing the correct PIN or searching the student directory by name.
3. **Amber (Inspection Flags):**
   - **Blank PIN Digit:** One or more PIN columns have zero marked bubbles.
   - **Multi-marked PIN Column:** Two bubbles filled in the same digit column.
   - **Duplicate Scan:** A scan for this student already exists in this exam session. (Prompts: `"Replace existing scan (Score: 34) with new scan (Score: 38)?"`).
   - **Ambiguous Bubble:** Bubble fill intensity falls within threshold gray zone ($35\% - 55\%$).
   - **Unreadable / Corrupt:** Corner markers missing or image cropped.

### 5.2 Scoring Matrix & Answer Key
- Exam creator defines answer keys per set (`Set A`, `Set B`, `Set C`, `Set D`).
- Configurable rules:
  - Correct answer: $+M$ marks (e.g., $+1.0$ or $+4.0$).
  - Incorrect answer: $-N$ marks (e.g., $-0.25$ or $0.0$).
  - Unattempted: $0.0$ marks.
  - Multi-marking rule: Default = marked as incorrect penalty.
- Faculty reviews summary analytics: Class Average, High Score, Flagged Count, and Question-wise Difficulty Analysis (% of class answering Q7 correctly).
- Faculty taps `"Approve & Push to Exam Marks"`: Atomic database transaction writes grades directly into `exam_marks` and records an immutable entry in `audit_logs`.

---

## 6. Automated Testing & Verification Suite

The OMR engine is verified via automated end-to-end tests using synthetic and real sample datasets:
1. `test_clean_scans`: Baseline 100% accuracy on standard 300 DPI flatbed scans.
2. `test_skewed_angles`: Rotations between $-15^\circ$ and $+15^\circ$; verifies homography warp restores accuracy.
3. `test_low_light_shadows`: Uneven gradient lighting; verifies CLAHE + gamma normalization.
4. `test_partial_erasure`: Incompletely erased bubble alongside newly filled bubble; verifies confidence threshold rejects ghost marks.
5. `test_duplicate_and_unmatched_idempotency`: Verifies database constraints prevent silent double-counting and enforce manual resolution.
