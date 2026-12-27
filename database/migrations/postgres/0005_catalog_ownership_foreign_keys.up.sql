-- sdkwork:migration
-- id: 0005_catalog_ownership_foreign_keys
-- engine: postgres
-- module: merchandise
-- purpose: Make catalog child-to-parent foreign keys owner-aware by including
--   tenant_id and organization_id alongside the referenced parent id, and add
--   the parent owner-inclusive id unique indexes those constraints require
--   (PAYMENT_SCOPE_SPEC.md section 3, DATABASE_SPEC.md section 16.3).
-- reversible: false
-- rollback: forward-fix (reverting would re-introduce cross-owner parent
--   references; the owner-inclusive foreign keys are integrity evidence)
-- transactional: true
-- lock: explicit
-- lock_timeout: 5s
-- statement_timeout: 60s

BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_category_scope_id
    ON commerce_product_category (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_scope_id
    ON commerce_product_attribute (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_value_scope_id
    ON commerce_product_attribute_value (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_brand_scope_id
    ON commerce_product_brand (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_spu_scope_id
    ON commerce_product_spu (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_scope_id
    ON commerce_product_sku (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_price_list_scope_id
    ON commerce_price_list (tenant_id, organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_price_list_scope_id_currency
    ON commerce_price_list (tenant_id, organization_id, id, currency_code);

ALTER TABLE commerce_product_category DROP CONSTRAINT IF EXISTS fk_commerce_product_category_parent;
ALTER TABLE commerce_product_category
    ADD CONSTRAINT fk_commerce_product_category_parent
    FOREIGN KEY (tenant_id, organization_id, parent_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id);

ALTER TABLE commerce_product_category DROP CONSTRAINT IF EXISTS fk_commerce_product_category_back_parent;
ALTER TABLE commerce_product_category
    ADD CONSTRAINT fk_commerce_product_category_back_parent
    FOREIGN KEY (tenant_id, organization_id, back_parent_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id);

ALTER TABLE commerce_product_category_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_category_translation_category;
ALTER TABLE commerce_product_category_translation
    ADD CONSTRAINT fk_commerce_product_category_translation_category
    FOREIGN KEY (tenant_id, organization_id, category_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_attribute_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_attribute_translation_attribute;
ALTER TABLE commerce_product_attribute_translation
    ADD CONSTRAINT fk_commerce_product_attribute_translation_attribute
    FOREIGN KEY (tenant_id, organization_id, attribute_id)
    REFERENCES commerce_product_attribute (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_attribute_value DROP CONSTRAINT IF EXISTS fk_commerce_product_attribute_value_attribute;
ALTER TABLE commerce_product_attribute_value
    ADD CONSTRAINT fk_commerce_product_attribute_value_attribute
    FOREIGN KEY (tenant_id, organization_id, attribute_id)
    REFERENCES commerce_product_attribute (tenant_id, organization_id, id);

ALTER TABLE commerce_product_attribute_value_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_attribute_value_translation_value;
ALTER TABLE commerce_product_attribute_value_translation
    ADD CONSTRAINT fk_commerce_product_attribute_value_translation_value
    FOREIGN KEY (tenant_id, organization_id, attribute_value_id)
    REFERENCES commerce_product_attribute_value (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_category_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_category_attribute_category;
ALTER TABLE commerce_product_category_attribute
    ADD CONSTRAINT fk_commerce_product_category_attribute_category
    FOREIGN KEY (tenant_id, organization_id, category_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_category_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_category_attribute_attribute;
ALTER TABLE commerce_product_category_attribute
    ADD CONSTRAINT fk_commerce_product_category_attribute_attribute
    FOREIGN KEY (tenant_id, organization_id, attribute_id)
    REFERENCES commerce_product_attribute (tenant_id, organization_id, id);

ALTER TABLE commerce_product_category_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_category_attribute_source;
ALTER TABLE commerce_product_category_attribute
    ADD CONSTRAINT fk_commerce_product_category_attribute_source
    FOREIGN KEY (tenant_id, organization_id, source_category_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id);

ALTER TABLE commerce_product_spu DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_category;
ALTER TABLE commerce_product_spu
    ADD CONSTRAINT fk_commerce_product_spu_category
    FOREIGN KEY (tenant_id, organization_id, category_id)
    REFERENCES commerce_product_category (tenant_id, organization_id, id);

ALTER TABLE commerce_product_spu DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_brand;
ALTER TABLE commerce_product_spu
    ADD CONSTRAINT fk_commerce_product_spu_brand
    FOREIGN KEY (tenant_id, organization_id, brand_id)
    REFERENCES commerce_product_brand (tenant_id, organization_id, id);

ALTER TABLE commerce_product_spu_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_translation_spu;
ALTER TABLE commerce_product_spu_translation
    ADD CONSTRAINT fk_commerce_product_spu_translation_spu
    FOREIGN KEY (tenant_id, organization_id, spu_id)
    REFERENCES commerce_product_spu (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_spu_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_attribute_spu;
ALTER TABLE commerce_product_spu_attribute
    ADD CONSTRAINT fk_commerce_product_spu_attribute_spu
    FOREIGN KEY (tenant_id, organization_id, spu_id)
    REFERENCES commerce_product_spu (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_spu_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_attribute_attribute;
ALTER TABLE commerce_product_spu_attribute
    ADD CONSTRAINT fk_commerce_product_spu_attribute_attribute
    FOREIGN KEY (tenant_id, organization_id, attribute_id)
    REFERENCES commerce_product_attribute (tenant_id, organization_id, id);

ALTER TABLE commerce_product_spu_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_spu_attribute_value;
ALTER TABLE commerce_product_spu_attribute
    ADD CONSTRAINT fk_commerce_product_spu_attribute_value
    FOREIGN KEY (tenant_id, organization_id, attribute_value_id)
    REFERENCES commerce_product_attribute_value (tenant_id, organization_id, id);

ALTER TABLE commerce_product_sku DROP CONSTRAINT IF EXISTS fk_commerce_product_sku_spu;
ALTER TABLE commerce_product_sku
    ADD CONSTRAINT fk_commerce_product_sku_spu
    FOREIGN KEY (tenant_id, organization_id, spu_id)
    REFERENCES commerce_product_spu (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_sku_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_sku_attribute_sku;
ALTER TABLE commerce_product_sku_attribute
    ADD CONSTRAINT fk_commerce_product_sku_attribute_sku
    FOREIGN KEY (tenant_id, organization_id, sku_id)
    REFERENCES commerce_product_sku (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_sku_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_sku_attribute_attribute;
ALTER TABLE commerce_product_sku_attribute
    ADD CONSTRAINT fk_commerce_product_sku_attribute_attribute
    FOREIGN KEY (tenant_id, organization_id, attribute_id)
    REFERENCES commerce_product_attribute (tenant_id, organization_id, id);

ALTER TABLE commerce_product_sku_attribute DROP CONSTRAINT IF EXISTS fk_commerce_product_sku_attribute_value;
ALTER TABLE commerce_product_sku_attribute
    ADD CONSTRAINT fk_commerce_product_sku_attribute_value
    FOREIGN KEY (tenant_id, organization_id, attribute_value_id)
    REFERENCES commerce_product_attribute_value (tenant_id, organization_id, id);

ALTER TABLE commerce_product_sku_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_sku_translation_sku;
ALTER TABLE commerce_product_sku_translation
    ADD CONSTRAINT fk_commerce_product_sku_translation_sku
    FOREIGN KEY (tenant_id, organization_id, sku_id)
    REFERENCES commerce_product_sku (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_price_list_item DROP CONSTRAINT IF EXISTS fk_commerce_price_list_item_list;
ALTER TABLE commerce_price_list_item
    ADD CONSTRAINT fk_commerce_price_list_item_list
    FOREIGN KEY (tenant_id, organization_id, price_list_id)
    REFERENCES commerce_price_list (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_price_list_item DROP CONSTRAINT IF EXISTS fk_commerce_price_list_item_list_currency;
ALTER TABLE commerce_price_list_item
    ADD CONSTRAINT fk_commerce_price_list_item_list_currency
    FOREIGN KEY (tenant_id, organization_id, price_list_id, currency_code)
    REFERENCES commerce_price_list (tenant_id, organization_id, id, currency_code);

ALTER TABLE commerce_price_list_item DROP CONSTRAINT IF EXISTS fk_commerce_price_list_item_sku;
ALTER TABLE commerce_price_list_item
    ADD CONSTRAINT fk_commerce_price_list_item_sku
    FOREIGN KEY (tenant_id, organization_id, sku_id)
    REFERENCES commerce_product_sku (tenant_id, organization_id, id) ON DELETE CASCADE;

ALTER TABLE commerce_product_brand_translation DROP CONSTRAINT IF EXISTS fk_commerce_product_brand_translation_brand;
ALTER TABLE commerce_product_brand_translation
    ADD CONSTRAINT fk_commerce_product_brand_translation_brand
    FOREIGN KEY (tenant_id, organization_id, brand_id)
    REFERENCES commerce_product_brand (tenant_id, organization_id, id) ON DELETE CASCADE;

COMMIT;
