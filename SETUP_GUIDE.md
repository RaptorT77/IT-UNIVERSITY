# Setup Guide

## 1. Database Schema (Supabase)

The orchestrator relies on two tables in Supabase for customer tracking and conversation history. Run the following SQL in your Supabase SQL Editor:

```sql
-- 1. Customers Table (Identity)
create table public.customers (
    id uuid not null default gen_random_uuid(),
    created_at timestamp with time zone not null default now(),
    phone text not null, -- Maps to Telegram User ID
    name text null,
    metadata jsonb null,
    constraint customers_pkey primary key (id),
    constraint customers_phone_key unique (phone)
);

-- 2. Interactions Table (Memory)
create table public.interactions (
    id uuid not null default gen_random_uuid(),
    created_at timestamp with time zone not null default now(),
    customer_id uuid not null,
    interaction_type text not null, -- 'user_message' or 'ai_response'
    summary text not null, -- The actual message content
    metadata jsonb null,
    constraint interactions_pkey primary key (id),
    constraint interactions_customer_id_fkey foreign key (customer_id) references customers (id) on delete cascade
);

-- Indexes for performance
create index idx_interactions_customer on public.interactions (customer_id);
create index idx_customers_phone on public.customers (phone);
```

## 2. Vector Database Collection (Qdrant)

The Sync Manager expects a collection named `it-university_catalog_v1`.

### Configuration
*   **Name**: `it-university_catalog_v1`
*   **Vector Size**: 1536 (OpenAI `text-embedding-3-small` dimensions)
*   **Distance**: Cosine

### Payload Schema
The ETL process populates the following fields in the vector payload:

```json
{
  "sku": "String (Unique Identifier)",
  "nombre": "String (Product Name)",
  "categoria": "String",
  "descripcion": "String",
  "precio_lista": "Number",
  "rendimiento": "String",
  "productos_auxiliares": "String or JSON Array",
  "batch_id": "Integer (Timestamp for Sync)"
}
```

> **Note**: You must create an index on `batch_id` in Qdrant to optimize the cleanup (delete) queries.
