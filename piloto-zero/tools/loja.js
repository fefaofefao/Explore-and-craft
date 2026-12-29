// Monta a arte da página da loja: node tools/loja.js <pasta das fotos de "telas.tscn vitrine_loja">  ->  loja/
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path');
const R = path.join(__dirname, '..'), src = path.resolve(process.argv[2]); const b64 = (f, t) => `data:${t};base64,` + fs.readFileSync(f).toString('base64');
const F = ['grande', 'forte'].map(n => `@font-face{font-family:${n};src:url(${b64(`${R}/assets/fonts/${n}.woff2`, 'font/woff2')})}`).join('');
const T = [['corrida_campo', 'O carro acelera.', 'Você decide!', '#3f8fe0', '#1c4fb8'], ['cartas', 'Escolha cartas', 'e vire a corrida', '#ff5f9a', '#b8286a'], ['corrida_vulcao', '12 pistas,', '12 regras', '#ff7a24', '#b8301a'], ['garagem', 'Junte, funda', 'e reforce peças', '#8a5cff', '#4a22c8'],
  ['corrida_lua', 'Do bairro', 'até a Lua', '#39348a', '#120e36'], ['pilotos', '14 pilotos', 'com habilidades', '#17b8a8', '#0b6a6a'], ['corrida_porto', 'Rivais que', 'lembram de você', '#ffb51f', '#e0721a'], ['carreira', 'Suba 25 degraus', 'até o Mestre', '#ff4b6b', '#a81f4a']];
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  for (const [i, [f, a, c, c1, c2]] of T.entries()) {
    await p.setContent(`<style>${F}body{margin:0;width:1080px;height:1920px;overflow:hidden;background:radial-gradient(circle,#fff2 22%,transparent 24%) 0 0/34px 34px,linear-gradient(${c1},${c2});font-family:grande;text-align:center}
      h1{margin:52px 0 0;font-size:98px;line-height:1.02;color:#fff6e6;-webkit-text-stroke:22px #1a0f2e;paint-order:stroke fill;font-weight:400}h1 b{color:#c8ff2e;font-weight:400}
      img{margin-top:44px;width:830px;border:12px solid #1a0f2e;border-radius:52px;box-shadow:16px 18px 0 #1a0f2e}</style><h1>${a}<br><b>${c}</b></h1><img src="${b64(`${src}/${f}.png`, 'image/png')}">`);
    await p.evaluate(() => document.fonts.ready); await p.screenshot({ path: `${R}/loja/capturas/${i + 1}_${f.replace('corrida_', '')}.png` });
  }
  await p.setViewportSize({ width: 1024, height: 500 });
  await p.setContent(`<style>${F}body{margin:0;width:1024px;height:500px;overflow:hidden;background:url(${b64(`${R}/assets/capas/copa_relampago.webp`, 'image/webp')}) center/cover;font-family:grande}
    div{position:absolute;left:44px;top:88px;font-size:128px;line-height:.92;color:#fff6e6;-webkit-text-stroke:26px #1a0f2e;paint-order:stroke fill;transform:rotate(-4deg)}div b{color:#c8ff2e;font-weight:400}p{position:absolute;left:52px;bottom:42px;margin:0;font:34px forte;color:#1a0f2e;background:#ffc21a;border:6px solid #1a0f2e;border-radius:14px;padding:6px 20px}</style><div>PILOTO<br><b>ZERO</b></div><p>O carro acelera. Você decide.</p>`);
  await p.evaluate(() => document.fonts.ready); await p.screenshot({ path: `${R}/loja/destaque_1024x500.png` }); await b.close();
})();
