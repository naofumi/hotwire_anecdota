class SeoDates
  PATH = Rails.root.join("config/seo_dates.yml")

  def self.for(request_path)
    data[request_path.to_s] || {}
  end

  def self.data
    @data ||= load_data
  end

  def self.reload!
    @data = load_data
  end

  def self.load_data
    return {} unless PATH.exist?

    YAML.safe_load_file(PATH, permitted_classes: [ Date, Time ]) || {}
  end
  private_class_method :load_data
end
