import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services import inference


class InferenceTests(unittest.TestCase):
    def test_no_artifact_returns_none(self):
        with patch.object(inference, "load_model", return_value=None):
            self.assertIsNone(inference.classify(b"image", "logo"))

    def test_prediction_overrides_placeholder(self):
        spec = {"size": 1, "centroids": {"genuine": (0.0,), "counterfeit": (1.0,)}}
        model = {"version": 1, "models": {"logo": spec}}
        with patch.object(inference, "load_model", return_value=model), \
             patch.object(inference, "vectorize", return_value=(0.0,)):
            result = inference.classify(b"image", "logo")
        self.assertEqual(result["assessment"], "Potentially Original")
        self.assertEqual(result["confidence"], 100)
        self.assertEqual(result["source"], "model")


if __name__ == "__main__":
    unittest.main()
