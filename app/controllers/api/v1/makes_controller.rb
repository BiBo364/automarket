module Api
  module V1
    class MakesController < BaseController
      def index
        @makes = Make.includes(:car_models).alphabetical
        expires_in 10.minutes, public: true
      end
    end
  end
end
