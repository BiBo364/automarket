# Authorization rules (CanCanCan). Controllers call load_and_authorize_resource / authorize!,
# and index pages scope records with accessible_by, so the same rules drive both.
class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Listing, status: %w[published sold]
    can :read, Make

    return if user.blank?

    can :create, Inquiry
    can %i[read create destroy], Favorite, user_id: user.id

    if user.seller?
      can :create, Listing
      can %i[read update destroy], Listing, user_id: user.id
      can %i[read update], Inquiry, listing: { user_id: user.id }
      can :create, Payment, listing: { user_id: user.id }
      can :read, Payment, user_id: user.id
      can :read, :dealer_dashboard
    end

    can :manage, :all if user.admin?
  end
end
