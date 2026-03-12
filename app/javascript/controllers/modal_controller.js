import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    connect() {
        this.element.showModal()
    }

    disconnect() {
        if (this.element.open) {
            this.element.close()
        }
    }

    close() {
        if (this.closing) return
        this.closing = true

        this.element.classList.add("modal-closing")

        const fallback = setTimeout(() => this.#finishClose(), 200)

        this.element.addEventListener("animationend", () => {
            clearTimeout(fallback)
            this.#finishClose()
        }, {once: true})
    }

    #finishClose() {
        if (!this.closing) return
        this.closing = false
        this.element.classList.remove("modal-closing")
        this.element.close()
    }
}