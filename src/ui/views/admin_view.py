import tkinter as tk
from tkinter import messagebox, ttk
import pyodbc

from src.services.report_service import ReportService


class AdminView(ttk.Frame):
    """Şüpheli ve inceleme kuyruğundaki oyuncuları listeler."""

    def __init__(self, parent: tk.Widget, report_service: ReportService) -> None:
        super().__init__(parent, padding=12)
        self._service = report_service
        self._build()

    def _build(self) -> None:
        top_bar = ttk.Frame(self)
        top_bar.pack(fill="x", pady=(0, 8))

        ttk.Label(top_bar, text="Şüpheli Oyuncular ve İnceleme Kuyruğu", font=("Segoe UI", 10, "bold")).pack(
            side="left"
        )
        ttk.Button(top_bar, text="Listeyi Yenile", command=self.refresh).pack(side="right")

        columns = (
            "player_id",
            "username",
            "status",
            "risk_score",
            "hs_pct",
            "reaction",
            "open_reports",
            "priority",
        )
        headers = {
            "player_id": "ID",
            "username": "Kullanıcı",
            "status": "Durum",
            "risk_score": "Risk Skoru",
            "hs_pct": "HS %",
            "reaction": "Tepki (ms)",
            "open_reports": "Açık Rapor",
            "priority": "Öncelik",
        }
        widths = {
            "player_id": 50,
            "username": 130,
            "status": 115,
            "risk_score": 85,
            "hs_pct": 70,
            "reaction": 85,
            "open_reports": 80,
            "priority": 70,
        }

        self._tree = ttk.Treeview(self, columns=columns, show="headings", height=14)
        for col in columns:
            self._tree.heading(col, text=headers[col])
            self._tree.column(col, width=widths[col], anchor="center")

        scrollbar = ttk.Scrollbar(self, orient="vertical", command=self._tree.yview)
        self._tree.configure(yscrollcommand=scrollbar.set)

        self._tree.pack(side="left", fill="both", expand=True)
        scrollbar.pack(side="right", fill="y")

    def refresh(self) -> None:
        for item in self._tree.get_children():
            self._tree.delete(item)

        try:
            players = self._service.get_flagged_players(limit=50)
        except pyodbc.Error as exc:
            messagebox.showerror("Veritabanı Hatası", f"Şüpheli liste yüklenemedi:\n{exc}")
            return

        for p in players:
            hs = f"{p.headshot_percent:.1f}" if p.headshot_percent is not None else "-"
            reaction = f"{p.avg_reaction_time_ms:.1f}" if p.avg_reaction_time_ms is not None else "-"
            self._tree.insert(
                "",
                "end",
                values=(
                    p.player_id,
                    p.username,
                    p.account_status,
                    f"{p.risk_score:.2f}",
                    hs,
                    reaction,
                    p.open_reports,
                    p.queue_priority,
                ),
            )