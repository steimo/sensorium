import { Controller } from "@hotwired/stimulus"

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

export default class extends Controller {
    static targets = ["container", "track", "beforeSentinel", "afterSentinel"]
    static values = { year: Number, url: String, dashboardUrl: String }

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

        const response = await fetch(url, { headers: { Accept: "application/json" } })
        if (!response.ok) return false

        const data = await response.json()
        const nodes = this.buildYearNodes(data)

        if (position === "before") {
            const container = this.containerTarget
            const prevScrollLeft = container.scrollLeft
            const prevScrollWidth = container.scrollWidth
            this.beforeSentinelTarget.after(...nodes)
            container.scrollLeft = prevScrollLeft + (container.scrollWidth - prevScrollWidth)
        } else {
            this.afterSentinelTarget.before(...nodes)
        }

        return true
    }

    buildYearNodes({ year, today, selected_date, active_dates }) {
        const activeDatesSet = new Set(active_dates)
        const nodes = []
        const pad = (n) => String(n).padStart(2, "0")

        const d = new Date(year, 0, 1)
        const endMs = new Date(year, 11, 31).getTime()

        while (d.getTime() <= endMs) {
            const month = d.getMonth()
            const day = d.getDate()
            const iso = `${d.getFullYear()}-${pad(month + 1)}-${pad(day)}`

            const isToday = iso === today
            const isSelected = iso === selected_date
            const hasActivity = activeDatesSet.has(iso)

            const wrapper = document.createElement("div")
            wrapper.className = "flex flex-col items-center w-7"
            if (isSelected) wrapper.dataset.timelineSelected = "true"
            if (isToday) wrapper.dataset.timelineToday = "true"

            const label = document.createElement("span")
            label.className = "text-[9px] mb-1 leading-none"
            if (month === 0 && day === 1) {
                label.classList.add("text-[var(--half-way-shade)]")
                label.textContent = String(year)
            } else if (day === 1) {
                label.classList.add("text-[var(--half-way-shade)]")
                label.textContent = MONTHS[month]
            } else {
                label.classList.add("opacity-0")
                label.setAttribute("aria-hidden", "true")
                label.textContent = "x"
            }

            const link = document.createElement("a")
            link.href = `${this.dashboardUrlValue}?date=${iso}`
            link.className = "w-5 h-6 flex items-center justify-center rounded text-[10px] transition-colors "
            if (isSelected) {
                link.className += "bg-[var(--foreground-color-titles)] text-[var(--bg-main)] font-bold"
            } else if (isToday) {
                link.className += "ring-1 ring-[var(--foreground-color-titles)] text-[var(--foreground-color-titles)]"
            } else if (hasActivity) {
                link.className += "bg-[var(--bg-container)] text-[var(--foreground-color)]"
            } else {
                link.className += "text-[var(--half-way-shade)] hover:bg-[var(--bg-container-hover)]"
            }
            link.textContent = day

            wrapper.appendChild(label)
            wrapper.appendChild(link)
            nodes.push(wrapper)

            d.setDate(d.getDate() + 1)
        }

        return nodes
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
