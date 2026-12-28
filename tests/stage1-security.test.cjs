const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const manifest = JSON.parse(fs.readFileSync(path.join(root, 'docs/manifest.webmanifest'), 'utf8'));

test('manifesto PWA declara ícone raster de 192x192', () => {
  const icon = manifest.icons.find(x => x.src === 'icons/icon-192.png' && x.sizes === '192x192' && x.type === 'image/png');
  assert.ok(icon, 'ícone PNG 192x192 ausente no manifesto');
  const png = fs.readFileSync(path.join(root, 'docs', icon.src));
  assert.deepEqual([...png.subarray(0, 8)], [137,80,78,71,13,10,26,10], 'assinatura PNG inválida');
  assert.equal(png.readUInt32BE(16), 192, 'largura do ícone não é 192');
  assert.equal(png.readUInt32BE(20), 192, 'altura do ícone não é 192');
});

test('manifesto PWA declara ícones PNG reais de 192x192 e 512x512', () => {
  const icon = manifest.icons.find(x => x.src === 'icons/icon-512.png' && x.sizes === '512x512' && x.type === 'image/png');
  assert.ok(icon, 'ícone PNG 512x512 ausente');
  const png = fs.readFileSync(path.join(root, 'docs', icon.src));
  assert.deepEqual([...png.subarray(0, 8)], [137,80,78,71,13,10,26,10], 'assinatura PNG inválida');
  assert.equal(png.readUInt32BE(16), 512, 'largura do ícone não é 512');
  assert.equal(png.readUInt32BE(20), 512, 'altura do ícone não é 512');
  assert.ok(manifest.icons.some(x => x.src === 'icons/Gemini_Generated_Image.png' && x.sizes === '1024x1024'));
});

test('importação com estorno usa a RPC V6 para persistir movement_type', () => {
  const cards = fs.readFileSync(path.join(root, 'docs/cards.js'), 'utf8');
  assert.ok(cards.includes("items.some(r=>['payment','credit','fee'].includes(r.movement_type)"), 'estornos não acionam a RPC V6');
});
test('script versionado de provisionamento não contém e-mails pessoais', () => {
  const sql = fs.readFileSync(path.join(root, 'database/02-provision.sql'), 'utf8');
  assert.doesNotMatch(sql, /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i);
  assert.match(sql, /EMAIL_DO_USUARIO_1/);
  assert.match(sql, /EMAIL_DO_USUARIO_2/);
  assert.match(sql, /Substitua os dois marcadores/);
});

test('cópias locais de SQL e arquivos financeiros permanecem ignorados pelo Git', () => {
  const ignore = fs.readFileSync(path.join(root, '.gitignore'), 'utf8');
  for (const rule of ['*.local.sql', '*.csv', '*.db', '*.sqlite', '.env']) {
    assert.ok(ignore.split(/\r?\n/).includes(rule), 'regra ausente: ' + rule);
  }
});
