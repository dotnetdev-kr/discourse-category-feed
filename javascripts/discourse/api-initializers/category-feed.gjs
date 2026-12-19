import Component from "@glimmer/component";
import { apiInitializer } from "discourse/lib/api";
import CategoryFeedDetail from "../components/category-feed-detail.gjs";
import CategoryFeedHeader from "../components/category-feed-header.gjs";
import { shouldRenderTopic, shouldUseFeed } from "../lib/category-feed.js";
import { currentGroup, groupLayout } from "../lib/group-navigation.js";

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");
  const site = api.container.lookup("service:site");

  function feedEnabled() {
    if (router.currentRouteName === "discovery.filter") {
      return (
        settings.show_on_latest &&
        (!site.mobileView || settings.show_on_mobile) &&
        !!currentGroup(router)
      );
    }
    return shouldUseFeed({
      routeName: router.currentRouteName,
      mobileView: site.mobileView,
      options: settings,
    });
  }

  function applies(topic) {
    return (
      feedEnabled() &&
      shouldRenderTopic(
        topic,
        settings.enabled_categories,
        settings.include_subcategories
      )
    );
  }

  function isCard(topic) {
    return groupLayout(router) === "feed" && applies(topic);
  }

  api.registerValueTransformer("topic-list-class", ({ value }) => {
    if (feedEnabled()) {
      const layout = groupLayout(router);
      const classes = [...value, "category-feed", `category-feed--${layout}`];
      if (layout !== "feed" || !settings.adaptive_excerpt) {
        classes.push(`category-feed--lines-${settings.excerpt_lines}`);
      }
      return classes;
    }
    return value;
  });

  api.registerValueTransformer(
    "topic-list-item-class",
    ({ value, context }) => {
      if (applies(context.topic)) {
        return [
          ...value,
          "category-feed__item",
          ...(isCard(context.topic) ? ["category-feed__card"] : []),
        ];
      }
      return value;
    }
  );

  // Use the standard TopicCell on mobile too, but only for card rows.
  api.registerValueTransformer(
    "topic-list-item-mobile-layout",
    ({ value, context }) => (isCard(context.topic) ? false : value)
  );

  // Avoid a second copy of the first-post excerpt on pinned topics.
  api.registerValueTransformer(
    "topic-list-item-expand-pinned",
    ({ value, context }) => (applies(context.topic) ? false : value)
  );

  api.renderInOutlet(
    "topic-list-before-link",
    class extends Component {
      get show() {
        return isCard(this.args.outletArgs.topic);
      }

      <template>
        {{#if this.show}}
          <CategoryFeedHeader @topic={{@outletArgs.topic}} />
        {{/if}}
      </template>
    }
  );

  api.renderInOutlet(
    "topic-list-main-link-bottom",
    class extends Component {
      get show() {
        return applies(this.args.outletArgs.topic);
      }

      get card() {
        return isCard(this.args.outletArgs.topic);
      }

      <template>
        {{#if this.show}}
          <CategoryFeedDetail
            @card={{this.card}}
            @topic={{@outletArgs.topic}}
          />
        {{/if}}
      </template>
    }
  );
});
