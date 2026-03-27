from __future__ import annotations

import argparse
import csv
import random
from datetime import date, datetime, timedelta
from pathlib import Path

FIRST_NAMES = [
    "Ava", "Noah", "Mia", "Liam", "Emma", "Ethan", "Olivia", "Mason", "Sophia", "James",
    "Charlotte", "Lucas", "Isla", "Benjamin", "Amelia", "Logan", "Harper", "Henry", "Ella", "Jack",
]
LAST_NAMES = [
    "Taylor", "Johnson", "Smith", "Wilson", "Martin", "Clark", "Hall", "Young", "Walker", "Allen",
    "Scott", "King", "Wright", "Baker", "Campbell",
]
SPECIALTIES = [
    "Cardiology", "General Practice", "Endocrinology", "Pulmonology", "Neurology",
    "Dermatology", "Psychiatry", "Oncology", "Orthopedics",
]
FACILITIES = [
    ("F-01", "Melbourne Central Hospital", "Melbourne", "VIC"),
    ("F-02", "Royal Community Clinic", "Geelong", "VIC"),
    ("F-03", "Northside Medical Center", "Ballarat", "VIC"),
    ("F-04", "Southbank Specialist Hub", "Melbourne", "VIC"),
]
PHARMACIES = [
    ("PH-01", "CityCare Pharmacy", "Melbourne", "VIC", "3000", "retail"),
    ("PH-02", "Bayview Pharmacy", "Geelong", "VIC", "3220", "retail"),
    ("PH-03", "Regional Scripts Pharmacy", "Ballarat", "VIC", "3350", "fulfillment"),
]
CARRIERS = [
    ("C-01", "AusPost Health", "standard", "1800-111-001"),
    ("C-02", "MediExpress", "same_day", "1800-111-002"),
    ("C-03", "ColdChain Courier", "temperature_controlled", "1800-111-003"),
]
DIAG_CODES = ["I10", "E11", "J45", "M54", "K21", "F41", "N18", "L20", "G43"]
ENCOUNTER_TYPES = ["outpatient", "inpatient", "telehealth", "emergency"]
CONSULTATION_MODES = ["video", "phone", "in_person"]
PROVIDER_ROLES = ["doctor", "consultant", "nurse"]
ORDER_CHANNELS = ["web", "app", "call_centre"]
ORDER_STATUSES = ["paid", "packed", "shipped", "delivered"]
TRAFFIC_SOURCES = [
    ("google", "cpc", "brand_search", "pain-relief-search", "gclid"),
    ("google", "cpc", "telehealth_consult", "telehealth-generic", "gclid"),
    ("facebook", "paid_social", "winter_wellness", "carousel-retargeting", ""),
    ("instagram", "paid_social", "skin_health_awareness", "stories-creative-b", ""),
    ("email", "crm", "repeat_script_refill", "refill-reminder", ""),
    ("direct", "(none)", "(direct)", "(not set)", ""),
]
EVENT_FLOW = [
    ("session_start", "engagement", "Session Start"),
    ("page_view", "navigation", "Landing Page"),
    ("view_item", "content", "Service Detail"),
    ("generate_lead", "conversion", "Lead Form"),
    ("book_consultation", "conversion", "Consult Booking"),
    ("purchase", "ecommerce", "Order Complete"),
]
CHIEF_COMPLAINTS = [
    "Medication refill",
    "Blood pressure review",
    "Asthma symptom follow-up",
    "Skin irritation assessment",
    "Migraine management",
    "Back pain review",
]
MEDICATIONS = [
    ("Metformin", "500mg"),
    ("Atorvastatin", "20mg"),
    ("Ventolin", "100mcg"),
    ("Lisinopril", "10mg"),
    ("Omeprazole", "20mg"),
    ("Sertraline", "50mg"),
]
PAGE_PATHS = [
    ("/", "Home"),
    ("/services/telehealth", "Telehealth"),
    ("/services/chronic-care", "Chronic Care"),
    ("/consultations/book", "Book Consultation"),
    ("/prescriptions/refill", "Prescription Refill"),
    ("/checkout", "Checkout"),
]
SUBURBS = [
    ("Melbourne", "VIC", "3000"),
    ("Southbank", "VIC", "3006"),
    ("Richmond", "VIC", "3121"),
    ("Geelong", "VIC", "3220"),
    ("Ballarat", "VIC", "3350"),
]


def random_name(rng: random.Random) -> str:
    return f"{rng.choice(FIRST_NAMES)} {rng.choice(LAST_NAMES)}"


def random_dob(rng: random.Random) -> str:
    start = date(1945, 1, 1)
    end = date(2010, 12, 31)
    offset_days = rng.randint(0, (end - start).days)
    return (start + timedelta(days=offset_days)).isoformat()


def random_phone(rng: random.Random) -> str:
    return f"+61 4{rng.randint(10, 99)} {rng.randint(100, 999)} {rng.randint(100, 999)}"


def random_email(full_name: str, rng: random.Random) -> str:
    local = full_name.lower().replace(" ", ".")
    return f"{local}{rng.randint(1, 99)}@examplehealth.com"


def random_datetime(rng: random.Random, start: datetime, end: datetime) -> datetime:
    delta_seconds = int((end - start).total_seconds())
    return start + timedelta(seconds=rng.randint(0, delta_seconds))


def write_csv(path: Path, headers: list[str], rows: list[list[str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(headers)
        writer.writerows(rows)


def generate(out_dir: Path, patients: int, encounters: int, seed: int) -> None:
    rng = random.Random(seed)

    patient_rows: list[list[str]] = []
    for idx in range(1, patients + 1):
        patient_id = f"P-{idx:04d}"
        full_name = random_name(rng)
        sex = rng.choice(["F", "M"])
        dob = random_dob(rng)
        suburb, state, postal_code = rng.choice(SUBURBS)
        patient_rows.append(
            [
                patient_id,
                full_name,
                sex,
                dob,
                random_email(full_name, rng),
                random_phone(rng),
                suburb,
                state,
                postal_code,
            ]
        )

    provider_count = max(8, patients // 12)
    provider_rows: list[list[str]] = []
    for idx in range(1, provider_count + 1):
        provider_id = f"PR-{1000 + idx}"
        role = PROVIDER_ROLES[(idx - 1) % len(PROVIDER_ROLES)]
        specialty = rng.choice(SPECIALTIES)
        facility_id = FACILITIES[(idx - 1) % len(FACILITIES)][0]
        full_name = random_name(rng)
        provider_rows.append([provider_id, full_name, specialty, role, facility_id])

    facility_rows = [[fid, name, city, state] for fid, name, city, state in FACILITIES]
    pharmacy_rows = [list(pharmacy) for pharmacy in PHARMACIES]
    carrier_rows = [list(carrier) for carrier in CARRIERS]

    encounter_start = datetime(2025, 1, 1, 8, 0, 0)
    encounter_end = datetime(2026, 12, 31, 18, 0, 0)
    encounter_rows: list[list[str]] = []
    consultation_rows: list[list[str]] = []
    prescription_rows: list[list[str]] = []
    sales_order_rows: list[list[str]] = []
    delivery_rows: list[list[str]] = []
    session_rows: list[list[str]] = []
    interaction_rows: list[list[str]] = []
    campaign_rows: list[list[str]] = []

    campaign_lookup: dict[tuple[str, str, str, str], str] = {}
    for idx, (source, medium, campaign_name, ad_content, click_id_type) in enumerate(TRAFFIC_SOURCES, start=1):
        campaign_id = f"M-{idx:03d}"
        landing_path, _ = rng.choice(PAGE_PATHS[1:5])
        campaign_rows.append(
            [
                campaign_id,
                campaign_name,
                source,
                medium,
                "google_ads" if source == "google" else source,
                ad_content,
                landing_path,
                click_id_type,
            ]
        )
        campaign_lookup[(source, medium, campaign_name, ad_content)] = campaign_id

    encounter_index = 1
    consultation_index = 1
    prescription_index = 1
    order_index = 1
    delivery_index = 1
    session_index = 1
    event_index = 1

    for idx in range(encounters):
        enc_id = f"E-{100000 + encounter_index}"
        encounter_index += 1
        patient_row = patient_rows[rng.randrange(len(patient_rows))]
        patient_id = patient_row[0]
        provider_row = provider_rows[rng.randrange(len(provider_rows))]
        provider_id = provider_row[0]
        facility_id = provider_row[4]
        enc_dt = random_datetime(rng, encounter_start, encounter_end)
        enc_type = rng.choice(ENCOUNTER_TYPES)
        diagnosis = rng.choice(DIAG_CODES)
        encounter_rows.append(
            [
                enc_id,
                patient_id,
                provider_id,
                facility_id,
                enc_dt.date().isoformat(),
                enc_type,
                diagnosis,
            ]
        )

        consultation_id = f"C-{200000 + consultation_index}"
        consultation_index += 1
        consultation_mode = "in_person" if enc_type in {"inpatient", "emergency"} else rng.choice(CONSULTATION_MODES)
        complaint = rng.choice(CHIEF_COMPLAINTS)
        consultation_rows.append(
            [
                consultation_id,
                enc_id,
                patient_id,
                provider_id,
                facility_id,
                enc_dt.isoformat(),
                consultation_mode,
                complaint,
                "completed",
            ]
        )

        source, medium, campaign_name, ad_content, click_id_type = rng.choice(TRAFFIC_SOURCES)
        campaign_id = campaign_lookup[(source, medium, campaign_name, ad_content)]
        user_pseudo_id = f"web-{patient_id.lower()}"
        session_id = f"S-{300000 + session_index}"
        session_index += 1
        session_start = enc_dt - timedelta(days=rng.randint(0, 21), hours=rng.randint(1, 48))
        landing_path, landing_title = rng.choice(PAGE_PATHS[:4])
        gclid = f"GCLID-{rng.randint(100000, 999999)}" if click_id_type == "gclid" else ""
        fbclid = f"FBCLID-{rng.randint(100000, 999999)}" if source in {"facebook", "instagram"} else ""
        session_rows.append(
            [
                session_id,
                user_pseudo_id,
                patient_id,
                campaign_id,
                session_start.isoformat(),
                session_start.date().isoformat(),
                rng.choice(["mobile", "desktop", "tablet"]),
                patient_row[6],
                patient_row[7],
                source,
                medium,
                campaign_name,
                ad_content,
                gclid,
                fbclid,
                f"https://www.google.com/search?q={campaign_name.replace('_', '+')}" if source == "google" else "",
                f"https://examplehealth.com{landing_path}",
                str(rng.choice([0, 1, 1, 1])),
            ]
        )

        event_paths = [PAGE_PATHS[0], (landing_path, landing_title), PAGE_PATHS[2], PAGE_PATHS[3], PAGE_PATHS[4], PAGE_PATHS[5]]
        current_event_time = session_start
        related_order_id = ""

        issue_prescription = rng.random() < 0.72
        if issue_prescription:
            prescription_id = f"RX-{400000 + prescription_index}"
            prescription_index += 1
            pharmacy_id, _, _, _, _, _ = rng.choice(PHARMACIES)
            medication_name, dosage = rng.choice(MEDICATIONS)
            repeats = str(rng.randint(0, 3))
            quantity = str(rng.choice([14, 28, 30, 56, 84]))
            prescription_rows.append(
                [
                    prescription_id,
                    consultation_id,
                    patient_id,
                    provider_id,
                    pharmacy_id,
                    medication_name,
                    dosage,
                    quantity,
                    repeats,
                    enc_dt.date().isoformat(),
                    rng.choice(["active", "dispensed", "completed"]),
                ]
            )

            order_id = f"SO-{500000 + order_index}"
            order_index += 1
            related_order_id = order_id
            order_dt = enc_dt + timedelta(hours=rng.randint(1, 36))
            order_total = f"{rng.randint(25, 180)}.{rng.randint(0, 99):02d}"
            channel = rng.choice(ORDER_CHANNELS)
            pharmacy_id = prescription_rows[-1][4]
            sales_order_rows.append(
                [
                    order_id,
                    prescription_id,
                    patient_id,
                    pharmacy_id,
                    order_dt.isoformat(),
                    channel,
                    rng.choice(ORDER_STATUSES),
                    order_total,
                    "AUD",
                ]
            )

            carrier_id, _, service_level, _ = rng.choice(CARRIERS)
            shipped_at = order_dt + timedelta(hours=rng.randint(2, 18))
            delivered_at = shipped_at + timedelta(hours=rng.randint(4, 72))
            delivery_id = f"D-{600000 + delivery_index}"
            delivery_index += 1
            delivery_rows.append(
                [
                    delivery_id,
                    order_id,
                    carrier_id,
                    pharmacy_id,
                    patient_id,
                    service_level,
                    shipped_at.isoformat(),
                    delivered_at.isoformat(),
                    "delivered",
                    f"TRK{rng.randint(10000000, 99999999)}",
                    patient_row[6],
                    patient_row[7],
                    patient_row[8],
                ]
            )

        for step, (event_name, event_category, default_label) in enumerate(EVENT_FLOW):
            if event_name in {"generate_lead", "book_consultation"} and idx % 5 == 0:
                continue
            if event_name == "purchase" and not related_order_id:
                continue

            current_event_time += timedelta(minutes=rng.randint(1, 12))
            page_path, page_title = event_paths[min(step, len(event_paths) - 1)]
            event_label = default_label if event_name != "purchase" else related_order_id
            interaction_rows.append(
                [
                    f"EV-{700000 + event_index}",
                    session_id,
                    user_pseudo_id,
                    patient_id,
                    consultation_id if event_name in {"book_consultation", "purchase"} else "",
                    related_order_id if event_name == "purchase" else "",
                    current_event_time.isoformat(),
                    event_name,
                    event_category,
                    event_label,
                    f"https://examplehealth.com{page_path}",
                    page_title,
                    f"https://examplehealth.com{landing_path}" if step > 0 else "",
                    str(rng.choice([0, 0, 1, 1, 1, 2])),
                ]
            )
            event_index += 1

    write_csv(
        out_dir / "patients.csv",
        ["patient_id", "full_name", "sex", "dob", "email", "phone", "city", "state", "postal_code"],
        patient_rows,
    )
    write_csv(
        out_dir / "providers.csv",
        ["provider_id", "full_name", "specialty", "provider_role", "facility_id"],
        provider_rows,
    )
    write_csv(out_dir / "facilities.csv", ["facility_id", "name", "city", "state"], facility_rows)
    write_csv(
        out_dir / "encounters.csv",
        ["encounter_id", "patient_id", "provider_id", "facility_id", "encounter_date", "encounter_type", "diagnosis_code"],
        encounter_rows,
    )
    write_csv(
        out_dir / "consultations.csv",
        ["consultation_id", "encounter_id", "patient_id", "provider_id", "facility_id", "consultation_datetime", "consultation_mode", "chief_complaint", "status"],
        consultation_rows,
    )
    write_csv(
        out_dir / "prescriptions.csv",
        ["prescription_id", "consultation_id", "patient_id", "provider_id", "pharmacy_id", "medication_name", "dosage", "quantity", "refills", "issued_date", "status"],
        prescription_rows,
    )
    write_csv(
        out_dir / "pharmacies.csv",
        ["pharmacy_id", "name", "city", "state", "postal_code", "pharmacy_type"],
        pharmacy_rows,
    )
    write_csv(
        out_dir / "sales_orders.csv",
        ["sales_order_id", "prescription_id", "patient_id", "pharmacy_id", "order_datetime", "channel", "order_status", "order_total", "currency"],
        sales_order_rows,
    )
    write_csv(
        out_dir / "carriers.csv",
        ["carrier_id", "name", "service_level", "support_phone"],
        carrier_rows,
    )
    write_csv(
        out_dir / "deliveries.csv",
        ["delivery_id", "sales_order_id", "carrier_id", "pharmacy_id", "patient_id", "delivery_service", "shipped_at", "delivered_at", "delivery_status", "tracking_number", "delivery_city", "delivery_state", "delivery_postal_code"],
        delivery_rows,
    )
    write_csv(
        out_dir / "marketing_campaigns.csv",
        ["campaign_id", "campaign_name", "source", "medium", "ad_platform", "ad_content", "landing_path", "click_id_type"],
        campaign_rows,
    )
    write_csv(
        out_dir / "website_sessions.csv",
        ["session_id", "user_pseudo_id", "patient_id", "campaign_id", "session_start", "session_date", "device_category", "geo_city", "geo_state", "traffic_source", "traffic_medium", "traffic_campaign", "ad_content", "gclid", "fbclid", "page_referrer", "landing_page", "engaged_session"],
        session_rows,
    )
    write_csv(
        out_dir / "user_interactions.csv",
        ["event_id", "session_id", "user_pseudo_id", "patient_id", "consultation_id", "sales_order_id", "event_timestamp", "event_name", "event_category", "event_label", "page_location", "page_title", "page_referrer", "event_value"],
        interaction_rows,
    )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Generate synthetic healthcare CSV files")
    parser.add_argument("--patients", type=int, default=100)
    parser.add_argument("--encounters", type=int, default=300)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--out", type=Path, default=Path("../../data/sample"))
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    generate(args.out, args.patients, args.encounters, args.seed)
    print(f"Generated CSV files in: {args.out.resolve()}")


if __name__ == "__main__":
    main()
