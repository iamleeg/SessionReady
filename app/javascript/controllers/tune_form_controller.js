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
  static targets = ["beatsPerBar", "beatUnit", "lengthPreset", "customLengthWrapper"]
  static values = { timeSignatures: Object }

  connect() {
    this.lengthChanged()
  }

  typeChanged(event) {
    const selectedType = event.target.value
    const defaults = this.timeSignaturesValue[selectedType]
    if (defaults) {
      this.beatsPerBarTarget.value = defaults[0]
      this.beatUnitTarget.value = defaults[1]
    }
  }

  lengthChanged() {
    const isCustom = this.lengthPresetTarget.value === "custom"
    this.customLengthWrapperTarget.hidden = !isCustom
  }
}
