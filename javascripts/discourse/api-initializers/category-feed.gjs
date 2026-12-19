import Component from "@glimmer/component";
import { apiInitializer } from "discourse/lib/api";
import CategoryFeedDetail from "../components/category-feed-detail.gjs";
import { shouldRenderTopic, shouldUseFeed } from "../lib/category-feed.js";

export default apiInitializer((api) => {
  const router = api.container.lookup("service:router");
  const site = api.container.lookup("service:site");

  function feedEnabled() {
    return shouldUseFeed({
      routeName: router.currentRouteName,
      mobileView: site.mobileView,
      options: settings,
    });
  }

  api.registerValueTransformer("topic-list-class", ({ value }) => {
    if (feedEnabled()) {
      return [
        ...value,
        "category-feed",
        `category-feed--lines-${settings.excerpt_lines}`,
      ];
    }
    return value;
  });

  api.registerValueTransformer(
    "topic-list-item-class",
    ({ value, context }) => {
      if (
        feedEnabled() &&
        shouldRenderTopic(context.topic, settings.enabled_categories)
      ) {
        return [...value, "category-feed__item"];
      }
      return value;
    }
  );

  api.renderInOutlet(
    "topic-list-main-link-bottom",
    class extends Component {
      get show() {
        return (
          feedEnabled() &&
          shouldRenderTopic(
            this.args.outletArgs.topic,
            settings.enabled_categories
          )
        );
      }

      <template>
        {{#if this.show}}
          <CategoryFeedDetail @topic={{@outletArgs.topic}} />
        {{/if}}
      </template>
    }
  );
});
