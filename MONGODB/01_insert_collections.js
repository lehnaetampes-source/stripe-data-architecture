// ============================================================
// STRIPE BUSINESS CASE — MongoDB Atlas
// Colle chaque bloc dans l'onglet "Collections" > "+ Insert Document"
// ou dans MongoDB Compass > shell
// ============================================================

// ─── ÉTAPE 1 : Créer la database ────────────────────────────
// Dans Atlas : clique "Browse Collections" > "+ Create Database"
// Database name : stripe_db
// Collection name : user_profiles

// ─── COLLECTION : user_profiles ─────────────────────────────
// Insère ces documents UN PAR UN dans user_profiles

db.user_profiles.insertMany([
  {
    customer_id: "b1c2d3e4-0001-0001-0001-000000000001",
    email_hash: "sha256_alice_martin",
    segments: ["high_value", "europe", "mobile_user", "verified"],
    behavioral_features: {
      avg_transaction_value: 127.50,
      transaction_frequency: "weekly",
      preferred_currency: "EUR",
      device_preference: "mobile",
      risk_tolerance: 0.82,
      churn_probability: 0.08,
      lifetime_value_usd: 4820.00
    },
    recent_transactions: [
      {
        txn_id: "d1e2f3a4-0001-0001-0001-000000000001",
        amount: 120.00,
        currency: "EUR",
        status: "succeeded",
        merchant: "Airbnb Europe",
        created_at: new Date("2026-06-07")
      }
    ],
    ml_scores: {
      fraud_risk: 0.02,
      churn_risk: 0.08,
      next_purchase_days: 5,
      recommended_products: ["stripe_billing", "stripe_radar"]
    },
    consent: {
      gdpr_consent: true,
      marketing_consent: true,
      consent_date: new Date("2025-01-15"),
      data_retention_until: new Date("2027-01-15")
    },
    updated_at: new Date(),
    schema_version: 3
  },
  {
    customer_id: "b1c2d3e4-0004-0004-0004-000000000004",
    email_hash: "sha256_diana_chen",
    segments: ["medium_value", "apac", "mobile_user", "pending_kyc"],
    behavioral_features: {
      avg_transaction_value: 2500.00,
      transaction_frequency: "monthly",
      preferred_currency: "USD",
      device_preference: "mobile",
      risk_tolerance: 0.35,
      churn_probability: 0.45,
      lifetime_value_usd: 2500.00
    },
    recent_transactions: [
      {
        txn_id: "d1e2f3a4-0004-0004-0004-000000000004",
        amount: 2500.00,
        currency: "USD",
        status: "failed",
        merchant: "Crypto Exchange X",
        created_at: new Date("2026-06-10")
      }
    ],
    ml_scores: {
      fraud_risk: 0.92,
      churn_risk: 0.45,
      next_purchase_days: 30,
      recommended_products: []
    },
    consent: {
      gdpr_consent: false,
      marketing_consent: false,
      consent_date: new Date("2025-06-01"),
      data_retention_until: new Date("2027-06-01")
    },
    updated_at: new Date(),
    schema_version: 3
  },
  {
    customer_id: "b1c2d3e4-0005-0005-0005-000000000005",
    email_hash: "sha256_eve_nguyen",
    segments: ["high_value", "europe", "apple_pay_user", "verified"],
    behavioral_features: {
      avg_transaction_value: 35.00,
      transaction_frequency: "daily",
      preferred_currency: "EUR",
      device_preference: "mobile",
      risk_tolerance: 0.95,
      churn_probability: 0.05,
      lifetime_value_usd: 3200.00
    },
    recent_transactions: [
      {
        txn_id: "d1e2f3a4-0005-0005-0005-000000000005",
        amount: 35.00,
        currency: "EUR",
        status: "succeeded",
        merchant: "Bolt Food FR",
        created_at: new Date("2026-06-11")
      }
    ],
    ml_scores: {
      fraud_risk: 0.01,
      churn_risk: 0.05,
      next_purchase_days: 1,
      recommended_products: ["stripe_billing", "stripe_connect"]
    },
    consent: {
      gdpr_consent: true,
      marketing_consent: true,
      consent_date: new Date("2024-03-10"),
      data_retention_until: new Date("2026-03-10")
    },
    updated_at: new Date(),
    schema_version: 3
  }
]);

// ─── COLLECTION : fraud_events ───────────────────────────────
db.fraud_events.insertMany([
  {
    transaction_id: "d1e2f3a4-0004-0004-0004-000000000004",
    customer_id: "b1c2d3e4-0004-0004-0004-000000000004",
    merchant_id: "a1b2c3d4-0005-0005-0005-000000000005",
    event_type: "fraud_attempt",
    risk_signals: {
      ip_reputation_score: 0.95,
      device_fingerprint_match: false,
      velocity_1h: 8,
      velocity_24h: 23,
      geo_distance_km: 9420,
      is_vpn: true,
      is_tor: false,
      card_testing_score: 0.88
    },
    ml_prediction: {
      model_version: "fraud_v2.3",
      fraud_probability: 0.92,
      confidence: 0.97,
      decision: "block",
      inference_time_ms: 4.2
    },
    outcome: {
      action_taken: "blocked",
      reviewed_by: "system",
      false_positive: null,
      reviewed_at: new Date()
    },
    context: {
      ip_address: "185.220.101.50",
      country: "SG",
      device_type: "mobile",
      user_agent: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0)"
    },
    created_at: new Date("2026-06-10T14:32:00Z")
  },
  {
    transaction_id: "d1e2f3a4-0006-0006-0006-000000000006",
    customer_id: "b1c2d3e4-0006-0006-0006-000000000006",
    merchant_id: "a1b2c3d4-0005-0005-0005-000000000005",
    event_type: "fraud_attempt",
    risk_signals: {
      ip_reputation_score: 0.98,
      device_fingerprint_match: false,
      velocity_1h: 15,
      velocity_24h: 42,
      geo_distance_km: 12500,
      is_vpn: true,
      is_tor: true,
      card_testing_score: 0.96
    },
    ml_prediction: {
      model_version: "fraud_v2.3",
      fraud_probability: 0.98,
      confidence: 0.99,
      decision: "block",
      inference_time_ms: 3.8
    },
    outcome: {
      action_taken: "blocked",
      reviewed_by: "fraud_team",
      false_positive: false,
      reviewed_at: new Date()
    },
    context: {
      ip_address: "194.165.16.77",
      country: "MT",
      device_type: "desktop",
      user_agent: "curl/7.64.1"
    },
    created_at: new Date("2026-06-12T06:15:00Z")
  },
  {
    transaction_id: "d1e2f3a4-0001-0001-0001-000000000001",
    customer_id: "b1c2d3e4-0001-0001-0001-000000000001",
    merchant_id: "a1b2c3d4-0001-0001-0001-000000000001",
    event_type: "geo_anomaly",
    risk_signals: {
      ip_reputation_score: 0.15,
      device_fingerprint_match: true,
      velocity_1h: 1,
      velocity_24h: 3,
      geo_distance_km: 50,
      is_vpn: false,
      is_tor: false,
      card_testing_score: 0.02
    },
    ml_prediction: {
      model_version: "fraud_v2.3",
      fraud_probability: 0.02,
      confidence: 0.95,
      decision: "approve",
      inference_time_ms: 3.1
    },
    outcome: {
      action_taken: "approved",
      reviewed_by: "system",
      false_positive: null,
      reviewed_at: new Date()
    },
    context: {
      ip_address: "82.64.52.10",
      country: "FR",
      device_type: "mobile",
      user_agent: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_4)"
    },
    created_at: new Date("2026-06-07T09:45:00Z")
  }
]);

// ─── COLLECTION : event_logs (Bucket Pattern) ────────────────
db.event_logs.insertMany([
  {
    bucket_id: "merchant_crypto_x_2026_06_12_14",
    merchant_id: "a1b2c3d4-0005-0005-0005-000000000005",
    hour: new Date("2026-06-12T14:00:00Z"),
    event_count: 3,
    events: [
      {
        event_id: "evt_001",
        event_type: "payment.failed",
        severity: "warning",
        transaction_id: "d1e2f3a4-0004-0004-0004-000000000004",
        amount_usd: 2500.00,
        latency_ms: 98,
        error_code: "fraud_blocked",
        timestamp: new Date("2026-06-12T14:32:00Z")
      },
      {
        event_id: "evt_002",
        event_type: "payment.failed",
        severity: "critical",
        transaction_id: "d1e2f3a4-0006-0006-0006-000000000006",
        amount_usd: 1800.00,
        latency_ms: 87,
        error_code: "fraud_blocked",
        timestamp: new Date("2026-06-12T14:45:00Z")
      },
      {
        event_id: "evt_003",
        event_type: "dispute.created",
        severity: "critical",
        transaction_id: "d1e2f3a4-0006-0006-0006-000000000006",
        amount_usd: 1800.00,
        latency_ms: 210,
        error_code: null,
        timestamp: new Date("2026-06-12T14:50:00Z")
      }
    ],
    metrics: {
      avg_latency_ms: 131.67,
      error_rate: 1.0,
      success_rate: 0.0
    }
  }
]);

print("Collections insérées avec succès !");
print("user_profiles : " + db.user_profiles.countDocuments());
print("fraud_events  : " + db.fraud_events.countDocuments());
print("event_logs    : " + db.event_logs.countDocuments());
