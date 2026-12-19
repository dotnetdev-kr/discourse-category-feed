import assert from "node:assert/strict";
import test from "node:test";
import {
  parseCategoryIds,
  shouldRenderTopic,
  shouldUseFeed,
} from "../javascripts/discourse/lib/category-feed.js";

const options = {
  show_on_latest: true,
  show_on_category_pages: true,
  show_on_mobile: true,
};

test("empty category list means every category", () => {
  assert.deepEqual(parseCategoryIds(""), []);
  assert.equal(shouldRenderTopic({ category_id: 42 }, ""), true);
});

test("category allowlist handles Discourse pipe-separated values", () => {
  assert.deepEqual(parseCategoryIds("12|34|0|bad"), [12, 34]);
  assert.equal(shouldRenderTopic({ category_id: 12 }, "12|34"), true);
  assert.equal(shouldRenderTopic({ categoryId: 34 }, "12|34"), true);
  assert.equal(shouldRenderTopic({ category_id: 99 }, "12|34"), false);
  assert.equal(shouldRenderTopic(null, "12|34"), false);
});

test("only chosen discovery routes enable feed", () => {
  assert.equal(
    shouldUseFeed({ routeName: "discovery.latest", mobileView: false, options }),
    true
  );
  assert.equal(
    shouldUseFeed({ routeName: "discovery.category", mobileView: false, options }),
    true
  );
  assert.equal(
    shouldUseFeed({ routeName: "discovery.categoryNone", mobileView: false, options }),
    true
  );
  assert.equal(
    shouldUseFeed({ routeName: "discovery.tags", mobileView: false, options }),
    false
  );
  assert.equal(
    shouldUseFeed({ routeName: "topic.fromParamsNear", mobileView: false, options }),
    false
  );
});

test("settings control latest, category and mobile independently", () => {
  assert.equal(
    shouldUseFeed({
      routeName: "discovery.latest",
      mobileView: false,
      options: { ...options, show_on_latest: false },
    }),
    false
  );
  assert.equal(
    shouldUseFeed({
      routeName: "discovery.category",
      mobileView: false,
      options: { ...options, show_on_category_pages: false },
    }),
    false
  );
  assert.equal(
    shouldUseFeed({
      routeName: "discovery.latest",
      mobileView: true,
      options: { ...options, show_on_mobile: false },
    }),
    false
  );
});
