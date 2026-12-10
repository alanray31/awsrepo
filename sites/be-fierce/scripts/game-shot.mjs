import { chromium } from '@playwright/test';
const [w='1280',h='720',out='/tmp/shots/game.png', act='play'] = process.argv.slice(2);
const b = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'] });
const p = await b.newPage({ viewport: { width: +w, height: +h } });
const errs=[]; p.on('pageerror', e=>errs.push(String(e))); p.on('console', m=>{ if(m.type()==='error') errs.push(m.text()); });
await p.goto('http://localhost:4173/fierce-polly/?test=1&seed=42', { waitUntil: 'networkidle' });
await p.waitForSelector('[data-act="play"]:not([disabled])', { timeout: 20000 });
if (act === 'start') { await p.waitForTimeout(800); await p.screenshot({ path: out }); }
else {
  await p.click('[data-act="play"]');
  await p.keyboard.down('KeyW');
  for (let i=0;i<6;i++){ await p.waitForTimeout(450); await p.keyboard.press('Space'); }
  await p.waitForTimeout(300);
  await p.screenshot({ path: out });
  await p.keyboard.up('KeyW');
}
console.log(JSON.stringify({ errs, dbg: await p.evaluate(() => window.__polly?.debug()) }));
await b.close();
