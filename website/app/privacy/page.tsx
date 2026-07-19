import type { Metadata } from "next";
import { LegalPage } from "../components/LegalPage";
import {
  appName,
  appVersion,
  effectiveDate,
  legalName,
  supportEmail,
} from "../site-content";

export const metadata: Metadata = {
  title: "隐私政策",
  description: "Fun Card 隐私政策。",
};

export default function PrivacyPage() {
  return (
    <LegalPage
      eyebrow="Privacy Policy"
      title="隐私政策"
      summary="Fun Card 是一款纯本地工具。我们不要求注册账号，也不会把你的课程、事项和任务上传到开发者服务器。"
      meta={`生效日期：${effectiveDate} · 适用于 ${appName} ${appVersion}`}
    >
      <section>
        <h2>1. 我们收集的数据</h2>
        <p>
          当前版本不收集、上传、出售或与第三方共享任何个人数据，也不使用广告、分析、追踪或崩溃收集 SDK。
        </p>
      </section>

      <section>
        <h2>2. 本地保存的数据</h2>
        <p>
          你在 App 中创建的学期配置、课程、事项和任务仅保存在你的设备本地，用于提供课表和事项管理功能。这些内容不会传输给开发者。
        </p>
      </section>

      <section>
        <h2>3. 数据删除</h2>
        <p>
          你可以在 App 内删除课程、事项和任务。卸载 App
          也会删除保存在其本地沙盒中的数据。删除前请确认不再需要相关内容。
        </p>
      </section>

      <section>
        <h2>4. 第三方服务</h2>
        <p>
          当前版本不接入第三方账号、广告平台、分析服务、云存储或开发者服务器。如后续版本引入此类能力，我们会在功能上线前更新本政策和
          App Store 隐私信息。
        </p>
      </section>

      <section>
        <h2>5. 儿童隐私</h2>
        <p>
          本 App 不以收集任何年龄用户的个人数据为目的，也不会基于年龄建立用户档案。
        </p>
      </section>

      <section>
        <h2>6. 政策更新</h2>
        <p>
          如果数据处理方式发生变化，我们会更新本页面的内容和生效日期。重大变化会在适当位置向用户说明。
        </p>
      </section>

      <section>
        <h2>7. 联系我们</h2>
        <dl className="contact-list">
          <div>
            <dt>版权持有者</dt>
            <dd>{legalName}</dd>
          </div>
          <div>
            <dt>联系邮箱</dt>
            <dd>{supportEmail}</dd>
          </div>
        </dl>
      </section>
    </LegalPage>
  );
}
