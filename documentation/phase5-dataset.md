# Phase 5 - Dataset Collection (scaffolding, no images committed)

Goal: collect verified images so later phases can train a genuine/counterfeit classifier for logos and whole products.

## What is in scope

- A local manifest (`ai/dataset/manifest.csv`) describing each image.
- A deterministic prep script (`ai/training/prepare_dataset.py`) that copies images into a train/val layout.
- Collection rules below, so the data is usable and legally safe.

Not in scope: downloading images, training models, bounding-box labels, or changing the Flutter app. Those come later.

## Collecting images

- Use images you own or have explicit license to use; record the source in the manifest.
- No personal data (faces, receipts with names/addresses, order numbers).
- For logos: one close, sharp, evenly lit shot of the mark.
- For products: one full-item shot plus any detail shots that show the stitching, label, or hardware.
- Avoid heavy filters, glare, and blurred shots; keep the original file.
- Label honestly: `genuine` only when provenance is verified, `counterfeit` only when confirmed. Use `inconclusive` images elsewhere, not in this dataset.

## Manifest format

`ai/dataset/manifest.csv` (created on first run of the script):

```csv
image_path,kind,brand,label,source
images/nike-001.jpg,logo,Nike,genuine,own-camera-shoot-2026-12
images/nike-002.jpg,product,Nike,counterfeit,verified-sample-2026-12
```

- `image_path`: relative to `ai/dataset/`
- `kind`: `logo` or `product`
- `brand`: normal brand name (Nike, Adidas, Puma, ...)
- `label`: `genuine` or `counterfeit`
- `source`: collection batch/shoot id; images from the same source stay in the same split

## Prepare the dataset

```powershell
python ai/training/prepare_dataset.py            # creates the manifest if missing
# fill ai/dataset/manifest.csv, then rerun
python ai/training/prepare_dataset.py
python ai/training/test_prepare_dataset.py       # pure self-check, no extra deps
```

Output goes to `ai/dataset/prepared/{train,val}/{logo,product}/{genuine,counterfeit}/` with a `summary.json`. Both the manifest and prepared images are gitignored; only this doc and the script are committed.

Split rule: groups of `(kind, brand, source)` are sorted and assigned ~80/20 to train/val, so images from one shoot never leak across splits. With a single group, everything stays in train.

## Label mapping

| Dataset label | App assessment |
| --- | --- |
| `genuine` | Potentially Original |
| `counterfeit` | Potentially Fake |

The app's `Inconclusive` result is not a training label.
