-- sdkwork:migration
-- id: 0003_catalog_organization_scope_keys
-- engine: postgres
-- module: sdkwork-merchandise
-- purpose: Make catalog business-key unique indexes owner-inclusive by adding
--   organization_id to every catalog uniqueness key (categories, attributes,
--   values, category bindings, SPUs, SKUs, SKU axes, media slots, price lists,
--   price list items, brands, and translation rows).
-- reversible: false
-- rollback: forward-fix (recreating the prior tenant-only indexes after two
--   organizations legitimately share a code would collapse their rows)
-- transactional: true
-- lock: lightweight
-- lock_timeout: 2s
-- statement_timeout: 30s

-- The baseline carries the owner-inclusive definitions; this forward migration
-- brings existing deployments to the same end state (DATABASE_SPEC section
-- 16.3/16.5, PAYMENT_SCOPE_SPEC section 3/7).

DROP INDEX IF EXISTS uk_commerce_product_category_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_category_tenant_no
    ON commerce_product_category (tenant_id, organization_id, category_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_category_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_category_translation
    ON commerce_product_category_translation (tenant_id, organization_id, category_id, locale, field_name);

DROP INDEX IF EXISTS uk_commerce_product_attribute_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_tenant_no
    ON commerce_product_attribute (tenant_id, organization_id, attribute_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_attribute_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_translation
    ON commerce_product_attribute_translation (tenant_id, organization_id, attribute_id, locale, field_name);

DROP INDEX IF EXISTS uk_commerce_product_attribute_value_tenant_attr_code;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_value_tenant_attr_code
    ON commerce_product_attribute_value (tenant_id, organization_id, attribute_id, value_code)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_attribute_value_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_attribute_value_translation
    ON commerce_product_attribute_value_translation (tenant_id, organization_id, attribute_value_id, locale, field_name);

DROP INDEX IF EXISTS uk_commerce_product_category_attribute_binding;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_category_attribute_binding
    ON commerce_product_category_attribute (tenant_id, organization_id, category_id, attribute_id)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_spu_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_spu_tenant_no
    ON commerce_product_spu (tenant_id, organization_id, spu_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_spu_tenant_barcode;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_spu_tenant_barcode
    ON commerce_product_spu (tenant_id, organization_id, barcode)
    WHERE deleted_at IS NULL AND barcode IS NOT NULL;

DROP INDEX IF EXISTS uk_commerce_product_spu_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_spu_translation
    ON commerce_product_spu_translation (tenant_id, organization_id, spu_id, locale, field_name);

DROP INDEX IF EXISTS uk_commerce_product_spu_attribute_value;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_spu_attribute_value
    ON commerce_product_spu_attribute (tenant_id, organization_id, spu_id, attribute_id)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_sku_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_tenant_no
    ON commerce_product_sku (tenant_id, organization_id, sku_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_sku_variant;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_variant
    ON commerce_product_sku (tenant_id, organization_id, spu_id, variant_signature)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_sku_tenant_barcode;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_tenant_barcode
    ON commerce_product_sku (tenant_id, organization_id, barcode)
    WHERE deleted_at IS NULL AND barcode IS NOT NULL;

DROP INDEX IF EXISTS uk_commerce_product_sku_attribute_axis;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_attribute_axis
    ON commerce_product_sku_attribute (tenant_id, organization_id, sku_id, attribute_id)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_sku_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_sku_translation
    ON commerce_product_sku_translation (tenant_id, organization_id, sku_id, locale, field_name);

DROP INDEX IF EXISTS uk_commerce_product_media_slot;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_media_slot
    ON commerce_product_media (tenant_id, organization_id, owner_type, owner_id, media_role, sort_order)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_media_main_image;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_media_main_image
    ON commerce_product_media (tenant_id, organization_id, owner_type, owner_id)
    WHERE deleted_at IS NULL AND media_role = 'main_image';

DROP INDEX IF EXISTS uk_commerce_price_list_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_price_list_tenant_no
    ON commerce_price_list (tenant_id, organization_id, price_list_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_price_list_item_tier;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_price_list_item_tier
    ON commerce_price_list_item (tenant_id, organization_id, price_list_id, sku_id, min_quantity)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_brand_tenant_no;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_brand_tenant_no
    ON commerce_product_brand (tenant_id, organization_id, brand_no)
    WHERE deleted_at IS NULL;

DROP INDEX IF EXISTS uk_commerce_product_brand_translation;
CREATE UNIQUE INDEX IF NOT EXISTS uk_commerce_product_brand_translation
    ON commerce_product_brand_translation (tenant_id, organization_id, brand_id, locale, field_name);
