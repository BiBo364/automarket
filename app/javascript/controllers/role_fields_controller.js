import { Controller } from "@hotwired/stimulus"

// Sign-up form: show "Dealership name" only when the dealer role is picked.
export default class extends Controller {
  static targets = ["dealer"]

  toggle(event) {
    const isDealer = event.target.value === "dealer"
    this.dealerTarget.hidden = !isDealer
    this.dealerTarget.querySelector("input").required = isDealer
  }
}
