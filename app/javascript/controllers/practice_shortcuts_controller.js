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
