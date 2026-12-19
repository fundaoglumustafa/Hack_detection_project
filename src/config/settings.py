from dataclasses import dataclass
import os
from dotenv import load_dotenv

load_dotenv()


def _require_env(key: str) -> str:
    value = os.getenv(key, "").strip()
    if not value:
        raise ValueError(f".env dosyasında '{key}' değeri eksik veya boş.")
    return value


def _to_bool(value: str, default: bool = False) -> bool:
    if not value:
        return default
    return value.strip().lower() in {"1", "true", "yes", "evet"}


@dataclass(frozen=True)
class DatabaseSettings:
    driver: str
    server: str
    database: str
    trusted_connection: bool
    trust_server_certificate: bool
    username: str
    password: str

    def build_connection_string(self) -> str:
        parts = [
            f"DRIVER={{{self.driver}}}",
            f"SERVER={self.server}",
            f"DATABASE={self.database}",
            f"TrustServerCertificate={'yes' if self.trust_server_certificate else 'no'}",
        ]
        if self.trusted_connection:
            parts.append("Trusted_Connection=yes")
        else:
            parts.append(f"UID={self.username}")
            parts.append(f"PWD={self.password}")
        return ";".join(parts) + ";"


def get_db_settings() -> DatabaseSettings:
    return DatabaseSettings(
        driver=_require_env("DB_DRIVER"),
        server=_require_env("DB_SERVER"),
        database=_require_env("DB_NAME"),
        trusted_connection=_to_bool(os.getenv("DB_TRUSTED_CONNECTION", ""), default=True),
        trust_server_certificate=_to_bool(os.getenv("DB_TRUST_SERVER_CERTIFICATE", ""), default=True),
        username=os.getenv("DB_USER", ""),
        password=os.getenv("DB_PASSWORD", ""),
    )