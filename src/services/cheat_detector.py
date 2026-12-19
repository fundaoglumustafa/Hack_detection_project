from dataclasses import dataclass
from typing import List, Optional

from src.models.player import PlayerStats


@dataclass(frozen=True)
class DetectionAssessment:
    player_id: int
    risk_score: float
    risk_level: str          # DUSUK, ORTA, YUKSEK, KRITIK
    suspected_types: List[str]
    findings: List[str]


class CheatDetector:
    """Telemetri istatistiklerine göre kural tabanlı hile anomali analizi yapar."""

    HEADSHOT_HIGH = 75.0
    HEADSHOT_MED = 55.0
    ACCURACY_HIGH = 70.0
    REACTION_CRITICAL_MS = 130.0
    REACTION_LOW_MS = 180.0
    MAX_FLICK_ANOMALY_DEG = 150.0

    def analyze(self, stats: PlayerStats) -> DetectionAssessment:
        findings: List[str] = []
        suspected: set[str] = set()
        score = 0.0

        hs = float(stats.headshot_percent) if stats.headshot_percent is not None else 0.0
        acc = float(stats.accuracy_percent) if stats.accuracy_percent is not None else 0.0
        reaction = float(stats.avg_reaction_time_ms) if stats.avg_reaction_time_ms is not None else None
        max_flick = float(stats.max_flick_angle_deg) if stats.max_flick_angle_deg is not None else 0.0

        # Headshot anomali kontrolü (Aimbot belirtisi)
        if stats.match_count > 0 and hs >= self.HEADSHOT_HIGH:
            score += 35.0
            suspected.add("AIMBOT")
            findings.append(f"Çok yüksek headshot oranı (%{hs:.1f}).")
        elif stats.match_count > 0 and hs >= self.HEADSHOT_MED:
            score += 18.0
            findings.append(f"Ortalamanın üzerinde headshot oranı (%{hs:.1f}).")

        # İsabet oranı kontrolü
        if stats.match_count > 0 and acc >= self.ACCURACY_HIGH:
            score += 15.0
            suspected.add("AIMBOT")
            findings.append(f"Olağan dışı isabet oranı (%{acc:.1f}).")

        # Tepki süresi kontrolü (Triggerbot belirtisi)
        if reaction is not None:
            if reaction < self.REACTION_CRITICAL_MS:
                score += 25.0
                suspected.add("TRIGGERBOT")
                findings.append(f"İnsan refleks sınırının altında ortalama tepki süresi ({reaction:.1f} ms).")
            elif reaction < self.REACTION_LOW_MS:
                score += 12.0
                findings.append(f"Hızlı tepki süresi ({reaction:.1f} ms).")

        # Ani açı değişimi / flick kontrolü
        if max_flick >= self.MAX_FLICK_ANOMALY_DEG and stats.total_snap_shots >= 5:
            score += 10.0
            suspected.add("AIMBOT")
            findings.append(f"Sık tekrarlanan ani açı kilitlenmesi ({stats.total_snap_shots} snap, maks {max_flick:.1f}°).")

        # Duvar arkası ve smoke içi kill kontrolü (Wallhack belirtisi)
        hidden_kills = stats.total_wallbang_kills + stats.total_smoke_kills
        if hidden_kills >= 6:
            score += 15.0
            suspected.add("WALLHACK")
            findings.append(
                f"Yüksek görüşsüz vuruş sayısı ({stats.total_wallbang_kills} wallbang, {stats.total_smoke_kills} smoke)."
            )
        elif hidden_kills >= 3:
            score += 8.0
            findings.append(
                f"Dikkat çekici görüşsüz vuruş ({stats.total_wallbang_kills} wallbang, {stats.total_smoke_kills} smoke)."
            )

        # Açık şikayet sayısı katkısı
        if stats.open_reports >= 3:
            score += min(15.0, stats.open_reports * 3.0)
            findings.append(f"{stats.open_reports} adet açık oyuncu raporu bulunuyor.")

        final_score = round(min(100.0, max(0.0, score)), 2)
        level = self._classify_level(final_score)

        return DetectionAssessment(
            player_id=stats.player_id,
            risk_score=final_score,
            risk_level=level,
            suspected_types=sorted(suspected),
            findings=findings or ["Belirgin bir hile anomalisi tespit edilmedi."],
        )

    @staticmethod
    def _classify_level(score: float) -> str:
        if score >= 80.0:
            return "KRITIK"
        if score >= 60.0:
            return "YUKSEK"
        if score >= 35.0:
            return "ORTA"
        return "DUSUK"

    def evaluate_or_default(self, stats: Optional[PlayerStats]) -> Optional[DetectionAssessment]:
        if stats is None:
            return None
        return self.analyze(stats)