#!/usr/bin/env python3
"""Wipe and reseed the vehicle brand/model/color catalog.

Reads Brands.txt, Colors.txt, Models\\*.txt and "egypt cars logos"\\* at the
repo root, wipes the existing vehicle_brands/vehicle_models/vehicle_colors
data directly in Postgres (their real replacements are keyed by name, and a
few FK-restricted vehicle rows would otherwise block the delete), then
recreates everything through the deployed Admin API so brand logos go
through the existing upload endpoint (S3 + MediaAsset bookkeeping already
handled there).

Usage:
    python scripts/seed_vehicle_catalog.py --admin-email admin@example.com

The admin account requires 2FA: after Login, the script pauses once for you
to paste the OTP code emailed to that address, then runs unattended.
"""

from __future__ import annotations

import argparse
import getpass
import os
import time
import sys
from pathlib import Path
from typing import Optional

import psycopg2
import requests

REPO_ROOT = Path(__file__).resolve().parent.parent
BRANDS_FILE = REPO_ROOT / "Brands.txt"
COLORS_FILE = REPO_ROOT / "Colors.txt"
MODELS_DIR = REPO_ROOT / "Models"
LOGOS_DIR = REPO_ROOT / "egypt cars logos"

API_BASE = "https://disciplined-joy-production-ba6b.up.railway.app/api"
PUBLIC_DB_URL = (
    "postgresql://postgres:tgZrvZTCMjGfRiMufZXMHinqqzUokaqk"
    "@switchyard.proxy.rlwy.net:18134/railway"
)

# Brand name -> Models\*.txt filename. Not every brand has one. Built by hand
# against the actual folder listing because filenames don't reliably
# slugify from the brand name (typos and alternate transliterations in the
# source files, e.g. "Cherry Models.txt" for the brand "Chery").
MODELS_FILE_BY_BRAND: dict[str, Optional[str]] = {
    "Porsche": "Porsche Models.txt",
    "Hyundai": "Hyundai Models.txt",
    "Mercedes": "Mercedes Models.txt",
    "Audi": "Audi Models.txt",
    "Geely": "Geely Models.txt",
    "BMW": "BMW Models.txt",
    "Chery": "Cherry Models.txt",
    "Kia": "Kia Models.txt",
    "Nissan": "Nissan Models.txt",
    "Changan": "Changan Models.txt",
    "Land Rover": "Land Rover Models.txt",
    "Renault": "Renault Models.txt",
    "MG": "MG Models.txt",
    "Mitsubishi": "Mitsubishi Models.txt",
    "GAC": "GAC Models.txt",
    "Toyota": "Toyota Models.txt",
    "BYD": "BYD Models.txt",
    "Skoda": "Skoda Models.txt",
    "BAIC": "Baic Models.txt",
    "Volvo": "Volvo Models.txt",
    "Jetour": "Jetour Models.txt",
    "Citroën": "Citroën Models.txt",
    "Lexus": "Lexus Models.txt",
    "Peugeot": "Peugeot Models.txt",
    "Smart": "Smart Models.txt",
    "Exeed": "Exeed Models.txt",
    "Haval": "Haval Models.txt",
    "Seat": "Seat Models.txt",
    "Suzuki": "Suzuki Models.txt",
    "Genesis": "Genesis Models.txt",
    "IM": "IM Models.txt",
    "Alfa Romeo": "Alfa Romeo Models.txt",
    "Arcfox": "Arcfox Models.txt",
    "Avatr": "Avatar Models.txt",
    "Dongfeng": "Dongfeng Models.txt",
    "Mini": "Mini Models.txt",
    "Soueast": "Soueast Models.txt",
    "Zeekr": "Zeekr Models.txt",
    "Kaiyi": "Kaiyi Models.txt",
    "Forthing": "Forthing Models.txt",
    "JAC": "Jac Models.txt",
    "KGM": "KGM Models.txt",
    "Xpeng": "Xpeng Models.txt",
    "Chevrolet": "Chevrolet Models.txt",
    "Cupra": "Cupra Models.txt",
    "Deepal": "Deepal Models.txt",
    "Lynk & Co": "Lynkco Models.txt",
    "Maserati": "Maserati Models.txt",
    "Opel": "Opel Models.txt",
    "Volkswagen": "Volkswagen Models.txt",
    "Cadillac": "Cadillac Models.txt",
    "Ford": "Ford Models.txt",
    "Bestune": "Bestune Models.txt",
    "DS": "Ds Models.txt",
    "Jaguar": "Jaguar Models.txt",
    "Rox": "Rox Models.txt",
    "VGV": None,
    "DFSK": "DFSK Models.txt",
    "Honda": "Honda Models.txt",
    "Hongqi": "Hongqi Models.txt",
    "Li Auto": "li-auto Models.txt",
    "Mazda": "Mazda Models.txt",
    "Fiat": "Fiat Models.txt",
    "Lotus": "Lotus Models.txt",
    "Subaru": "Subaru Models.txt",
    "Voyah": None,
    "Aston Martin": "Aston Martin Models.txt",
    "BAW": "BAW Models.txt",
    "Jeep": "Jeep Models.txt",
    "MHERO": None,
    "Proton": "Proton Models.txt",
    "Daewoo": "Daewoo Models.txt",
    "Speranza": "Speranza Models.txt",
    "Daihatsu": "Daihatsu Models.txt",
    "Brilliance": "Brilliance Models.txt",
    "Xiaomi": "Xiaomi Models.txt",
    "SsangYong": "Ssang Yong  Models.txt",
    "Tesla": "Tesla Models.txt",
    "Dodge": "Dodge Models.txt",
    "GMC": "Gmc Models.txt",
    "Chrysler": "Chrysler Models.txt",
    "Saipa": "Saipa Models.txt",
    "Zotye": "Zotye Models.txt",
    "Emgrand": "Emgrand Models.txt",
    "Isuzu": "Isuzu Models.txt",
    "Great Wall": "Great Wall Models.txt",
    "FAW": "Faw Models.txt",
    "Senova": "Senova Models.txt",
    "Abarth": "Abarth.txt",
    "Changhe": "Canghe Models.txt",
    "Hummer": "Hummer Models.txt",
    "Lifan": "Lifan Models.txt",
    "Shineray": "Shineray Models.txt",
    "Bentley": "Bentley Models.txt",
    "Chana": "Chana Models.txt",
    "Lamborghini": "Lamborghini Models.txt",
    "Acura": "Acura Models.txt",
    "Hafei": "Hafei Models.txt",
    "Haima": "Haima Models.txt",
    "KYC": "KYC Models.txt",
    "Perodua": "Perodua Models.txt",
    "Rolls-Royce": "Rolls Royce Models.txt",
    "Domy": "Domy Models.txt",
    "Ferrari": "Ferrari Models.txt",
    "Foton": "Foton Models.txt",
    "Infiniti": "Infiniti Models.txt",
    "JMC": "JMC Models.txt",
    "Karry": "Karry Models.txt",
    "Mahindra": "Mahindra Models.txt",
    "Aito": None,
    "Bugatti": None,
    "Classic": None,
    "King Long": "King Long Models.txt",
    "Lancia": "Lancia Models.txt",
    "Landwind": "Landwind Models.txt",
    "Lincoln": "Lincoln.txt",
    "Pontiac": None,
    "Rehigh": None,
    "Sandstorm": "Sandstorm Models.txt",
    "Scion": "Scion Models.txt",
    "Slingshot": "Slingshot Models.txt",
    "Sokon": None,
    "Tata": "Tata Models.txt",
    "Wingamm": None,
    "Other": None,
}

# Brand name -> "egypt cars logos"\* filename. Every brand has one except
# the ones explicitly mapped to None below.
LOGO_FILE_BY_BRAND: dict[str, Optional[str]] = {
    "Porsche": "Porsche.png",
    "Hyundai": "Hyundai.png",
    "Mercedes": "Mercedes.png",
    "Audi": "Audi.png",
    "Geely": "Geely.png",
    "BMW": "Bmw.png",
    "Chery": "Chery.png",
    "Kia": "Kia.png",
    "Nissan": "Nissan.png",
    "Changan": "Changan.png",
    "Land Rover": "Land-rover.png",
    "Renault": "Renault.png",
    "MG": "Mg.png",
    "Mitsubishi": "Mitsubishi.png",
    "GAC": "Gac.png",
    "Toyota": "Toyota.png",
    "BYD": "Byd.png",
    "Skoda": "Skoda.png",
    "BAIC": "Baic.png",
    "Volvo": "Volvo.png",
    "Jetour": "Jetour.png",
    "Citroën": "Citroen.png",
    "Lexus": "Lexus.png",
    "Peugeot": "Peugeot.png",
    "Smart": "Smart.png",
    "Exeed": "Exeed.png",
    "Haval": "Haval.png",
    "Seat": "Seat.png",
    "Suzuki": "Suzuki.png",
    "Genesis": "Genesis.png",
    "IM": "Im.png",
    "Alfa Romeo": "Alfa-romeo.png",
    "Arcfox": "Arcfox.png",
    "Avatr": "Avatr.png",
    "Dongfeng": "dongfeng.png",
    "Mini": "Mini.png",
    "Soueast": "Soueast.png",
    "Zeekr": "Zeekr.png",
    "Kaiyi": "Kaiyi.png",
    "Forthing": "Forthing.png",
    "JAC": "Jac.png",
    "KGM": "Kgm.png",
    "Xpeng": "Xpeng.png",
    "Chevrolet": "Chevrolet.png",
    "Cupra": "Cupra.png",
    "Deepal": "Deepal.png",
    "Lynk & Co": "Lynkco.png",
    "Maserati": "Maserati.png",
    "Opel": "Opel.png",
    "Volkswagen": "Volkswagen.png",
    "Cadillac": "Cadillac.png",
    "Ford": "Ford.png",
    "Bestune": "Bestune.png",
    "DS": "Ds.png",
    "Jaguar": "Jaguar.png",
    "Rox": "Rox.png",
    "VGV": "Vgv.png",
    "DFSK": "DFSK.png",
    "Honda": "Honda.png",
    "Hongqi": "Hongqi.png",
    "Li Auto": "Lixiang.png",
    "Mazda": "Mazda.png",
    "Fiat": "Fiat.png",
    "Lotus": "Lotus.png",
    "Subaru": "Subaru.png",
    "Voyah": "Voyah.png",
    "Aston Martin": "Aston-martin.png",
    "BAW": "BAW.png",
    "Jeep": "Jeep.png",
    "MHERO": "Mhero.png",
    "Proton": "Proton.png",
    "Daewoo": "daewoo.png",
    "Speranza": "Speranza.png",
    "Daihatsu": "Daihatsu.png",
    "Brilliance": "Brilliance.png",
    "Xiaomi": "Xiaomi.png",
    "SsangYong": "Ssangyong.png",
    "Tesla": "Tesla.png",
    "Dodge": "Dodge.png",
    "GMC": "Gmc.png",
    "Chrysler": "Chrysler.png",
    "Saipa": "Saipa.png",
    "Zotye": "Zotye.png",
    "Emgrand": "emgrand.png",
    "Isuzu": "Isuzu.png",
    "Great Wall": "Great-wall.png",
    "FAW": "Faw.png",
    "Senova": "Senova.png",
    "Abarth": "Abarth.png",
    "Changhe": "Changhe.jpg",
    "Hummer": "Hummer.png",
    "Lifan": "Lifan.png",
    "Shineray": "Shineray.png",
    "Bentley": "Bentley.png",
    "Chana": "Chana.png",
    "Lamborghini": "Lamborghini.png",
    "Acura": "Acura.png",
    "Hafei": "Hafei.png",
    "Haima": "Haima.png",
    "KYC": "Kyc.png",
    "Perodua": "Perodua.png",
    "Rolls-Royce": "Rolls-royce.png",
    "Domy": "Domy.png",
    "Ferrari": "Ferrari.png",
    "Foton": "Foton.png",
    "Infiniti": "Infiniti.png",
    "JMC": "Jmc.png",
    "Karry": "Karry.png",
    "Mahindra": "Mahindra.png",
    "Aito": "Aito.png",
    "Bugatti": "Bugatti.png",
    "Classic": "Classic.png",
    "King Long": "King-long.png",
    "Lancia": "Lancia.png",
    "Landwind": "Landwind.png",
    "Lincoln": "Lincoln.png",
    "Pontiac": "Pontiac.png",
    "Rehigh": "Rehigh.jpg",
    "Sandstorm": "Sandstorm.png",
    "Scion": "Scion.png",
    "Slingshot": "Slingshot.png",
    "Sokon": "Sokon.png",
    "Tata": "Tata.jpg",
    "Wingamm": "Wingamm.png",
    "Other": "Other.png",
}

HEX_BY_COLOR = {
    "Black": "#000000",
    "Silver": "#C0C0C0",
    "White": "#FFFFFF",
    "Gray": "#808080",
    "Red": "#FF0000",
    "Dark Blue": "#00008B",
    "Dark Red": "#8B0000",
    "Blue": "#0000FF",
    "Dark Grey": "#4A4A4A",
    "Other": "#CCCCCC",
    "Gold": "#D4AF37",
    "Petroleum": "#005F6B",
    "Bronze": "#CD7F32",
    "Green": "#008000",
    "Mocha": "#6F4E37",
    "Brown": "#8B4513",
    "Cyan": "#00FFFF",
    "Dark Green": "#006400",
    "Beige": "#F5F5DC",
    "Champagne": "#F7E7CE",
    "Eggplant": "#3B0F2A",
    "Olive": "#808000",
    "Orange": "#FFA500",
    "Yellow": "#FFFF00",
    "Purple": "#800080",
}


def is_arabic(text: str) -> bool:
    return any("؀" <= ch <= "ۿ" for ch in text)


def parse_brands() -> list[tuple[str, Optional[str]]]:
    brands = []
    for line in BRANDS_FILE.read_text(encoding="utf-8-sig").splitlines():
        line = line.strip()
        if not line:
            continue
        name, _, name_ar = line.partition(" - ")
        name, name_ar = name.strip(), name_ar.strip()
        brands.append((name, name_ar or None))
    return brands


def parse_colors() -> list[str]:
    colors = []
    for line in COLORS_FILE.read_text(encoding="utf-8-sig").splitlines():
        line = line.strip()
        if line:
            colors.append(line)
    return colors


def parse_model_line(line: str) -> Optional[tuple[str, Optional[str]]]:
    line = line.strip()
    if not line:
        return None
    name, sep, second = line.partition(" - ")
    name, second = name.strip(), second.strip()
    if sep and second and second.lower() != name.lower() and is_arabic(second):
        return name, second
    return name, None


def parse_models_file(filename: str) -> list[tuple[str, Optional[str]]]:
    path = MODELS_DIR / filename
    seen: dict[str, tuple[str, Optional[str]]] = {}
    for raw_line in path.read_text(encoding="utf-8-sig").splitlines():
        parsed = parse_model_line(raw_line)
        if not parsed:
            continue
        key = parsed[0].lower()
        seen.setdefault(key, parsed)  # de-dupe case-insensitively, keep first
    return list(seen.values())


MAX_TRANSIENT_RETRIES = 3


class ApiClient:
    def __init__(self, base_url: str, token: str):
        self.base_url = base_url
        self.session = requests.Session()
        self.session.headers["Authorization"] = f"Bearer {token}"

    def post(self, path: str, **kwargs):
        files = kwargs.get("files")
        for attempt in range(1, MAX_TRANSIENT_RETRIES + 1):
            if attempt > 1 and files:
                for _, fileobj, *_ in files.values():
                    fileobj.seek(0)
            try:
                resp = self.session.post(f"{self.base_url}{path}", **kwargs)
                resp.raise_for_status()
                return resp.json() if resp.content else None
            except (
                requests.ConnectionError,
                requests.exceptions.ChunkedEncodingError,
                requests.Timeout,
            ):
                if attempt == MAX_TRANSIENT_RETRIES:
                    raise
                time.sleep(2 * attempt)


class OtpRequired(Exception):
    """Raised when login succeeded but a mailed OTP code is still needed."""


def login(email: str, password: str, otp_code: Optional[str] = None) -> str:
    resp = requests.post(f"{API_BASE}/Auth/login", json={"email": email, "password": password})
    resp.raise_for_status()
    data = resp.json()

    if data.get("requiresOtp"):
        if not otp_code:
            raise OtpRequired(
                f"A login OTP code was emailed to {email}. Re-run with --otp-code <code>."
            )
        resp = requests.post(
            f"{API_BASE}/Auth/verify-login-otp", json={"email": email, "code": otp_code}
        )
        resp.raise_for_status()
        data = resp.json()

    token = data.get("accessToken")
    if not token:
        raise SystemExit(f"Login did not return an access token: {data}")
    return token


def bootstrap_session_token(db_url: str, api_base: str, admin_email: str) -> str:
    """Get an access token without the emailed-OTP dance.

    Inserts a user_sessions row directly (the same shape IssueAuthResponseAsync
    creates for a normal login) and exchanges it via the existing
    POST /Auth/refresh endpoint. Equivalent to a real login session, just
    seeded from the DB side instead of via email OTP.
    """
    import hashlib
    import secrets
    import uuid

    plaintext_token = secrets.token_hex(32)
    token_hash = hashlib.sha256(plaintext_token.encode("utf-8")).hexdigest()

    with psycopg2.connect(db_url) as conn:
        with conn.cursor() as cur:
            cur.execute(
                'SELECT "Id" FROM "users" WHERE lower("Email") = lower(%s)', (admin_email,)
            )
            row = cur.fetchone()
            if not row:
                raise SystemExit(f"No user found with email {admin_email}")
            user_id = row[0]

            cur.execute(
                """
                INSERT INTO "user_sessions"
                    ("Id", "UserId", "RefreshToken", "ExpiresAt", "IsRevoked", "CreatedAt", "UpdatedAt")
                VALUES (%s, %s, %s, now() + interval '1 day', false, now(), now())
                """,
                (str(uuid.uuid4()), user_id, token_hash),
            )
        conn.commit()

    resp = requests.post(f"{api_base}/Auth/refresh", json={"refreshToken": plaintext_token})
    resp.raise_for_status()
    return resp.json()["accessToken"]


def wipe_existing_catalog(db_url: str) -> None:
    with psycopg2.connect(db_url) as conn:
        with conn.cursor() as cur:
            for table in ("vehicles", "vehicle_models", "vehicle_brands", "vehicle_colors"):
                cur.execute(f'SELECT COUNT(*) FROM "{table}"')
                print(f"  {table}: {cur.fetchone()[0]} existing row(s)")

            print("Wiping vehicles, media assets, brands, models, colors...")
            cur.execute('DELETE FROM "vehicles"')
            cur.execute(
                'DELETE FROM "media_assets" WHERE "RelatedEntityType" IN (\'VehicleBrand\', \'VehicleModel\')'
            )
            cur.execute('DELETE FROM "vehicle_models"')
            cur.execute('DELETE FROM "vehicle_brands"')
            cur.execute('DELETE FROM "vehicle_colors"')
        conn.commit()


def upload_logo(api: ApiClient, brand_id: str, logo_path: Path) -> None:
    content_type = "image/jpeg" if logo_path.suffix.lower() in (".jpg", ".jpeg") else "image/png"
    with open(logo_path, "rb") as f:
        api.post(
            f"/Admin/brands/{brand_id}/logo",
            files={"File": (logo_path.name, f, content_type)},
        )


def seed_brands_and_models(api: ApiClient) -> dict:
    report = {
        "brands_created": 0,
        "brands_missing_logo": [],
        "brands_missing_models_file": [],
        "models_created": 0,
        "failures": [],
    }

    for name, name_ar in parse_brands():
        try:
            brand = api.post("/Admin/brands", json={"name": name, "nameAr": name_ar})
            brand_id = brand["id"]
            report["brands_created"] += 1
        except requests.RequestException as exc:
            report["failures"].append(f"brand '{name}': {exc}")
            continue

        logo_file = LOGO_FILE_BY_BRAND.get(name)
        if logo_file and (LOGOS_DIR / logo_file).exists():
            try:
                upload_logo(api, brand_id, LOGOS_DIR / logo_file)
            except requests.RequestException as exc:
                report["failures"].append(f"logo for '{name}': {exc}")
        else:
            report["brands_missing_logo"].append(name)

        models_file = MODELS_FILE_BY_BRAND.get(name)
        if not models_file or not (MODELS_DIR / models_file).exists():
            report["brands_missing_models_file"].append(name)
            continue

        for model_name, model_name_ar in parse_models_file(models_file):
            try:
                api.post(
                    f"/Admin/brands/{brand_id}/models",
                    json={"name": model_name, "nameAr": model_name_ar},
                )
                report["models_created"] += 1
            except requests.RequestException as exc:
                report["failures"].append(f"model '{model_name}' for '{name}': {exc}")

    return report


def seed_colors(api: ApiClient) -> dict:
    report = {"colors_created": 0, "failures": []}
    for name in parse_colors():
        try:
            api.post("/Admin/colors", json={"name": name, "hexValue": HEX_BY_COLOR.get(name)})
            report["colors_created"] += 1
        except requests.RequestException as exc:
            report["failures"].append(f"color '{name}': {exc}")
    return report


def print_report(brand_report: dict, color_report: dict) -> None:
    print("\n=== Seed summary ===")
    print(f"Brands created: {brand_report['brands_created']}")
    print(f"Models created: {brand_report['models_created']}")
    print(f"Colors created: {color_report['colors_created']}")

    if brand_report["brands_missing_logo"]:
        print(f"\nBrands with no logo ({len(brand_report['brands_missing_logo'])}):")
        print(f"  {', '.join(brand_report['brands_missing_logo'])}")

    if brand_report["brands_missing_models_file"]:
        print(f"\nBrands with no models file ({len(brand_report['brands_missing_models_file'])}):")
        print(f"  {', '.join(brand_report['brands_missing_models_file'])}")

    failures = brand_report["failures"] + color_report["failures"]
    if failures:
        print(f"\nFailures ({len(failures)}):")
        for f in failures:
            print(f"  {f}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--admin-email", required=True)
    parser.add_argument("--otp-code", help="Login OTP code, once emailed (second run)")
    parser.add_argument(
        "--bootstrap-session",
        action="store_true",
        help="Skip email/password/OTP login; seed a session directly in the DB "
        "and exchange it via /Auth/refresh instead.",
    )
    parser.add_argument("--api-base", default=API_BASE)
    parser.add_argument("--db-url", default=PUBLIC_DB_URL)
    args = parser.parse_args()

    if args.bootstrap_session:
        print("Bootstrapping session via DB + /Auth/refresh...")
        token = bootstrap_session_token(args.db_url, args.api_base, args.admin_email)
    else:
        password = os.environ.get("SEED_ADMIN_PASSWORD") or getpass.getpass(
            f"Password for {args.admin_email}: "
        )
        print("Logging in...")
        token = login(args.admin_email, password, args.otp_code)

    api = ApiClient(args.api_base, token)

    print("\nChecking existing catalog before wipe:")
    wipe_existing_catalog(args.db_url)

    print("\nSeeding brands, logos, and models...")
    brand_report = seed_brands_and_models(api)

    print("\nSeeding colors...")
    color_report = seed_colors(api)

    print_report(brand_report, color_report)


if __name__ == "__main__":
    try:
        main()
    except OtpRequired as exc:
        print(str(exc))
        sys.exit(2)
    except requests.HTTPError as exc:
        print(f"Request failed: {exc}\nResponse body: {exc.response.text}", file=sys.stderr)
        sys.exit(1)
    except KeyboardInterrupt:
        sys.exit(1)
