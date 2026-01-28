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
        this.element.close()
    }
}