# frozen_string_literal: true

RSpec.describe "Category feed" do
  fab!(:theme) { upload_theme_component }
  fab!(:author, :user)
  fab!(:logo) { Fabricate(:image_upload, width: 64, height: 64) }
  fab!(:category) { Fabricate(:category, uploaded_logo: logo) }
  fab!(:other_category, :category)
  fab!(:topic) { Fabricate(:post, user: author, topic: Fabricate(:topic, category: category, user: author)).topic }
  fab!(:image) { Fabricate(:image_upload, width: 640, height: 320) }
  fab!(:other_topic) { Fabricate(:topic_with_op, category: other_category) }

  let(:row) { ".topic-list-item[data-topic-id='#{topic.id}']" }
  let(:other_row) { ".topic-list-item[data-topic-id='#{other_topic.id}']" }

  before do
    # Each example starts from feed mode, independent of cached theme settings.
    theme.update_setting(:layout, "feed")
    theme.update_setting(:enabled_categories, "")
    theme.update_setting(:show_on_mobile, true)
    theme.save!
    topic.update!(excerpt: "A project update that appears in the activity feed.", image_upload: image)
    other_topic.update!(excerpt: "A different discussion.")
  end

  it "renders a single-column card with native title, category, author and activity" do
    visit "/latest"

    expect(page).to have_css("#{row}.category-feed__card .category-feed__excerpt", text: topic.excerpt)
    expect(page).to have_css("#{row} .category-feed__header", text: category.name)
    expect(page).to have_css("#{row} .category-feed__logo img")
    expect(page).to have_css("#{row} .category-feed__author", text: author.username)
    expect(page).to have_css("#{row} .category-feed__image")
    expect(page).to have_no_css("#{other_row} .category-feed__image")
    expect(page).to have_css("#{row} .category-feed__stats .category-feed__replies")
    expect(page).to have_css("#{row} .category-feed__stats .category-feed__likes")
    expect(page).to have_css("#{row} .category-feed__stats .category-feed__views")
    expect(page).to have_css("#{row} .category-feed__stats .category-feed__activity")
    expect(page).to have_no_css("#{row} > td.posters")
    expect(page).to have_no_css("#{row} > td.num")

    geometry = page.evaluate_script(<<~JS)
      (() => {
        const row = document.querySelector("#{row}");
        const rect = row.getBoundingClientRect();
        const main = row.querySelector(".main-link").getBoundingClientRect();
        const header = row.querySelector(".category-feed__header").getBoundingClientRect();
        const title = row.querySelector(".link-top-line").getBoundingClientRect();
        const excerpt = row.querySelector(".category-feed__excerpt").getBoundingClientRect();
        const stats = row.querySelector(".category-feed__stats").getBoundingClientRect();
        return main.width >= rect.width - 4 &&
          header.bottom <= title.top + 1 &&
          title.bottom <= excerpt.top + 1 &&
          excerpt.bottom <= stats.top + 1;
      })()
    JS
    expect(geometry).to eq(true)

    find("#{row} a.title").click
    expect(PageObjects::Pages::Topic.new).to have_topic_title(topic.title)
  end

  it "opens the topic from a 16:9 image and lets card excerpts wrap" do
    topic.update!(excerpt: "A longer preview that spans several lines. " * 12)
    theme.update_setting(:excerpt_lines, 1)
    theme.update_setting(:adaptive_excerpt, true)
    theme.save!
    visit "/latest"

    expect(page).to have_css("#{row} a.category-feed__media .category-feed__image")
    expect(page.evaluate_script(<<~JS)).to eq(true)
      (() => {
        const row = document.querySelector("#{row}");
        const image = row.querySelector(".category-feed__image").getBoundingClientRect();
        const excerpt = row.querySelector(".category-feed__excerpt");
        return image.width > 0 &&
          Math.abs(image.height - image.width * 9 / 16) < 1 &&
          excerpt.scrollHeight <= excerpt.clientHeight + 1 &&
          excerpt.clientHeight > parseFloat(getComputedStyle(excerpt).lineHeight);
      })()
    JS

    find("#{row} .category-feed__image").click
    expect(PageObjects::Pages::Topic.new).to have_topic_title(topic.title)
  end

  it "preserves compact layout as an administrator option" do
    theme.update_setting(:layout, "compact")
    theme.save!

    visit "/latest"
    expect(page).to have_css("#{row}.category-feed__item .category-feed__excerpt", text: topic.excerpt)
    expect(page).to have_no_css("#{row}.category-feed__card")
    expect(page).to have_no_css("#{row} .category-feed__header")
    expect(page).to have_no_css("#{row} .category-feed__image")
    expect(page).to have_css("#{row} > td.num.views")
  end

  it "keeps non-selected topics in their native list layout" do
    theme.update_setting(:enabled_categories, category.id.to_s)
    theme.save!

    visit "/latest"
    expect(page).to have_css("#{row}.category-feed__card")
    expect(page).to have_css(other_row)
    expect(page).to have_no_css("#{other_row}.category-feed__item")
    expect(page).to have_no_css("#{other_row} .category-feed__excerpt")
  end

  it "uses the card layout in category topic lists" do
    visit "/c/#{category.id}"
    expect(page).to have_css("#{row}.category-feed__card .category-feed__header")
  end
  context "on mobile", mobile: true do
    it "renders the same card structure without horizontal overflow" do
      visit "/latest"
      expect(page).to have_css("#{row}.category-feed__card .category-feed__header")
      expect(page).to have_css("#{row} .category-feed__excerpt", text: topic.excerpt)
      expect(page).to have_css("#{row} .category-feed__image")
      expect(page).to have_no_css("#{row} > td.num")
      expect(page.evaluate_script(<<~JS)).to eq(true)
        (() => {
          const row = document.querySelector("#{row}");
          return row.scrollWidth <= row.clientWidth + 2;
        })()
      JS
    end
  end
end
