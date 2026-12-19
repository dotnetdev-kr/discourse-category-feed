// Keep route/category selection independent of any particular community.
export function parseCategoryIds(raw) {
  return String(raw ?? "")
    .split("|")
    .map((value) => Number(value))
    .filter((value) => Number.isInteger(value) && value > 0);
}

export function shouldUseFeed({ routeName, mobileView, options }) {
  if (mobileView && !options.show_on_mobile) {
    return false;
  }

  const isLatest = routeName === "discovery.latest";
  const isCategory = routeName?.startsWith("discovery.category") ?? false;

  return (
    (isLatest && options.show_on_latest) ||
    (isCategory && options.show_on_category_pages)
  );
}

export function shouldRenderTopic(topic, enabledCategories) {
  const selected = parseCategoryIds(enabledCategories);
  return (
    selected.length === 0 ||
    selected.includes(Number(topic?.category_id ?? topic?.categoryId))
  );
}
