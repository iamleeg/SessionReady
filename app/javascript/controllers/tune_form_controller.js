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
