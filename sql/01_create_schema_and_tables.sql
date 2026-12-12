-- =============================================================================
-- 01_create_schema_and_tables.sql
-- Retail Sales & Profitability Analysis
-- Target RDBMS: MySQL 8.0+ / 8.4 LTS (Community Edition)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS retail_sales_analytics
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE retail_sales_analytics;

DROP TABLE IF EXISTS fact_order_lines;
DROP TABLE IF EXISTS dim_geography;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_date;

CREATE TABLE dim_date (
    date_key     DATE        NOT NULL,
    year         SMALLINT    NOT NULL,
    quarter      TINYINT     NOT NULL,
    year_quarter CHAR(7)     NOT NULL,
    month_num    TINYINT     NOT NULL,
    month_name   VARCHAR(15) NOT NULL,
    month_short  CHAR(3)     NOT NULL,
    `year_month` CHAR(7)     NOT NULL,
    day_of_week  VARCHAR(12) NOT NULL,
    PRIMARY KEY (date_key),
    INDEX idx_dim_date_ym (year, month_num)
) ENGINE=InnoDB;

CREATE TABLE dim_customer (
    customer_id   VARCHAR(15) NOT NULL,
    customer_name VARCHAR(80) NOT NULL,
    segment       VARCHAR(25) NOT NULL,
    PRIMARY KEY (customer_id),
    INDEX idx_dim_customer_seg (segment)
) ENGINE=InnoDB;

CREATE TABLE dim_product (
    product_key  INT          NOT NULL,
    product_id   VARCHAR(25)  NOT NULL,
    category     VARCHAR(30)  NOT NULL,
    sub_category VARCHAR(40)  NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (product_key),
    INDEX idx_dim_product_cat (category, sub_category),
    INDEX idx_dim_product_id (product_id)
) ENGINE=InnoDB;

CREATE TABLE dim_geography (
    geo_key     INT         NOT NULL,
    country     VARCHAR(30) NOT NULL,
    region      VARCHAR(20) NOT NULL,
    state       VARCHAR(40) NOT NULL,
    city        VARCHAR(60) NOT NULL,
    postal_code VARCHAR(10) NOT NULL,
    PRIMARY KEY (geo_key),
    INDEX idx_dim_geo_reg_state (region, state)
) ENGINE=InnoDB;

CREATE TABLE fact_order_lines (
    row_id            INT           NOT NULL,
    order_id          VARCHAR(25)   NOT NULL,
    order_date        DATE          NOT NULL,
    ship_date         DATE          NOT NULL,
    ship_days         TINYINT       NOT NULL,
    ship_mode         VARCHAR(25)   NOT NULL,
    customer_id       VARCHAR(15)   NOT NULL,
    geo_key           INT           NOT NULL,
    product_key       INT           NOT NULL,
    sales             DECIMAL(12,4) NOT NULL,
    quantity          INT           NOT NULL,
    discount          DECIMAL(5,4)  NOT NULL,
    discount_band     VARCHAR(25)   NOT NULL,
    profit            DECIMAL(12,4) NOT NULL,
    implied_cost      DECIMAL(12,4) NOT NULL,
    profit_margin_pct DECIMAL(8,2)  NOT NULL,
    is_loss_making    TINYINT(1)    NOT NULL,
    PRIMARY KEY (row_id),
    INDEX idx_fact_order_id   (order_id),
    INDEX idx_fact_order_date (order_date),
    INDEX idx_fact_customer   (customer_id),
    INDEX idx_fact_geo        (geo_key),
    INDEX idx_fact_product    (product_key),
    INDEX idx_fact_disc_band  (discount_band),
    CONSTRAINT fk_fact_order_date FOREIGN KEY (order_date)  REFERENCES dim_date (date_key),
    CONSTRAINT fk_fact_ship_date  FOREIGN KEY (ship_date)   REFERENCES dim_date (date_key),
    CONSTRAINT fk_fact_customer   FOREIGN KEY (customer_id) REFERENCES dim_customer (customer_id),
    CONSTRAINT fk_fact_geo        FOREIGN KEY (geo_key)     REFERENCES dim_geography (geo_key),
    CONSTRAINT fk_fact_product    FOREIGN KEY (product_key) REFERENCES dim_product (product_key),
    CONSTRAINT chk_fact_valid     CHECK (quantity > 0 AND sales >= 0 AND discount BETWEEN 0 AND 1 AND ship_days >= 0)
) ENGINE=InnoDB;
