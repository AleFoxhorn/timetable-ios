import assert from "node:assert/strict";
import test from "node:test";

async function render(pathname = "/") {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("test", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);

  return worker.fetch(
    new Request(`http://localhost${pathname}`, {
      headers: { accept: "text/html" },
    }),
    {
      ASSETS: {
        fetch: async () => new Response("Not found", { status: 404 }),
      },
    },
    {
      waitUntil() {},
      passThroughOnException() {},
    },
  );
}

test("renders the public Fun Card homepage", async () => {
  const response = await render();
  assert.equal(response.status, 200);
  assert.match(response.headers.get("content-type") ?? "", /^text\/html\b/i);

  const html = await response.text();
  assert.match(html, /<title>把每一周放进一张清晰的课程表<\/title>/);
  assert.match(html, /把每一周放进/);
  assert.match(html, /Fun Card/);
  assert.match(html, /href="\/privacy"/);
  assert.match(html, /href="\/support"/);
  assert.match(html, /src="\/fun-cardx-icon\.png"/);
  assert.doesNotMatch(html, /_vinext\/image\?url=%2Ffun-cardx-icon/);
});

test("renders the privacy policy and support pages", async () => {
  const [privacyResponse, supportResponse] = await Promise.all([
    render("/privacy"),
    render("/support"),
  ]);

  assert.equal(privacyResponse.status, 200);
  assert.equal(supportResponse.status, 200);

  const [privacyHtml, supportHtml] = await Promise.all([
    privacyResponse.text(),
    supportResponse.text(),
  ]);

  assert.match(privacyHtml, /隐私政策/);
  assert.match(privacyHtml, /设备本地/);
  assert.match(supportHtml, /用户支持/);
  assert.match(supportHtml, /联系/);
  assert.match(privacyHtml, /src="\/fun-cardx-icon\.png"/);
  assert.match(supportHtml, /src="\/fun-cardx-icon\.png"/);
});
