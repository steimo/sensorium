import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input"]

    open() {
        try {
            this.inputTarget.showPicker()
        } catch {
            this.inputTarget.click()
        }
    }

    navigate(event) {
        const url = new URL(window.location.href)
        url.searchParams.set("date", event.target.value)
        window.location.href = url.toString()
    }
}
