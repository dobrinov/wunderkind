import { Controller } from "@hotwired/stimulus"

// Fills a report form's hidden `device` field with what the page can see of
// the device it is on, so the team can tell an iPad from a Mac (iPadOS sends
// a Mac's user agent) and a phone held upright from a laptop: touch points,
// the screen and the window in CSS pixels, the pixel ratio, and whether the
// app runs installed. The server adds the user agent (DeviceReport).
export default class extends Controller {
  connect() {
    const screen = window.screen || {}
    this.element.value = JSON.stringify({
      touch_points: navigator.maxTouchPoints || 0,
      screen: `${screen.width}x${screen.height}`,
      viewport: `${window.innerWidth}x${window.innerHeight}`,
      pixel_ratio: window.devicePixelRatio || 1,
      standalone: window.matchMedia?.("(display-mode: standalone)").matches || navigator.standalone === true,
      language: navigator.language
    })
  }
}
