/*
 * SessionReady: keep up regular practice on the tunes you play in sessions.
 * Copyright (C) 2026 Graham Lee
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import { Controller } from "@hotwired/stimulus"

// Below this width (in CSS pixels), break the score into short lines so the notes stay legible
const NARROW = 600
const BARS_PER_NARROW_LINE = 2

const BARLINE = /(\|:|:\||::|\|\||\|\]|\[\||\|)/
const NOTES = /[A-Ga-gzxZ]/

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
        this.render(renderer)
        if (this.hasFallbackTarget) {
          this.fallbackTarget.hidden = true
        }
      }
    } catch (_error) {
      // Keep the ABC text fallback visible if abcjs cannot load
    }
  }

  render(renderer) {
    // The page already shows the Title, so leave it off the score
    const abc = this.abcValue.replace(/^T:.*\n/gm, "")
    const options = { responsive: "resize", ariaLabel: "Sheet music", paddingleft: 0, paddingright: 0 }
    const width = this.canvasTarget.clientWidth
    const narrow = width > 0 && width < NARROW

    renderer.renderAbc(
      this.canvasTarget,
      narrow ? this.shortLines(abc) : abc,
      narrow ? { ...options, staffwidth: width, format: { stretchlast: true } } : options
    )
  }

  // abcjs's own line wrapping counts an opening |: as a bar, so re-break each line here
  shortLines(abc) {
    if (/^w:/m.test(abc)) {
      return abc // breaking lines would separate words from their notes
    }

    return abc
      .split("\n")
      .map((line) => (/^([A-Za-z]:|%)/.test(line) ? line : this.breakLine(line)))
      .join("\n")
  }

  breakLine(line) {
    const tokens = line.split(BARLINE)
    const [first, second] = tokens.filter((token) => NOTES.test(token))
    let bars = second && first.length * 2 < second.length ? -1 : 0 // a pickup is not a full bar
    let current = ""
    const lines = []

    tokens.forEach((token) => {
      if (NOTES.test(token)) {
        if (bars === BARS_PER_NARROW_LINE) {
          const repeat = current.trimEnd().endsWith("|:")
          const ending = repeat ? current.trimEnd().slice(0, -2) : current
          // A |: that also closes the bar leaves a plain barline behind
          lines.push(repeat && !/[|\]]\s*$/.test(ending) ? `${ending}|` : ending)
          current = repeat ? "|:" : ""
          bars = 0
          if (/^\d/.test(token)) {
            current += "[" // first and second endings need a bracket at the start of a line
          }
        }
        bars += 1
      }
      current += token
    })

    return [...lines, current].join("\n")
  }
}
