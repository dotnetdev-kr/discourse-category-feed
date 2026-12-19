import { apiInitializer } from "discourse/lib/api";
import Category from "discourse/models/category";
import { i18n } from "discourse-i18n";
import FeedGroupTabs from "../components/feed-group-tabs.gjs";
import { groupEntries } from "../lib/group-navigation.js";

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");

  api.renderInOutlet("discovery-navigation-bar-above", FeedGroupTabs);

  // Only redirect the unqualified homepage, not explicit /latest visits.
  api.onPageChange((url) => {
    if (
      url === "/" &&
      router.currentRouteName === "discovery.latest" &&
      settings.show_on_latest
    ) {
      const entries = groupEntries();
      const target =
        entries.find(
          (entry) => entry.identifier === settings.default_feed_group
        ) ?? entries.find((entry) => entry.identifier === "all");
      if (target?.route === "discovery.filter") {
        router.replaceWith(target.route, { queryParams: target.query });
      }
    }
  });

  api.addSidebarSection((BaseSection, BaseLink) => {
    class GroupLink extends BaseLink {
      constructor(entry) {
        super();
        this.entry = entry;
      }

      get name() {
        return `category-feed-${this.entry.identifier}`;
      }

      get text() {
        return this.entry.name;
      }

      get title() {
        return this.text;
      }

      get route() {
        return this.entry.route;
      }

      get query() {
        return this.entry.query;
      }

      get prefixType() {
        return "icon";
      }

      get prefixValue() {
        return this.entry.icon || "folder";
      }
    }

    return class extends BaseSection {
      get name() {
        return "category-feed-groups";
      }

      get text() {
        return i18n(themePrefix("feed_navigation"));
      }

      get displaySection() {
        return settings.show_on_latest && this.links.length > 0;
      }

      get links() {
        return groupEntries()
          .filter((entry) => entry.show_in_sidebar !== false)
          .map((entry) => new GroupLink(entry));
      }
    };
  });

  // A separate section per configured group provides direct category links.
  for (const group of groupEntries().filter(
    (entry) => entry.selected && entry.show_in_sidebar
  )) {
    api.addSidebarSection((BaseSection, BaseLink) => {
      class CategoryLink extends BaseLink {
        constructor(category) {
          super();
          this.category = category;
        }

        get name() {
          return `category-feed-${group.identifier}-${this.category.id}`;
        }

        get text() {
          return this.category.displayName || this.category.name;
        }

        get title() {
          return this.text;
        }

        get route() {
          return "discovery.category";
        }

        get model() {
          return `${Category.slugFor(this.category)}/${this.category.id}`;
        }

        get prefixType() {
          return "icon";
        }

        get prefixValue() {
          return this.category.icon || "folder";
        }
      }

      return class extends BaseSection {
        get name() {
          return `category-feed-section-${group.identifier}`;
        }

        get text() {
          return group.name;
        }

        get displaySection() {
          return settings.show_on_latest && this.links.length > 0;
        }

        get links() {
          const current = groupEntries().find(
            (entry) => entry.identifier === group.identifier
          );
          return (current?.selected ?? []).map(
            (category) => new CategoryLink(category)
          );
        }
      };
    });
  }
});
