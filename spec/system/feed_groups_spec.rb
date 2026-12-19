# frozen_string_literal: true

RSpec.describe "Category feed groups" do
  fab!(:theme) { upload_theme_component }
  fab!(:projects, :category)
  fab!(:child) { Fabricate(:category, parent_category: projects) }
  fab!(:community, :category)
  fab!(:other, :category)
  fab!(:project_topic) { Fabricate(:topic_with_op, category: projects) }
  fab!(:child_topic) { Fabricate(:topic_with_op, category: child) }
  fab!(:community_topic) { Fabricate(:topic_with_op, category: community) }
  fab!(:other_topic) { Fabricate(:topic_with_op, category: other) }

  def row(topic)
    ".topic-list-item[data-topic-id='#{topic.id}']"
  end

  before do
    theme.update_setting(
      :feed_groups,
      [
        {
          "name" => "Projects",
          "identifier" => "projects",
          "categories" => [projects.id],
          "include_subcategories" => true,
          "position" => 1,
          "show_in_sidebar" => true,
          "layout" => "feed",
        },
        {
          "name" => "Community",
          "identifier" => "community",
          "categories" => [community.id],
          "include_subcategories" => false,
          "position" => 2,
          "show_in_sidebar" => true,
          "layout" => "compact",
        },
      ],
    )
    theme.update_setting(:ungrouped_topics, "separate")
    theme.save!
  end

  it "uses native filtered routes and preserves group layout and direct URLs" do
    visit "/latest"
    expect(page).to have_css(".category-feed-groups [data-feed-group='projects']")
    find(".category-feed-groups [data-feed-group='projects']").click
    expect(page).to have_css("#{row(project_topic)}.category-feed__card")
    expect(page).to have_css(row(child_topic))
    expect(page).to have_no_css(row(community_topic))
    expect(page).to have_no_css(row(other_topic))
    expect(page).to have_current_path(%r{/filter\?})

    url = page.current_url
    visit url
    expect(page).to have_css("#{row(project_topic)}.category-feed__card")
    expect(page).to have_no_css(row(community_topic))

    find(".category-feed-groups [data-feed-group='community']").click
    expect(page).to have_css("#{row(community_topic)}.category-feed__item")
    expect(page).to have_no_css("#{row(community_topic)}.category-feed__card")
    expect(page).to have_no_css(row(project_topic))

    find(".category-feed-groups [data-feed-group='other']").click
    expect(page).to have_css(row(other_topic))
    expect(page).to have_no_css(row(project_topic))
    expect(page).to have_no_css(row(child_topic))
    expect(page).to have_no_css(row(community_topic))
  end

  it "provides native sidebar group and category navigation" do
    SiteSetting.navigation_menu = "sidebar"
    visit "/latest"
    expect(page).to have_css("[data-link-name='category-feed-projects-#{projects.id}']")
    find("[data-link-name='category-feed-projects']").click
    expect(page).to have_css("#{row(project_topic)}.category-feed__card")
    expect(page).to have_no_css(row(community_topic))
  end

  it "opens the configured group on the Latest homepage" do
    SiteSetting.top_menu = "latest|categories|top"
    theme.update_setting(:default_feed_group, "projects")
    theme.save!

    visit "/"
    expect(page).to have_css("#{row(project_topic)}.category-feed__card")
    expect(page).to have_no_css(row(community_topic))
    expect(page).to have_current_path(%r{/filter\?})
  end
end
