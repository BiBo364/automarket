FactoryBot.define do
  factory :make do
    sequence(:name) { |n| "Make #{n}" }
  end

  factory :car_model do
    make
    sequence(:name) { |n| "Model #{n}" }
  end

  factory :listing do
    association :user, factory: :dealer
    car_model
    title { "#{car_model.make.name} #{car_model.name} 2021" }
    year { 2021 }
    price { 500_000_000 }
    mileage_km { 30_000 }
    fuel_type { :petrol }
    transmission { :automatic }
    body_type { :sedan }
    city { "Ho Chi Minh City" }
    latitude { 10.7769 }
    longitude { 106.7009 }
    status { :published }

    trait :draft do
      status { :draft }
    end

    trait :featured do
      featured_until { 3.days.from_now }
    end
  end

  factory :favorite do
    user
    listing
  end

  factory :inquiry do
    listing
    user
    name { "Bao Buyer" }
    email { "buyer@example.com" }
    message { "Is this car still available?" }
  end

  factory :payment do
    listing
    user { listing.user }
    amount { 99_000 }
    sequence(:stripe_session_id) { |n| "cs_test_#{n}" }
  end
end
