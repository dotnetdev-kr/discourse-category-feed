import Category from "discourse/models/category";
import { i18n } from "discourse-i18n";
import { activeEntry, buildEntries } from "./feed-groups.js";

export function groupEntries() {
  return buildEntries(
    settings.feed_groups,
    Category.list(),
    (category) => {
      const slug = Category.slugFor(category, ":");
      if (Category.slugEncoded()) {
        try {
          return decodeURI(slug);
        } catch {
          return slug;
        }
      }
      return slug;
    },
    settings,
    {
      all: i18n(themePrefix("all_activity")),
      other: i18n(themePrefix("other_activity")),
    }
  );
}

export function currentGroup(router) {
  return activeEntry(
    groupEntries(),
    router.currentRouteName,
    router.currentRoute?.queryParams
  );
}

export function groupLayout(router) {
  const layout = currentGroup(router)?.layout;
  return layout === "feed" || layout === "compact" ? layout : settings.layout;
}
