-- sdkwork:migration
-- id: 0004_merchandise_reference_indexes
-- engine: postgres
-- module: merchandise
-- purpose: Revert the reference/tenant supporting indexes.
-- reversible: true
-- rollback: down-migration
-- transactional: false
-- lock: share-update-exclusive (DROP INDEX CONCURRENTLY does not block reads/writes)
-- lock_timeout: 5s
-- statement_timeout: 60min

SET lock_timeout = '5s';
SET statement_timeout = '60min';

DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_category_translation_category_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_attribute_translation_attribute_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_attribute_value_attribute_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_attribute_value_translation_attri_35f454de;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_category_attribute_category_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_category_attribute_source_category_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_spu_translation_spu_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_spu_attribute_spu_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_sku_currency_code;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_sku_attribute_sku_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_sku_translation_sku_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_price_list_currency_code;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_price_list_item_price_list_id;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_price_list_item_price_list_id_currency_code;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_price_list_item_currency_code;
DROP INDEX CONCURRENTLY IF EXISTS idx_commerce_product_brand_translation_brand_id;
