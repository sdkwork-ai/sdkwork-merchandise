#!/usr/bin/env node
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const baseline = readFileSync(path.join(ROOT, 'database/ddl/baseline/postgres/0001_merchandise_baseline.sql'), 'utf8');
const up = readFileSync(path.join(ROOT, 'database/migrations/postgres/0004_merchandise_reference_indexes.up.sql'), 'utf8');
const down = readFileSync(path.join(ROOT, 'database/migrations/postgres/0004_merchandise_reference_indexes.down.sql'), 'utf8');
const expected = ["idx_commerce_product_category_translation_category_id","idx_commerce_product_attribute_translation_attribute_id","idx_commerce_product_attribute_value_attribute_id","idx_commerce_product_attribute_value_translation_attri_35f454de","idx_commerce_product_category_attribute_category_id","idx_commerce_product_category_attribute_source_category_id","idx_commerce_product_spu_translation_spu_id","idx_commerce_product_spu_attribute_spu_id","idx_commerce_product_sku_currency_code","idx_commerce_product_sku_attribute_sku_id","idx_commerce_product_sku_translation_sku_id","idx_commerce_price_list_currency_code","idx_commerce_price_list_item_price_list_id","idx_commerce_price_list_item_price_list_id_currency_code","idx_commerce_price_list_item_currency_code","idx_commerce_product_brand_translation_brand_id"];
for (const name of expected) {
  assert.ok(name.length <= 63, `index name too long: ${name}`);
  assert.ok(baseline.includes(`CREATE INDEX IF NOT EXISTS ${name}`), `baseline missing ${name}`);
  assert.ok(up.includes(`CREATE INDEX CONCURRENTLY IF NOT EXISTS ${name}`), `up missing ${name}`);
  assert.ok(down.includes(`DROP INDEX CONCURRENTLY IF EXISTS ${name}`), `down missing ${name}`);
}
process.stdout.write('0004_merchandise_reference_indexes-indexes.contract.test.mjs passed (' + expected.length + ' indexes)\n');
