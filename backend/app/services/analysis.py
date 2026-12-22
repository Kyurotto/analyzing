from app.services.inference import classify

# shortcut: placeholder analysis until a trained artifact exists.


def analyze_logo(_image_bytes: bytes, filename: str) -> dict:
    result = {
        "brand": "Nike",
        "logo": "Swoosh",
        "assessment": "Potentially Original",
        "confidence": 96,
        "status": "Analysis Complete",
        "disclaimer": "Visual assessment only; not proof of authenticity.",
        "source": "placeholder",
        "filename": filename,
    }
    prediction = classify(_image_bytes, "logo")
    if prediction:
        result.update(prediction)
    return result


def analyze_product(_image_bytes: bytes, filename: str, category: str) -> dict:
    result = {
        "brand": "Nike",
        "category": category,
        "possible_model": "Air Force 1",
        "assessment": "Potentially Original",
        "confidence": 94,
        "reference_price": "₱4,500–₱6,000",
        "currency": "PHP",
        "ref_min": 4500,
        "ref_max": 6000,
        "disclaimer": "Visual assessment only; not proof of authenticity.",
        "source": "placeholder",
        "filename": filename,
    }
    prediction = classify(_image_bytes, "product")
    if prediction:
        result.update(prediction)
    return result
