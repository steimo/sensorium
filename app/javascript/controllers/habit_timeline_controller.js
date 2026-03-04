import {Controller} from "@hotwired/stimulus"

const LEFT_MARGIN = 8
const RIGHT_MARGIN = 20
const TOP_MARGIN = 24
const BOTTOM_MARGIN = 32
const ROW_HEIGHT = 36
const DAY_WIDTH = 22
const MAX_DOT_RADIUS = 9
const MIN_DOT_RADIUS = 3
const DEFAULT_DOT_RADIUS = (MIN_DOT_RADIUS + MAX_DOT_RADIUS) / 2
const TOOLTIP_OFFSET_X = 12

export default class extends Controller {
    static targets = ["chart", "scrollContainer", "yLabels", "legend"]
    static values = {chartData: String}

    connect() {
        this.parsedData = this.parseData()
        if (!this.parsedData) return
        this.render()
        this.scrollToToday()
    }

    parseData() {
        try {
            return JSON.parse(this.chartDataValue)
        } catch (_e) {
            return null
        }
    }

    render() {
        const {senses, data, today, days} = this.parsedData
        if (!senses || senses.length === 0) {
            this.renderEmpty()
            return
        }

        const dates = this.buildDateRange(today, days)
        const svgWidth = LEFT_MARGIN + dates.length * DAY_WIDTH + RIGHT_MARGIN
        const svgHeight = TOP_MARGIN + senses.length * ROW_HEIGHT + BOTTOM_MARGIN

        const svg = this.chartTarget
        svg.setAttribute("width", svgWidth)
        svg.setAttribute("height", svgHeight)
        svg.setAttribute("viewBox", `0 0 ${svgWidth} ${svgHeight}`)
        svg.style.minWidth = `${svgWidth}px`
        svg.style.display = "block"

        let maxDuration = 0
        senses.forEach(sense => {
            const senseData = data[sense.id] || {}
            Object.values(senseData).forEach(dur => {
                if (dur > maxDuration) maxDuration = dur
            })
        })

        // Draw day columns: grid lines and date labels
        dates.forEach((date, i) => {
            const x = LEFT_MARGIN + i * DAY_WIDTH + DAY_WIDTH / 2
            const isToday = date === today
            const gridLine = this.svgEl("line", {
                x1: x, y1: TOP_MARGIN / 2,
                x2: x, y2: TOP_MARGIN + senses.length * ROW_HEIGHT,
                stroke: isToday ? "var(--foreground-color)" : "var(--half-way-shade)",
                "stroke-width": isToday ? 1 : 0.3,
                "stroke-opacity": isToday ? 0.4 : 0.5
            })
            svg.appendChild(gridLine)

            const daysFromEnd = dates.length - 1 - i
            if (daysFromEnd % 7 === 0 || isToday) {
                const d = new Date(date + "T00:00:00")
                const labelText = isToday ? "Today" : `${d.getMonth() + 1}/${d.getDate()}`
                const label = this.svgEl("text", {
                    x: x,
                    y: TOP_MARGIN + senses.length * ROW_HEIGHT + 18,
                    "text-anchor": "middle",
                    "font-size": 10,
                    fill: isToday ? "var(--foreground-color)" : "var(--half-way-shade)",
                    "font-weight": isToday ? "bold" : "normal"
                })
                label.textContent = labelText
                svg.appendChild(label)
            }
        })

        // Draw a row per sense
        senses.forEach((sense, rowIndex) => {
            const y = TOP_MARGIN + rowIndex * ROW_HEIGHT + ROW_HEIGHT / 2
            const senseData = data[sense.id] || {}
            const senseColor = sense.color || "currentColor"

            // Baseline for this sense row
            const baseline = this.svgEl("line", {
                x1: LEFT_MARGIN, y1: y,
                x2: LEFT_MARGIN + dates.length * DAY_WIDTH, y2: y,
                stroke: senseColor,
                "stroke-width": 0.5,
                "stroke-opacity": 0.3
            })
            svg.appendChild(baseline)

            // Draw streak lines and dots
            let prevActiveX = null
            dates.forEach((date, i) => {
                const duration = senseData[date] || 0
                const x = LEFT_MARGIN + i * DAY_WIDTH + DAY_WIDTH / 2

                if (duration > 0) {
                    if (prevActiveX !== null) {
                        const streakLine = this.svgEl("line", {
                            x1: prevActiveX, y1: y,
                            x2: x, y2: y,
                            stroke: senseColor,
                            "stroke-width": 2,
                            "stroke-linecap": "round",
                            "stroke-opacity": 0.7
                        })
                        svg.appendChild(streakLine)
                    }

                    const radius = maxDuration > 0
                        ? MIN_DOT_RADIUS + (MAX_DOT_RADIUS - MIN_DOT_RADIUS) * Math.sqrt(duration / maxDuration)
                        : DEFAULT_DOT_RADIUS

                    const circle = this.svgEl("circle", {
                        cx: x, cy: y, r: radius,
                        fill: senseColor,
                        "fill-opacity": 0.85,
                        stroke: "var(--background-color)",
                        "stroke-width": 1.5,
                        style: "cursor: pointer"
                    })

                    const dObj = new Date(date + "T00:00:00")
                    const dateLabel = date === today
                        ? "Today"
                        : dObj.toLocaleDateString("en-US", {month: "short", day: "numeric"})
                    const mins = Math.round(duration / 60)
                    const hours = (duration / 3600).toFixed(1)
                    const durationStr = duration >= 3600 ? `${hours}h` : `${mins}m`
                    const tipText = `${sense.name} · ${dateLabel}: ${durationStr}`

                    circle.addEventListener("mouseenter", (e) => this.showTooltip(e, tipText))
                    circle.addEventListener("mouseleave", () => this.hideTooltip())

                    svg.appendChild(circle)
                    prevActiveX = x
                } else {
                    prevActiveX = null
                }
            })
        })

        this.renderYLabels(senses)
        this.renderLegend(senses)
        this.createTooltip()
    }

    renderYLabels(senses) {
        const container = this.yLabelsTarget
        container.style.paddingTop = `${TOP_MARGIN}px`
        senses.forEach(sense => {
            const item = document.createElement("div")
            item.className = "flex items-center justify-end pr-2"
            item.style.height = `${ROW_HEIGHT}px`
            item.style.color = sense.color || "var(--foreground-color)"
            item.style.fontSize = "11px"
            item.style.fontWeight = "500"
            item.style.minWidth = "72px"
            item.style.maxWidth = "88px"
            item.style.overflow = "hidden"
            item.style.textOverflow = "ellipsis"
            item.style.whiteSpace = "nowrap"
            item.textContent = sense.name
            container.appendChild(item)
        })
    }

    renderEmpty() {
        const svg = this.chartTarget
        svg.setAttribute("width", 400)
        svg.setAttribute("height", 60)
        svg.style.display = "block"
        const text = this.svgEl("text", {
            x: 200, y: 35,
            "text-anchor": "middle",
            "font-size": 12,
            fill: "var(--half-way-shade)"
        })
        text.textContent = "No activity data yet. Start tracking to see your streaks!"
        svg.appendChild(text)
    }

    renderLegend(senses) {
        const legend = this.legendTarget
        senses.forEach(sense => {
            const item = document.createElement("div")
            item.className = "flex items-center gap-1.5 text-xs"
            const dot = document.createElement("span")
            dot.style.cssText = `display:inline-block; width:10px; height:10px; border-radius:50%; background:${sense.color || "currentColor"};`
            const name = document.createElement("span")
            name.style.color = "var(--foreground-color)"
            name.textContent = sense.name
            item.appendChild(dot)
            item.appendChild(name)
            legend.appendChild(item)
        })
    }

    createTooltip() {
        this.tooltip = document.createElement("div")
        this.tooltip.className = "hidden absolute z-50 pointer-events-none text-xs px-2 py-1 rounded shadow-md"
        this.tooltip.style.cssText = "background: var(--background-color); color: var(--foreground-color); border: 1px solid var(--half-way-shade); white-space: nowrap;"
        this.scrollContainerTarget.style.position = "relative"
        this.scrollContainerTarget.appendChild(this.tooltip)
    }

    showTooltip(event, text) {
        if (!this.tooltip) return
        this.tooltip.textContent = text
        this.tooltip.classList.remove("hidden")
        const containerRect = this.scrollContainerTarget.getBoundingClientRect()
        const x = event.clientX - containerRect.left + this.scrollContainerTarget.scrollLeft + TOOLTIP_OFFSET_X
        const y = event.clientY - containerRect.top - 32
        this.tooltip.style.left = `${x}px`
        this.tooltip.style.top = `${y}px`
    }

    hideTooltip() {
        if (this.tooltip) this.tooltip.classList.add("hidden")
    }

    scrollToToday() {
        const container = this.scrollContainerTarget
        container.scrollLeft = container.scrollWidth - container.clientWidth
    }

    buildDateRange(today, days) {
        const result = []
        const end = new Date(today + "T00:00:00")
        for (let i = days - 1; i >= 0; i--) {
            const d = new Date(end)
            d.setDate(d.getDate() - i)
            result.push(d.toISOString().split("T")[0])
        }
        return result
    }

    svgEl(tag, attrs) {
        const el = document.createElementNS("http://www.w3.org/2000/svg", tag)
        Object.entries(attrs).forEach(([k, v]) => el.setAttribute(k, v))
        return el
    }
}
