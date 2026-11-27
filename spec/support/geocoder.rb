# Geocoder answers from fixtures in tests instead of calling OpenStreetMap.
Geocoder.configure(lookup: :test, ip_lookup: :test)
Geocoder::Lookup::Test.set_default_stub([ { "coordinates" => [ 10.7769, 106.7009 ] } ])
