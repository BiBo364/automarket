import { Controller } from "@hotwired/stimulus"

// "Use my location": fills hidden lat/lng fields from the browser and re-runs the search.
export default class extends Controller {
  static targets = ["lat", "lng", "button"]

  locate() {
    if (!("geolocation" in navigator)) {
      this.buttonTarget.textContent = "Location not supported"
      return
    }
    this.buttonTarget.disabled = true
    this.buttonTarget.textContent = "Locating…"
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        this.latTarget.value = coords.latitude.toFixed(6)
        this.lngTarget.value = coords.longitude.toFixed(6)
        this.element.requestSubmit()
      },
      () => {
        this.buttonTarget.disabled = false
        this.buttonTarget.textContent = "Location blocked — pick a city instead"
      },
      { timeout: 10000 }
    )
  }
}
