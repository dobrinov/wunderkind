import { Controller } from "@hotwired/stimulus"

// Picture choice: tap one picture. {tile: id} is the answer state (the id is
// the masked token the page was given). The hidden field stays empty until a
// tile is chosen, which keeps „Провери“ from sending an empty answer. A flashed
// scene hides after `flash` ms; „Покажи пак“ shows it again for as long.
export default class extends Controller {
  static targets = ["hidden", "scene"]
  static values = { flash: Number }

  connect() {
    if (this.flashValue && this.hasSceneTarget) this.hideLater()
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  choose(event) {
    const chosen = event.currentTarget
    this.element.querySelectorAll(".pic-tile").forEach((tile) => {
      const on = tile === chosen
      tile.classList.toggle("is-chosen", on)
      tile.setAttribute("aria-pressed", on)
    })
    this.hiddenTarget.value = JSON.stringify({ tile: chosen.dataset.tile })
  }

  again() {
    this.hideLater()
  }

  hideLater() {
    this.sceneTarget.classList.remove("is-hidden")
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.sceneTarget.classList.add("is-hidden"), this.flashValue)
  }
}
