import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "form"]

  showForm() {
    this.contentTarget.classList.add("hidden")
    this.formTarget.classList.remove("hidden")
  }

  hideForm() {
    this.formTarget.classList.add("hidden")
    this.contentTarget.classList.remove("hidden")
  }

  // Called when turbo successfully processes a form submission
  handleSuccess(event) {
    // The Turbo Stream response will handle updating the card
    // We just need to reset the state
    this.hideForm()
  }

  // Called when form submission fails
  handleError(event) {
    // Keep the form visible so user can see errors and retry
    console.error("Form submission failed", event)
  }
}
