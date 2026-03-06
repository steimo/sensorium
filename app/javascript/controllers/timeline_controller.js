import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container", "track"]
    static values = { date: String }

    connect() {
        this.loadedYears = new Set()
        this.loading = false
        this.selectedDate = this.dateValue ? new Date(this.dateValue + "T00:00:00") : new Date()
        const year = this.selectedDate.getFullYear()
        this.loadYear(year).then(() => this.centerOnFocus())
        this.boundOnScroll = this.onScroll.bind(this)
        this.containerTarget.addEventListener("scroll", this.boundOnScroll)
    }

    disconnect() {
        this.containerTarget.removeEventListener("scroll", this.boundOnScroll)
    }

    async loadYear(year) {
        if (this.loadedYears.has(year) || this.loading) return
        this.loading = true

        const url = `/timeline?year=${year}&date=${this.dateValue || ""}`
        const response = await fetch(url, { headers: { "Accept": "text/html" } })
        const html = await response.text()

        const track = this.trackTarget
        const firstYearEl = track.querySelector("[data-timeline-year]")

        if (firstYearEl && parseInt(firstYearEl.dataset.timelineYear) > year) {
            const scrollWidthBefore = this.containerTarget.scrollWidth
            track.insertAdjacentHTML("afterbegin", html)
            this.containerTarget.scrollLeft += this.containerTarget.scrollWidth - scrollWidthBefore
        } else {
            track.insertAdjacentHTML("beforeend", html)
        }

        this.loadedYears.add(year)
        this.loading = false
    }

    onScroll() {
        if (this.loading) return
        const container = this.containerTarget
        const track = this.trackTarget

        if (container.scrollLeft < 200) {
            const firstYear = parseInt(track.querySelector("[data-timeline-year]")?.dataset.timelineYear)
            if (!isNaN(firstYear)) this.loadYear(firstYear - 1)
        }

        if (container.scrollLeft + container.clientWidth > container.scrollWidth - 200) {
            const allYears = [...track.querySelectorAll("[data-timeline-year]")]
            const lastYear = parseInt(allYears[allYears.length - 1]?.dataset.timelineYear)
            if (!isNaN(lastYear)) this.loadYear(lastYear + 1)
        }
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
