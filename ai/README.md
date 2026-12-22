# LogoGuard AI

- `logo_detection/` - YOLO logo detector training/inference code
- `product_detection/` - product detector/classifier code
- `dataset/` - verified genuine/counterfeit images (not committed)
- `training/` - training scripts/configs
- `models/` - exported model artifacts (not committed)

Phase 5: local dataset collection plus `training/prepare_dataset.py` (manifest -> train/val folders). Images and manifest stay uncommitted; see `documentation/phase5-dataset.md`.
Phase 6: `training/train_classifier.py` trains a small baseline into `ai/models/classifier.json` (gitignored). Backend uses that artifact when present; see `documentation/phase6-training.md`. YOLO/detector training is still deferred.
