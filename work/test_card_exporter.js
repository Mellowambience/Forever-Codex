// Headless-browser check of CampfireCardExporter.html: real PNG downloads, offline.
// Needs Chrome/Chromium and puppeteer-core:  npm i puppeteer-core ; CHROME=/path/to/chrome node work/test_card_exporter.js
const path = require('path');
const assert = require('assert');
let puppeteer;
try { puppeteer = require('puppeteer-core'); }
catch { puppeteer = require(path.join(process.env.PUPPETEER_DIR || '', 'node_modules/puppeteer-core')); }
const page_url = 'file://' + path.resolve(__dirname, '../outputs/ForeverBestiary/CampfireCardExporter.html');
const chrome = process.env.CHROME || '/usr/bin/google-chrome';
const card = (o = {}) => JSON.stringify({ title: 'Road to Westfall', identity: 'Amara of the Test Realm', story: 'I made my way to Westfall.', theme: 'Gothic Aether', caption: 'x https://www.curseforge.com/wow/addons/forever-codex #ForeverCodex', ...o });
(async () => {
  const browser = await puppeteer.launch({ executablePath: chrome, headless: true, args: ['--no-sandbox'] });
  const page = await browser.newPage();
  const external = [];
  await page.setRequestInterception(true);
  page.on('request', r => { if (!r.url().startsWith('file://') && !r.url().startsWith('blob:') && !r.url().startsWith('data:')) external.push(r.url()); r.continue(); });
  const errors = []; page.on('pageerror', e => errors.push(String(e)));
  async function run(json, label) {
    await page.goto(page_url);
    await page.evaluate(() => { window.__blobs = []; const orig = URL.createObjectURL; URL.createObjectURL = b => { window.__blobs.push(b); return orig.call(URL, b); }; HTMLAnchorElement.prototype.click = function () {}; });
    await page.evaluate(v => { const d = document.querySelector('#data'); d.value = v; d.dispatchEvent(new Event('input')); }, json);
    await new Promise(r => setTimeout(r, 400));
    const state = await page.evaluate(() => ({ status: document.querySelector('#status').textContent, disabled: document.querySelector('#save').disabled, hidden: document.querySelector('#card').hidden, h: document.querySelector('#card').height }));
    let png = null;
    if (!state.disabled) {
      await page.click('#save');
      for (let i = 0; i < 50 && !(await page.evaluate(() => window.__blobs.length)); i++) await new Promise(r => setTimeout(r, 100));
      png = await page.evaluate(async () => { const b = window.__blobs[0]; if (!b) return null; const u = new Uint8Array(await b.arrayBuffer()); return { type: b.type, size: u.length, sig: Array.from(u.slice(0, 8)), w: new DataView(u.buffer).getUint32(16), h: new DataView(u.buffer).getUint32(20) }; });
    }
    console.log(label, JSON.stringify({ ...state, png }));
    return { state, png };
  }
  const sig = [137, 80, 78, 71, 13, 10, 26, 10];
  let r = await run(card(), 'short');
  assert(!r.state.disabled && r.png && r.png.type === 'image/png' && r.png.sig.join() === sig.join() && r.png.w === 1200 && r.png.h === r.state.h && r.png.h >= 620, 'short card -> 1200px PNG');
  const longStory = Array.from({ length: 120 }, (_, i) => `Line ${i}: the road bent toward Westfall and the fire burned low.`).join('\n');
  r = await run(card({ story: longStory.slice(0, 8000) }), 'long');
  assert(!r.state.disabled && r.png && r.png.h > 2000 && r.png.sig.join() === sig.join(), 'long card -> tall PNG');
  r = await run(card({ title: 'Tale of 龍 and 🔥', identity: 'Zoë — Everbloom', story: 'Ünïcödé 龍の物語 🔥 survives.', theme: 'Ember and Brass' }), 'unicode');
  assert(!r.state.disabled && r.png && r.png.sig.join() === sig.join(), 'unicode card');
  r = await run(card({ theme: 'Not A Theme' }), 'unknown-theme');
  assert(!r.state.disabled, 'unknown theme falls back');
  r = await run(card({ story: 'x'.repeat(9000) }), 'oversize');
  assert(r.state.disabled && /Could not render|too tall/.test(r.state.status), 'oversize story refused');
  r = await run('{not json}', 'invalid');
  assert(r.state.disabled && /Could not render/.test(r.state.status), 'invalid JSON refused');
  r = await run('hello', 'partial');
  assert(r.state.disabled && /complete card data/.test(r.state.status), 'partial paste explained');
  assert.deepStrictEqual(external, [], 'no network requests: ' + external.join(','));
  assert.deepStrictEqual(errors, [], 'no page errors: ' + errors.join(';'));
  await browser.close();
  console.log('PASS: card exporter downloads real PNGs offline (short, long, unicode, unknown theme) and rejects oversize/invalid data');
})().catch(e => { console.error('FAIL', e.message); process.exit(1); });
