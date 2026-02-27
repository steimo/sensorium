import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input"]
    static values = {basePath: String}

    pick() {
        if (typeof this.inputTarget.showPicker === "function") {
            this.inputTarget.showPicker()
        } else {
            this.inputTarget.click()
        }
    }

    navigate(event) {
        const date = event.target.value
        if (date) {
            window.location.href = `${this.basePathValue}?date=${date}`
        }
    }
}
