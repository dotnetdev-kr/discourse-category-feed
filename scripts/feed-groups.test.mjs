import assert from "node:assert/strict";
import test from "node:test";
import { activeEntry, buildEntries, normalizeGroups } from "../javascripts/discourse/lib/feed-groups.js";

const categories = [{ id: 1, slug: "projects" }, { id: 2, slug: "general" }];
const groups = [
  { identifier: "community", name: "Community", categories: [2], position: 2, include_subcategories: false },
  { identifier: "projects", name: "Projects", categories: [1, 99], position: 1, layout: "compact" },
];
const labels = { all: "All", other: "Other" };
const build = (ungrouped_topics) => buildEntries(groups, categories, (c) => c.slug, { ungrouped_topics }, labels);

test("group queries are server-side, ordered and omit invisible categories", () => {
  const entries = build("include");
  assert.deepEqual(entries.map((e) => e.identifier), ["all", "projects", "community"]);
  assert.equal(entries[1].query.q, "category:projects order:activity");
  assert.equal(entries[2].query.q, "=category:general order:activity");
  assert.equal(entries[1].layout, "compact");
  assert.equal(activeEntry(entries, "discovery.filter", entries[1].query).identifier, "projects");
  assert.equal(activeEntry(entries, "discovery.filter", { ...entries[1].query, q: "category:general" }), undefined);
});

test("other and all use native exclusion and inclusion queries", () => {
  assert.equal(build("separate").at(-1).query.q, "-category:projects -=category:general order:activity");
  assert.equal(build("exclude")[0].query.q, "category:projects =category:general order:activity");
});

test("no groups or no visible categories preserves native behavior", () => {
  assert.deepEqual(buildEntries([], categories, (c) => c.slug, {}, labels), []);
  assert.deepEqual(buildEntries(groups, [], (c) => c.slug, {}, labels), []);
  assert.equal(normalizeGroups([...groups, groups[0], { identifier: "all", name: "Bad" }]).length, 2);
});
