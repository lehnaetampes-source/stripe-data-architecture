// ============================================================
// STRIPE BUSINESS CASE — Requêtes MongoDB 
// ============================================================


// ─── REQUÊTE 1 : Clients à haut risque de fraude ─────────────


db.fraud_events.aggregate([
  {
    $match: {
      "ml_prediction.fraud_probability": { $gt: 0.7 },
      "created_at": { $gte: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000) }
    }
  },
  {
    $group: {
      _id: "$customer_id",
      nb_evenements_fraude: { $sum: 1 },
      score_max: { $max: "$ml_prediction.fraud_probability" },
      score_moyen: { $avg: "$ml_prediction.fraud_probability" },
      pays: { $addToSet: "$context.country" },
      decisions: { $addToSet: "$ml_prediction.decision" }
    }
  },
  {
    $addFields: {
      nb_pays_differents: { $size: "$pays" }
    }
  },
  { $sort: { score_max: -1 } }
])


// ─── REQUÊTE 2 : Clients haute valeur à risque de churn ──────


db.user_profiles.aggregate([
  {
    $match: {
      "ml_scores.churn_risk": { $gt: 0.04 },
      "behavioral_features.lifetime_value_usd": { $gt: 1000 }
    }
  },
  {
    $project: {
      customer_id: 1,
      segments: 1,
      ltv_usd: "$behavioral_features.lifetime_value_usd",
      churn_risk: "$ml_scores.churn_risk",
      fraud_risk: "$ml_scores.fraud_risk",
      produits_recommandes: "$ml_scores.recommended_products",
      prochain_achat_dans_jours: "$ml_scores.next_purchase_days"
    }
  },
  { $sort: { churn_risk: -1, ltv_usd: -1 } }
])


// ─── REQUÊTE 3 : Stats fraude par pays ───────────────────────


db.fraud_events.aggregate([
  {
    $group: {
      _id: "$context.country",
      nb_incidents: { $sum: 1 },
      score_fraude_moyen: { $avg: "$ml_prediction.fraud_probability" },
      incidents_bloques: {
        $sum: {
          $cond: [{ $eq: ["$outcome.action_taken", "blocked"] }, 1, 0]
        }
      },
      utilisation_vpn: {
        $sum: { $cond: ["$risk_signals.is_vpn", 1, 0] }
      }
    }
  },
  { $sort: { score_fraude_moyen: -1 } }
])



