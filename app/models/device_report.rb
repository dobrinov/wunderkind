# The device a question was reported from (question_reports.device): the
# user agent the server saw plus what the page measured (device_info_controller),
# read into a line the team can scan — „iPad · Safari 18 · 1180×820 ·
# приложение“. Nothing here is trusted for anything but reading: it is what
# the browser said about itself.
class DeviceReport
  CLIENT_KEYS = %w[touch_points screen viewport pixel_ratio standalone language].freeze

  # The stored hash, from the request and the form's JSON field.
  def self.capture(request, json)
    client = begin
      JSON.parse(json.to_s)
    rescue JSON::ParserError
      {}
    end
    client = client.is_a?(Hash) ? client.slice(*CLIENT_KEYS).transform_values { |value| value.to_s.first(40) } : {}
    { "user_agent" => request.user_agent.to_s.first(400) }.merge(client)
  end

  def initialize(data)
    @data = data || {}
  end

  def present?
    @data["user_agent"].present?
  end

  def user_agent = @data["user_agent"].to_s
  def viewport = @data["viewport"].presence
  def screen = @data["screen"].presence
  def standalone? = @data["standalone"].to_s == "true"
  def touch? = @data["touch_points"].to_i.positive?

  def kind
    case user_agent
    when /iPad/ then "iPad"
    when /iPhone/ then "iPhone"
    when /Android.*Mobile/ then "Android телефон"
    when /Android/ then "Android таблет"
    # iPadOS asks for desktop sites and says it is a Mac; a Mac has no touch.
    when /Macintosh/ then touch? ? "iPad" : "Mac"
    when /Windows/ then "Windows"
    when /CrOS/ then "Chromebook"
    when /Linux/ then "Linux"
    else "?"
    end
  end

  def browser
    case user_agent
    when %r{EdgA?/(\d+)} then "Edge #{$1}"
    when %r{SamsungBrowser/(\d+)} then "Samsung Internet #{$1}"
    when %r{(?:CriOS|Chrome)/(\d+)} then "Chrome #{$1}"
    when %r{(?:FxiOS|Firefox)/(\d+)} then "Firefox #{$1}"
    when %r{Version/(\d+(?:\.\d+)?).*Safari} then "Safari #{$1}"
    when /AppleWebKit/ then "WebKit"
    end
  end

  def os_version
    case user_agent
    when /OS (\d+)_(\d+)[^)]* like Mac OS X/ then "iOS #{$1}.#{$2}"
    when /Android (\d+(?:\.\d+)?)/ then "Android #{$1}"
    end
  end

  # One line: what it is, what it runs, the window the problem was drawn in.
  def summary
    [ kind, os_version, browser, viewport&.tr("x", "×"), (I18n.t("device_report.installed") if standalone?) ].compact.join(" · ")
  end
end
