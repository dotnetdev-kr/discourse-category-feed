// Pure query construction. Discourse's /filter route owns authorization,
// topic ordering and pagination. Never filter a downloaded page of topics.
const RESERVED = new Set(["all", "other"]);

export function normalizeGroups(raw) {
  const seen = new Set();
  return (Array.isArray(raw) ? raw : [])
    .filter((group) => {
      const id = group?.identifier;
      if (
        typeof id !== "string" ||
        !/^[a-z][a-z0-9-]*$/.test(id) ||
        RESERVED.has(id) ||
        seen.has(id) ||
        !group.name?.trim()
      ) {
        return false;
      }
      seen.add(id);
      return true;
    })
    .map((group) => ({
      ...group,
      categories: Array.isArray(group.categories)
        ? group.categories.map(Number)
        : [],
      include_subcategories: group.include_subcategories !== false,
      show_in_sidebar: group.show_in_sidebar !== false,
      position: Number(group.position) || 0,
    }))
    .sort((a, b) => a.position - b.position);
}

function clauses(groups, exclude = false) {
  const inclusive = new Set();
  const exact = new Set();
  for (const group of groups) {
    const target = group.include_subcategories ? inclusive : exact;
    group.slugs.forEach((slug) => target.add(slug));
  }
  const prefix = exclude ? "-" : "";
  return [
    inclusive.size && `${prefix}category:${[...inclusive].join(",")}`,
    exact.size && `${prefix}=category:${[...exact].join(",")}`,
  ].filter(Boolean);
}

function queryFor(groups, exclude = false) {
  const filters = clauses(groups, exclude);
  // Core limits a filter to 100 category slugs. Do not truncate a query,
  // which would silently omit categories or broaden an exclusion.
  if (filters.join(",").split(",").length > 100) {
    return null;
  }
  return [...filters, "order:activity"].join(" ");
}

export function buildEntries(raw, categories, slugFor, options, labels) {
  const byId = new Map(
    categories.map((category) => [Number(category.id), category])
  );
  const groups = normalizeGroups(raw)
    .map((group) => {
      const selected = [...new Set(group.categories)]
        .map((id) => byId.get(id))
        .filter(Boolean);
      const slugs = selected.map(slugFor).filter(Boolean);
      return { ...group, selected, slugs };
    })
    .filter((group) => group.slugs.length > 0);
  if (!groups.length) {
    return [];
  }

  function entry(group, q) {
    if (!q) {
      return null;
    }
    return {
      ...group,
      route: "discovery.filter",
      query: {
        q,
        query_label: `${group.name} [${group.identifier}]`,
        subset: null,
      },
    };
  }

  const all = { identifier: "all", name: labels.all, icon: "layer-group" };
  const entries = [
    options.ungrouped_topics === "exclude"
      ? entry(all, queryFor(groups))
      : { ...all, route: "discovery.latest", query: {} },
    ...groups.map((group) => entry(group, queryFor([group]))),
  ];
  if (options.ungrouped_topics === "separate") {
    entries.push(
      entry(
        { identifier: "other", name: labels.other, icon: "folder" },
        queryFor(groups, true)
      )
    );
  }
  return entries.filter(Boolean);
}

export function activeEntry(entries, routeName, queryParams = {}) {
  return entries.find(
    (entry) =>
      entry.route === routeName &&
      (routeName !== "discovery.filter" ||
        (entry.query.q === queryParams.q &&
          entry.query.query_label === queryParams.query_label))
  );
}
