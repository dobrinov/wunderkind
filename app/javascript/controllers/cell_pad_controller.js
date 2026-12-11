import { Controller } from "@hotwired/stimulus"

// The keypad under a widget made of boxes to type in (blanks, grid_fill,
// operation_chain). Those boxes are real <input>s, one per blank, but they
// ask for no system keyboard (inputmode="none"): on a tablet the letters
// keyboard came up, and children who could not find the digits on it typed
// „Петнайсет“ or mashed letters, or skipped the problem (a quarter of
// grid_fill answers were skips). Every blank in the bank holds a number, so
// these keys are enough: digits, a comma, a minus, the fraction bar, delete,
// and „next box“.
//
// A key types into the box that last had the focus (the first empty one if
// none has), at its caret, and fires the same `input` event a keystroke
// would, so the widget's own controller records it without knowing the
// keypad exists. A physical keyboard still types into the boxes as before.
export default class extends Controller {
  connect() {
    this.active = null
    this.touches = new Set()
  }

  // The box a key types into: the one last focused — or last touched, since
  // a box that raises no keyboard is the box the finger chose even before
  // the browser has moved the focus to it.
  track(event) {
    if (this.isBox(event.target)) this.active = event.target
  }

  // The plain editor's two-step, so a key never takes the focus off the box:
  // a mouse press is refused on pointerdown; a touch cannot be (Safari treats
  // a refused touch pointerdown as a cancelled tap), so it is refused at its
  // end and the click sent from here.
  keepFocus(event) {
    if (event.pointerType !== "touch") event.preventDefault()
  }

  // A finger that came down on a key. A touchend is a press only for a touch
  // that started here: a touch delivered twice (seen under automation in the
  // iOS Simulator) ends twice but starts once. The identifier alone cannot
  // tell a second tap from that, because Chrome numbers the first finger of
  // every new touch 0: on an Android tablet a guard on it threw away every
  // key after the first, and a box took one digit (ticket 31).
  touchStart(event) {
    for (const touch of event.changedTouches) this.touches.add(touch.identifier)
  }

  tap(event) {
    event.preventDefault()
    const touch = event.changedTouches?.[0]?.identifier
    if (touch !== undefined && !this.touches.delete(touch)) return
    event.currentTarget.click()
  }

  press(event) {
    // Stimulus reads "7" as the number 7.
    const key = String(event.params.key)
    const boxes = this.boxes()
    if (boxes.length === 0) return

    let box = this.active && this.active.isConnected ? this.active : (boxes.find((b) => b.value === "") || boxes[0])

    if (key === "next") {
      box = boxes[(boxes.indexOf(box) + 1) % boxes.length]
      this.focus(box)
      box.setSelectionRange(box.value.length, box.value.length)
      return
    }

    this.focus(box)
    const start = box.selectionStart ?? box.value.length
    const end = box.selectionEnd ?? start

    if (key === "backspace") {
      if (start === end && start === 0) return
      box.setRangeText("", start === end ? start - 1 : start, end, "end")
    } else {
      box.setRangeText(key, start, end, "end")
    }
    box.dispatchEvent(new Event("input", { bubbles: true }))
  }

  focus(box) {
    this.active = box
    if (document.activeElement !== box) box.focus({ preventScroll: true })
  }

  boxes() {
    return [ ...this.element.querySelectorAll("input") ].filter((input) => this.isBox(input))
  }

  isBox(element) {
    return element instanceof HTMLInputElement && element.type === "text" && !element.disabled
  }
}
