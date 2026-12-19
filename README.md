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
| `excerpt_lines` | 3 | Clamp excerpts to 1-10 lines |

Category selection changes presentation, not visibility or filtering. A missing logo or representative image leaves no empty image placeholder. Discourse's own serialized excerpt and thumbnail data are used. Existing customized settings are retained when upgrading; check `show_views` if you previously disabled it.

## Development

```sh
node --test scripts/category-feed.test.mjs
python3 scripts/validate_metadata.py
```

GitHub Actions runs the independent unit tests and the official Discourse theme workflow (linting, locale validation and browser system tests). The browser tests check card geometry, native navigation, compact mode and category selection.

## Release process

1. Update `about.json` (`theme_version`) in a reviewed commit on `main`.
2. Create and push the matching version tag, e.g. `v0.2.0`.
3. The Release workflow runs verification and validates tag/version consistency before creating a GitHub Release with a source ZIP.

Discourse installs and updates directly from Git. A GitHub Release is a versioned distribution snapshot, not an automatic production deployment.

## License

Copyright 2026 dotnetdev-kr. Distributed under the [Apache License 2.0](LICENSE).
