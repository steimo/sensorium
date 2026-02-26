import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["picker"]

    navigate() {
        const date = this.pickerTarget.value
        if (date) {
            const url = new URL(window.location.href)
            url.searchParams.set("date", date)
            const period = this.pickerTarget.dataset.period
            if (period) {
                url.searchParams.set("period", period)
            }
            window.location.href = url.toString()
        }
    }
}
