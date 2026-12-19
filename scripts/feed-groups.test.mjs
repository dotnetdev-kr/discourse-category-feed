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

test("optional identifiers are generated for Korean and English group names", () => {
  const result = normalizeGroups([
    { name: "Projects", categories: [1] },
    { name: "프로젝트", categories: [1] },
    { name: "일반 커뮤니티", categories: [2] },
    { name: "Explicit", identifier: "projects", categories: [2] },
    { name: "Projects", categories: [1] },
  ]);
  assert.equal(result[0].identifier, "projects-2");
  assert.match(result[1].identifier, /^group-[a-z0-9]+$/);
  assert.notEqual(result[1].identifier, result[2].identifier);
  assert.equal(result[3].identifier, "projects");
  assert.equal(result[4].identifier, "projects-3");
  assert.equal(normalizeGroups([{ name: "프로젝트" }])[0].identifier, result[1].identifier);
});
