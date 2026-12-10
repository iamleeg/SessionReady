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

export default class extends Controller {
  static targets = ["action"]

  handleKeydown(event) {
    if (event.repeat || event.metaKey || event.ctrlKey || event.altKey) {
      return
    }

    if (this.isEditableTarget(event.target)) {
      return
    }

    const shortcut = event.key === " " || event.code === "Space" ? "Space" : event.key.toLowerCase()
    if (shortcut === "Space" && event.target.closest?.("button, summary")) {
      // Space must activate whichever button has focus
      return
    }

    const button = this.actionTargets.find((el) => el.dataset.shortcut === shortcut)
    if (!button) {
      return
    }

    event.preventDefault()
    button.click()
  }

  isEditableTarget(element) {
    if (!element) {
      return false
    }

    const tagName = element.tagName
    return (
      tagName === "INPUT" ||
      tagName === "TEXTAREA" ||
      tagName === "SELECT" ||
      element.isContentEditable
    )
  }
}
