-- LogoGuard MySQL schema (Phase 2-ready). Currency: PHP.

CREATE DATABASE IF NOT EXISTS logoguard CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE logoguard;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  firebase_uid VARCHAR(128) UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  name VARCHAR(255),
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE brands (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  brand_id BIGINT UNSIGNED NOT NULL,
  category_id BIGINT UNSIGNED NOT NULL,
  model_name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (brand_id) REFERENCES brands(id),
  FOREIGN KEY (category_id) REFERENCES categories(id),
  UNIQUE KEY uq_product (brand_id, category_id, model_name)
);

CREATE TABLE product_prices (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  min_price DECIMAL(10,2) NOT NULL,
  max_price DECIMAL(10,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'PHP',
  condition_label VARCHAR(50) NOT NULL DEFAULT 'new',
  source VARCHAR(255),
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id),
  CONSTRAINT chk_price_range CHECK (min_price <= max_price)
);

CREATE TABLE logo_scans (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  brand_id BIGINT UNSIGNED NULL,
  image_url TEXT,
  detected_logo VARCHAR(100),
  assessment ENUM('Potentially Original','Potentially Fake','Inconclusive') NOT NULL,
  confidence DECIMAL(5,2),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (brand_id) REFERENCES brands(id)
);

CREATE TABLE product_scans (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  brand_id BIGINT UNSIGNED NULL,
  category_id BIGINT UNSIGNED NULL,
  product_id BIGINT UNSIGNED NULL,
  image_url TEXT,
  assessment ENUM('Potentially Original','Potentially Fake','Inconclusive') NOT NULL,
  confidence DECIMAL(5,2),
  ref_min_price DECIMAL(10,2),
  ref_max_price DECIMAL(10,2),
  currency CHAR(3) NOT NULL DEFAULT 'PHP',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (brand_id) REFERENCES brands(id),
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE price_comparisons (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_scan_id BIGINT UNSIGNED NOT NULL,
  seller_price DECIMAL(10,2) NOT NULL,
  ref_min_price DECIMAL(10,2) NOT NULL,
  ref_max_price DECIMAL(10,2) NOT NULL,
  result ENUM('Below Reference','Within Reference','Above Reference') NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_scan_id) REFERENCES product_scans(id)
);

CREATE TABLE dataset_images (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  brand_id BIGINT UNSIGNED NULL,
  kind ENUM('logo','product') NOT NULL,
  label ENUM('genuine','counterfeit') NOT NULL,
  image_path TEXT NOT NULL,
  source VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (brand_id) REFERENCES brands(id)
);

CREATE TABLE ai_models (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  kind ENUM('logo_detection','logo_classification','product_detection','product_classification') NOT NULL,
  version VARCHAR(50) NOT NULL,
  artifact_path TEXT,
  metrics_json JSON,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  actor_user_id BIGINT UNSIGNED NULL,
  action VARCHAR(255) NOT NULL,
  details_json JSON,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (actor_user_id) REFERENCES users(id)
);
