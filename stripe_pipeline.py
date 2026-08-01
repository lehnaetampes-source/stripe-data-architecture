"""
STRIPE BUSINESS CASE — Data Pipeline
=====================================
Simule le pipeline de données Stripe :
  PostgreSQL (OLTP) → Kafka (CDC) → MongoDB (NoSQL enrichi)

Ce script démontre la logique du pipeline sans infrastructure réelle.
En production : Debezium + Kafka + Consumer répartis sur des services distincts.

Auteur : Data Engineering Team — Jedha Bootcamp 2026
"""

import json
import random
import uuid
from datetime import datetime, timedelta
from typing import Optional

# ─── SIMULATION DES DONNÉES ─────────────────────────────────────────────────

COUNTRIES = ["FR", "DE", "GB", "US", "SG", "JP"]
CURRENCIES = {"FR": "EUR", "DE": "EUR", "GB": "GBP", "US": "USD", "SG": "SGD", "JP": "JPY"}
MERCHANTS = [
    "Airbnb Europe", "Spotify AB", "Shopify Merchant", "Bolt Food FR", "Crypto Exchange X"
]
FRAUD_IPS = ["185.220.101.50", "194.165.16.77", "91.108.4.0"]  # IPs connues suspectes


def generate_transaction() -> dict:
    """Génère une transaction simulée (source : OLTP PostgreSQL)."""
    country = random.choice(COUNTRIES)
    amount = random.randint(100, 500000)  # en centimes
    is_suspicious = random.random() < 0.15  # 15% de transactions suspectes

    return {
        "transaction_id": str(uuid.uuid4()),
        "merchant_id": str(uuid.uuid4()),
        "customer_id": str(uuid.uuid4()),
        "amount": amount,
        "currency": CURRENCIES[country],
        "amount_usd": int(amount * 1.09) if CURRENCIES[country] == "EUR" else amount,
        "country_code": country,
        "device_type": random.choice(["mobile", "desktop", "api"]),
        "ip_address": random.choice(FRAUD_IPS) if is_suspicious else f"82.{random.randint(1,254)}.{random.randint(1,254)}.{random.randint(1,254)}",
        "status": "processing",
        "created_at": datetime.utcnow().isoformat(),
        "_suspicious": is_suspicious  # flag interne simulation
    }


# ─── ÉTAPE 1 : CAPTURE CDC (Debezium simulé) ────────────────────────────────

def debezium_cdc_event(transaction: dict) -> dict:
    """
    Simule un événement Debezium CDC.
    En production : Debezium lit le WAL PostgreSQL et publie sur Kafka.
    """
    return {
        "before": None,  # INSERT → pas d'état précédent
        "after": transaction,
        "op": "c",  # c=create, u=update, d=delete
        "ts_ms": int(datetime.utcnow().timestamp() * 1000),
        "source": {
            "connector": "postgresql",
            "db": "stripe_oltp",
            "table": "transactions",
            "server": "stripe-postgres-primary"
        }
    }


# ─── ÉTAPE 2 : CALCUL DU SCORE DE FRAUDE ────────────────────────────────────

def compute_fraud_score(transaction: dict, velocity_1h: int) -> float:
    """
    Calcule un score de fraude basé sur les features disponibles.
    En production : appel au modèle ML GBM via FastAPI (< 10ms).

    Features utilisées :
    - Vélocité (nombre de transactions dernière heure)
    - IP suspecte
    - Montant élevé
    - Pays à risque
    """
    score = 0.0

    # Feature 1 : Vélocité anormale
    if velocity_1h > 10:
        score += 0.35
    elif velocity_1h > 5:
        score += 0.15

    # Feature 2 : IP suspecte connue
    if transaction["ip_address"] in FRAUD_IPS:
        score += 0.40

    # Feature 3 : Montant très élevé (> 1000€)
    if transaction["amount_usd"] > 100000:
        score += 0.20

    # Feature 4 : Pays à risque élevé
    HIGH_RISK_COUNTRIES = ["SG", "MT"]
    if transaction["country_code"] in HIGH_RISK_COUNTRIES:
        score += 0.15

    # Feature 5 : Device API (souvent utilisé pour les attaques automatisées)
    if transaction["device_type"] == "api":
        score += 0.10

    return min(round(score, 4), 1.0)


# ─── ÉTAPE 3 : DÉCISION FRAUDE ───────────────────────────────────────────────

def fraud_decision(fraud_score: float) -> str:
    """Applique les seuils de décision du modèle."""
    if fraud_score >= 0.90:
        return "block"
    elif fraud_score >= 0.70:
        return "review"
    else:
        return "approve"


# ─── ÉTAPE 4 : ENRICHISSEMENT ET STOCKAGE MONGODB ───────────────────────────

def enrich_for_mongodb(transaction: dict, fraud_score: float, velocity_1h: int) -> dict:
    """
    Enrichit la transaction pour MongoDB.
    Crée le document fraud_event si score élevé.
    """
    decision = fraud_decision(fraud_score)

    fraud_event = {
        "_id": str(uuid.uuid4()),
        "transaction_id": transaction["transaction_id"],
        "customer_id": transaction["customer_id"],
        "merchant_id": transaction["merchant_id"],
        "event_type": "fraud_attempt" if fraud_score > 0.7 else "normal_transaction",
        "risk_signals": {
            "ip_reputation_score": 0.95 if transaction["ip_address"] in FRAUD_IPS else 0.10,
            "velocity_1h": velocity_1h,
            "geo_anomaly": transaction["country_code"] in ["SG", "MT"],
            "is_vpn": transaction["ip_address"] in FRAUD_IPS,
            "high_value": transaction["amount_usd"] > 100000
        },
        "ml_prediction": {
            "model_version": "fraud_v2.3",
            "fraud_probability": fraud_score,
            "confidence": round(random.uniform(0.88, 0.99), 2),
            "decision": decision,
            "inference_time_ms": round(random.uniform(2.5, 8.0), 1)
        },
        "outcome": {
            "action_taken": decision + "ed" if decision != "review" else "flagged_for_review",
            "reviewed_by": "system" if decision != "review" else "pending_human_review"
        },
        "context": {
            "ip_address": transaction["ip_address"],
            "country": transaction["country_code"],
            "device_type": transaction["device_type"]
        },
        "created_at": datetime.utcnow().isoformat()
    }

    return fraud_event


# ─── PIPELINE PRINCIPAL ───────────────────────────────────────────────────────

def run_pipeline(n_transactions: int = 10):
    """
    Exécute le pipeline complet :
    1. Génère des transactions (source OLTP)
    2. Simule Debezium CDC → Kafka
    3. Calcule le score de fraude (ML)
    4. Enrichit et stocke dans MongoDB
    """
    print("=" * 60)
    print("STRIPE DATA PIPELINE — Démarrage")
    print(f"Traitement de {n_transactions} transactions...")
    print("=" * 60)

    results = {
        "total": n_transactions,
        "approved": 0,
        "reviewed": 0,
        "blocked": 0,
        "fraud_events": []
    }

    # Simulation cache Redis pour la vélocité
    velocity_cache = {}

    for i in range(n_transactions):
        # ── ÉTAPE 1 : Source OLTP → CDC ──────────────────────────
        transaction = generate_transaction()
        cdc_event = debezium_cdc_event(transaction)

        # ── ÉTAPE 2 : Consumer Kafka → Feature Engineering ────────
        customer_key = transaction["customer_id"]
        velocity_cache[customer_key] = velocity_cache.get(customer_key, 0) + 1
        velocity_1h = velocity_cache[customer_key]

        # ── ÉTAPE 3 : Calcul score ML ─────────────────────────────
        fraud_score = compute_fraud_score(transaction, velocity_1h)
        decision = fraud_decision(fraud_score)

        # ── ÉTAPE 4 : Stockage MongoDB (si score > 0.1) ───────────
        if fraud_score > 0.1:
            fraud_event = enrich_for_mongodb(transaction, fraud_score, velocity_1h)
            results["fraud_events"].append(fraud_event)

        # ── ÉTAPE 5 : Compteurs ───────────────────────────────────
        key = {"approve": "approved", "review": "reviewed", "block": "blocked"}[decision]; results[key] += 1

        # ── Log en temps réel ──────────────────────────────────────
        status_icon = "🔴" if decision == "block" else "🟡" if decision == "review" else "🟢"
        print(f"  {status_icon} Txn #{i+1:02d} | "
              f"Pays: {transaction['country_code']} | "
              f"Montant: ${transaction['amount_usd']/100:.2f} | "
              f"Score fraude: {fraud_score:.4f} | "
              f"Décision: {decision.upper()}")

    # ── RÉSUMÉ FINAL ──────────────────────────────────────────────
    print("\n" + "=" * 60)
    print("RÉSUMÉ DU PIPELINE")
    print("=" * 60)
    print(f"  ✅ Approuvées  : {results['approved']:3d} ({100*results['approved']//n_transactions}%)")
    print(f"  🔍 En revue    : {results['reviewed']:3d} ({100*results['reviewed']//n_transactions}%)")
    print(f"  🚫 Bloquées    : {results['blocked']:3d} ({100*results['blocked']//n_transactions}%)")
    print(f"  📊 Événements fraude envoyés vers MongoDB : {len(results['fraud_events'])}")
    print("=" * 60)

    # Affiche un exemple de document MongoDB généré
    if results["fraud_events"]:
        print("\nExemple de document MongoDB (fraud_events) :")
        print(json.dumps(results["fraud_events"][0], indent=2, default=str))

    return results


# ─── POINT D'ENTRÉE ──────────────────────────────────────────────────────────

if __name__ == "__main__":
    print("""
    ╔══════════════════════════════════════════════════════════╗
    ║     STRIPE — Data Engineering Pipeline Simulation       ║
    ║     OLTP → Kafka (CDC) → ML Scoring → MongoDB           ║
    ║     Jedha Bootcamp 2026                                  ║
    ╚══════════════════════════════════════════════════════════╝
    """)
    run_pipeline(n_transactions=20)
