import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["icon"]

    connect() {
        this.applyTheme(this.currentTheme)
    }

    toggle() {
        const next = this.currentTheme === "dark" ? "light" : "dark"
        localStorage.setItem("theme", next)
        this.applyTheme(next)
    }

    applyTheme(theme) {
        document.documentElement.setAttribute("data-theme", theme)
        if (this.hasIconTarget) {
            this.iconTarget.textContent = theme === "dark" ? "☀️" : "🌙"
            this.element.setAttribute("aria-label", theme === "dark" ? "Switch to light theme" : "Switch to dark theme")
        }
    }

    get currentTheme() {
        return localStorage.getItem("theme") || "dark"
    }
}
