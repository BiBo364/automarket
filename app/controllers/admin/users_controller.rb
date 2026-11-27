module Admin
  class UsersController < BaseController
    def index
      scope = User.order(created_at: :desc)
      scope = scope.where(role: params[:role]) if User.roles.key?(params[:role])
      if params[:q].present?
        term = "%#{User.sanitize_sql_like(params[:q].strip)}%"
        scope = scope.where("users.name LIKE :t OR users.email LIKE :t OR users.dealership_name LIKE :t", t: term)
      end
      @pagy, @users = pagy(scope, limit: 20)
      @listing_counts = Listing.where(user_id: @users.map(&:id)).group(:user_id).count
    end

    def update
      user = User.find(params[:id])
      if user == current_user
        redirect_to admin_users_path, alert: "You can't change your own role."
      elsif user.update(params.expect(user: [ :role ]))
        redirect_to admin_users_path, notice: "#{user.email} is now #{user.role}."
      else
        redirect_to admin_users_path, alert: user.errors.full_messages.to_sentence
      end
    end
  end
end
