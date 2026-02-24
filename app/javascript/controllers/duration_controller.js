import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input", "unit"]

    connect() {
        this.updateStep()
    }

    switchUnit() {
        const currentValue = parseFloat(this.inputTarget.value) || 0
        const unit = this.unitTarget.value

        if (unit === "hours") {
            this.inputTarget.value = (currentValue / 60).toFixed(2)
        } else {
            this.inputTarget.value = Math.round(currentValue * 60)
        }
        this.updateStep()
    }

    updateStep() {
        const unit = this.unitTarget.value
        if (unit === "hours") {
            this.inputTarget.step = "0.25"
            this.inputTarget.min = "0"
            this.inputTarget.max = "24"
        } else {
            this.inputTarget.step = "5"
            this.inputTarget.min = "0"
            this.inputTarget.max = "1440"
        }
    }
}
