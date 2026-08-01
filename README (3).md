# 🏦 Stripe — Data Architecture & Engineering Pipeline

> **Jedha Bootcamp 2026 — Certification Data Engineer**  
> Business Case : Lead Data Science — From SQL to NoSQL

---

## 📋 Contexte

Stripe traite des **milliards de transactions** par an pour des millions de marchands dans le monde. Ce projet conçoit et déploie une architecture de données complète intégrant :

- **OLTP** (PostgreSQL) — Traitement transactionnel haute fréquence
- **OLAP** (Snowflake) — Analytique avancée en schéma étoile  
- **NoSQL** (MongoDB Atlas) — Données non structurées & ML
- **Pipeline temps réel** (Kafka + Debezium CDC)
- **ML** — Détection de fraude en < 10ms

---

## 🏗️ Architecture

```
Sources (APIs, SDKs, Logs)
         │
         ▼
  Apache Kafka ◄── Debezium CDC ◄── PostgreSQL OLTP
         │
         ├──► MongoDB Atlas (NoSQL + ML Features)
         │         └──► Modèle Fraude (GBM, < 10ms)
         │
         └──► Snowflake OLAP (Star Schema)
                   └──► Airflow DAG (toutes les heures)
```

---

## 📁 Structure du projet

```
stripe-data-architecture/
│
├── supabase/                    # PostgreSQL OLTP
│   ├── 01_create_tables.sql     # Schéma normalisé 3NF (7 tables)
│   ├── 02_insert_data.sql       # Données de démonstration
│   └── 03_queries_business.sql  # 5 requêtes métier
│
├── mongodb/                     # NoSQL MongoDB Atlas
│   ├── 01_insert_collections.js # 3 collections + documents
│   └── 02_queries.js            # Aggregation pipelines
│
├── stripe_pipeline.py           # Pipeline Python simulé
│                                # OLTP → Kafka CDC → ML → MongoDB
└── README.md
```

---

## 🚀 Démarrage rapide

### 1. Pipeline Python (aucune installation requise)

```bash
python stripe_pipeline.py
```

Exemple de sortie :
```
🟢 Txn #01 | Pays: FR | Montant: $127.50 | Score fraude: 0.0200 | Décision: APPROVE
🟡 Txn #05 | Pays: SG | Montant: $890.00 | Score fraude: 0.7500 | Décision: REVIEW
🔴 Txn #09 | Pays: MT | Montant: $2500.00| Score fraude: 0.9500 | Décision: BLOCK
```

### 2. PostgreSQL sur Supabase

1. Créer un compte sur [supabase.com](https://supabase.com) (gratuit)
2. Ouvrir le **SQL Editor**
3. Coller et exécuter `supabase/01_create_tables.sql`
4. Coller et exécuter `supabase/02_insert_data.sql`
5. Coller et exécuter `supabase/03_queries_business.sql`

### 3. MongoDB Atlas

1. Créer un compte sur [mongodb.com/atlas](https://cloud.mongodb.com) (gratuit)
2. Créer un cluster **M0 gratuit**
3. Ouvrir **Collections** > créer `stripe_db`
4. Dans le shell Mongo, coller `mongodb/01_insert_collections.js`
5. Explorer les requêtes dans `mongodb/02_queries.js`

---

## 🗄️ Modèle OLTP — PostgreSQL

Schéma normalisé **3NF** avec 7 tables :

| Table | Description |
|-------|-------------|
| `customers` | Clients avec KYC et score de risque |
| `merchants` | Marchands avec catégorie MCC |
| `payment_methods` | Méthodes tokenisées (PCI-DSS) |
| `transactions` | Table centrale — tous les paiements |
| `refunds` | Remboursements liés aux transactions |
| `disputes` | Litiges et chargebacks |
| `countries` | Table de référence géographique |

**Garanties ACID** : PostgreSQL avec isolation SERIALIZABLE pour les opérations critiques.

---

## 📊 Modèle OLAP — Snowflake Star Schema

```
        dim_date ─────────────────────────────┐
                                              │
dim_merchant ──────── fact_transactions ──────┤
                            │                 │
        dim_customer ────────┘                │
                                              │
        dim_geography ────────────────────────┘
```

**Optimisations** : Clustering sur `(date_sk, merchant_sk)`, Dynamic Tables refresh 1h, Result Cache 24h, SCD Type 2 pour marchands et clients.

---

## 🍃 Modèle NoSQL — MongoDB Atlas

| Collection | Pattern | Utilisation |
|-----------|---------|-------------|
| `user_profiles` | Subset Pattern | Profils enrichis + scores ML |
| `fraud_events` | Referencing | Événements de fraude + décisions |
| `event_logs` | Bucket Pattern | Logs groupés par heure |
| `ml_features` | Feature Store | Features pour entraînement ML |

---

## 🔄 Pipeline de données

### Streaming temps réel (< 500ms)
```
PostgreSQL WAL → Debezium → Kafka → Consumer Python → MongoDB + Redis
```

### Batch processing (toutes les heures)
```
PostgreSQL → Airflow DAG → S3 Staging → Snowflake MERGE → Dynamic Tables Refresh
```

---

## 🤖 Machine Learning — Détection de fraude

**Features utilisées** :
- Vélocité (1h, 24h, 7 jours)
- Score de réputation IP
- Distance géographique
- Comportement historique client

**Seuils de décision** :
| Score | Action |
|-------|--------|
| > 0.90 | 🔴 Blocage automatique |
| 0.70 – 0.90 | 🟡 Revue manuelle |
| < 0.70 | 🟢 Approbation |

**SLA** : < 10ms pour l'inférence en production (FastAPI + Redis cache).

---

## 🔒 Sécurité & Conformité

- **Chiffrement** : AES-256 au repos, TLS 1.3 en transit
- **PCI-DSS Level 1** : PAN jamais stocké, tokenisation vault
- **GDPR** : Soft delete, TTL 90 jours MongoDB, export API automatique
- **RBAC** : Row Level Security PostgreSQL par marchand
- **Audit** : Logs immuables archivés 7 ans

---

## 📈 KPIs cibles

| Métrique | Cible |
|----------|-------|
| Latence OLTP p99 | < 5ms |
| Inférence ML fraude | < 10ms |
| AUC-ROC modèle | > 98% |
| Disponibilité OLTP | 99.99% |
| Time-to-insight OLAP | < 5 min |
| Conformité GDPR | 100% automatisée |

---

## 🛠️ Stack technique

`PostgreSQL 16` · `Snowflake` · `MongoDB Atlas` · `Apache Kafka` · `Apache Airflow` · `Debezium` · `Redis` · `MLflow` · `FastAPI` · `Python 3.11`

---

*Jedha Bootcamp — Certification Data Engineer — 2026*
