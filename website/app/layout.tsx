import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: {
    default: "把每一周放进一张清晰的课程表",
    template: "%s | Fun Card",
  },
  description: "Fun Card 官方信息、隐私政策与用户支持。",
  icons: {
    icon: "/fun-cardx-icon.png",
    shortcut: "/fun-cardx-icon.png",
    apple: "/fun-cardx-icon.png",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="zh-CN">
      <body>{children}</body>
    </html>
  );
}
