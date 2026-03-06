import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container", "track", "beforeSentinel", "afterSentinel"]
    static values = { year: Number, url: String }

    async connect() {
        this.minYear = this.yearValue
        this.maxYear = this.yearValue
        await this.loadYear(this.yearValue, "after")
        this.setupObservers()
        this.centerOnFocus()
    }

    disconnect() {
        this.observer?.disconnect()
    }

    setupObservers() {
        this.observer = new IntersectionObserver(
            (entries) => entries.forEach(e => this.handleSentinel(e)),
            { root: this.containerTarget, threshold: 0 }
        )
        this.observer.observe(this.beforeSentinelTarget)
        this.observer.observe(this.afterSentinelTarget)
    }

    async handleSentinel(entry) {
        if (!entry.isIntersecting) return

        const isBefore = entry.target === this.beforeSentinelTarget
        const sentinel = isBefore ? this.beforeSentinelTarget : this.afterSentinelTarget

        this.observer.unobserve(sentinel)

        if (isBefore) {
            const year = this.minYear - 1
            if (await this.loadYear(year, "before")) this.minYear = year
        } else {
            const year = this.maxYear + 1
            if (await this.loadYear(year, "after")) this.maxYear = year
        }

        this.observer.observe(sentinel)
    }

    async loadYear(year, position) {
        const url = new URL(this.urlValue, window.location.origin)
        url.searchParams.set("year", year)
        const selectedDate = new URLSearchParams(window.location.search).get("date")
        if (selectedDate) url.searchParams.set("date", selectedDate)

        const response = await fetch(url, { headers: { Accept: "text/html" } })
        if (!response.ok) return false

        const html = await response.text()
        const temp = document.createElement("div")
        temp.innerHTML = html

        if (position === "before") {
            const container = this.containerTarget
            const prevScrollLeft = container.scrollLeft
            const prevScrollWidth = container.scrollWidth
            this.beforeSentinelTarget.after(...temp.childNodes)
            container.scrollLeft = prevScrollLeft + (container.scrollWidth - prevScrollWidth)
        } else {
            this.afterSentinelTarget.before(...temp.childNodes)
        }

        return true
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
