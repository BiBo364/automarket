import { useEffect, useId, useState } from "react"

// Live search box: queries GET /api/v1/listings?q=… (debounced) and shows the top matches.
export default function QuickSearch({ listingsUrl, placeholderUrl }) {
  const [query, setQuery] = useState("")
  const [results, setResults] = useState([])
  const [count, setCount] = useState(null)
  const [loading, setLoading] = useState(false)
  const listId = useId()

  useEffect(() => {
    const term = query.trim()
    if (term.length < 2) {
      setResults([])
      setCount(null)
      return
    }

    const controller = new AbortController()
    const timer = setTimeout(async () => {
      setLoading(true)
      try {
        const response = await fetch(`/api/v1/listings?q=${encodeURIComponent(term)}&limit=5`, {
          headers: { Accept: "application/json" },
          signal: controller.signal,
        })
        const json = await response.json()
        setResults(json.data)
        setCount(json.meta.count)
      } catch (error) {
        if (error.name !== "AbortError") setResults([])
      } finally {
        setLoading(false)
      }
    }, 250)

    return () => {
      clearTimeout(timer)
      controller.abort()
    }
  }, [query])

  const searchUrl = `${listingsUrl}?search[q]=${encodeURIComponent(query.trim())}`
  const open = query.trim().length >= 2

  function onSubmit(event) {
    event.preventDefault()
    window.Turbo ? window.Turbo.visit(searchUrl) : (window.location.href = searchUrl)
  }

  return (
    <form role="search" className="position-relative" onSubmit={onSubmit}>
      <div className="input-group input-group-lg shadow">
        <span className="input-group-text bg-white border-0">
          <i className="bi bi-search" aria-hidden="true" />
        </span>
        <input
          type="search"
          className="form-control border-0"
          placeholder="Search make, model or title…"
          aria-label="Search cars"
          aria-controls={listId}
          aria-expanded={open}
          autoComplete="off"
          value={query}
          onChange={(event) => setQuery(event.target.value)}
        />
        <button className="btn btn-warning" type="submit">Search</button>
      </div>

      {open && (
        <div id={listId} className="card position-absolute w-100 mt-1 shadow text-body quick-search-results" role="region" aria-live="polite">
          <ul className="list-group list-group-flush">
            {loading && results.length === 0 && <li className="list-group-item text-body-secondary">Searching…</li>}
            {!loading && results.length === 0 && <li className="list-group-item text-body-secondary">No cars match “{query}”.</li>}
            {results.map((listing) => (
              <li key={listing.id} className="list-group-item list-group-item-action">
                <a href={listing.url} className="d-flex gap-3 align-items-center text-decoration-none text-body">
                  <img
                    src={listing.image_url || placeholderUrl}
                    alt=""
                    width="72"
                    height="54"
                    className="rounded object-fit-cover bg-light"
                  />
                  <span className="flex-grow-1">
                    <span className="d-block fw-semibold">{listing.title}</span>
                    <span className="small text-body-secondary">{listing.year} · {listing.city}</span>
                  </span>
                  <span className="fw-bold text-primary text-nowrap">{listing.price_formatted}</span>
                </a>
              </li>
            ))}
          </ul>
          {count > results.length && (
            <a href={searchUrl} className="card-footer text-center small">See all {count} results</a>
          )}
        </div>
      )}
    </form>
  )
}
