require "rails_helper"

describe DeviceReport do
  ipad = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.7.5 Safari/605.1.15"
  iphone = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.2 Mobile/15E148 Safari/604.1"
  android = "Mozilla/5.0 (Linux; Android 14; SM-X200) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

  it "tells an iPad from a Mac by its touch points, since both say Macintosh" do
    DeviceReport.new("user_agent" => ipad, "touch_points" => "5", "viewport" => "1180x820").summary.
      should eq("iPad · Safari 18.7 · 1180×820")
    DeviceReport.new("user_agent" => ipad, "touch_points" => "0").kind.should eq("Mac")
  end

  it "names a phone, its system and an installed app" do
    DeviceReport.new("user_agent" => iphone, "touch_points" => "5", "viewport" => "390x664", "standalone" => "true").summary.
      should eq("iPhone · iOS 18.2 · Safari 18.2 · 390×664 · #{I18n.t("device_report.installed")}")
    DeviceReport.new("user_agent" => android).summary.should eq("Android таблет · Android 14 · Chrome 131")
  end

  it "keeps only the fields it knows from what the page sent, and survives junk" do
    request = instance_double(ActionDispatch::Request, user_agent: iphone)

    DeviceReport.capture(request, { touch_points: 5, viewport: "390x664", password: "x" }.to_json).
      should eq("user_agent" => iphone, "touch_points" => "5", "viewport" => "390x664")
    DeviceReport.capture(request, "not json").should eq("user_agent" => iphone)
  end
end
