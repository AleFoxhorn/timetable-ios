import type { Metadata } from "next";
import { LegalPage } from "../components/LegalPage";
import {
  appName,
  appVersion,
  legalName,
  supportEmail,
} from "../site-content";

export const metadata: Metadata = {
  title: "用户支持",
  description: "Fun Card 用户支持与常见问题。",
};

export default function SupportPage() {
  return (
    <LegalPage
      eyebrow="Support"
      title="用户支持"
      summary="在这里查看 Fun Card 的使用说明、常见问题和联系信息。"
      meta={`${appName} · iOS · 当前版本 ${appVersion}`}
    >
      <section>
        <h2>开始使用</h2>
        <p>
          首次打开 App 后，先通过左上角入口设置学期第一周。完成设置后，使用右上角按钮添加课程，并为课程选择星期、节次和上课周数。
        </p>
      </section>

      <section>
        <h2>切换周次</h2>
        <p>
          在课表区域左右滑动即可查看上一周或下一周。顶部周数会在页面切换完成后更新。
        </p>
      </section>

      <section>
        <h2>课程、事项与任务</h2>
        <p>
          底部切换按钮用于在课程和事项视图之间切换。轻点课程卡片可以查看相关任务，长按课程或事项卡片可以进入编辑或删除操作。
        </p>
      </section>

      <section>
        <h2>数据保存与备份</h2>
        <p>
          当前版本的数据只保存在本机，不提供账号、云同步或开发者服务器备份。卸载 App
          可能会删除全部本地内容，请在卸载前确认不再需要这些数据。
        </p>
      </section>

      <section>
        <h2>联系支持</h2>
        <p>
          如果遇到问题，请在邮件中注明设备型号、iOS 版本、App
          版本、问题发生步骤，并在方便时附上截图。
        </p>
        <dl className="contact-list">
          <div>
            <dt>支持邮箱</dt>
            <dd>{supportEmail}</dd>
          </div>
          <div>
            <dt>版权持有者</dt>
            <dd>{legalName}</dd>
          </div>
        </dl>
      </section>
    </LegalPage>
  );
}
