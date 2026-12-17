// Runs the installed app's own code on a fresh Windows machine, without the Skool login and without a Claude sign-in:
// installs Node.js, Claude Code and the video engine the way the app does, makes a video from the template and exports it.
// usage: node windows-setup.mjs <unpacked app dir> <resources dir> <out dir>
import {_electron as electron} from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
const [APPDIR, RES, OUT] = process.argv.slice(2);
fs.mkdirSync(OUT, {recursive: true});
const T = path.join(OUT, 'profile');
const log = (...a) => { console.log(...a); fs.appendFileSync(path.join(OUT, 'log.txt'), a.join(' ') + '\n'); };
const app = await electron.launch({args: [APPDIR], env: {...process.env, STUDIO_SKOOL_OFF: '1', STUDIO_RES: RES, STUDIO_HOME: path.join(T, 'Dot on AI Studio'), STUDIO_USERDATA: path.join(T, 'userdata'), STUDIO_TEST_FRESH: '1'}});
const w = await app.firstWindow();
const errs = []; w.on('pageerror', (e) => errs.push(e.message)); w.on('console', (m) => m.type() === 'error' && errs.push(m.text()));
const call = (name, ...a) => w.evaluate(([n, args]) => window.studio.call(n, ...args), [name, a]);
const shot = (n) => w.screenshot({path: path.join(OUT, n + '.png')}).catch(() => {});
await w.waitForTimeout(6000); await shot('1-start');
const step = async (name, fn) => { const t0 = Date.now(); try { const r = await fn(); log('PASS', name, Math.round((Date.now() - t0) / 1000) + ' s', JSON.stringify(r ?? '').slice(0, 300)); return r; } catch (e) { log('FAIL', name, String(e?.message || e).slice(0, 600)); return null; } };
log('status before', JSON.stringify(await call('setup:status')).slice(0, 400));
await step('install Node.js', () => call('setup:installNode'));
await step('install Claude Code', () => call('setup:installClaude'));
await step('install video engine', () => call('setup:installEngine'));
const st = await call('setup:status');
log('status after', JSON.stringify(st).slice(0, 600));
const v = await step('create video', () => call('videos:create', {title: 'Windows test', styleId: 'clean-motion', format: '16:9', length: 15}));
await w.waitForTimeout(3000); await shot('2-after-setup');
if (v) {
  await step('open preview', () => call('preview:open', v.id));
  await step('test export', async () => {
    await call('export:start', v.id, 'draft');
    const dir = path.join(T, 'Dot on AI Studio', 'Videos');
    for (let i = 0; i < 600; i++) {
      const mp4 = fs.readdirSync(dir, {recursive: true}).filter((f) => String(f).endsWith('.mp4'));
      if (mp4.length) { const f = path.join(dir, mp4[0]); await new Promise((r) => setTimeout(r, 3000)); return {file: mp4[0], bytes: fs.statSync(f).size}; }
      await new Promise((r) => setTimeout(r, 1000));
    }
    throw new Error('no MP4 after 10 minutes');
  });
}
log('page errors', JSON.stringify(errs.slice(0, 10)));
await shot('3-end');
await app.close();
const failed = fs.readFileSync(path.join(OUT, 'log.txt'), 'utf8').includes('FAIL');
process.exit(failed ? 1 : 0);
