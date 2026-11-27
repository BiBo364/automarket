module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action { authorize! :manage, :all }
  end
end
