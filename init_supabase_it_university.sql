-- IT-UNIVERSITY Database Schema
-- Run this in your Supabase SQL Editor

-- 1. Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Customers Table
CREATE TABLE IF NOT EXISTS public.customers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    first_name TEXT,
    last_name TEXT,
    phone TEXT UNIQUE NOT NULL, -- Identificador principal (WhatsApp/Telegram ID)
    email TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    metadata JSONB DEFAULT '{}'::jsonb
);

-- 3. Conversations Table
CREATE TABLE IF NOT EXISTS public.conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES public.customers(id),
    channel TEXT DEFAULT 'telegram', -- 'telegram' or 'whatsapp'
    status TEXT DEFAULT 'active', -- 'active', 'closed', 'archived'
    last_message_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Interactions Table (Log of messages)
CREATE TABLE IF NOT EXISTS public.interactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID REFERENCES public.conversations(id),
    role TEXT NOT NULL, -- 'user', 'assistant', 'system'
    content TEXT,
    metadata JSONB, -- Token usage, relevance score, etc.
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Quotes Table (Cotizaciones)
CREATE TABLE IF NOT EXISTS public.quotes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES public.customers(id),
    products JSONB NOT NULL, -- Array of objects: [{sku, quantity, price}]
    total_amount NUMERIC(10, 2),
    currency TEXT DEFAULT 'MXN',
    status TEXT DEFAULT 'draft', -- 'draft', 'sent', 'accepted', 'rejected'
    valid_until TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Appointments Table (Citas)
CREATE TABLE IF NOT EXISTS public.appointments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES public.customers(id),
    scheduled_at TIMESTAMP WITH TIME ZONE NOT NULL,
    topic TEXT,
    status TEXT DEFAULT 'scheduled', -- 'scheduled', 'completed', 'cancelled'
    meeting_link TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. System Logs (Optional but recommended for tracing)
CREATE TABLE IF NOT EXISTS public.system_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    level TEXT DEFAULT 'info', -- 'info', 'warn', 'error'
    component TEXT,
    message TEXT,
    details JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_customers_phone ON public.customers(phone);
CREATE INDEX IF NOT EXISTS idx_conversations_customer_id ON public.conversations(customer_id);
CREATE INDEX IF NOT EXISTS idx_interactions_conversation_id ON public.interactions(conversation_id);

-- RLS (Row Level Security) - Optional based on your needs
-- ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
-- For now, we assume using service_role key for backend access which bypasses RLS.
