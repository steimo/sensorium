import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container"]

    connect() {
        this.centerToday()
    }

    centerToday() {
        const today = this.element.querySelector("[data-timeline-today]")
        if (!today) return

        const container = this.containerTarget
        const scrollLeft = today.offsetLeft - container.clientWidth / 2 + today.offsetWidth / 2
        container.scrollLeft = Math.max(0, scrollLeft)
    }
}
