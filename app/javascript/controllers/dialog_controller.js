import { Controller } from "@hotwired/stimulus"

// Opens the <dialog> it holds as a modal: showModal for the top layer, the
// focus trap, Esc and an inert page behind. A click on the backdrop (which is
// the dialog element itself, outside its content box) closes it.
export default class extends Controller {
  static targets = ["dialog"]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
