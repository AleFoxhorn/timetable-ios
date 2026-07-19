# Fun Card Website

Fun Card 的公开信息网站，包含首页、隐私政策和用户支持页面。这个目录用于迁移到 Cloudflare Pages。

## Cloudflare Pages 设置

- Root directory: `website`
- Framework preset: `None` 或 `Vite`
- Build command: `npm run build`
- Build output directory: `dist`
- Node.js version: `22.13.0` 或更高

## 页面地址

- `/`: 官网首页，可作为 Marketing URL
- `/privacy`: App Store Connect 的 Privacy Policy URL
- `/support`: App Store Connect 的 Support URL

## 本地命令

```bash
npm install
npm run build
npm test
```

当前网站不使用账号、数据库、D1、R2 或环境变量。
