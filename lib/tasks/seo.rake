namespace :seo do
  desc "Refresh config/seo_dates.yml and public/sitemap.xml from published pages and git history"
  task refresh: :environment do
    dates = {}
    published_pages.each do |page|
      path = content_file_for(page)
      dates[page.request_path] = {
        "published" => git_date(path, first: true),
        "modified" => git_date(path, first: false)
      }.compact
    end

    Rails.root.join("config/seo_dates.yml").write(dates.to_yaml)
    SeoDates.reload!
    write_sitemap(dates)
    puts "Wrote #{dates.size} date entries and public/sitemap.xml"
  end

  def published_pages
    Sitepress.site.resources
             .select { |page| html_page?(page) && page.data.published }
             .sort_by(&:request_path)
  end

  def html_page?(page)
    page.asset.path.to_s.match?(/\.html(\.|$)/)
  end

  def content_file_for(page)
    Pathname.new(page.asset.path).relative_path_from(Rails.root).to_s
  end

  def git_date(path, first:)
    return unless Rails.root.join(".git").directory?

    args = if first
      [ "git", "log", "--follow", "--diff-filter=A", "--format=%cI", "--", path ]
    else
      [ "git", "log", "-1", "--format=%cI", "--", path ]
    end
    output = IO.popen(args, chdir: Rails.root.to_s, err: File::NULL, &:read).to_s.strip
    dates = output.lines.map(&:strip).compact_blank
    first ? dates.last : dates.first
  end

  def write_sitemap(dates)
    origin = SeoHelper::SITE_ORIGIN
    xml = +%(<?xml version="1.0" encoding="UTF-8"?>\n)
    xml << %(<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n)
    published_pages.each do |page|
      loc = page.request_path == "/" ? "#{origin}/" : "#{origin}#{page.request_path}"
      xml << "  <url>\n"
      xml << "    <loc>#{loc}</loc>\n"
      modified = dates.dig(page.request_path, "modified")
      xml << "    <lastmod>#{modified[0, 10]}</lastmod>\n" if modified.present?
      xml << "  </url>\n"
    end
    xml << "</urlset>\n"
    Rails.public_path.join("sitemap.xml").write(xml)
  end
end
