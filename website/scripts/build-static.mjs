import fs from "node:fs/promises";
import path from "node:path";

const root = process.cwd();
const dist = path.join(root, "dist");
const publicDir = path.join(root, "public");

const appName = "Fun Card";
const legalName = "Yilin Zhang, Zichen Li, Yuqi Wang";
const supportEmail = "tuongguongchen@gmail.com";
const effectiveDate = "2026 年 7 月 19 日";

const css = `
@font-face{font-family:MiSans;src:url("/fonts/MiSans-Regular.ttf") format("truetype");font-weight:400;font-display:swap}
@font-face{font-family:MiSans;src:url("/fonts/MiSans-Medium.ttf") format("truetype");font-weight:600;font-display:swap}
:root{--ink:#080808;--paper:#f4f3ee;--white:#fff;--lime:#ccff00;--line:rgba(8,8,8,.18);--muted:#696963}
*{box-sizing:border-box}html{background:var(--paper)}body{margin:0;background:radial-gradient(circle at 10% 16%,rgba(204,255,0,.12),transparent 26rem),var(--paper);color:var(--ink);font-family:MiSans,"PingFang SC",sans-serif;-webkit-font-smoothing:antialiased}a{color:inherit;text-decoration:none}
.home-shell,.document-shell{width:min(100%,1440px);min-height:100vh;margin:0 auto;padding:0 48px}.site-nav{min-height:88px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)}.wordmark{display:inline-flex;align-items:center;gap:12px;font-size:20px;font-weight:600}.wordmark img{border-radius:9px}.nav-links{display:flex;align-items:center;gap:32px;font-size:14px}.nav-links a{padding:12px 0;border-bottom:1px solid transparent}.nav-links a:hover{border-color:var(--ink)}
.hero{min-height:660px;display:grid;grid-template-columns:1.16fr .84fr;gap:64px;align-items:center;padding:72px 0}.eyebrow{margin:0 0 24px;color:var(--muted);font-size:12px;font-weight:600;letter-spacing:.14em;text-transform:uppercase}.hero h1{max-width:780px;margin:0;font-size:clamp(56px,7vw,108px);font-weight:600;letter-spacing:-.07em;line-height:.98}.hero-description{max-width:640px;margin:34px 0 0;color:#3d3d38;font-size:clamp(18px,1.6vw,24px);line-height:1.7}.hero-actions{display:flex;flex-wrap:wrap;gap:12px;margin-top:40px}.primary-action,.secondary-action{min-height:50px;display:inline-flex;align-items:center;justify-content:center;padding:0 22px;border:1px solid var(--ink);border-radius:999px;font-size:15px;font-weight:600}.primary-action{background:var(--ink);color:var(--white)}
.brand-stage{min-height:500px;position:relative;display:grid;place-items:center;overflow:hidden;border-radius:48px;background:var(--ink)}.brand-stage:before{content:"";position:absolute;width:300px;height:300px;top:-90px;right:-70px;border-radius:50%;background:var(--lime)}.brand-card{width:min(68%,320px);position:relative;z-index:1;overflow:hidden;border-radius:23%;box-shadow:0 30px 80px rgba(0,0,0,.42);transform:rotate(-4deg)}.brand-card img{display:block;width:100%;height:auto}.stage-note{position:absolute;right:28px;bottom:26px;left:28px;color:rgba(255,255,255,.58);font-size:10px;letter-spacing:.13em;text-align:center}
.link-grid{display:grid;grid-template-columns:1fr 1fr;gap:16px;padding:0 0 64px}.info-card{min-height:190px;display:grid;grid-template-columns:auto 1fr auto;gap:24px;align-items:start;padding:28px;border:1px solid var(--line);border-radius:28px;background:rgba(255,255,255,.42)}.accent-card{background:var(--lime)}.card-index{color:var(--muted);font-size:13px}.info-card h2{margin:0 0 12px;font-size:28px}.info-card p{margin:0;color:#3d3d38;font-size:16px;line-height:1.7}.card-arrow{font-size:24px}.site-footer{display:flex;justify-content:space-between;gap:24px;padding:28px 0 42px;border-top:1px solid var(--line);color:var(--muted);font-size:13px}
.document-shell{max-width:1000px}.document-main{padding:64px 0 96px}.document-header{margin-bottom:48px}.document-header h1{margin:10px 0 18px;font-size:clamp(42px,7vw,82px);letter-spacing:-.06em;line-height:.98}.document-summary{max-width:760px;margin:0;color:#3d3d38;font-size:20px;line-height:1.7}.document-meta{margin-top:18px;color:var(--muted);font-size:13px}.document-section{padding:30px 0;border-top:1px solid var(--line)}.document-section h2{margin:0 0 14px;font-size:26px}.document-section p{margin:0;color:#30302c;font-size:17px;line-height:1.85}.contact-list{display:grid;gap:14px;margin:16px 0 0}.contact-list div{display:grid;grid-template-columns:150px 1fr;gap:16px;padding:16px 0;border-top:1px solid rgba(8,8,8,.1)}.contact-list dt{color:var(--muted)}.contact-list dd{margin:0;font-weight:600}
@media(max-width:820px){.home-shell,.document-shell{padding:0 22px}.site-nav{min-height:74px}.nav-links{gap:16px}.hero{grid-template-columns:1fr;gap:34px;padding:46px 0;min-height:auto}.hero h1{font-size:clamp(48px,15vw,72px)}.brand-stage{min-height:360px;border-radius:34px}.link-grid{grid-template-columns:1fr}.site-footer{flex-direction:column}.contact-list div{grid-template-columns:1fr;gap:6px}}
`;

function shell({ title, description, body }) {
  return `<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${title}</title><meta name="description" content="${description}"><link rel="icon" href="/fun-cardx-icon.png"><link rel="stylesheet" href="/styles.css"></head><body>${body}</body></html>`;
}

const nav = `<nav class="site-nav" aria-label="主导航"><a class="wordmark" href="/"><img src="/fun-cardx-icon.png" width="36" height="36" alt=""><span>${appName}</span></a><div class="nav-links"><a href="/privacy/">隐私政策</a><a href="/support/">用户支持</a></div></nav>`;

const home = shell({
  title: "把每一周放进一张清晰的课程表",
  description: "Fun Card 官方信息、隐私政策与用户支持。",
  body: `<main class="home-shell">${nav}<section class="hero"><div class="hero-copy"><p class="eyebrow">本地课程表与事项管理</p><h1>把每一周放进<br>清晰的课程表。</h1><p class="hero-description">Fun Card 帮助学生按周安排课程、事项与任务。无需注册，数据保存在你的设备本地。</p><div class="hero-actions"><a class="primary-action" href="/privacy/">查看隐私政策</a><a class="secondary-action" href="/support/">获取用户支持</a></div></div><div class="brand-stage" aria-label="Fun Card 品牌图形"><div class="brand-card"><img src="/fun-cardx-icon.png" width="1024" height="1024" alt="Fun Card 图标"></div><span class="stage-note">NO ACCOUNT · LOCAL DATA · NO TRACKING</span></div></section><section class="link-grid" aria-label="网站页面"><a class="info-card" href="/privacy/"><span class="card-index">01</span><div><h2>隐私政策</h2><p>了解 Fun Card 如何在设备本地处理你的课程与事项数据。</p></div><span class="card-arrow" aria-hidden="true">↗</span></a><a class="info-card accent-card" href="/support/"><span class="card-index">02</span><div><h2>用户支持</h2><p>查看常见问题、使用说明与联系开发者的方式。</p></div><span class="card-arrow" aria-hidden="true">↗</span></a></section><footer class="site-footer"><span>${appName}</span><span>© 2026 ${legalName}</span></footer></main>`,
});

function legalPage({ title, eyebrow, summary, meta, sections }) {
  return shell({
    title: `${title} | ${appName}`,
    description: `${appName} ${title}`,
    body: `<main class="document-shell">${nav}<article class="document-main"><header class="document-header"><p class="eyebrow">${eyebrow}</p><h1>${title}</h1><p class="document-summary">${summary}</p><p class="document-meta">${meta}</p></header>${sections}</article></main>`,
  });
}

const privacy = legalPage({
  title: "隐私政策",
  eyebrow: "Privacy Policy",
  summary: "Fun Card 是一款纯本地工具。我们不要求注册账号，也不会把你的课程、事项和任务上传到开发者服务器。",
  meta: `生效日期：${effectiveDate} · 适用于 ${appName} 1.0`,
  sections: `<section class="document-section"><h2>1. 我们收集的数据</h2><p>当前版本不收集、上传、出售或与第三方共享任何个人数据，也不使用广告、分析、追踪或崩溃收集 SDK。</p></section><section class="document-section"><h2>2. 本地保存的数据</h2><p>你在 App 中创建的学期配置、课程、事项和任务仅保存在你的设备本地，用于提供课表和事项管理功能。这些内容不会传输给开发者。</p></section><section class="document-section"><h2>3. 数据删除</h2><p>你可以在 App 内删除课程、事项和任务。卸载 App 也会删除保存在其本地沙盒中的数据。删除前请确认不再需要相关内容。</p></section><section class="document-section"><h2>4. 第三方服务</h2><p>当前版本不接入第三方账号、广告平台、分析服务、云存储或开发者服务器。如后续版本引入此类能力，我们会在功能上线前更新本政策和 App Store 隐私信息。</p></section><section class="document-section"><h2>5. 儿童隐私</h2><p>本 App 不以收集任何年龄用户的个人数据为目的，也不会基于年龄建立用户档案。</p></section><section class="document-section"><h2>6. 政策更新</h2><p>如果数据处理方式发生变化，我们会更新本页面的内容和生效日期。重大变化会在适当位置向用户说明。</p></section><section class="document-section"><h2>7. 联系我们</h2><dl class="contact-list"><div><dt>版权持有者</dt><dd>${legalName}</dd></div><div><dt>联系邮箱</dt><dd>${supportEmail}</dd></div></dl></section>`,
});

const support = legalPage({
  title: "用户支持",
  eyebrow: "Support",
  summary: "在这里查看 Fun Card 的使用说明、常见问题和联系信息。",
  meta: `${appName} · iOS · 当前版本 1.0`,
  sections: `<section class="document-section"><h2>开始使用</h2><p>首次打开 App 后，先通过左上角入口设置学期第一周。完成设置后，使用右上角按钮添加课程，并为课程选择星期、节次和上课周数。</p></section><section class="document-section"><h2>切换周次</h2><p>在课表区域左右滑动即可查看上一周或下一周。顶部周数会在页面切换完成后更新。</p></section><section class="document-section"><h2>课程、事项与任务</h2><p>底部切换按钮用于在课程和事项视图之间切换。轻点课程卡片可以查看相关任务，长按课程或事项卡片可以进入编辑或删除操作。</p></section><section class="document-section"><h2>数据保存与备份</h2><p>当前版本的数据只保存在本机，不提供账号、云同步或开发者服务器备份。卸载 App 可能会删除全部本地内容，请在卸载前确认不再需要这些数据。</p></section><section class="document-section"><h2>联系支持</h2><p>如果遇到问题，请在邮件中注明设备型号、iOS 版本、App 版本、问题发生步骤，并在方便时附上截图。</p><dl class="contact-list"><div><dt>支持邮箱</dt><dd>${supportEmail}</dd></div><div><dt>版权持有者</dt><dd>${legalName}</dd></div></dl></section>`,
});

await fs.rm(dist, { recursive: true, force: true });
await fs.mkdir(path.join(dist, "privacy"), { recursive: true });
await fs.mkdir(path.join(dist, "support"), { recursive: true });
await fs.cp(publicDir, dist, { recursive: true });
await fs.writeFile(path.join(dist, "styles.css"), css.trim());
await fs.writeFile(path.join(dist, "index.html"), home);
await fs.writeFile(path.join(dist, "privacy", "index.html"), privacy);
await fs.writeFile(path.join(dist, "support", "index.html"), support);
