"""Prepare an image-level genuine/counterfeit dataset from a local CSV manifest.

shortcut: image-level labels only; bounding boxes and detector training come in a later phase.
"""

import argparse
import csv
import hashlib
import json
import shutil
from pathlib import Path

HEADER = ["image_path", "kind", "brand", "label", "source"]
KINDS = {"logo", "product"}
LABELS = {"genuine", "counterfeit"}


def load_rows(manifest: Path, root: Path) -> list[tuple[Path, str, str, str, str]]:
    with manifest.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames != HEADER:
            raise ValueError(f"manifest header must be {','.join(HEADER)}")
        rows = []
        for number, row in enumerate(reader, 2):
            kind = (row["kind"] or "").strip().lower()
            label = (row["label"] or "").strip().lower()
            brand = (row["brand"] or "").strip()
            source = (row["source"] or "").strip()
            image = (row["image_path"] or "").strip()
            if kind not in KINDS:
                raise ValueError(f"row {number}: kind must be logo or product")
            if label not in LABELS:
                raise ValueError(f"row {number}: label must be genuine or counterfeit")
            if not brand or not source or not image:
                raise ValueError(f"row {number}: brand, source and image_path are required")
            path = root / image
            if not path.is_file():
                raise FileNotFoundError(f"row {number}: image not found: {path}")
            rows.append((path, kind, brand, label, source))
    return rows


def split_rows(rows):
    groups: dict[tuple[str, str, str], list] = {}
    for row in rows:
        groups.setdefault((row[1], row[2], row[4]), []).append(row)
    keys = sorted(groups)
    val_keys = {key for index, key in enumerate(keys) if len(keys) > 1 and index % 5 == 0}
    train = [row for key in keys if key not in val_keys for row in groups[key]]
    val = [row for key in keys if key in val_keys for row in groups[key]]
    return train, val


def prepare(rows, out: Path) -> dict:
    summary = {"train": {}, "val": {}}
    for split, items in (("train", rows[0]), ("val", rows[1])):
        for path, kind, _brand, label, _source in items:
            destination = out / split / kind / label
            destination.mkdir(parents=True, exist_ok=True)
            name = f"{hashlib.sha1(str(path).encode()).hexdigest()[:8]}_{path.name}"
            shutil.copy2(path, destination / name)
            counts = summary[split].setdefault(kind, {}).setdefault(label, 0)
            summary[split][kind][label] = counts + 1
    out.mkdir(parents=True, exist_ok=True)
    (out / "summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    return summary


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, default=Path("ai/dataset/manifest.csv"))
    parser.add_argument("--root", type=Path, default=Path("ai/dataset"))
    parser.add_argument("--out", type=Path, default=Path("ai/dataset/prepared"))
    args = parser.parse_args(argv)

    if not args.manifest.exists():
        args.manifest.parent.mkdir(parents=True, exist_ok=True)
        args.manifest.write_text(",".join(HEADER) + "\n", encoding="utf-8")
        print(f"Created {args.manifest}. Add image rows, then rerun.")
        return 0

    rows = load_rows(args.manifest, args.root)
    if not rows:
        raise ValueError("manifest has no image rows")
    summary = prepare(split_rows(rows), args.out)
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
