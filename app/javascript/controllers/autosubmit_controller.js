import { Controller } from "@hotwired/stimulus"

// Submits the surrounding form when a control changes (sort dropdown).
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
