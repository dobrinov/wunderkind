import { Controller } from "@hotwired/stimulus"

// A picture scene is one line, read left to right: a pattern and its gap, a
// sum, two amounts and the sign between them. Wrapped on a phone it read
// wrong (a pattern of eight as six and two, the „?“ under the row, a
// comparison as two problems), so the line does not wrap and is scaled down
// to the width it has instead. Used by the widget and by the feedback card.
//
// Scaled too far, a five-year-old cannot see the ducks, so before that a long
// counting row folds into two lines (9 as 5 and 4, which still counts), and a
// scene that would still shrink under MIN_ZOOM wraps after all, unless it is a
// sentence (a „?“, a sign or an arrow in it): what wraps is pictures standing
// side by side, three scales to compare, never a sum split in two.
const TIGHT_ZOOM = 0.75
const MIN_ZOOM = 0.6
const SENTENCE = ".pic-slot, .pic-op, .pic-arrow"

export default class extends Controller {
  static targets = ["line"]

  connect() {
    this.width = null
    this.observer = new ResizeObserver(() => this.fit())
    this.observer.observe(this.element)
    document.fonts?.ready.then(() => this.fit(true))
  }

  disconnect() {
    this.observer.disconnect()
  }

  // Only a change of width matters: the zoom itself changes the height.
  fit(force = false) {
    const width = this.element.clientWidth
    if (!force && width === this.width) return
    this.width = width

    const line = this.lineTarget
    const style = getComputedStyle(this.element)
    const room = width - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight)

    line.classList.remove("is-wrapping")
    this.rows.forEach((row) => { row.style.maxWidth = row.dataset.maxWidth || "" })
    if (this.shrink(line, room) >= TIGHT_ZOOM) return

    line.style.zoom = ""
    this.foldRows()
    if (this.shrink(line, room) >= MIN_ZOOM || line.querySelector(SENTENCE)) return

    line.classList.add("is-wrapping")
    this.shrink(line, room)
  }

  // Emoji and text do not shrink exactly with the zoom, so measure what was
  // drawn and correct, a pass or two at most.
  shrink(line, room) {
    line.style.zoom = ""
    let zoom = 1
    for (let pass = 0; pass < 3; pass++) {
      const drawn = Math.max(line.getBoundingClientRect().width, line.scrollWidth * zoom)
      if (drawn <= room + 0.5) break
      zoom = Math.floor(zoom * (room / drawn) * 100) / 100
      line.style.zoom = zoom
    }
    return zoom
  }

  get rows() {
    return this.lineTarget.querySelectorAll(".pic-row")
  }

  foldRows() {
    this.rows.forEach((row) => {
      const glyphs = row.children
      // A row spaced on purpose (pic-row-nowrap) hides its count in its length.
      if (glyphs.length <= 5 || row.classList.contains("pic-row-nowrap")) return

      row.dataset.maxWidth ??= row.style.maxWidth
      const perLine = Math.ceil(glyphs.length / 2)
      const gap = parseFloat(getComputedStyle(row).columnGap) || 0
      const glyph = Math.max(...[...glyphs].map((one) => one.getBoundingClientRect().width))
      // Room for perLine glyphs and most of another, never a whole one more.
      row.style.maxWidth = `${((perLine + 1) * glyph) + ((perLine - 1) * gap) - 1}px`
    })
  }
}
