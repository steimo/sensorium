import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container"]

  connect() {
    // Close modal when clicking outside
    this.containerTarget.addEventListener("click", (e) => {
      if (e.target === this.containerTarget) {
        this.close()
      }
    })

    // Close modal on escape key
    this.escapeHandler = (e) => {
      if (e.key === "Escape") {
        this.close()
      }
    }
    document.addEventListener("keydown", this.escapeHandler)
  }

  disconnect() {
    document.removeEventListener("keydown", this.escapeHandler)
  }

  close() {
    this.element.remove()
  }
}
