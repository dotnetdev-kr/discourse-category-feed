# Discourse Category Feed

A reusable [Discourse](https://www.discourse.org/) Theme Component for browsing discussions as a category-aware activity feed. It adds excerpts and activity metadata to the existing topic list while preserving native Discourse navigation, permissions, sorting, unread states, category badges, and tags.

## Features

- Excerpts from the first post, using Discourse's own topic-list serializer
- Category selection (optional allowlist)
- Recent discussions on `/latest` and category discovery pages
- Reply, like, view, and last-activity details
- Adjustable excerpt length and mobile support
- English and Korean administrator settings
- No server plugin, third-party API, or client-side scraping

## Install

1. Open **Admin > Customize > Themes > Install > From a git repository** in Discourse.
2. Enter `https://github.com/dotnetdev-kr/discourse-category-feed`.
3. Add the installed component to a preview theme.
4. Configure the component and verify the latest and category pages on desktop and mobile.
5. After review, add the component to the active theme.

This component requires the modern **Glimmer topic list**. With `glimmer_topic_list_mode: disabled`, no feed customization is available. Test with an up-to-date Discourse release.

## Configuration

| Setting | Default | Purpose |
| --- | --- | --- |
| `enabled_categories` | empty | Empty includes every category; otherwise style selected category topics |
| `show_on_latest` | true | Enable the feed on the Latest page |
| `show_on_category_pages` | true | Enable the feed on category topic lists |
| `show_on_mobile` | true | Enable it on mobile |
| `show_replies` | true | Display replies |
| `show_views` | false | Display views |
| `show_likes` | true | Display likes |
| `show_activity` | true | Display last activity |
| `excerpt_lines` | 3 | Clamp excerpts to 1-10 lines |

On `/latest`, an allowlist styles matching rows without suppressing other discussions. Discourse itself continues to enforce permissions, filtering, ordering and pagination. This component does not replace the native topic title or category badge.

## Development

```sh
node --test scripts/category-feed.test.mjs
python3 scripts/validate_metadata.py
```

The `Discourse Theme CI` GitHub Actions workflow runs these tests and the official Discourse theme reusable workflow, including its lint and compatibility checks.

## Release process

1. Update `about.json` (`theme_version`) in a reviewed commit on `main`.
2. Create and push the matching version tag, e.g. `v0.1.0`.
3. The Release workflow runs official Discourse checks and validates tag/version consistency before creating a GitHub Release with a source ZIP.

Discourse installs/updates from Git directly. A GitHub Release is a versioned distribution snapshot, not an automatic update of your production forum. Install it on a preview theme before enabling it in production.

## Compatibility notes

- Avoid combining this component with another Theme Component that injects excerpts into the same topic list outlet.
- This component intentionally does not modify the core topic list's pagination, unread tracking, navigation, or category/tag rendering.
- Frontend results still require verification against the particular Discourse release and installed theme extensions in your forum.

## License

Copyright 2026 dotnetdev-kr. Distributed under the [Apache License 2.0](LICENSE).
