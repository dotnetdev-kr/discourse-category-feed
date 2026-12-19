import dDirSpan from "discourse/ui-kit/helpers/d-dir-span";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import { i18n } from "discourse-i18n";

const CategoryFeedDetail = <template>
  <div class="category-feed__details">
    {{#if @topic.escapedExcerpt}}
      <div class="category-feed__excerpt">
        {{dDirSpan @topic.escapedExcerpt htmlSafe="true"}}
      </div>
    {{/if}}

    <div class="category-feed__stats">
      {{#if settings.show_replies}}
        <span class="category-feed__stat">
          {{i18n (themePrefix "replies")}}:
          {{@topic.replyCount}}
        </span>
      {{/if}}
      {{#if settings.show_views}}
        <span class="category-feed__stat">
          {{i18n (themePrefix "views")}}:
          {{@topic.views}}
        </span>
      {{/if}}
      {{#if settings.show_likes}}
        <span class="category-feed__stat">
          {{i18n (themePrefix "likes")}}:
          {{@topic.like_count}}
        </span>
      {{/if}}
      {{#if settings.show_activity}}
        <span class="category-feed__stat">
          {{dFormatDate @topic.bumpedAt format="medium-with-ago"}}
        </span>
      {{/if}}
    </div>
  </div>
</template>;

export default CategoryFeedDetail;
