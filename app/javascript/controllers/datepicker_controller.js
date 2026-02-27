import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input"]
    static values = { view: String }

    open() {
        this.inputTarget.showPicker()
    }

    navigate() {
        const date = this.inputTarget.value
        const url = new URL(window.location.href)
        url.searchParams.set("date", date)
        if (this.hasViewValue && this.viewValue) {
            url.searchParams.set("view", this.viewValue)
        }
        window.location.href = url.toString()
    }
}
