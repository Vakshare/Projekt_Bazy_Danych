SET TIME ZONE 'UTC';

-- 1. Czyszczenie starej bazy (kolejność jest ważna ze względu na klucze obce)
DROP TABLE IF EXISTS review CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS cart_items CASCADE;
DROP TABLE IF EXISTS carts CASCADE;
DROP TABLE IF EXISTS product_images CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS user_addresses CASCADE;
DROP TABLE IF EXISTS user_auth CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Usuwamy stare typy enum jeśli istnieją
DROP TYPE IF EXISTS user_role;
DROP TYPE IF EXISTS order_status;

CREATE TYPE user_role AS ENUM ('user', 'admin');
CREATE TYPE order_status AS ENUM ('pending', 'paid', 'shipped', 'delivered', 'cancelled');

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    role user_role NOT NULL DEFAULT 'user',
    username VARCHAR(255) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    phone_number VARCHAR(20), -- Przydatne dla kuriera
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL -- Soft delete
);


CREATE TABLE user_auth (
    user_id INTEGER PRIMARY KEY,
    password_hash VARCHAR(255) NOT NULL, 
    is_verified_seller BOOLEAN DEFAULT FALSE, 
    
    CONSTRAINT fk_user_auth_users
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);


CREATE TABLE user_addresses (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    city VARCHAR(255) NOT NULL,
    street VARCHAR(255) NOT NULL,
    zip_code VARCHAR(20) NOT NULL,
    building_no VARCHAR(50) NOT NULL,
    apartment_no VARCHAR(50),
    is_default BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_address_users
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);


CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    parent_id INTEGER DEFAULT NULL, 
    name VARCHAR(255) NOT NULL,
    description TEXT,

    CONSTRAINT fk_category_parent
        FOREIGN KEY(parent_id) REFERENCES categories(id) ON DELETE SET NULL
);


CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    seller_id INTEGER NOT NULL, -- Link do tabeli Users
    category_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price INTEGER NOT NULL CHECK (price >= 0), 
    weight DECIMAL(6,2),
    quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE DEFAULT NULL, -- Soft delete produktu

    CONSTRAINT fk_product_seller
        FOREIGN KEY(seller_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_product_category
        FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE RESTRICT
);

CREATE TABLE product_images (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    image_url VARCHAR(1024) NOT NULL,
    is_main BOOLEAN DEFAULT FALSE,
    sort_order INTEGER DEFAULT 0,

    CONSTRAINT fk_images_product
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);


CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    
    shipping_city VARCHAR(255) NOT NULL,
    shipping_street VARCHAR(255) NOT NULL,
    shipping_zip_code VARCHAR(20) NOT NULL,
    shipping_building_no VARCHAR(50) NOT NULL,

    total_amount INTEGER NOT NULL, 
    status order_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_orders_user
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE RESTRICT
);


CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_at_purchase INTEGER NOT NULL, 

    CONSTRAINT fk_items_order
        FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE RESTRICT
);


CREATE TABLE review (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    stars INTEGER NOT NULL CHECK (stars >= 1 AND stars <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NULL,

    CONSTRAINT fk_review_user
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_review_product
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE carts (
    user_id INTEGER PRIMARY KEY, -- Jeden koszyk na użytkownika
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_cart_user
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE cart_items (
    id SERIAL PRIMARY KEY,
    cart_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT fk_cart_items_cart
        FOREIGN KEY(cart_id) REFERENCES carts(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_items_product
        FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);
