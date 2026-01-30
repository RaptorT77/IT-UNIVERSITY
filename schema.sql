-- Habilitar extensión para UUIDs
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Tabla de Clientes
CREATE TABLE IF NOT EXISTS customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(200),
    email VARCHAR(200),
    company VARCHAR(200),
    industry VARCHAR(100),
    location VARCHAR(200),
    lead_quality VARCHAR(10), -- hot, warm, cold
    created_at TIMESTAMP DEFAULT NOW()
);

-- Tabla de Conversaciones
CREATE TABLE IF NOT EXISTS conversations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    started_at TIMESTAMP DEFAULT NOW(),
    summary TEXT,
    outcome VARCHAR(50)
);

-- Tabla de Cotizaciones
CREATE TABLE IF NOT EXISTS quotes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quote_number SERIAL,
    customer_id UUID REFERENCES customers(id),
    products JSONB NOT NULL, -- Requerimiento crítico 
    total DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT NOW()
);

-- Tabla de Visitas Técnicas
CREATE TABLE IF NOT EXISTS appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    scheduled_date DATE NOT NULL,
    address TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled'
);

-- Tabla de Interacciones
CREATE TABLE IF NOT EXISTS interactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    interaction_type VARCHAR(50),
    summary TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);