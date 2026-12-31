class CanonicalPathRedirect
  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)
    return @app.call(env) unless request.get? || request.head?

    original = request.path_info
    canonical = canonicalize(original)
    return @app.call(env) if canonical == original

    location = canonical
    location = "#{location}?#{request.query_string}" if request.query_string.present?
    [ 301, { "location" => location, "content-type" => "text/html; charset=utf-8" }, [ "Moved Permanently" ] ]
  end

  private
    def canonicalize(path)
      cleaned = path.to_s.sub(%r{/+\z}, "")
      cleaned = "/" if cleaned.blank?
      cleaned = cleaned.sub(%r{/index\.html\z}i, "")
      cleaned = "/" if cleaned.blank?
      cleaned = cleaned.sub(/\.html\z/i, "")
      cleaned = "/" if cleaned.blank?
      cleaned
    end
end
