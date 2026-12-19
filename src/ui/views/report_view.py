import tkinter as tk
from tkinter import messagebox, ttk
import pyodbc

from src.services.cheat_detector import CheatDetector
from src.services.report_service import ReportService
from src.ui.components.player_card import PlayerCard
from src.ui.components.report_form import ReportForm
from src.utils.validators import parse_positive_int


class ReportView(ttk.Frame):
    """Oyuncu arama, risk analizi ve rapor gönderme ana ekranı."""

    def __init__(
        self,
        parent: tk.Widget,
        report_service: ReportService,
        cheat_detector: CheatDetector,
    ) -> None:
        super().__init__(parent, padding=12)
        self._service = report_service
        self._detector = cheat_detector
        self._search_var = tk.StringVar()

        self._build()
        self.load_reasons()

    def _build(self) -> None:
        # Üst arama çubuğu
        search_bar = ttk.Frame(self)
        search_bar.pack(fill="x", pady=(0, 12))

        ttk.Label(search_bar, text="Oyuncu ID ile Sorgula:").pack(side="left", padx=(0, 8))
        entry = ttk.Entry(search_bar, textvariable=self._search_var, width=18)
        entry.pack(side="left", padx=(0, 8))
        entry.bind("<Return>", lambda _event: self._search_player())

        ttk.Button(search_bar, text="Oyuncuyu Getir", command=self._search_player).pack(side="left")

        # İki sütunlu içerik alanı
        content = ttk.Frame(self)
        content.pack(fill="both", expand=True)
        content.columnconfigure(0, weight=1)
        content.columnconfigure(1, weight=1)

        self._player_card = PlayerCard(content)
        self._player_card.grid(row=0, column=0, sticky="nsew", padx=(0, 8))
        self._player_card.clear()

        self._report_form = ReportForm(
            content,
            on_submit=self._service.submit_report,
            on_success=self._refresh_player,
        )
        self._report_form.grid(row=0, column=1, sticky="nsew", padx=(8, 0))

    def load_reasons(self) -> None:
        try:
            reasons = self._service.get_reasons()
            self._report_form.set_reasons(reasons)
        except pyodbc.Error as exc:
            messagebox.showwarning(
                "Bağlantı Uyarısı",
                f"Şikayet nedenleri veritabanından alınamadı:\n{exc}",
            )

    def _search_player(self) -> None:
        try:
            player_id = parse_positive_int(self._search_var.get(), "Oyuncu ID")
        except ValueError as exc:
            messagebox.showwarning("Geçersiz ID", str(exc))
            return
        self._refresh_player(player_id)

    def _refresh_player(self, player_id: int) -> None:
        try:
            stats = self._service.find_player(player_id)
        except pyodbc.Error as exc:
            messagebox.showerror("Veritabanı Hatası", f"Oyuncu sorgulanamadı:\n{exc}")
            return

        if stats is None:
            self._player_card.clear(f"ID #{player_id} ile kayıtlı oyuncu bulunamadı.")
            return

        assessment = self._detector.analyze(stats)
        self._player_card.display(stats, assessment)
        self._report_form.set_reported_player_id(stats.player_id)