"""Train a small nearest-centroid baseline from the Phase 5 prepared dataset.

shortcut: image-level grayscale baseline; swap for YOLO after labelled boxes and a real dataset exist.
"""

import argparse
import json
from pathlib import Path

from PIL import Image

LABELS = ("genuine", "counterfeit")
KINDS = ("logo", "product")
SIZE = 32
EXTENSIONS = {".jpg", ".jpeg", ".png"}


def vectorize(path: Path, size: int = SIZE) -> tuple[float, ...]:
    with Image.open(path) as image:
        pixels = image.convert("L").resize((size, size)).tobytes()
        return tuple(round(value / 255, 3) for value in pixels)


def load_features(folder: Path, size: int = SIZE) -> dict[str, list[tuple[float, ...]]]:
    features: dict[str, list[tuple[float, ...]]] = {}
    for label in LABELS:
        images = sorted(p for p in (folder / label).glob("*") if p.suffix.lower() in EXTENSIONS)
        features[label] = [vectorize(path, size) for path in images]
    return features


def centroid(vectors: list[tuple[float, ...]]) -> tuple[float, ...]:
    count = len(vectors)
    return tuple(round(sum(v[i] for v in vectors) / count, 3) for i in range(len(vectors[0])))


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


def train(prepared: Path, out: Path) -> dict:
    models: dict = {}
    metrics: dict = {}
    for kind in KINDS:
        train_features = load_features(prepared / "train" / kind)
        if not any(train_features.values()):
            continue
        if not all(train_features.values()):
            raise ValueError(f"{kind}: need at least one image per label")

        models[kind] = {
            "size": SIZE,
            "centroids": {label: centroid(vectors) for label, vectors in train_features.items()},
        }
        val_features = load_features(prepared / "val" / kind)
        val_images = [vector for vectors in val_features.values() for vector in vectors]
        correct = sum(
            predict(vector, models[kind])[0] == label
            for label, vectors in val_features.items()
            for vector in vectors
        )
        metrics[kind] = {
            "train_images": sum(len(vectors) for vectors in train_features.values()),
            "val_images": len(val_images),
            "val_accuracy": round(correct / len(val_images), 3) if val_images else None,
        }

    if not models:
        raise FileNotFoundError(f"no prepared images found under {prepared}")
    artifact = {"version": 1, "kind": "nearest-centroid", "models": models, "metrics": metrics}
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(artifact) + "\n", encoding="utf-8")
    return metrics


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepared", type=Path, default=Path("ai/dataset/prepared"))
    parser.add_argument("--out", type=Path, default=Path("ai/models/classifier.json"))
    args = parser.parse_args(argv)
    print(json.dumps(train(args.prepared, args.out), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
