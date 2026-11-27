json.data @makes do |make|
  json.id make.id
  json.name make.name
  json.slug make.slug
  json.models make.car_models, :id, :name
end
