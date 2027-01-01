require "test_helper"

class InternalContentLinksTest < ActionDispatch::IntegrationTest
  CONTENT_ROOT = Rails.root.join("app/content/pages")
  SITE_ORIGIN = "https://frontend.naofumi.dev".freeze
  MARKDOWN_LINK = /(?<!!)\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)/
  HREF = /href\s*=\s*["']([^"']+)["']/i
  FENCED_CODE = /```.*?```/m

  test "internal links on content pages resolve to a published route" do
    failures = []
    checked = 0

    content_pages.each do |page_path|
      extract_internal_targets(page_path).each do |target|
        checked += 1
        result = resolve_internal_target(target)
        failures << "#{relative_page(page_path)} -> #{target}: #{result}" if result
      end
    end

    assert_operator checked, :>, 0, "expected to find internal links on content pages"
    assert_empty failures, "Broken internal links:\n#{failures.join("\n")}"
  end

  private
    def content_pages
      Dir.glob(CONTENT_ROOT.join("**/*.{md,erb,html}"))
    end

    def relative_page(page_path)
      Pathname.new(page_path).relative_path_from(CONTENT_ROOT).to_s
    end

    def extract_internal_targets(page_path)
      text = File.read(page_path).gsub(FENCED_CODE, "")
      targets = text.scan(MARKDOWN_LINK).flatten + text.scan(HREF).flatten
      targets.filter_map { |target| normalize_internal_target(target) }.uniq
    end

    def normalize_internal_target(target)
      value = target.to_s.strip.delete_prefix("<").delete_suffix(">")
      return if value.blank? || value.start_with?("#", "mailto:", "tel:", "javascript:")

      if value.start_with?("http://", "https://")
        uri = URI.parse(value)
        return unless uri.host == URI.parse(SITE_ORIGIN).host

        value = uri.request_uri
      end

      return unless value.start_with?("/")

      value
    rescue URI::InvalidURIError
      nil
    end

    def resolve_internal_target(target)
      path = target.split("#", 2).first
      path = "/" if path.blank?

      get path
      redirect_hops = 0
      while response.redirect?
        redirect_hops += 1
        return "redirect loop after #{redirect_hops} hops" if redirect_hops > 5

        follow_redirect!
      end

      unless response.successful?
        return "expected 200 or redirect to 200, got #{response.status}"
      end

      unpublished_reason(path) || unpublished_reason(request.path)
    rescue AbstractController::ActionNotFound, ActionController::RoutingError
      "route not found"
    end

    def unpublished_reason(path)
      request_path = path.split("?", 2).first
      page = Sitepress.site.get(request_path)
      return if page.nil?
      return if page.data.published

      "content page is unpublished"
    end
end
