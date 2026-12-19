import tkinter as tk
from tkinter import messagebox, ttk
from typing import Callable, List, Optional

from src.models.report import ReportReason, ReportRequest, ReportResult
from src.utils.validators import parse_optional_positive_int, parse_positive_int


class ReportForm(ttk.LabelFrame):
    """Oyuncu ID'sine göre şikayet gönderme formu."""

    def __init__(
        self,
        parent: tk.Widget,
        on_submit: Callable[[ReportRequest], ReportResult],
        on_success: Optional[Callable[[int], None]] = None,
    ) -> None:
        super().__init__(parent, text="Oyuncu Raporla", padding=12)
        self._on_submit = on_submit
        self._on_success = on_success
        self._reason_map: dict[str, str] = {}

        self._reporter_var = tk.StringVar()
        self._reported_var = tk.StringVar()
        self._match_var = tk.StringVar()
        self._reason_var = tk.StringVar()

        self._build()

    def _build(self) -> None:
        ttk.Label(self, text="Raporlayan Oyuncu ID *:").grid(row=0, column=0, sticky="w", pady=4)
        ttk.Entry(self, textvariable=self._reporter_var, width=28).grid(row=0, column=1, sticky="ew", pady=4)

        ttk.Label(self, text="Raporlanan Oyuncu ID *:").grid(row=1, column=0, sticky="w", pady=4)
        ttk.Entry(self, textvariable=self._reported_var, width=28).grid(row=1, column=1, sticky="ew", pady=4)

        ttk.Label(self, text="Maç ID (Opsiyonel):").grid(row=2, column=0, sticky="w", pady=4)
        ttk.Entry(self, textvariable=self._match_var, width=28).grid(row=2, column=1, sticky="ew", pady=4)

        ttk.Label(self, text="Şikayet Nedeni *:").grid(row=3, column=0, sticky="w", pady=4)
        self._reason_combo = ttk.Combobox(self, textvariable=self._reason_var, state="readonly", width=26)
        self._reason_combo.grid(row=3, column=1, sticky="ew", pady=4)

        ttk.Label(self, text="Açıklama (Opsiyonel):").grid(row=4, column=0, sticky="nw", pady=4)
        self._desc_text = tk.Text(self, height=5, width=30, wrap="word")
        self._desc_text.grid(row=4, column=1, sticky="ew", pady=4)

        ttk.Button(self, text="Raporu Gönder", command=self._handle_submit).grid(
            row=5, column=0, columnspan=2, sticky="ew", pady=(10, 0)
        )
        self.columnconfigure(1, weight=1)

    def set_reasons(self, reasons: List[ReportReason]) -> None:
        self._reason_map = {r.reason_title: r.reason_code for r in reasons}
        titles = list(self._reason_map.keys())
        self._reason_combo["values"] = titles
        if titles:
            self._reason_combo.current(0)

    def set_reported_player_id(self, player_id: int) -> None:
        self._reported_var.set(str(player_id))

    def _handle_submit(self) -> None:
        try:
            reporter_id = parse_positive_int(self._reporter_var.get(), "Raporlayan Oyuncu ID")
            reported_id = parse_positive_int(self._reported_var.get(), "Raporlanan Oyuncu ID")
            match_id = parse_optional_positive_int(self._match_var.get(), "Maç ID")
            reason_title = self._reason_var.get()
            reason_code = self._reason_map.get(reason_title, "")
            description = self._desc_text.get("1.0", tk.END).strip()
        except ValueError as exc:
            messagebox.showwarning("Eksik veya Hatalı Bilgi", str(exc))
            return

        request = ReportRequest(
            reporter_player_id=reporter_id,
            reported_player_id=reported_id,
            reason_code=reason_code,
            match_id=match_id,
            description=description or None,
        )
        result = self._on_submit(request)

        if result.success:
            messagebox.showinfo("Başarılı", result.message)
            self._desc_text.delete("1.0", tk.END)
            if self._on_success:
                self._on_success(reported_id)
        else:
            messagebox.showerror("Rapor Gönderilemedi", result.message)