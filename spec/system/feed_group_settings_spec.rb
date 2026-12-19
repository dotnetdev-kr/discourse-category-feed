# frozen_string_literal: true

RSpec.describe "Category feed group settings" do
  fab!(:theme) { upload_theme_component }
  fab!(:admin)
  fab!(:projects, :category)
  fab!(:community, :category)

  let(:editor) { PageObjects::Pages::AdminObjectsSettingEditor.new }

  before { sign_in(admin) }

  it "creates groups with the native category picker and persists optional identifiers" do
    editor
      .visit_theme(theme, "feed_groups")
      .add_object_in_root
      .fill_in_field("name", "Projects")
      .select_categories(projects)
      .save

    expect(page).to have_current_path("/admin/customize/themes/#{theme.id}")
    expect(theme.reload.settings[:feed_groups].value.first).to include(
      "name" => "Projects",
      "categories" => [projects.id],
    )

    editor
      .visit_theme(theme, "feed_groups")
      .add_object_in_root
      .fill_in_field("name", "일반 커뮤니티")
      .fill_in_field("identifier", "community")
      .select_categories(community)
      .save

    expect(page).to have_current_path("/admin/customize/themes/#{theme.id}")
    expect(theme.reload.settings[:feed_groups].value.map { |group| group["categories"] }).to eq(
      [[projects.id], [community.id]],
    )

    visit "/latest"
    expect(page).to have_css(".category-feed-groups [data-feed-group='projects']", text: "Projects")
    expect(page).to have_css(".category-feed-groups [data-feed-group='community']", text: "일반 커뮤니티")
  end

  it "rejects an empty category selection with a validation error" do
    editor.visit_theme(theme, "feed_groups").add_object_in_root.fill_in_field("name", "Empty").save
    expect(editor).to have_validation_error
    expect(page).to have_css(".schema-setting-editor__errors", text: "/0/categories")
    expect(theme.reload.settings[:feed_groups].value).to eq([])
  end
end
