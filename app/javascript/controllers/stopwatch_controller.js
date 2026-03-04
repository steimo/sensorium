import {Controller} from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["display", "extensionSelect", "extensionInput", "senseInput", "startedAtInput", "endedAtInput", "startBtn", "pauseBtn", "resumeBtn", "stopBtn", "discardBtn", "form"]
    static values = {storageKey: {type: String, default: "sensorium_stopwatch"}}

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

        const state = {startedAt: Date.now(), extensionId, senseId, elapsedMs: 0, status: "running"}
        this.saveState(state)
        this.beginTicking(state)
        this.setState("running")
    }

    pause() {
        const state = this.loadState()
        if (!state || state.status !== "running") return

        state.elapsedMs += Date.now() - state.startedAt
        state.startedAt = null
        state.status = "paused"
        this.saveState(state)
        this.clearTimer()
        this.updateDisplay(state.elapsedMs)
        this.setState("paused")
    }

    resume() {
        const state = this.loadState()
        if (!state || state.status !== "paused") return

        state.startedAt = Date.now()
        state.status = "running"
        this.saveState(state)
        this.beginTicking(state)
        this.setState("running")
    }

    stop() {
        const state = this.loadState()
        if (!state) return

        const now = Date.now()
        const elapsedMs = this.totalElapsedMs(state)
        const startedAt = new Date(now - elapsedMs).toISOString()
        const endedAt = new Date(now).toISOString()

        this.clearTimer()
        localStorage.removeItem(this.storageKeyValue)
        this.displayTarget.textContent = "00:00:00"
        this.setState("idle")

        this.extensionInputTarget.value = state.extensionId
        this.senseInputTarget.value = state.senseId
        this.startedAtInputTarget.value = startedAt
        this.endedAtInputTarget.value = endedAt
        this.formTarget.requestSubmit()
    }

    discard() {
        if (!confirm("Are you sure you want to discard this?")) return

        this.clearTimer()
        localStorage.removeItem(this.storageKeyValue)
        this.displayTarget.textContent = "00:00:00"
        this.setState("idle")
    }

    restore() {
        const state = this.loadState()
        if (!state) return

        this.extensionSelectTarget.value = state.extensionId

        if (state.status === "running") {
            this.beginTicking(state)
            this.setState("running")
        } else if (state.status === "paused") {
            this.updateDisplay(state.elapsedMs)
            this.setState("paused")
        }
    }

    loadState() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return null
        try {
            return JSON.parse(raw)
        } catch (_e) {
            localStorage.removeItem(this.storageKeyValue)
            return null
        }
    }

    saveState(state) {
        localStorage.setItem(this.storageKeyValue, JSON.stringify(state))
    }

    totalElapsedMs(state) {
        const base = state.elapsedMs || 0
        if (state.status === "running" && state.startedAt) {
            return base + (Date.now() - state.startedAt)
        }
        return base
    }

    beginTicking(state) {
        this.updateDisplay(this.totalElapsedMs(state))
        this.timer = setInterval(() => this.updateDisplay(this.totalElapsedMs(state)), 1000)
    }

    onSelectChange() {
        this.extensionSelectTarget.blur();
        const state = this.loadState()

        if (state && (state.status === "running" || state.status === "paused")) {
            this.discard()
        }

        if (this.extensionSelectTarget.value) {
            this.start()
        }
    }

    updateDisplay(elapsedMs) {
        const totalSeconds = Math.floor(elapsedMs / 1000)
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

    setState(status) {
        const idle = status === "idle"
        const running = status === "running"
        const paused = status === "paused"

        this.startBtnTarget.classList.toggle("hidden", !idle)
        this.pauseBtnTarget.classList.toggle("hidden", !running)
        this.resumeBtnTarget.classList.toggle("hidden", !paused)
        this.stopBtnTarget.classList.toggle("hidden", idle)
        this.discardBtnTarget.classList.toggle("hidden", idle)
        this.extensionSelectTarget.disabled = !idle
    }
}
