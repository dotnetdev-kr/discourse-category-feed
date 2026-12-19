// Route and category selection are independent of the forum's identity.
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

export function shouldRenderTopic(
  topic,
  enabledCategories,
  includeSubcategories = false
) {
  const selected = parseCategoryIds(enabledCategories);
  if (selected.length === 0) {
    return true;
  }
  if (selected.includes(Number(topic?.category_id ?? topic?.categoryId))) {
    return true;
  }
  if (!includeSubcategories) {
    return false;
  }

  // Walk the already-loaded category hierarchy, not a separate API request.
  const visited = new Set();
  let category = topic?.category;
  while (category && !visited.has(category)) {
    visited.add(category);
    if (selected.includes(Number(category.parent_category_id))) {
      return true;
    }
    category = category.parentCategory;
  }
  return false;
}

export function selectThumbnail(thumbnails) {
  const available = (thumbnails ?? []).filter((image) => image?.url);
  const resized = available
    .filter((image) => image.max_width > 0)
    .sort((a, b) => a.max_width - b.max_width);
  return (
    resized.find((image) => image.max_width >= 800) ??
    resized.at(-1) ??
    available[0]
  );
}

let sentenceSegmenter;

export function previewExcerpt(excerpt) {
  // Keep rich excerpts intact. Never slice through markup or entities.
  const text = String(excerpt ?? "").trimEnd();
  if (!/(?:…|\.{3})$/u.test(text) || /[<>]/.test(text)) {
    return excerpt;
  }

  const body = text.replace(/(?:…|\.{3})$/u, "").trimEnd();
  if (!body || !Intl.Segmenter) {
    return excerpt;
  }

  sentenceSegmenter ??= new Intl.Segmenter(undefined, {
    granularity: "sentence",
  });
  let boundary = 0;
  for (const part of sentenceSegmenter.segment(body)) {
    boundary = part.index;
  }

  // Avoid reducing an informative preview to a greeting or short heading.
  if (boundary < body.length / 2 || /[.!?。！？]["'”’)]?$/u.test(body)) {
    return excerpt;
  }
  return `${body.slice(0, boundary).trimEnd()} …`;
}
