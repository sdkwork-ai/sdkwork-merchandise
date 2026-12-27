#!/usr/bin/env node
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const baseline = readFileSync(path.join(ROOT, 'database/ddl/baseline/postgres/0001_merchandise_baseline.sql'), 'utf8');
const up = readFileSync(path.join(ROOT, 'database/migrations/postgres/0005_catalog_ownership_foreign_keys.up.sql'), 'utf8');

const parentIndexes = [
  'commerce_product_category',
  'commerce_product_attribute',
  'commerce_product_attribute_value',
  'commerce_product_brand',
  'commerce_product_spu',
  'commerce_product_sku',
  'commerce_price_list',
];

for (const table of parentIndexes) {
  const name = `uk_${table}_scope_id`;
  assert.ok(up.includes(`CREATE UNIQUE INDEX IF NOT EXISTS ${name}`), `migration 0005 missing ${name}`);
  assert.ok(baseline.includes(`CREATE UNIQUE INDEX IF NOT EXISTS ${name}`), `baseline missing ${name}`);
}
assert.ok(up.includes('uk_commerce_price_list_scope_id_currency'), 'migration 0005 missing price-list currency scope index');

const foreignKeys = [
  'fk_commerce_product_category_parent',
  'fk_commerce_product_category_back_parent',
  'fk_commerce_product_category_translation_category',
  'fk_commerce_product_attribute_translation_attribute',
  'fk_commerce_product_attribute_value_attribute',
  'fk_commerce_product_attribute_value_translation_value',
  'fk_commerce_product_category_attribute_category',
  'fk_commerce_product_category_attribute_attribute',
  'fk_commerce_product_category_attribute_source',
  'fk_commerce_product_spu_category',
  'fk_commerce_product_spu_brand',
  'fk_commerce_product_spu_translation_spu',
  'fk_commerce_product_spu_attribute_spu',
  'fk_commerce_product_spu_attribute_attribute',
  'fk_commerce_product_spu_attribute_value',
  'fk_commerce_product_sku_spu',
  'fk_commerce_product_sku_attribute_sku',
  'fk_commerce_product_sku_attribute_attribute',
  'fk_commerce_product_sku_attribute_value',
  'fk_commerce_product_sku_translation_sku',
  'fk_commerce_price_list_item_list',
  'fk_commerce_price_list_item_list_currency',
  'fk_commerce_price_list_item_sku',
  'fk_commerce_product_brand_translation_brand',
];

for (const name of foreignKeys) {
  assert.ok(up.includes(`DROP CONSTRAINT IF EXISTS ${name};`), `migration 0005 missing drop for ${name}`);
  assert.ok(up.includes(`ADD CONSTRAINT ${name}`), `migration 0005 missing owner-aware add for ${name}`);
  assert.ok(up.includes(`ADD CONSTRAINT ${name}\n    FOREIGN KEY (tenant_id, organization_id,`), `${name} must include tenant and organization columns in the foreign key`);
  assert.ok(baseline.includes(`ADD CONSTRAINT ${name}\n    FOREIGN KEY (tenant_id, organization_id,`), `baseline missing owner-aware ${name}`);
}
assert.equal((up.match(/ADD CONSTRAINT fk_/g) || []).length, foreignKeys.length, 'all catalog foreign keys must be owner-aware');
assert.ok(!/FOREIGN KEY \((?!tenant_id, organization_id,)[^)]*\) REFERENCES commerce_product_/.test(up), 'no id-only catalog foreign key may remain in migration 0005');

process.stdout.write(`0005_catalog_ownership_foreign_keys.contract.test.mjs passed (${parentIndexes.length + 1} indexes, ${foreignKeys.length} foreign keys)\n`);
