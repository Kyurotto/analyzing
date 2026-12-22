# Phase 6 - Baseline training and optional inference

Defaults applied: a small image-level **nearest-centroid** classifier trained from the Phase 5 prepared folders, plus optional backend inference that uses the artifact when present. No YOLO, no bounding boxes, no downloaded data.

## Train

```powershell
pip install -r ai/requirements.txt
python ai/training/train_classifier.py
python ai/training/test_train_classifier.py
```

Input: `ai/dataset/prepared/{train,val}/{logo,product}/{genuine,counterfeit}/` from `prepare_dataset.py`.
Output: `ai/models/classifier.json` (gitignored), containing one 32x32 grayscale centroid per label/kind and a small `metrics` block (`val_accuracy` when a val split exists).

Each kind needs at least one genuine and one counterfeit training image; otherwise training stops with a clear error.

## Use in the API

No wiring needed: `backend/app/services/analysis.py` calls `backend/app/services/inference.py`, which loads `ai/models/classifier.json` by default. Set `MODEL_ARTIFACT` in `backend/.env` to point elsewhere.

- Artifact present and readable: scan results use `source: "model"` with the predicted assessment and confidence.
- Artifact missing/unreadable or Pillow unavailable: results stay `source: "placeholder"` as in Phase 4.

## Confidence and limits

Confidence is a distance margin between the two centroids, not a calibrated probability. Treat it as a ranking signal only.

Not included: detector training (`ultralytics`/YOLO), bounding-box labels, class weights, calibration, or model versioning. Those need a real labelled dataset and belong in a later phase.
