-- ============================================================
-- STRIPE BUSINESS CASE — Requêtes métier à faire tourner
-- ============================================================

-- ─── REQUÊTE 1 : Revenus par pays ───────────────────────────

SELECT
  c.country_name,
  c.region,
  COUNT(*)                              AS nb_transactions,
  SUM(t.amount_usd) / 100.0            AS revenus_usd,
  ROUND(AVG(t.amount_usd) / 100.0, 2)  AS panier_moyen_usd,
  SUM(CASE WHEN t.status = 'succeeded' THEN 1 ELSE 0 END) AS succes,
  SUM(CASE WHEN t.is_flagged THEN 1 ELSE 0 END)           AS fraudes_detectees
FROM transactions t
JOIN countries c ON t.country_code = c.country_code
GROUP BY c.country_name, c.region
ORDER BY revenus_usd DESC;


-- ─── REQUÊTE 2 : Top marchands par volume ───────────────────


SELECT
  m.business_name,
  m.merchant_type,
  m.risk_level,
  COUNT(*)                   AS nb_transactions,
  SUM(t.amount_usd) / 100.0  AS volume_total_usd,
  ROUND(AVG(t.fraud_score), 4) AS score_fraude_moyen
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.business_name, m.merchant_type, m.risk_level
ORDER BY volume_total_usd DESC;


-- ─── REQUÊTE 3 : Transactions suspectes (fraude) ────────────


SELECT
  t.transaction_id,
  cu.name           AS client,
  cu.country_code   AS pays_client,
  m.business_name   AS marchand,
  t.amount_usd / 100.0 AS montant_usd,
  t.fraud_score,
  t.status,
  t.ip_address,
  t.created_at
FROM transactions t
JOIN customers cu ON t.customer_id = cu.customer_id
JOIN merchants  m ON t.merchant_id = m.merchant_id
WHERE t.is_flagged = true
   OR t.fraud_score > 0.70
ORDER BY t.fraud_score DESC;


-- ─── R- ─── REQUÊTE 4 : Segmentation clients par risque ────────────


SELECT
  CASE
    WHEN cu.risk_score < 0.10 THEN '🟢 Faible risque'
    WHEN cu.risk_score < 0.40 THEN '🟡 Risque modéré'
    WHEN cu.risk_score < 0.70 THEN '🟠 Risque élevé'
    ELSE                           '🔴 Très haut risque'
  END AS segment_risque,
  COUNT(*)                      AS nb_clients,
  ROUND(AVG(cu.risk_score), 3)  AS score_moyen,
  cu.kyc_status
FROM customers cu
GROUP BY segment_risque, cu.kyc_status
ORDER BY score_moyen DESC; ────────────
-- Screenshot cette requête + résultat

SELECT
  CASE
    WHEN cu.risk_score < 0.10 THEN '🟢 Faible risque'
    WHEN cu.risk_score < 0.40 THEN '🟡 Risque modéré'
    WHEN cu.risk_score < 0.70 THEN '🟠 Risque élevé'
    ELSE                           '🔴 Très haut risque'
  END AS segment_risque,
  COUNT(*)                      AS nb_clients,
  ROUND(AVG(cu.risk_score), 3)  AS score_moyen,
  cu.kyc_status
FROM customers cu
GROUP BY segment_risque, cu.kyc_status
ORDER BY score_moyen DESC;


-- ─── REQUÊTE 5 : Taux de fraude par méthode de paiement ─────


SELECT
  pm.method_type,
  pm.provider,
  COUNT(t.transaction_id)                                  AS total_transactions,
  SUM(CASE WHEN t.is_flagged THEN 1 ELSE 0 END)           AS transactions_frauduleuses,
  ROUND(
    100.0 * SUM(CASE WHEN t.is_flagged THEN 1 ELSE 0 END)
    / NULLIF(COUNT(t.transaction_id), 0), 2
  )                                                         AS taux_fraude_pct,
  ROUND(AVG(t.fraud_score), 4)                             AS score_fraude_moyen
FROM transactions t
LEFT JOIN payment_methods pm ON t.method_id = pm.method_id
GROUP BY pm.method_type, pm.provider
ORDER BY taux_fraude_pct DESC NULLS LAST;
