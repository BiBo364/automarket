# Demo data for local development: `bin/rails db:seed` (safe to re-run — it wipes demo data first).
# Coordinates are set directly, so seeding never calls the geocoding API; jobs are discarded, so no emails are sent.
require "faker"

abort "Seeds are for development only." if Rails.env.production?

ActiveJob::Base.queue_adapter = :test
Faker::Config.random = Random.new(42)
srand(42)

puts "Cleaning…"
[ Payment, Inquiry, PriceChange, Favorite, ListingPhoto, Listing, CarModel, Make, User ].each(&:delete_all)

PASSWORD = "password123".freeze

# make => [country, { model => [body_type, new_price_million_vnd, fuel, transmission] }]
CATALOG = {
  "Toyota" => [ "Japan", { "Vios" => [ :sedan, 520, :petrol, :automatic ], "Corolla Cross" => [ :suv, 820, :hybrid, :automatic ],
                           "Camry" => [ :sedan, 1_220, :petrol, :automatic ], "Fortuner" => [ :suv, 1_150, :diesel, :automatic ],
                           "Innova" => [ :mpv, 780, :petrol, :manual ], "Veloz Cross" => [ :mpv, 660, :petrol, :automatic ] } ],
  "Honda" => [ "Japan", { "City" => [ :sedan, 560, :petrol, :automatic ], "Civic" => [ :sedan, 790, :petrol, :automatic ],
                          "CR-V" => [ :suv, 1_100, :petrol, :automatic ], "HR-V" => [ :suv, 760, :petrol, :automatic ] } ],
  "Hyundai" => [ "South Korea", { "Accent" => [ :sedan, 500, :petrol, :automatic ], "Creta" => [ :suv, 680, :petrol, :automatic ],
                                  "Tucson" => [ :suv, 880, :diesel, :automatic ], "Santa Fe" => [ :suv, 1_200, :diesel, :automatic ],
                                  "Grand i10" => [ :hatchback, 390, :petrol, :manual ] } ],
  "Kia" => [ "South Korea", { "Morning" => [ :hatchback, 380, :petrol, :manual ], "Seltos" => [ :suv, 680, :petrol, :automatic ],
                              "Sonet" => [ :suv, 560, :petrol, :automatic ], "Carnival" => [ :mpv, 1_400, :diesel, :automatic ],
                              "K3" => [ :sedan, 620, :petrol, :automatic ] } ],
  "Mazda" => [ "Japan", { "Mazda2" => [ :hatchback, 480, :petrol, :automatic ], "Mazda3" => [ :sedan, 690, :petrol, :automatic ],
                          "CX-5" => [ :suv, 860, :petrol, :automatic ], "CX-8" => [ :suv, 1_050, :petrol, :automatic ] } ],
  "Ford" => [ "USA", { "Ranger" => [ :pickup, 880, :diesel, :automatic ], "Everest" => [ :suv, 1_300, :diesel, :automatic ],
                       "Territory" => [ :suv, 850, :petrol, :automatic ] } ],
  "Mitsubishi" => [ "Japan", { "Xpander" => [ :mpv, 620, :petrol, :automatic ], "Outlander" => [ :suv, 850, :petrol, :automatic ],
                               "Triton" => [ :pickup, 700, :diesel, :manual ] } ],
  "VinFast" => [ "Vietnam", { "VF 5" => [ :suv, 480, :electric, :automatic ], "VF 6" => [ :suv, 690, :electric, :automatic ],
                              "VF 8" => [ :suv, 1_090, :electric, :automatic ], "Fadil" => [ :hatchback, 380, :petrol, :automatic ] } ],
  "Mercedes-Benz" => [ "Germany", { "C 200" => [ :sedan, 1_600, :petrol, :automatic ], "E 300" => [ :sedan, 2_700, :petrol, :automatic ],
                                    "GLC 300" => [ :suv, 2_600, :petrol, :automatic ] } ],
  "BMW" => [ "Germany", { "320i" => [ :sedan, 1_550, :petrol, :automatic ], "X3" => [ :suv, 2_300, :petrol, :automatic ] } ],
  "Nissan" => [ "Japan", { "Almera" => [ :sedan, 520, :petrol, :automatic ], "Navara" => [ :pickup, 750, :diesel, :automatic ] } ],
  "Suzuki" => [ "Japan", { "XL7" => [ :mpv, 600, :petrol, :automatic ], "Swift" => [ :hatchback, 560, :petrol, :automatic ] } ],
  "Peugeot" => [ "France", { "3008" => [ :suv, 1_000, :petrol, :automatic ], "2008" => [ :suv, 830, :petrol, :automatic ] } ]
}.freeze

puts "Catalog…"
models = CATALOG.flat_map do |make_name, (country, model_specs)|
  make = Make.create!(name: make_name, country: country)
  model_specs.map { |name, spec| [ make.car_models.create!(name: name), spec ] }
end

puts "Users…"
User.create!(email: "admin@automarket.test", password: PASSWORD, name: "Ada Admin", role: :admin, city: "Ho Chi Minh City")
dealers = [
  [ "Saigon Auto Hub", "Ho Chi Minh City" ], [ "Thu Duc Car Center", "Ho Chi Minh City" ], [ "Ha Noi Motors", "Ha Noi" ],
  [ "Da Nang Auto", "Da Nang" ], [ "Mekong Cars", "Can Tho" ], [ "Binh Duong Car Mart", "Binh Duong" ]
].each_with_index.map do |(dealership, city), i|
  User.create!(email: "dealer#{i + 1}@automarket.test", password: PASSWORD, role: :dealer, name: Faker::Name.name,
               dealership_name: dealership, city: city, phone: "09#{rand(10_000_000..99_999_999)}")
end
buyers = [ User.create!(email: "buyer@automarket.test", password: PASSWORD, name: "Bao Buyer", city: "Ho Chi Minh City") ]
buyers += Array.new(14) do
  User.create!(email: Faker::Internet.unique.email(domain: "example.com"), password: PASSWORD, name: Faker::Name.name,
               city: Listing::CITIES.keys.sample, phone: "09#{rand(10_000_000..99_999_999)}")
end

COLORS = %w[White Black Silver Grey Red Blue Brown].freeze
TRIMS = [ "1.5 AT", "2.0 Premium", "Luxury", "Signature", "Standard", "Sport", "Deluxe" ].freeze
STREETS = [ "Nguyen Van Linh", "Le Loi", "Tran Hung Dao", "Vo Van Kiet", "Pham Van Dong", "Hai Ba Trung", "Nguyen Hue" ].freeze
NOTES = [ "Full service history at the dealer.", "One owner, never in an accident.", "New tyres and battery.",
          "Inspected and certified by our technicians." ].freeze

puts "Listings…"
listings = Array.new(96) do |i|
  car_model, (body, new_price, fuel, transmission) = models.sample
  dealer = dealers.sample
  year = rand(2014..2025)
  age = Date.current.year - year
  created = rand(84).days.ago - rand(24).hours
  status = if i < 6 then :draft elsif i < 16 then :sold else :published end
  lat, lng = Listing::CITIES.fetch(dealer.city)

  Listing.create!(
    user: dealer, car_model: car_model, year: year,
    price: (new_price * 1_000_000 * (0.88**age) * rand(0.9..1.08)).round(-6),
    title: "#{car_model.full_name} #{TRIMS.sample} #{year}",
    mileage_km: (age * rand(8_000..18_000) + rand(500..3_000)).round(-2),
    fuel_type: fuel, transmission: (rand < 0.15 ? :manual : transmission), body_type: body, color: COLORS.sample,
    description: "#{car_model.full_name} in #{%w[excellent great good].sample} condition. #{NOTES.sample(2).join(' ')} " \
                 "Test drives welcome.",
    address: "#{rand(1..400)} #{STREETS.sample}", city: dealer.city,
    latitude: lat + rand(-0.06..0.06), longitude: lng + rand(-0.06..0.06),
    status: status, published_at: (status == :draft ? nil : created), views_count: rand(15..900),
    featured_until: (i.between?(16, 23) ? rand(2..7).days.from_now : nil),
    created_at: created, updated_at: created
  )
end
live = listings.select(&:published?)

puts "Price drops…"
live.sample(26).each do |listing|
  rand(1..2).times do |n|
    old_price = listing.price
    new_price = (old_price * rand(0.93..0.98)).round(-6)
    listing.price_changes.create!(old_price: old_price, new_price: new_price,
                                  created_at: listing.created_at + (n + 1) * rand(3..12).days)
    listing.update_column(:price, new_price)
  end
end

puts "Favorites, inquiries, payments…"
buyers.each do |buyer|
  live.sample(rand(2..8)).each { |listing| Favorite.create!(user: buyer, listing: listing) }
end

MESSAGES = [
  "Is this car still available? I'd like to see it this weekend.",
  "Can you share the service history and the last inspection date?",
  "What is your best price if I pay in cash this week?",
  "Does the price include registration fees? Can I trade in my old car?",
  "Is a test drive possible tomorrow afternoon?"
].freeze
60.times do
  buyer = buyers.sample
  created = rand(30).days.ago - rand(10).hours
  Inquiry.create!(listing: live.sample, user: buyer, name: buyer.name, email: buyer.email, phone: buyer.phone,
                  message: MESSAGES.sample, read_at: (rand < 0.5 ? created + 2.hours : nil),
                  created_at: created, updated_at: created)
end

listings.select(&:featured?).each do |listing|
  paid_at = rand(1..7).days.ago
  Payment.create!(user: listing.user, listing: listing, amount: 99_000, status: :paid, paid_at: paid_at,
                  stripe_session_id: "cs_test_seed_#{listing.id}", created_at: paid_at, updated_at: paid_at)
end
8.times do
  listing = live.sample
  paid_at = rand(40..170).days.ago
  Payment.create!(user: listing.user, listing: listing, amount: 99_000, status: :paid, paid_at: paid_at,
                  stripe_session_id: "cs_test_seed_old_#{SecureRandom.hex(4)}", created_at: paid_at, updated_at: paid_at)
end

puts "Done: #{User.count} users (#{dealers.size} dealers), #{Listing.count} listings (#{live.size} live), " \
     "#{PriceChange.count} price changes, #{Favorite.count} favorites, #{Inquiry.count} inquiries, #{Payment.count} payments."
puts "Sign in with admin@automarket.test / dealer1@automarket.test / buyer@automarket.test — password: #{PASSWORD}"
