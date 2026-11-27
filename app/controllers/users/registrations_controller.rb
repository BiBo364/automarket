module Users
  # Sign-up lets people choose buyer or dealer; any other role value (e.g. "admin") falls back to buyer.
  class RegistrationsController < Devise::RegistrationsController
    private

    def sign_up_params
      super.tap do |attrs|
        attrs[:role] = "buyer" unless User::SIGN_UP_ROLES.include?(attrs[:role])
      end
    end
  end
end
