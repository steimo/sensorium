import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input", "unit"]

    connect() {
        this._previousUnit = this.unitTarget.value
        this.updateStep()
    }

    switchUnit() {
        const currentValue = parseFloat(this.inputTarget.value) || 0
        const fromUnit = this._previousUnit
        const toUnit = this.unitTarget.value

        const seconds = this.toSeconds(currentValue, fromUnit)
        this.inputTarget.value = this.fromSeconds(seconds, toUnit)

        this._previousUnit = toUnit
        this.updateStep()
    }

    toSeconds(value, unit) {
        if (unit === "hours")   return Math.round(value * 3600)
        if (unit === "minutes") return Math.round(value * 60)
        return Math.round(value)
    }

    fromSeconds(seconds, unit) {
        if (unit === "hours")   return (seconds / 3600).toFixed(2)
        if (unit === "minutes") return Math.round(seconds / 60)
        return seconds
    }

    updateStep() {
        const unit = this.unitTarget.value
        if (unit === "hours") {
            this.inputTarget.step = "0.25"
            this.inputTarget.min = "0"
            this.inputTarget.max = "24"
        } else if (unit === "minutes") {
            this.inputTarget.step = "1"
            this.inputTarget.min = "0"
            this.inputTarget.max = "1440"
        } else {
            this.inputTarget.step = "1"
            this.inputTarget.min = "0"
            this.inputTarget.max = "86400"
        }
    }
}
