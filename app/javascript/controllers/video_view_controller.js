import { Controller } from "@hotwired/stimulus"

// Usage: <video data-controller="video-view"
//               data-video-view-video-id-value="42"
//               data-video-view-duration-seconds-value="900"
//               data-video-view-player-target="player" ...>
export default class extends Controller {
  static targets = ["player"]
  static values = {
    videoId: Number,
    durationSeconds: Number // optional: server-provided duration in seconds
  }

  connect() {
    this.sent = false
    this.minSeconds = 3       // require at least this many seconds watched
    this.percentThreshold = 10 // 10%

    // player may be the video tag itself or a nested element
    this.player = this.playerTarget || this.element.tagName.toLowerCase() === 'video' ? this.element : this.element.querySelector('video')

    if (!this.player) return

    // Use server-provided durationSeconds value if present, otherwise wait for metadata
    if (this.durationSecondsValue && this.durationSecondsValue > 0) {
      this.duration = Number(this.durationSecondsValue)
      this._startListening()
    } else if (this.player.readyState >= 1 && this.player.duration && isFinite(this.player.duration)) {
      this.duration = Math.floor(this.player.duration)
      this._startListening()
    } else {
      // wait for metadata to populate duration
      this.player.addEventListener('loadedmetadata', () => {
        this.duration = Math.floor(this.player.duration || 0)
        this._startListening()
      }, { once: true })
    }
  }

  _startListening() {
    // If duration is unknown, allow send only on ended with fallback
    if (!this.duration || this.duration <= 0) {
      this.duration = 0
    }

    this.storageKey = `video:${this.videoIdValue}:viewed`
    if (localStorage.getItem(this.storageKey)) return // already tracked in this browser

    this.onTimeUpdate = this._onTimeUpdate.bind(this)
    this.onEnded = this._onEnded.bind(this)

    this.player.addEventListener('timeupdate', this.onTimeUpdate)
    this.player.addEventListener('ended', this.onEnded)
  }

  _onTimeUpdate() {
    if (this.sent) return

    const current = Math.floor(this.player.currentTime || 0)
    const percent = this.duration > 0 ? (current / this.duration) * 100 : 0

    if (current >= this.minSeconds && percent >= this.percentThreshold) {
      this._sendView(current, percent)
    }
  }

  _onEnded() {
    if (this.sent) return

    const current = Math.floor(this.player.currentTime || this.duration || 0)
    const percent = this.duration > 0 ? (current / this.duration) * 100 : 100

    if (current >= this.minSeconds && percent >= this.percentThreshold) {
      this._sendView(current, percent)
    }
  }

  _ensureViewerToken() {
    let token = localStorage.getItem('viewer_token')
    if (!token) {
      token = (window.crypto && window.crypto.randomUUID) ? window.crypto.randomUUID() : ('viewer-' + Date.now() + '-' + Math.random().toString(36).slice(2, 10))
      localStorage.setItem('viewer_token', token)
    }
    return token
  }

  _csrfToken() {
    const meta = document.querySelector('meta[name="csrf-token"]')
    return meta ? meta.getAttribute('content') : ''
  }

  async _sendView(watchedSeconds, watchedPercent) {
    // prevent double sends locally
    this.sent = true

    const videoId = this.videoIdValue
    const viewerToken = this._ensureViewerToken()

    try {
      const res = await fetch(`/videos/${videoId}/views`, {
        method: 'POST',
        credentials: 'same-origin',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': this._csrfToken()
        },
        body: JSON.stringify({
          viewer_token: viewerToken,
          watched_seconds: watchedSeconds,
          watched_percent: Math.round(watchedPercent * 100) / 100
        })
      })

      // mark locally if server accepted or even if duplicate - prevents repeated sends
      if (res.ok) {
        localStorage.setItem(this.storageKey, '1')
      } else {
        // if server rejects due to validation, we still set flag to avoid retries
        localStorage.setItem(this.storageKey, '1')
      }
    } catch (err) {
      // network failure: allow retry on next page view (do not set storage key)
      console.error('Video view tracking error', err)
      this.sent = false
    } finally {
      // cleanup listeners (avoid memory leaks)
      this._removeListeners()
    }
  }

  _removeListeners() {
    if (!this.player) return
    this.player.removeEventListener('timeupdate', this.onTimeUpdate)
    this.player.removeEventListener('ended', this.onEnded)
  }

  disconnect() {
    this._removeListeners()
  }
}