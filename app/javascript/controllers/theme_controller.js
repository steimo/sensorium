import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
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
        this.element.setAttribute("aria-label", theme === "dark" ? "Switch to light theme" : "Switch to dark theme")
    }

    get currentTheme() {
        return localStorage.getItem("theme") || "dark"
    }
}
