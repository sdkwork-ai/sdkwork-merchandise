-- sdkwork:migration
-- id: 0004_merchandise_reference_indexes
-- engine: postgres
-- module: merchandise
-- purpose: Add leading supporting indexes for reference/foreign-key columns
--   and tenant-leading indexes for tenant-scoped tables without one
--   (DATABASE_SPEC.md sections 10.1 and 10.2, DB180).
-- reversible: true
-- rollback: down-migration
-- transactional: false
-- lock: share-update-exclusive (concurrent builds; does not block reads/writes)
-- lock_timeout: 5s
-- statement_timeout: 60min
--
-- Run each statement outside a transaction (CREATE INDEX CONCURRENTLY is
-- rejected inside one). An interrupted build may leave an invalid index; drop
-- that exact invalid index and rerun.

SET lock_timeout = '5s';
SET statement_timeout = '60min';

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_category_translation_category_id
    ON commerce_product_category_translation (category_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_attribute_translation_attribute_id
    ON commerce_product_attribute_translation (attribute_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_attribute_value_attribute_id
    ON commerce_product_attribute_value (attribute_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_attribute_value_translation_attri_35f454de
    ON commerce_product_attribute_value_translation (attribute_value_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_category_attribute_category_id
    ON commerce_product_category_attribute (category_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_category_attribute_source_category_id
    ON commerce_product_category_attribute (source_category_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_spu_translation_spu_id
    ON commerce_product_spu_translation (spu_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_spu_attribute_spu_id
    ON commerce_product_spu_attribute (spu_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_sku_currency_code
    ON commerce_product_sku (currency_code);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_sku_attribute_sku_id
    ON commerce_product_sku_attribute (sku_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_sku_translation_sku_id
    ON commerce_product_sku_translation (sku_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_price_list_currency_code
    ON commerce_price_list (currency_code);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_price_list_item_price_list_id
    ON commerce_price_list_item (price_list_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_price_list_item_price_list_id_currency_code
    ON commerce_price_list_item (price_list_id, currency_code);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_price_list_item_currency_code
    ON commerce_price_list_item (currency_code);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_commerce_product_brand_translation_brand_id
    ON commerce_product_brand_translation (brand_id);
