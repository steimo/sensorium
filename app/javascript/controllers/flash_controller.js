import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static values = {autoDismiss: {type: Number, default: 4000}}

    connect() {
        if (this.autoDismissValue > 0) {
            this.timeout = setTimeout(() => this.dismiss(), this.autoDismissValue)
        }
    }

    disconnect() {
        clearTimeout(this.timeout)
    }

    dismiss() {
        this.element.classList.add("flash-dismiss")
        this.element.addEventListener("animationend", () => this.element.remove(), {once: true})
    }
}
