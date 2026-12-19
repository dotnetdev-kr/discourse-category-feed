// Pure query construction. Discourse's /filter route owns authorization,
// topic ordering and pagination. Never filter a downloaded page of topics.
const RESERVED = new Set(["all", "other"]);

// Deterministic ASCII identifier for names in any language. Explicit IDs
// remain unchanged, so existing links and default group settings still work.
export function identifierForName(name) {
  const normalized = name.trim().normalize("NFKC").toLowerCase();
  const slug = normalized
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
  if (
    /^[a-z][a-z0-9-]*$/.test(slug) &&
    !RESERVED.has(slug) &&
    /^[a-z0-9 -]+$/.test(normalized)
  ) {
    return slug;
  }
  let hash = 2166136261;
  for (const character of normalized) {
    hash = Math.imul(hash ^ character.codePointAt(0), 16777619);
  }
  return `group-${(hash >>> 0).toString(36)}`;
}

export function normalizeGroups(raw) {
  const seen = new Set();
  const groups = (Array.isArray(raw) ? raw : []).filter(
    (group) => typeof group?.name === "string" && group.name.trim()
  );
  const explicitIds = new Set(
    groups.map((group) => group.identifier?.trim()).filter(Boolean)
  );
  return groups
    .map((group) => {
      const explicit = group.identifier?.trim();
      if (explicit) {
        return { ...group, identifier: explicit };
      }
      const base = identifierForName(group.name);
      let identifier = base;
      let suffix = 2;
      while (seen.has(identifier) || explicitIds.has(identifier)) {
        identifier = `${base}-${suffix++}`;
      }
      seen.add(identifier);
      return { ...group, identifier };
    })
    .filter((group, index, entries) => {
      const id = group.identifier;
      if (
        typeof id !== "string" ||
        !/^[a-z][a-z0-9-]*$/.test(id) ||
        RESERVED.has(id) ||
        entries.findIndex((entry) => entry.identifier === id) !== index
      ) {
        return false;
      }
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
