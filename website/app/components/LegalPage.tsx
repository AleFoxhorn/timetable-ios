import Image from "next/image";
import Link from "next/link";
import type { ReactNode } from "react";
import { legalName } from "../site-content";

type LegalPageProps = {
  eyebrow: string;
  title: string;
  summary: string;
  meta: string;
  children: ReactNode;
};

export function LegalPage({
  eyebrow,
  title,
  summary,
  meta,
  children,
}: LegalPageProps) {
  return (
    <main className="document-shell">
      <nav className="site-nav document-nav" aria-label="主导航">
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
        <Link className="back-link" href="/">
          返回首页
        </Link>
      </nav>

      <header className="document-header">
        <p className="eyebrow">{eyebrow}</p>
        <h1>{title}</h1>
        <p className="document-summary">{summary}</p>
        <p className="document-meta">{meta}</p>
      </header>

      <article className="document-content">{children}</article>

      <footer className="site-footer document-footer">
        <span>Fun Card</span>
        <span>© 2026 {legalName}</span>
      </footer>
    </main>
  );
}
