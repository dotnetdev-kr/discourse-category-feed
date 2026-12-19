import DLightDarkImg from "discourse/ui-kit/d-light-dark-img";
import DUserLink from "discourse/ui-kit/d-user-link";
import dAvatar from "discourse/ui-kit/helpers/d-avatar";
import dCategoryLink from "discourse/ui-kit/helpers/d-category-link";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";

const CategoryFeedHeader = <template>
  <div class="category-feed__header">
    {{#if @topic.category}}
      {{#if settings.show_category_logo}}
        {{#if @topic.category.uploaded_logo.url}}
          <div class="category-feed__logo">
            <DLightDarkImg
              @lightImg={{@topic.category.uploaded_logo}}
              @darkImg={{@topic.category.uploaded_logo_dark}}
              loading="lazy"
            />
          </div>
        {{/if}}
      {{/if}}
    {{/if}}
    <div class="category-feed__identity">
      {{#if @topic.category}}
        <div class="category-feed__category">
          {{dCategoryLink @topic.category allowUncategorized=true}}
        </div>
      {{/if}}
      <div class="category-feed__byline">
        {{#if settings.show_author}}
          {{#if @topic.creator}}
            <DUserLink class="category-feed__author" @user={{@topic.creator}}>
              {{dAvatar @topic.creator imageSize="tiny"}}
              <span>{{@topic.creator.username}}</span>
            </DUserLink>
          {{/if}}
        {{/if}}
        <span class="category-feed__published">
          {{dFormatDate @topic.createdAt format="medium-with-ago"}}
        </span>
      </div>
    </div>
  </div>
</template>;

export default CategoryFeedHeader;
