import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";

test("renders the public Fun Card homepage", async () => {
  const html = await readFile("dist/index.html", "utf8");

  assert.match(html, /<title>把每一周放进一张清晰的课程表<\/title>/);
  assert.match(html, /把每一周放进/);
  assert.match(html, /Fun Card/);
  assert.match(html, /href="\/privacy\//);
  assert.match(html, /href="\/support\//);
  assert.match(html, /src="\/fun-cardx-icon\.png"/);
  assert.doesNotMatch(html, /_vinext\/image\?url=%2Ffun-cardx-icon/);
});

test("renders the privacy policy and support pages", async () => {
  const [privacyHtml, supportHtml] = await Promise.all([
    readFile("dist/privacy/index.html", "utf8"),
    readFile("dist/support/index.html", "utf8"),
  ]);

  assert.match(privacyHtml, /隐私政策/);
  assert.match(privacyHtml, /设备本地/);
  assert.match(supportHtml, /用户支持/);
  assert.match(supportHtml, /联系/);
  assert.match(privacyHtml, /src="\/fun-cardx-icon\.png"/);
  assert.match(supportHtml, /src="\/fun-cardx-icon\.png"/);
});
