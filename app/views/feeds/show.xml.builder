xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.feed xmlns: "http://www.w3.org/2005/Atom" do
  xml.title SeoHelper::SITE_NAME
  xml.subtitle SeoHelper::DEFAULT_DESCRIPTION
  xml.id "#{SeoHelper::SITE_ORIGIN}/"
  xml.link href: "#{SeoHelper::SITE_ORIGIN}/feed.xml", rel: "self", type: "application/atom+xml"
  xml.link href: "#{SeoHelper::SITE_ORIGIN}/", rel: "alternate", type: "text/html"
  xml.updated(@updated_at.presence || Time.current.iso8601)
  xml.author do
    xml.name SeoHelper::AUTHOR_NAME
  end

  @pages.each do |page|
    dates = SeoDates.for(page.request_path)
    url = page.request_path == "/" ? "#{SeoHelper::SITE_ORIGIN}/" : "#{SeoHelper::SITE_ORIGIN}#{page.request_path}"
    xml.entry do
      xml.title page.data.seo_title.presence || page.data.title
      xml.id url
      xml.link href: url, rel: "alternate", type: "text/html"
      xml.updated(dates["modified"].presence || dates["published"].presence || Time.current.iso8601)
      xml.published dates["published"] if dates["published"].present?
      xml.summary page.data.description.presence || page.data.subtitle.presence || page.data.title
      xml.author do
        xml.name SeoHelper::AUTHOR_NAME
      end
    end
  end
end
