require "test_helper"

class SeoTest < ActionDispatch::IntegrationTest
  test "homepage exposes title, description, canonical, social tags, and website json-ld" do
    get "/"

    assert_response :success
    assert_select "html[lang=ja]"
    assert_select "title", text: /Turbo・Stimulus/
    assert_select "meta[name=description][content*=Hotwire]"
    assert_select "link[rel=canonical][href='https://frontend.naofumi.dev/']"
    assert_select "meta[property='og:title'][content*='Turbo']"
    assert_select "meta[property='og:description'][content*=Hotwire]"
    assert_select "meta[property='og:url'][content='https://frontend.naofumi.dev/']"
    assert_select "meta[property='og:type'][content='website']"
    assert_select "meta[property='og:image']"
    assert_select "meta[name='twitter:card'][content='summary_large_image']"
    assert_select "link[rel=alternate][type='application/atom+xml'][href='https://frontend.naofumi.dev/feed.xml']"

    json = json_ld
    types = json["@graph"].pluck("@type")
    assert_includes types, "WebSite"
    assert_includes types, "Person"
    person = json["@graph"].find { |node| node["@type"] == "Person" }
    assert_equal "Naofumi Kagami", person["name"]
  end

  test "article pages expose article metadata, breadcrumbs, and sibling links" do
    get "/introduction/about_this_site"

    assert_response :success
    assert_select "title", text: "このサイトについて | Hotwire Anecdota"
    assert_select "meta[name=description]"
    assert_select "meta[property='og:type'][content='article']"
    assert_select "link[rel=canonical][href='https://frontend.naofumi.dev/introduction/about_this_site']"

    json = json_ld
    article = json["@graph"].find { |node| node["@type"] == "TechArticle" }
    assert_equal "このサイトについて", article["headline"]
    assert_equal "Naofumi Kagami", json["@graph"].find { |node| node["@type"] == "Person" }["name"]
    assert article["datePublished"].present?
    assert article["dateModified"].present?

    crumbs = json["@graph"].find { |node| node["@type"] == "BreadcrumbList" }
    names = crumbs["itemListElement"].pluck("name")
    assert_equal %w[Home 概要 このサイトについて], names

    assert_select "nav[aria-label='前後の記事'] a"
  end

  test "section pages have keyword-bearing titles and descriptions" do
    get "/concepts"

    assert_response :success
    assert_select "title", text: /Hotwireの考え方/
    assert_select "meta[name=description][content*=Turbo]"
  end

  test "html and index.html urls redirect to the clean canonical path" do
    get "/index.html"
    assert_redirected_to "/"
    assert_equal 301, response.status

    get "/introduction/about_this_site.html"
    assert_redirected_to "/introduction/about_this_site"
    assert_equal 301, response.status
  end

  test "legacy redirect is permanent and lands on a published page" do
    get "/tech_selection/what_is_hoge"
    assert_redirected_to "/introduction/techinical_aspects_of_hotwire"
    assert_equal 301, response.status

    follow_redirect!
    assert_response :success
  end

  test "demo pages are noindexed" do
    get "/todos"

    assert_response :success
    assert_select "meta[name=robots][content='noindex,follow']"
    assert_select "html[lang=ja]"
  end

  test "atom feed lists published content pages" do
    get "/feed.xml"

    assert_response :success
    assert_equal "application/xml", response.media_type
    assert_includes response.body, "<feed"
    assert_includes response.body, "https://frontend.naofumi.dev/introduction/about_this_site"
    assert_not_includes response.body, "/todos"
  end

  test "sitemap lists published pages with lastmod and omits unpublished pages" do
    xml = Rails.public_path.join("sitemap.xml").read

    assert_includes xml, "<loc>https://frontend.naofumi.dev/</loc>"
    assert_includes xml, "<lastmod>"
    assert_not_includes xml, "/opinions"
    assert_no_match(%r{<loc>https://frontend.naofumi.dev/[^<]+\.html</loc>}, xml)
  end

  test "published content pages have a unique title and description" do
    pages = Sitepress.site.resources.select do |page|
      page.asset.path.to_s.match?(/\.html(\.|$)/) && page.data.published
    end

    pages.each do |page|
      get page.request_path
      assert_response :success, page.request_path
      assert_select "title", count: 1
      title = css_select("title").text
      assert title.present?, page.request_path
      assert_not_equal "Hotwire Anecdota", title, page.request_path
      assert_select "meta[name=description]" do |nodes|
        assert nodes.first["content"].present?, page.request_path
      end
    end
  end

  private
    def json_ld
      node = css_select("script[type='application/ld+json']").first
      JSON.parse(node.text)
    end
end
