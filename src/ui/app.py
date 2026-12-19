import tkinter as tk
from tkinter import ttk

from src.database.connection import test_connection
from src.services.cheat_detector import CheatDetector
from src.services.report_service import ReportService
from src.ui.views.admin_view import AdminView
from src.ui.views.report_view import ReportView


class AntiCheatApp(tk.Tk):
    """FPS Anti-Cheat masaüstü uygulamasının ana penceresi."""

    def __init__(self) -> None:
        super().__init__()
        self.title("FPS Anti-Cheat & Oyuncu Raporlama Sistemi")
        self.geometry("880x520")
        self.minsize(780, 460)

        self._report_service = ReportService()
        self._cheat_detector = CheatDetector()

        self._build_ui()
        self._check_db_status()

    def _build_ui(self) -> None:
        notebook = ttk.Notebook(self)
        notebook.pack(fill="both", expand=True, padx=10, pady=(10, 4))

        self._report_view = ReportView(notebook, self._report_service, self._cheat_detector)
        self._admin_view = AdminView(notebook, self._report_service)

        notebook.add(self._report_view, text="  Oyuncu Raporla  ")
        notebook.add(self._admin_view, text="  Şüpheli Oyuncular  ")
        notebook.bind("<<NotebookTabChanged>>", lambda _e: self._admin_view.refresh())

        self._status_var = tk.StringVar(value="Veritabanı kontrol ediliyor...")
        status_bar = ttk.Label(self, textvariable=self._status_var, relief="sunken", anchor="w", padding=(8, 3))
        status_bar.pack(fill="x", side="bottom")

    def _check_db_status(self) -> None:
        ok, message = test_connection()
        self._status_var.set(message)
        if ok:
            self._admin_view.refresh()