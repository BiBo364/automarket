// Mounts React components into server-rendered pages: <div data-react-component="Name" data-props="{...}">.
// Works with Turbo: mount on every page load, unmount before Turbo caches the page.
import { createRoot } from "react-dom/client"
import QuickSearch from "./components/QuickSearch"
import LoanCalculator from "./components/LoanCalculator"

const components = { QuickSearch, LoanCalculator }
const roots = new Map()

function mountAll() {
  document.querySelectorAll("[data-react-component]").forEach((element) => {
    if (roots.has(element)) return
    const Component = components[element.dataset.reactComponent]
    if (!Component) return

    const props = JSON.parse(element.dataset.props || "{}")
    const root = createRoot(element)
    root.render(<Component {...props} />)
    roots.set(element, root)
    // The plain HTML form next to the island is the no-JS fallback.
    element.parentElement.querySelector(".react-fallback")?.classList.add("d-none")
  })
}

function unmountAll() {
  roots.forEach((root) => root.unmount())
  roots.clear()
}

document.addEventListener("turbo:load", mountAll)
document.addEventListener("turbo:before-cache", unmountAll)
