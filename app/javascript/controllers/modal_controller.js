import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["backdrop"]

    connect() {
        if (!this.element.open) this.open()
        this.applyBackdrop(true)
    }

    disconnect() {
        this.close()
    }

    open() {
        setTimeout(() => this.element.show(), 0)
    }

    close() {
        this.element.close()
        this.applyBackdrop(false)

        // Remove the entire turbo frame (which includes both dialog and backdrop)
        const turboFrame = this.element.closest('turbo-frame')
        if (turboFrame) {
            turboFrame.innerHTML = ''
        }
    }

    applyBackdrop(value) {
        const mainContent = document.querySelector('main[role="main"]')
        if (mainContent) {
            mainContent.inert = value
        }
    }
}