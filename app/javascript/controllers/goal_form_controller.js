import { Controller } from "@hotwired/stimulus"

// A parent's „Нова цел": asks the server for a fresh preview of what the child
// will see, and of how the goal would have gone over the last weeks, as the
// form changes. The preview is rendered by the home page's own partial
// (GoalsController#preview), never written here, so the two cannot word a goal
// differently. Nothing here is needed to set a goal; this is the polish.
export default class extends Controller {
  static values = { url: String }

  disconnect() {
    clearTimeout(this.timer)
  }

  // Debounced: a number typed digit by digit is one preview, not three.
  refresh() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.load(), 250)
  }

  load() {
    const frame = document.getElementById("goal_preview")
    if (!frame) return

    const data = new FormData(this.element)
    data.delete("authenticity_token")
    data.delete("return_to")
    const url = new URL(this.urlValue, window.location.origin)
    url.search = new URLSearchParams(data).toString()
    frame.src = url.toString()
  }
}
