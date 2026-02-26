import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["display", "extensionSelect", "extensionInput", "senseInput", "durationInput", "startBtn", "pauseBtn", "resumeBtn", "stopBtn", "discardBtn", "form"]
    static values = { storageKey: { type: String, default: "sensorium_stopwatch" } }

    connect() {
        this.runState = "idle"
        this.restore()
    }

    disconnect() {
        this.clearTimer()
    }

    startOnSelect() {
        if (this.extensionSelectTarget.value && this.runState === "idle") {
            this.start()
        }
    }

    start() {
        const extensionId = this.extensionSelectTarget.value
        if (!extensionId) return

        const selectedOption = this.extensionSelectTarget.selectedOptions[0]
        const senseId = selectedOption?.dataset.senseId
        if (!senseId) return

        const state = { startedAt: Date.now(), extensionId, senseId, accumulatedSeconds: 0 }
        localStorage.setItem(this.storageKeyValue, JSON.stringify(state))
        this.beginTicking(state.startedAt, 0)
        this.setState("running")
    }

    pause() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return

        const state = JSON.parse(raw)
        if (!state.startedAt) return
        const elapsed = Math.round((Date.now() - state.startedAt) / 1000)
        state.accumulatedSeconds = (state.accumulatedSeconds || 0) + elapsed
        state.paused = true
        state.startedAt = null
        localStorage.setItem(this.storageKeyValue, JSON.stringify(state))

        this.clearTimer()
        this.showElapsed(state.accumulatedSeconds)
        this.setState("paused")
    }

    resume() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return

        const state = JSON.parse(raw)
        state.startedAt = Date.now()
        state.paused = false
        localStorage.setItem(this.storageKeyValue, JSON.stringify(state))

        this.beginTicking(state.startedAt, state.accumulatedSeconds)
        this.setState("running")
    }

    stop() {
        const raw = localStorage.getItem(this.storageKeyValue)
        if (!raw) return

        const state = JSON.parse(raw)
        let totalSeconds
        if (state.paused) {
            totalSeconds = state.accumulatedSeconds || 0
        } else {
            const elapsed = Math.round((Date.now() - state.startedAt) / 1000)
            totalSeconds = (state.accumulatedSeconds || 0) + elapsed
        }
        totalSeconds = Math.max(1, totalSeconds)

        this.clearTimer()
        localStorage.removeItem(this.storageKeyValue)
        this.displayTarget.textContent = "00:00:00"
        this.setState("idle")

        this.extensionInputTarget.value = state.extensionId
        this.senseInputTarget.value = state.senseId
        this.durationInputTarget.value = totalSeconds
        this.formTarget.requestSubmit()
    }

    discard() {
        this.clearTimer()
        localStorage.removeItem(this.storageKeyValue)
        this.displayTarget.textContent = "00:00:00"
        this.setState("idle")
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
        if (state.paused) {
            this.showElapsed(state.accumulatedSeconds || 0)
            this.setState("paused")
        } else {
            this.beginTicking(state.startedAt, state.accumulatedSeconds || 0)
            this.setState("running")
        }
    }

    beginTicking(startedAt, accumulatedSeconds) {
        this.tick(startedAt, accumulatedSeconds)
        this.timer = setInterval(() => this.tick(startedAt, accumulatedSeconds), 1000)
    }

    tick(startedAt, accumulatedSeconds) {
        const currentSeconds = Math.floor((Date.now() - startedAt) / 1000)
        this.showElapsed((accumulatedSeconds || 0) + currentSeconds)
    }

    showElapsed(totalSeconds) {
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

    setState(state) {
        this.runState = state
        const idle = state === "idle"
        const running = state === "running"
        const paused = state === "paused"

        this.startBtnTarget.classList.toggle("hidden", !idle)
        this.pauseBtnTarget.classList.toggle("hidden", !running)
        this.resumeBtnTarget.classList.toggle("hidden", !paused)
        this.stopBtnTarget.classList.toggle("hidden", idle)
        this.discardBtnTarget.classList.toggle("hidden", idle)
        this.extensionSelectTarget.disabled = !idle
    }
}
