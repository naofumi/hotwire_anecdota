module SeoHelper
  SITE_ORIGIN = ENV.fetch("SITE_ORIGIN", "https://frontend.naofumi.dev").delete_suffix("/").freeze
  SITE_NAME = "Hotwire Anecdota".freeze
  AUTHOR_NAME = "Naofumi Kagami".freeze
  DEFAULT_DESCRIPTION = "HTML、CSS、JavaScript本来の簡潔さと表現力を活かすHotwireについて、TurboとStimulusの仕組み、Reactとの違い、実践的な活用方法を紹介します。".freeze
  HOME_TITLE = "Hotwire Anecdota — Turbo・StimulusとReactの違いを実践で解説".freeze

  def canonical_path(path = request.path)
    cleaned = path.to_s.split("?", 2).first.to_s
    cleaned = cleaned.sub(%r{/+\z}, "")
    cleaned = "/" if cleaned.blank?
    cleaned = cleaned.sub(%r{/index\.html\z}i, "")
    cleaned = "/" if cleaned.blank?
    cleaned = cleaned.sub(/\.html\z/i, "")
    cleaned = "/" if cleaned.blank?
    cleaned
  end

  def canonical_url
    path = canonical_path
    path == "/" ? "#{SITE_ORIGIN}/" : "#{SITE_ORIGIN}#{path}"
  end

  def seo_title
    if content_page?
      current_page.data.seo_title.presence || default_content_title
    else
      content_for(:title).presence || SITE_NAME
    end
  end

  def seo_description
    if content_page?
      current_page.data.description.presence || fallback_content_description
    else
      DEFAULT_DESCRIPTION
    end
  end

  def seo_og_type
    article_page? ? "article" : "website"
  end

  def content_page?
    defined?(current_page) && current_page.present?
  rescue StandardError
    false
  end

  def article_page?
    content_page? && current_page.data.layout.to_s == "article"
  end

  def seo_dates_for(page = current_page)
    SeoDates.for(page.request_path)
  end

  def seo_json_ld
    graphs = []
    graphs << website_json_ld if homepage?
    graphs << person_json_ld if homepage? || article_page?
    graphs << webpage_json_ld unless article_page?
    graphs << article_json_ld if article_page?
    graphs << breadcrumb_json_ld if content_page? && !homepage?
    { "@context" => "https://schema.org", "@graph" => graphs.compact }
  end

  def seo_json_ld_tag
    tag.script(json_escape(seo_json_ld.to_json).html_safe, type: "application/ld+json") # rubocop:disable Rails/OutputSafety
  end

  def previous_article
    sibling_navigation[:previous]
  end

  def next_article
    sibling_navigation[:next]
  end

  def published_sibling_articles
    return [] unless content_page? && current_page.parent

    current_page.parent.children
                .select { |child| child.data.published && child.data.layout.to_s == "article" }
                .sort_by { |child| child.data.order.to_i }
  end

  private
    def homepage?
      content_page? && canonical_path(current_page.request_path) == "/"
    end

    def default_content_title
      title = current_page.data.title.to_s
      return HOME_TITLE if homepage?
      return title if title.include?(SITE_NAME)

      "#{title} | #{SITE_NAME}"
    end

    def fallback_content_description
      title = current_page.data.title.to_s
      subtitle = current_page.data.subtitle.to_s
      return "#{title}。#{subtitle}" if subtitle.present?

      "#{title}について、Hotwire・Turbo・Stimulusの観点から解説します。"
    end

    def sibling_navigation
      articles = published_sibling_articles
      index = articles.index { |page| page.request_path == current_page.request_path }
      return { previous: nil, next: nil } unless index

      {
        previous: index.positive? ? articles[index - 1] : nil,
        next: index < articles.length - 1 ? articles[index + 1] : nil
      }
    end

    def website_json_ld
      {
        "@type" => "WebSite",
        "@id" => "#{SITE_ORIGIN}/#website",
        "name" => SITE_NAME,
        "url" => "#{SITE_ORIGIN}/",
        "inLanguage" => "ja",
        "description" => seo_description,
        "publisher" => { "@id" => "#{SITE_ORIGIN}/#person" }
      }
    end

    def person_json_ld
      {
        "@type" => "Person",
        "@id" => "#{SITE_ORIGIN}/#person",
        "name" => AUTHOR_NAME,
        "url" => "#{SITE_ORIGIN}/",
        "sameAs" => [
          "https://x.com/naofumi",
          "https://github.com/naofumi"
        ]
      }
    end

    def webpage_json_ld
      {
        "@type" => homepage? ? "WebPage" : "CollectionPage",
        "@id" => "#{canonical_url}#webpage",
        "url" => canonical_url,
        "name" => seo_title,
        "description" => seo_description,
        "inLanguage" => "ja",
        "isPartOf" => { "@id" => "#{SITE_ORIGIN}/#website" }
      }
    end

    def article_json_ld
      dates = seo_dates_for
      data = {
        "@type" => "TechArticle",
        "@id" => "#{canonical_url}#article",
        "headline" => current_page.data.title,
        "description" => seo_description,
        "inLanguage" => "ja",
        "url" => canonical_url,
        "mainEntityOfPage" => canonical_url,
        "author" => { "@id" => "#{SITE_ORIGIN}/#person" },
        "publisher" => { "@id" => "#{SITE_ORIGIN}/#person" },
        "image" => image_url("ogp.webp")
      }
      data["datePublished"] = dates["published"] if dates["published"].present?
      data["dateModified"] = dates["modified"] if dates["modified"].present?
      data
    end

    def breadcrumb_json_ld
      items = [ { name: "Home", path: "/" } ]
      ancestors = current_page.parents[0..-2].reverse.compact
      (ancestors + [ current_page ]).each do |page|
        path = canonical_path(page.request_path)
        next if path == "/"

        items << { name: page.data.title.presence || path, path: path }
      end

      {
        "@type" => "BreadcrumbList",
        "itemListElement" => items.each_with_index.map do |item, index|
          url = item[:path] == "/" ? "#{SITE_ORIGIN}/" : "#{SITE_ORIGIN}#{item[:path]}"
          {
            "@type" => "ListItem",
            "position" => index + 1,
            "name" => item[:name],
            "item" => url
          }
        end
      }
    end
end
