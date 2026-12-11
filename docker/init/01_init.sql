-- Tables Synergo
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    hfsql_id INTEGER UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    family VARCHAR(100),
    laboratory VARCHAR(255),
    barcode VARCHAR(50),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS purchases (
    id SERIAL PRIMARY KEY,
    hfsql_id BIGINT UNIQUE NOT NULL,
    purchase_date TIMESTAMP,
    supplier VARCHAR(255),
    total_amount NUMERIC(12,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS purchase_details (
    id SERIAL PRIMARY KEY,
    hfsql_id BIGINT UNIQUE NOT NULL,
    purchase_hfsql_id BIGINT NOT NULL,
    product_hfsql_id INTEGER NOT NULL,
    product_name VARCHAR(255),
    quantity INTEGER,
    purchase_price NUMERIC(10,4),
    expiry_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sales (
    id SERIAL PRIMARY KEY,
    hfsql_id BIGINT UNIQUE NOT NULL,
    sale_date TIMESTAMP NOT NULL,
    customer VARCHAR(255),
    total_amount NUMERIC(12,2),
    profit_amount NUMERIC(12,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sale_details (
    id SERIAL PRIMARY KEY,
    hfsql_id BIGINT UNIQUE NOT NULL,
    sale_hfsql_id BIGINT NOT NULL,
    product_hfsql_id INTEGER NOT NULL,
    quantity INTEGER,
    sale_price NUMERIC(10,4),
    line_profit NUMERIC(12,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    hfsql_id INTEGER UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(50),
    chifa_number VARCHAR(50),
    current_balance NUMERIC(14,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS suppliers (
    id SERIAL PRIMARY KEY,
    hfsql_id INTEGER UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(50),
    current_balance NUMERIC(14,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sync_states (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) UNIQUE NOT NULL,
    last_sync_id BIGINT DEFAULT 0,
    last_sync_date TIMESTAMP,
    total_records INTEGER DEFAULT 0,
    sync_status VARCHAR(20) DEFAULT 'pending'
);

-- Init sync states
INSERT INTO sync_states (table_name) VALUES 
('nomenclature'),('entrees'),('entrees_produits'),('sorties'),('sorties_produits'),('clients'),('fournisseurs')
ON CONFLICT DO NOTHING;

-- Index
CREATE INDEX IF NOT EXISTS idx_products_hfsql ON products(hfsql_id);
CREATE INDEX IF NOT EXISTS idx_sales_date ON sales(sale_date);
CREATE INDEX IF NOT EXISTS idx_purchases_date ON purchases(purchase_date);
