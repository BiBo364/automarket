FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    name { Faker::Name.name }
    city { "Ho Chi Minh City" }
    role { :buyer }

    factory :dealer do
      role { :dealer }
      sequence(:dealership_name) { |n| "Dealer #{n} Auto" }
    end

    factory :admin do
      role { :admin }
    end
  end
end
