"""Optional model inference; falls back to placeholder results when no artifact exists."""

import json
from io import BytesIO
from pathlib import Path

from app.config import MODEL_ARTIFACT

ASSESSMENTS = {"genuine": "Potentially Original", "counterfeit": "Potentially Fake"}


def load_model(path: str | Path | None = None) -> dict | None:
    artifact = Path(path or MODEL_ARTIFACT)
    if not artifact.is_file():
        return None
    try:
        model = json.loads(artifact.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    return model if model.get("version") == 1 else None


def vectorize(image_bytes: bytes, size: int) -> tuple[float, ...]:
    from PIL import Image

    with Image.open(BytesIO(image_bytes)) as image:
        pixels = image.convert("L").resize((size, size)).tobytes()
        return tuple(round(value / 255, 3) for value in pixels)


def predict(vector: tuple[float, ...], spec: dict) -> tuple[str, int]:
    distances = {
        label: sum(abs(a - b) for a, b in zip(vector, center))
        for label, center in spec["centroids"].items()
    }
    ordered = sorted(distances.items(), key=lambda item: item[1])
    label, best = ordered[0]
    other = ordered[1][1] if len(ordered) > 1 else best
    confidence = 50 if best + other == 0 else round(100 * other / (best + other))
    return label, confidence


def classify(image_bytes: bytes, kind: str) -> dict | None:
    model = load_model()
    if model is None:
        return None
    spec = model.get("models", {}).get(kind)
    if spec is None:
        return None
    try:
        vector = vectorize(image_bytes, spec["size"])
    except (ImportError, OSError, ValueError, KeyError):
        # Bad upload or missing Pillow: keep the placeholder assessment.
        return None
    label, confidence = predict(vector, spec)
    return {
        "assessment": ASSESSMENTS[label],
        "confidence": confidence,
        "source": "model",
        "label": label,
    }
