import { Controller } from "@hotwired/stimulus"

let makesRequest

// Dependent dropdown: picking a make narrows the model list (data from GET /api/v1/makes).
export default class extends Controller {
  static targets = ["make", "model"]

  async load() {
    const makes = await this.fetchMakes()
    const slug = this.makeTarget.value
    const select = this.modelTarget
    const blankLabel = select.querySelector("option[value='']")?.textContent || "Any model"

    select.replaceChildren(new Option(blankLabel, ""))
    makes
      .filter((make) => !slug || make.slug === slug)
      .forEach((make) => {
        const group = document.createElement("optgroup")
        group.label = make.name
        make.models.forEach((model) => group.appendChild(new Option(model.name, model.id)))
        select.appendChild(group)
      })
  }

  fetchMakes() {
    makesRequest ||= fetch("/api/v1/makes", { headers: { Accept: "application/json" } })
      .then((response) => response.json())
      .then((json) => json.data)
    return makesRequest
  }
}
