# Discourse Category Feed

A reusable [Discourse](https://www.discourse.org/) Theme Component for browsing discussions as a category-aware activity feed.

## Features

- **Feed** (default): a single-column stream of full-width topic cards, with the category's uploaded logo (including its dark variant), category link, original author's avatar and username, publication date, native topic title, first-post excerpt, optional representative image, and footer activity metrics.
- **Compact**: the original table-style layout with excerpts and activity metadata.
- Category allowlist with optional descendant matching; unselected topics remain in the native list.
- Desktop and mobile support; theme colors follow the active Discourse color scheme.
- English and Korean administrator settings.
- Native title links, unread indicators, tags, sorting, pagination, bulk selection, and server-side permissions remain in use. No additional per-topic API requests.

## Install or upgrade

1. Open **Admin > Customize > Themes > Install > From a git repository**.
2. Enter `https://github.com/dotnetdev-kr/discourse-category-feed`, or update the existing component from Git.
3. Include the component in the active theme (and any other themes users may select).
4. Set `layout` to `feed` for cards, or `compact` for the v0.1 presentation.
5. Preview on desktop and mobile before changing the production theme.

To make the activity feed the homepage, configure Discourse's `top menu` with Latest first (and check for a separate homepage override). The component styles Latest and category topic lists, not the Categories directory itself.

Requires a current Discourse release with the modern Glimmer topic list and UI Kit. Avoid other components that replace the same topic list layout or inject duplicate excerpts.

## Configuration

| Setting | Default | Purpose |
| --- | --- | --- |
| `layout` | feed | Full-width cards or compact table |
| `enabled_categories` | empty | All categories if empty; otherwise selected categories |
| `include_subcategories` | true | Include descendants of selected categories |
| `show_category_logo` | true | Display uploaded category logo if available |
| `show_author` | true | Display the original author's avatar and username |
| `show_topic_image` | true | Display representative image if supplied by Discourse |
| `show_on_latest` | true | Enable on Latest |
| `show_on_category_pages` | true | Enable on category topic lists |
| `show_on_mobile` | true | Enable on mobile |
| `show_replies` | true | Display replies |
| `show_views` | true | Display views |
| `show_likes` | true | Display likes |
| `show_activity` | true | Display last activity |
| `adaptive_excerpt` | true | Let feed excerpts wrap naturally. Trim a trailing fragment in plain text ending in an ellipsis if at least half the preview remains. |
| `excerpt_lines` | 3 | Clamp to 1-10 lines in compact mode or when adaptive excerpts are disabled. |

Card images link to their topic and use a centered 16:9 crop. The original upload is unchanged. Adaptive previews use only the excerpt returned by Discourse. They do not fetch individual posts.

Category selection changes presentation, not visibility or filtering. A missing logo or representative image leaves no empty image placeholder. Discourse's own serialized excerpt and thumbnail data are used. Existing customized settings are retained when upgrading; check `show_views` if you previously disabled it.

## Feed groups (v0.3)

Use the `feed_groups` object editor to add any number of groups. For example,
create **Projects** with identifier `projects` and **Community** with identifier
`community`, then select the categories for each group. Identifiers are optional; when omitted, a deterministic ASCII identifier is generated from the group name (including non-Latin names). Explicit identifiers must be unique lowercase ASCII letters, numbers and hyphens, starting with a letter; `all` and `other` are reserved. Invalid or duplicate explicit entries are ignored. Use an explicit identifier for `default_feed_group` and to preserve identity when renaming.

Open the component's **feed_groups > Edit** object editor, not the global JSON settings editor. Click the add button, enter the group name, and search/select one or more categories by name in the native category picker. Save the group list. Numeric IDs are only needed when editing raw JSON. The editor URL on current Discourse is `/admin/customize/themes/<component-id>/schema/feed_groups`. An empty category selection cannot be saved because a group must contain at least one category.

Each group supports an icon, optional descendants (default true), numeric
position (ascending), sidebar visibility (default true), and layout
(`inherit`, `feed`, or `compact`). Overlapping groups are allowed. Group
tabs appear on Latest and Filter; sidebar sections provide group and category
links. Only categories available in the visitor's Discourse site data are used.

- `default_feed_group`: optional identifier to open from the unqualified
  Latest homepage. Explicit /latest remains available.
- `ungrouped_topics`: `include` keeps all topics in All activity,
  `separate` adds Other activity, and `exclude` restricts the All activity
  tab to configured groups. The native /latest route is not restricted.
- No groups configured: existing v0.2 behavior remains unchanged.

Group links use native `/filter?q=...` with a query label, not client-side
filtering. Discourse handles permission checks, pagination, muted categories,
and activity ordering. URLs can be bookmarked; changing group membership
changes the generated query, so old bookmarks retain their original filter.
Core limits category filter slugs to 100; oversized group/aggregate links are
not generated rather than silently truncating the query. Native slug matching
rules apply. Groups with no visible categories are omitted.

## Development

```sh
node --test scripts/*.test.mjs
python3 scripts/validate_metadata.py
```

GitHub Actions runs the independent unit tests and the official Discourse theme workflow (linting, locale validation and browser system tests). The browser tests check card geometry, native navigation, compact mode and category selection.

## Release process

1. Update `about.json` (`theme_version`) in a reviewed commit on `main`.
2. Create and push the matching version tag, e.g. `v0.3.1`.
3. The Release workflow runs verification and validates tag/version consistency before creating a GitHub Release with a source ZIP.

Discourse installs and updates directly from Git. A GitHub Release is a versioned distribution snapshot, not an automatic production deployment.

## License

Copyright 2026 dotnetdev-kr. Distributed under the [Apache License 2.0](LICENSE).
