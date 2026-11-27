json.data @listings, partial: "api/v1/listings/listing", as: :listing
json.meta do
  json.page @pagy.page
  json.pages @pagy.pages
  json.count @pagy.count
  json.limit @pagy.limit
  json.next_page @pagy.next
end
