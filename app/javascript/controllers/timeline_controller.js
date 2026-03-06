import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container", "track"]

    connect() {
        this.centerOnFocus()
    }

    centerOnFocus() {
        const focus = this.element.querySelector("[data-timeline-selected]") ||
                      this.element.querySelector("[data-timeline-today]")
        if (!focus) return

        const container = this.containerTarget
        const containerRect = container.getBoundingClientRect()
        const focusRect = focus.getBoundingClientRect()

        const focusOffsetFromContainer = focusRect.left - containerRect.left + container.scrollLeft
        const scrollLeft = focusOffsetFromContainer - container.clientWidth / 2 + focus.offsetWidth / 2
        container.scrollLeft = Math.max(0, scrollLeft)
    }
}