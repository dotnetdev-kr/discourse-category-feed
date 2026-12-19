import Component from "@glimmer/component";
import DCdnImg from "discourse/ui-kit/d-cdn-img";
import dDirSpan from "discourse/ui-kit/helpers/d-dir-span";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { previewExcerpt, selectThumbnail } from "../lib/category-feed.js";

export default class CategoryFeedDetail extends Component {
  get excerpt() {
    const excerpt = this.args.topic.escapedExcerpt;
    return this.args.card && settings.adaptive_excerpt
      ? previewExcerpt(excerpt)
      : excerpt;
  }

  get image() {
    if (!this.args.card || !settings.show_topic_image) {
      return;
    }

    return (
      selectThumbnail(this.args.topic.thumbnails) ??
      (this.args.topic.image_url && { url: this.args.topic.image_url })
    );
  }

  <template>
    <div class="category-feed__details">
      {{#if this.excerpt}}
        <div class="category-feed__excerpt">
          {{dDirSpan this.excerpt htmlSafe="true"}}
        </div>
      {{/if}}

      {{#if this.image}}
        <a class="category-feed__media" href={{@topic.url}}>
          <DCdnImg
            alt={{@topic.title}}
            class="category-feed__image"
            decoding="async"
            loading="lazy"
            @height={{this.image.height}}
            @src={{this.image.url}}
            @width={{this.image.width}}
          />
        </a>
      {{/if}}

      <div class="category-feed__stats">
        {{#if settings.show_replies}}
          <span class="category-feed__stat category-feed__replies">
            {{dIcon "comment"}}
            {{i18n (themePrefix "replies")}}:
            {{@topic.replyCount}}
          </span>
        {{/if}}
        {{#if settings.show_likes}}
          <span class="category-feed__stat category-feed__likes">
            {{dIcon "heart"}}
            {{i18n (themePrefix "likes")}}:
            {{@topic.like_count}}
          </span>
        {{/if}}
        {{#if settings.show_views}}
          <span class="category-feed__stat category-feed__views">
            {{dIcon "eye"}}
            {{i18n (themePrefix "views")}}:
            {{@topic.views}}
          </span>
        {{/if}}
        {{#if settings.show_activity}}
          <span class="category-feed__stat category-feed__activity">
            {{dIcon "clock"}}
            {{i18n (themePrefix "activity")}}:
            {{dFormatDate @topic.bumpedAt format="medium-with-ago"}}
          </span>
        {{/if}}
      </div>
    </div>
  </template>
}
