-- ============================================================
-- STRIPE BUSINESS CASE — OLTP PostgreSQL Schema
-- À coller dans Supabase SQL Editor
-- ============================================================

-- 1. TABLE COUNTRIES (référence)
CREATE TABLE IF NOT EXISTS countries (
  country_code   CHAR(2) PRIMARY KEY,
  country_name   VARCHAR(100) NOT NULL,
  region         VARCHAR(50),
  gdpr_scope     BOOLEAN DEFAULT false,
  ccpa_scope     BOOLEAN DEFAULT false
);

-- 2. TABLE CUSTOMERS
CREATE TABLE IF NOT EXISTS customers (
  customer_id    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email          VARCHAR(255) UNIQUE NOT NULL,
  name           VARCHAR(255) NOT NULL,
  country_code   CHAR(2) NOT NULL REFERENCES countries(country_code),
  kyc_status     VARCHAR(20) CHECK (kyc_status IN ('pending','verified','rejected')) DEFAULT 'pending',
  risk_score     DECIMAL(5,2) DEFAULT 0.0,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at     TIMESTAMPTZ  -- soft delete GDPR
);

-- 3. TABLE MERCHANTS
CREATE TABLE IF NOT EXISTS merchants (
  merchant_id    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name  VARCHAR(255) NOT NULL,
  merchant_type  VARCHAR(50) NOT NULL,
  country_code   CHAR(2) NOT NULL REFERENCES countries(country_code),
  mcc_code       CHAR(4),
  risk_level     VARCHAR(20) DEFAULT 'standard',
  stripe_account VARCHAR(50) UNIQUE NOT NULL,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. TABLE PAYMENT_METHODS
CREATE TABLE IF NOT EXISTS payment_methods (
  method_id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id    UUID NOT NULL REFERENCES customers(customer_id),
  method_type    VARCHAR(30) NOT NULL,
  provider       VARCHAR(30),
  last_four      CHAR(4),
  token_vault    VARCHAR(100) NOT NULL,
  is_default     BOOLEAN DEFAULT false,
  expires_at     DATE,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. TABLE TRANSACTIONS (table centrale)
CREATE TABLE IF NOT EXISTS transactions (
  transaction_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  merchant_id     UUID NOT NULL REFERENCES merchants(merchant_id),
  customer_id     UUID NOT NULL REFERENCES customers(customer_id),
  method_id       UUID REFERENCES payment_methods(method_id),
  amount          BIGINT NOT NULL,           -- en centimes
  currency        CHAR(3) NOT NULL,
  amount_usd      BIGINT,
  fx_rate         DECIMAL(12,6),
  status          VARCHAR(20) NOT NULL CHECK (status IN (
                    'pending','processing','succeeded','failed','refunded','disputed','chargeback'
                  )),
  device_type     VARCHAR(20),
  ip_address      INET,
  country_code    CHAR(2) REFERENCES countries(country_code),
  fraud_score     DECIMAL(5,4) DEFAULT 0.0,
  is_flagged      BOOLEAN DEFAULT false,
  metadata        JSONB,
  idempotency_key VARCHAR(255) UNIQUE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at    TIMESTAMPTZ,
  CONSTRAINT positive_amount CHECK (amount > 0)
);

-- 6. TABLE REFUNDS
CREATE TABLE IF NOT EXISTS refunds (
  refund_id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID NOT NULL REFERENCES transactions(transaction_id),
  amount         BIGINT NOT NULL,
  reason         VARCHAR(100),
  status         VARCHAR(20) CHECK (status IN ('pending','succeeded','failed')),
  initiated_by   VARCHAR(20) CHECK (initiated_by IN ('customer','merchant','stripe')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. TABLE DISPUTES
CREATE TABLE IF NOT EXISTS disputes (
  dispute_id     UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID NOT NULL REFERENCES transactions(transaction_id),
  amount         BIGINT NOT NULL,
  reason_code    VARCHAR(50) NOT NULL,
  status         VARCHAR(30) CHECK (status IN (
                   'warning_needs_response','warning_under_review',
                   'charge_refunded','won','lost'
                 )),
  evidence_due   TIMESTAMPTZ,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- INDEX POUR LES PERFORMANCES
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_txn_merchant    ON transactions(merchant_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_txn_customer    ON transactions(customer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_txn_status      ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_txn_fraud       ON transactions(fraud_score) WHERE is_flagged = true;
CREATE INDEX IF NOT EXISTS idx_txn_created     ON transactions USING BRIN(created_at);

-- ============================================================
-- MESSAGE DE CONFIRMATION
-- ============================================================
SELECT 'Tables créées avec succès !' AS message;
