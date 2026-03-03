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
            if (scrolled) {
                this.element.classList.remove('border-transparent', 'bg-transparent')
                this.element.classList.add(
                    'border-[var(--half-way-shade)]',
                    'bg-[var(--bg-main)]/70',
                    'backdrop-blur-md',
                    'backdrop-saturate-150'
                )
            } else {
                this.element.classList.remove(
                    'border-[var(--half-way-shade)]',
                    'bg-[var(--bg-main)]/70',
                    'backdrop-blur-md',
                    'backdrop-saturate-150'
                )
                this.element.classList.add('border-transparent', 'bg-transparent')
            }
        }
    }

    applyMobileScrollEffect(scrolled) {
        this.element.style.transform = scrolled ? "translateY(-100%)" : "translateY(0)"
    }
}