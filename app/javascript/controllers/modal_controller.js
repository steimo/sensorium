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
        if (this.element.classList.contains("modal-closing")) return
        this.element.classList.add("modal-closing")
        this.element.addEventListener("animationend", () => {
            this.element.classList.remove("modal-closing")
            this.element.close()
        }, {once: true})
    }
}