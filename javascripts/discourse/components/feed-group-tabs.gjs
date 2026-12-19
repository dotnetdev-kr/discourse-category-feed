import Component from "@glimmer/component";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { currentGroup, groupEntries } from "../lib/group-navigation.js";

export default class FeedGroupTabs extends Component {
  @service router;

  get entries() {
    return groupEntries();
  }

  get show() {
    return (
      settings.show_on_latest &&
      this.entries.length > 0 &&
      (this.router.currentRouteName === "discovery.latest" ||
        this.router.currentRouteName === "discovery.filter")
    );
  }

  get activeId() {
    return currentGroup(this.router)?.identifier;
  }

  <template>
    {{#if this.show}}
      <nav
        class="category-feed-groups"
        aria-label={{i18n (themePrefix "feed_navigation")}}
      >
        {{#each this.entries as |entry|}}
          <LinkTo
            class="category-feed-groups__link"
            data-feed-group={{entry.identifier}}
            aria-current={{if (eq this.activeId entry.identifier) "page"}}
            @route={{entry.route}}
            @query={{entry.query}}
          >
            {{#if entry.icon}}
              {{dIcon entry.icon}}
            {{/if}}
            {{entry.name}}
          </LinkTo>
        {{/each}}
      </nav>
    {{/if}}
  </template>
}
