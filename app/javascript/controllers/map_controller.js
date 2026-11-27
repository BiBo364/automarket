import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

// Listing location on an OpenStreetMap map (coordinates come from Geocoder).
export default class extends Controller {
  static values = { lat: Number, lng: Number, label: String }

  connect() {
    const point = [this.latValue, this.lngValue]
    this.map = L.map(this.element, { scrollWheelZoom: false }).setView(point, 13)
    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: "&copy; OpenStreetMap contributors",
    }).addTo(this.map)
    L.circleMarker(point, { radius: 10, color: "#0d6efd", fillOpacity: 0.5 }).addTo(this.map).bindPopup(this.labelValue)
  }

  disconnect() {
    this.map?.remove()
  }
}
