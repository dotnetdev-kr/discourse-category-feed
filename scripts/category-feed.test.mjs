import assert from "node:assert/strict";
import test from "node:test";
import {
  parseCategoryIds,
  selectThumbnail,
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

test("selected parent categories can include descendants", () => {
  const topic = {
    category_id: 30,
    category: {
      id: 30,
      parent_category_id: 20,
      parentCategory: { id: 20, parent_category_id: 10 },
    },
  };
  assert.equal(shouldRenderTopic(topic, "10", true), true);
  assert.equal(shouldRenderTopic(topic, "10", false), false);
  assert.equal(shouldRenderTopic(topic, "99", true), false);
});

test("thumbnail selection prefers a suitable resized image", () => {
  const original = { url: "/original.png", width: 1800 };
  const small = { url: "/small.png", max_width: 400 };
  const large = { url: "/large.png", max_width: 800 };
  const images = [original, large, small, { max_width: 1200 }];
  assert.equal(selectThumbnail(images), large);
  assert.equal(selectThumbnail([original, small]), small);
  assert.equal(selectThumbnail([original]), original);
  assert.equal(selectThumbnail([]), undefined);
  assert.equal(selectThumbnail(null), undefined);
});
