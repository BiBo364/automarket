class ListingsController < ApplicationController
  before_action :authenticate_user!, except: %i[index show]
  load_and_authorize_resource except: :index

  def index
    @search = ListingSearch.new(search_params)
    @pagy, @listings = pagy(@search.results.for_cards)
  end

  def show
    # Old or mistyped slugs 301 to the canonical URL (one URL per car for search engines).
    return redirect_to(@listing, status: :moved_permanently) if params[:id] != @listing.to_param

    Listing.increment_counter(:views_count, @listing.id, touch: false) unless current_user&.id == @listing.user_id
    @photos = @listing.photos.to_a
    @price_changes = @listing.price_changes.to_a
    @similar = Listing.published.for_cards.where(car_model_id: @listing.car_model_id)
                      .where.not(id: @listing.id).order(published_at: :desc).limit(4)
    @inquiry = Inquiry.new(name: current_user&.name, email: current_user&.email, phone: current_user&.phone)
  end

  def new
    @listing.assign_attributes(status: :published, city: current_user.city.presence_in(Listing::CITIES.keys))
  end

  def create
    @listing.user = current_user
    build_photos
    if @listing.save
      redirect_to @listing, notice: "Listing created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit; end

  def update
    @listing.assign_attributes(listing_params)
    build_photos
    if @listing.save
      redirect_to @listing, notice: "Listing updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @listing.destroy!
    redirect_to dealer_dashboard_path, notice: "Listing deleted.", status: :see_other
  end

  private

  def listing_params
    params.expect(listing: %i[title car_model_id year price mileage_km fuel_type transmission body_type
                              color description address city status])
  end

  def search_params
    params.fetch(:search, {}).permit(ListingSearch.attribute_names)
  end

  def build_photos
    files = Array(params.dig(:listing, :photo_files)).compact_blank
    room = Listing::MAX_PHOTOS - @listing.photos.size
    files.first(room).each.with_index(@listing.photos.size) do |file, position|
      @listing.photos.build(image: file, position: position)
    end
  end
end
