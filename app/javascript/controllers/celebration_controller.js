import { Controller } from "@hotwired/stimulus"

// A won goal's celebration (goals/_celebration): opened with showModal as the
// page arrives, so it sits in the top layer with Esc and an inert page behind,
// and played by adding `.is-playing` a frame later — the entrance animations
// hang off that class, so `replay` (a parent previewing it) can run them again.
export default class extends Controller {
  connect() {
    if (!this.element.open) this.element.showModal()
    this.replay()
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  replay() {
    this.element.classList.remove("is-playing")
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.element.classList.add("is-playing"), 40)
  }

  close() {
    this.element.close()
  }

  // A parent's preview page has nothing behind the dialog: back to the list.
  closed() {
    const back = this.element.dataset.backUrl
    if (back) window.Turbo ? window.Turbo.visit(back) : (window.location.href = back)
  }
}
