import Image from "next/image";
import Link from "next/link";
import { legalName } from "./site-content";

export default function Home() {
  return (
    <main className="home-shell">
      <nav className="site-nav" aria-label="主导航">
        <Link className="wordmark" href="/">
          <Image
            src="/fun-cardx-icon.png"
            width={36}
            height={36}
            alt=""
            priority
            unoptimized
          />
          <span>Fun Card</span>
        </Link>
        <div className="nav-links">
          <Link href="/privacy">隐私政策</Link>
          <Link href="/support">用户支持</Link>
        </div>
      </nav>

      <section className="hero">
        <div className="hero-copy">
          <p className="eyebrow">本地课程表与事项管理</p>
          <h1>
            把每一周放进
            <br />
            清晰的课程表。
          </h1>
          <p className="hero-description">
            Fun Card 帮助学生按周安排课程、事项与任务。无需注册，数据保存在你的设备本地。
          </p>
          <div className="hero-actions">
            <Link className="primary-action" href="/privacy">
              查看隐私政策
            </Link>
            <Link className="secondary-action" href="/support">
              获取用户支持
            </Link>
          </div>
        </div>

        <div className="brand-stage" aria-label="Fun Card 品牌图形">
          <div className="brand-card">
            <Image
              src="/fun-cardx-icon.png"
              width={1024}
              height={1024}
              alt="Fun Card 图标"
              priority
              unoptimized
            />
          </div>
          <span className="stage-note">NO ACCOUNT · LOCAL DATA · NO TRACKING</span>
        </div>
      </section>

      <section className="link-grid" aria-label="网站页面">
        <Link className="info-card" href="/privacy">
          <span className="card-index">01</span>
          <div>
            <h2>隐私政策</h2>
            <p>了解 Fun Card 如何在设备本地处理你的课程与事项数据。</p>
          </div>
          <span className="card-arrow" aria-hidden="true">
            ↗
          </span>
        </Link>
        <Link className="info-card accent-card" href="/support">
          <span className="card-index">02</span>
          <div>
            <h2>用户支持</h2>
            <p>查看常见问题、使用说明与联系开发者的方式。</p>
          </div>
          <span className="card-arrow" aria-hidden="true">
            ↗
          </span>
        </Link>
      </section>

      <footer className="site-footer">
        <span>Fun Card</span>
        <span>© 2026 {legalName}</span>
      </footer>
    </main>
  );
}
