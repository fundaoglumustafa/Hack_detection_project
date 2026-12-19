import tkinter as tk
from tkinter import ttk
from typing import Optional

from src.models.player import PlayerStats
from src.services.cheat_detector import DetectionAssessment


class PlayerCard(ttk.LabelFrame):
    """Aranan oyuncunun istatistiklerini ve hile risk özetini gösterir."""

    def __init__(self, parent: tk.Widget) -> None:
        super().__init__(parent, text="Oyuncu Özeti & Risk Analizi", padding=12)
        self._vars: dict[str, tk.StringVar] = {}
        self._build()

    def _build(self) -> None:
        fields = [
            ("username", "Kullanıcı Adı:"),
            ("status", "Hesap Durumu:"),
            ("risk", "DB Risk / Güven Skoru:"),
            ("matches", "Maç Sayısı / K-D:"),
            ("accuracy", "İsabet / Headshot:"),
            ("reaction", "Ort. Tepki / Maks Flick:"),
            ("hidden", "Wallbang / Smoke Kill:"),
            ("reports", "Açık / Toplam Rapor:"),
            ("level", "Anomali Seviyesi:"),
        ]
        for row_idx, (key, label) in enumerate(fields):
            ttk.Label(self, text=label, font=("Segoe UI", 9, "bold")).grid(
                row=row_idx, column=0, sticky="w", padx=(0, 10), pady=3
            )
            var = tk.StringVar(value="-")
            self._vars[key] = var
            ttk.Label(self, textvariable=var).grid(row=row_idx, column=1, sticky="w", pady=3)

        ttk.Label(self, text="Tespit Bulguları:", font=("Segoe UI", 9, "bold")).grid(
            row=len(fields), column=0, columnspan=2, sticky="w", pady=(10, 2)
        )
        self._findings_text = tk.Text(self, height=6, width=42, wrap="word", state="disabled")
        self._findings_text.grid(row=len(fields) + 1, column=0, columnspan=2, sticky="ew")
        self.columnconfigure(1, weight=1)

    def clear(self, message: str = "Henüz oyuncu sorgulanmadı.") -> None:
        for var in self._vars.values():
            var.set("-")
        self._set_findings(message)

    def display(
        self,
        stats: PlayerStats,
        assessment: Optional[DetectionAssessment] = None,
    ) -> None:
        kd = f"{stats.kd_ratio:.2f}" if stats.kd_ratio is not None else "-"
        acc = f"%{stats.accuracy_percent:.1f}" if stats.accuracy_percent is not None else "-"
        hs = f"%{stats.headshot_percent:.1f}" if stats.headshot_percent is not None else "-"
        reaction = f"{stats.avg_reaction_time_ms:.1f} ms" if stats.avg_reaction_time_ms is not None else "-"
        flick = f"{stats.max_flick_angle_deg:.1f}°" if stats.max_flick_angle_deg is not None else "-"

        self._vars["username"].set(f"{stats.username} (#{stats.player_id})")
        self._vars["status"].set(stats.account_status)
        self._vars["risk"].set(f"{stats.risk_score:.2f} / {stats.trust_factor:.2f}")
        self._vars["matches"].set(f"{stats.match_count} maç  |  K/D: {kd}")
        self._vars["accuracy"].set(f"{acc}  |  HS: {hs}")
        self._vars["reaction"].set(f"{reaction}  |  {flick}")
        self._vars["hidden"].set(f"{stats.total_wallbang_kills} / {stats.total_smoke_kills}")
        self._vars["reports"].set(f"{stats.open_reports} / {stats.total_reports}")

        if assessment is not None:
            types_str = ", ".join(assessment.suspected_types) if assessment.suspected_types else "Yok"
            self._vars["level"].set(f"{assessment.risk_level} ({assessment.risk_score:.1f}) — {types_str}")
            lines = [f"• {item}" for item in assessment.findings]
            self._set_findings("\n".join(lines))
        else:
            self._vars["level"].set("-")
            self._set_findings("Değerlendirme yapılamadı.")

    def _set_findings(self, content: str) -> None:
        self._findings_text.configure(state="normal")
        self._findings_text.delete("1.0", tk.END)
        self._findings_text.insert("1.0", content)
        self._findings_text.configure(state="disabled")