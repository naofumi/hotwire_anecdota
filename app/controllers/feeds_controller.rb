class FeedsController < ApplicationController
  def show
    @pages = published_content_pages
    @updated_at = @pages.filter_map { |page| SeoDates.for(page.request_path)["modified"] }.max
    render formats: :xml
  end

  private
    def published_content_pages
      Sitepress.site.resources
               .select { |page| page.asset.path.to_s.match?(/\.html(\.|$)/) && page.data.published }
               .sort_by { |page| SeoDates.for(page.request_path)["modified"].to_s }
               .reverse
    end
end
