import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

MODULE_PATH = Path(__file__).with_name("train_classifier.py")
spec = importlib.util.spec_from_file_location("train_classifier", MODULE_PATH)
train_classifier = importlib.util.module_from_spec(spec)
spec.loader.exec_module(train_classifier)


class TrainClassifierTests(unittest.TestCase):
    def test_trains_artifact_and_predicts(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            prepared = base / "prepared"
            for kind in train_classifier.KINDS:
                for split in ("train", "val"):
                    for label, color in (("genuine", 255), ("counterfeit", 0)):
                        folder = prepared / split / kind / label
                        folder.mkdir(parents=True, exist_ok=True)
                        Image.new("L", (16, 16), color).save(folder / f"{split}.png")

            out = base / "models" / "classifier.json"
            metrics = train_classifier.train(prepared, out)
            artifact = json.loads(out.read_text(encoding="utf-8"))

            self.assertEqual(set(artifact["models"]), set(train_classifier.KINDS))
            self.assertEqual(metrics["logo"]["val_accuracy"], 1.0)
            vector = train_classifier.vectorize(prepared / "val/logo/genuine/val.png")
            label, confidence = train_classifier.predict(vector, artifact["models"]["logo"])
            self.assertEqual(label, "genuine")
            self.assertGreater(confidence, 50)

    def test_missing_data_is_reported(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(FileNotFoundError):
                train_classifier.train(Path(tmp) / "empty", Path(tmp) / "model.json")


if __name__ == "__main__":
    unittest.main()
