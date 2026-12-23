const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const sqlTest = fs.readFileSync(path.join(root, 'database/07-test-credit-cards.sql'), 'utf8');
const migration = fs.readFileSync(path.join(root, 'database/08-banks-and-cards.sql'), 'utf8');
const status = fs.readFileSync(path.join(root, 'database/STATUS-MIGRACOES.md'), 'utf8');

test('teste de cartões usa o ID UUID exigido pela migração 08', () => {
  assert.match(migration, /fin_save_card_statement\(p_workspace uuid,p_card_id uuid,p_due date,p_total bigint/);
  assert.match(sqlTest, /fin_save_card_statement\(wa,v_card,d,13000::bigint,h,items,null::uuid\)/);
  assert.doesNotMatch(sqlTest, /fin_save_card_statement\(wa,n,/);
});

test('documentação coloca a migração 08 antes do teste 07', () => {
  const migrationRow = status.indexOf('`08-banks-and-cards.sql`');
  const testRow = status.indexOf('`07-test-credit-cards.sql`');
  assert.ok(migrationRow >= 0 && testRow > migrationRow, 'ordem incorreta na documentação');
});
