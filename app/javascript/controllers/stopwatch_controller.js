import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["display", "extensionSelect", "extensionInput", "senseInput", "durationInput", "startBtn", "stopBtn", "form"]
    static values = { storageKey: { type: String, default: "sensorium_stopwatch" } }

    connect() {
        this.restore()
    }

    disconnect() {
        this.clearTimer()
    }

    start() {
        const extensionId = this.extensionSelectTarget.value
        if (!extensionId) return

        const selectedOption = this.extensionSelectTarget.selectedOptions[0]
        const senseId = selectedOption?.dataset.senseId
        if (!senseId) return

        const state = { startedAt: Date.now(), extensionId, senseId }
        localStorage.setItem(this.storageKeyValue, JSON.stringify(state))
        this.beginTicking(state.startedAt)
        this.setRunning(true)
    }

    stop() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return

        const state = JSON.parse(raw)
        const elapsedMinutes = Math.max(1, Math.round((Date.now() - state.startedAt) / 60000))

        this.clearTimer()
        localStorage.removeItem(this.storageKeyValue)
        this.displayTarget.textContent = "00:00:00"
        this.setRunning(false)

        this.extensionInputTarget.value = state.extensionId
        this.senseInputTarget.value = state.senseId
        this.durationInputTarget.value = elapsedMinutes
        this.formTarget.requestSubmit()
    }

    restore() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return

        let state
        try {
            state = JSON.parse(raw)
        } catch (_e) {
            localStorage.removeItem(this.storageKeyValue)
            return
        }

        this.extensionSelectTarget.value = state.extensionId
        this.beginTicking(state.startedAt)
        this.setRunning(true)
    }

    beginTicking(startedAt) {
        this.tick(startedAt)
        this.timer = setInterval(() => this.tick(startedAt), 1000)
    }

    tick(startedAt) {
        const totalSeconds = Math.floor((Date.now() - startedAt) / 1000)
        const hours = Math.floor(totalSeconds / 3600)
        const minutes = Math.floor((totalSeconds % 3600) / 60)
        const seconds = totalSeconds % 60
        this.displayTarget.textContent = [hours, minutes, seconds]
            .map(v => String(v).padStart(2, "0"))
            .join(":")
    }

    clearTimer() {
        if (this.timer) {
            clearInterval(this.timer)
            this.timer = null
        }
    }

    setRunning(running) {
        this.startBtnTarget.classList.toggle("hidden", running)
        this.stopBtnTarget.classList.toggle("hidden", !running)
        this.extensionSelectTarget.disabled = running
    }
}
