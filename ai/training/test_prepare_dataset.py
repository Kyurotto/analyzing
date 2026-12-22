import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

MODULE_PATH = Path(__file__).with_name("prepare_dataset.py")
spec = importlib.util.spec_from_file_location("prepare_dataset", MODULE_PATH)
prepare_dataset = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prepare_dataset)


class PrepareDatasetTests(unittest.TestCase):
    def test_prepare_creates_train_val_and_summary(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            root = base / "dataset"
            images = root / "images"
            images.mkdir(parents=True)
            groups = [
                ("Nike", "logo", "genuine", "shoot-a"),
                ("Adidas", "logo", "counterfeit", "shoot-b"),
                ("Nike", "product", "genuine", "shoot-c"),
                ("Puma", "product", "counterfeit", "shoot-d"),
                ("Puma", "logo", "genuine", "shoot-e"),
            ]
            lines = [",".join(prepare_dataset.HEADER)]
            for index, (brand, kind, label, source) in enumerate(groups):
                name = f"{index}.jpg"
                (images / name).write_bytes(b"image")
                lines.append(f"images/{name},{kind},{brand},{label},{source}")
            manifest = root / "manifest.csv"
            manifest.write_text("\n".join(lines) + "\n", encoding="utf-8")

            out = base / "prepared"
            self.assertEqual(prepare_dataset.main(["--manifest", str(manifest), "--root", str(root), "--out", str(out)]), 0)

            copied = list(out.rglob("*.jpg"))
            self.assertEqual(len(copied), len(groups))
            summary = json.loads((out / "summary.json").read_text(encoding="utf-8"))
            total = sum(count for split in summary.values() for kinds in split.values() for count in kinds.values())
            self.assertEqual(total, len(groups))
            self.assertTrue((out / "val/logo/counterfeit").is_dir())

    def test_missing_manifest_is_created(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            manifest = base / "dataset" / "manifest.csv"
            result = prepare_dataset.main([
                "--manifest", str(manifest), "--root", str(base / "dataset"), "--out", str(base / "prepared"),
            ])
            self.assertEqual(result, 0)
            self.assertEqual(manifest.read_text(encoding="utf-8").strip(), ",".join(prepare_dataset.HEADER))

    def test_invalid_label_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            image = base / "image.jpg"
            image.write_bytes(b"image")
            manifest = base / "manifest.csv"
            manifest.write_text(
                ",".join(prepare_dataset.HEADER) + "\nimage.jpg,logo,Nike,maybe,shoot-a\n",
                encoding="utf-8",
            )
            with self.assertRaises(ValueError):
                prepare_dataset.load_rows(manifest, base)


if __name__ == "__main__":
    unittest.main()
