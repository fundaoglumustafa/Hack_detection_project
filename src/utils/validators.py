from typing import Optional

MAX_DESCRIPTION_LENGTH = 500


def parse_positive_int(raw_value: str, field_name: str) -> int:
    """Metin olarak gelen ID değerini pozitif tam sayıya çevirir."""
    cleaned = str(raw_value).strip()
    if not cleaned:
        raise ValueError(f"{field_name} boş bırakılamaz.")
    if not cleaned.isdigit():
        raise ValueError(f"{field_name} yalnızca rakamlardan oluşmalıdır.")
    value = int(cleaned)
    if value <= 0:
        raise ValueError(f"{field_name} 0'dan büyük olmalıdır.")
    return value


def parse_optional_positive_int(raw_value: str, field_name: str) -> Optional[int]:
    """Boşsa None döner, doluysa pozitif tam sayı olarak doğrular."""
    cleaned = str(raw_value).strip()
    if not cleaned:
        return None
    return parse_positive_int(cleaned, field_name)


def validate_description(description: Optional[str]) -> Optional[str]:
    """Rapor açıklamasını temizler ve karakter sınırını kontrol eder."""
    if description is None:
        return None
    cleaned = description.strip()
    if not cleaned:
        return None
    if len(cleaned) > MAX_DESCRIPTION_LENGTH:
        raise ValueError(f"Açıklama en fazla {MAX_DESCRIPTION_LENGTH} karakter olabilir.")
    return cleaned


def validate_report_inputs(
    reporter_player_id: int,
    reported_player_id: int,
    reason_code: str,
    description: Optional[str] = None,
) -> Optional[str]:
    """Rapor iş kurallarına göre temel doğrulamayı yapar."""
    if reporter_player_id == reported_player_id:
        raise ValueError("Bir oyuncu kendisini raporlayamaz.")
    if not reason_code or not reason_code.strip():
        raise ValueError("Lütfen bir şikayet nedeni seçin.")
    return validate_description(description)