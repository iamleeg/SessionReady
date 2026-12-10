import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["canvas", "fallback"]
  static values = { abc: String }

  async connect() {
    if (!this.abcValue) {
      return
    }

    try {
      const abcjs = await import("abcjs")
      const renderer = abcjs.default || abcjs
      if (renderer && typeof renderer.renderAbc === "function") {
        renderer.renderAbc(this.canvasTarget, this.abcValue, { responsive: "resize" })
        if (this.hasFallbackTarget) {
          this.fallbackTarget.hidden = true
        }
      }
    } catch (_error) {
      // Keep the ABC text fallback visible if abcjs cannot load
    }
  }
}
