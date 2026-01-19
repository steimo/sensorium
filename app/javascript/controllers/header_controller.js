import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static classes = ["scrolled"]

    connect() {
        this.bindEvents()
        this.updateHeaderOnScroll()
    }

    disconnect() {
        this.unbindEvents()
    }

    bindEvents() {
        this.boundScrollHandler = this.updateHeaderOnScroll.bind(this)
        window.addEventListener("scroll", this.boundScrollHandler)
    }

    unbindEvents() {
        window.removeEventListener("scroll", this.boundScrollHandler)
    }

    updateHeaderOnScroll() {
        const scrolled = window.scrollY > 10
        const isMobile = window.innerWidth < 768

        if (isMobile) {
            this.applyMobileScrollEffect(scrolled)
        } else {
            this.applyDesktopScrollEffect(scrolled)
        }
    }

    applyMobileScrollEffect(scrolled) {
        this.element.style.transform = scrolled ? "translateY(-100%)" : "translateY(0)"
    }

    applyDesktopScrollEffect(scrolled) {
        this.element.style.opacity = scrolled ? "0.9" : "1"
    }
}
