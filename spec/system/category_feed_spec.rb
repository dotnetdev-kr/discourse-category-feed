# frozen_string_literal: true

RSpec.describe "Category feed" do
  fab!(:theme) { upload_theme_component }
  fab!(:topic) { Fabricate(:post).topic }

  before do
    topic.update!(excerpt: "A project update that appears in the activity feed.")
    visit "/latest"
  end

  it "renders the topic excerpt without replacing the native topic link" do
    expect(page).to have_css(
      ".category-feed .category-feed__item .category-feed__excerpt",
      text: topic.excerpt,
    )
    expect(page).to have_link(topic.title)
  end
end
