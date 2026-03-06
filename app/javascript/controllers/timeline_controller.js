import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container", "track"]

    connect() {
        this.centerToday()
    }

    centerToday() {
        const today = this.element.querySelector("[data-timeline-today]")
        if (!today) return

        const container = this.containerTarget
        const track = this.trackTarget

        const containerRect = container.getBoundingClientRect()
        const todayRect = today.getBoundingClientRect()

        const todayOffsetFromContainer = todayRect.left - containerRect.left + container.scrollLeft
        const scrollLeft = todayOffsetFromContainer - container.clientWidth / 2 + today.offsetWidth / 2
        container.scrollLeft = Math.max(0, scrollLeft)
    }
}