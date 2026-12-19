import Component from "@glimmer/component";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { currentGroup, groupEntries } from "../lib/group-navigation.js";

export default class FeedGroupTabs extends Component {
  @service router;

  get entries() {
    return groupEntries().map((entry) => ({
      ...entry,
      active: this.activeId === entry.identifier,
    }));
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
        aria-label={{i18n (themePrefix "feed_navigation")}}
        class="category-feed-groups"
      >
        {{#each this.entries as |entry|}}
          <LinkTo
            aria-current={{if entry.active "page"}}
            class="category-feed-groups__link"
            data-feed-group={{entry.identifier}}
            @query={{entry.query}}
            @route={{entry.route}}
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
