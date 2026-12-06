package com.github.h4ckuna_matata.artapp

/**
 * Hysteresis on a yes/no signal: turns on after [onCount] yeses in a row, off after [offCount] noes.
 * Stops "wall found" from flickering when single frames miss.
 */
class Debounce(private val onCount: Int = 3, private val offCount: Int = 12) {
    var value = false
        private set
    private var streak = 0

    fun update(sample: Boolean): Boolean {
        streak = if (sample == value) 0 else streak + 1
        if (streak >= if (value) offCount else onCount) {
            value = sample
            streak = 0
        }
        return value
    }

    fun reset() {
        value = false
        streak = 0
    }
}
