require "rails_helper"

RSpec.describe Listing do
  describe "validations" do
    subject { build(:listing) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_numericality_of(:price).only_integer.is_greater_than(0) }
    it { is_expected.to validate_inclusion_of(:city).in_array(Listing::CITIES.keys) }

    it "rejects years outside 1990..next year" do
      expect(build(:listing, year: 1989)).not_to be_valid
      expect(build(:listing, year: Date.current.year + 2)).not_to be_valid
      expect(build(:listing, year: Date.current.year + 1)).to be_valid
    end
  end

  describe "URLs" do
    it "uses an id-slug parameter built from the title" do
      listing = create(:listing, title: "Toyota Vios 1.5G CVT 2021")
      expect(listing.to_param).to eq("#{listing.id}-toyota-vios-1-5g-cvt-2021")
    end
  end

  describe "publishing" do
    it "stamps published_at the first time it is published" do
      listing = create(:listing, :draft)
      expect(listing.published_at).to be_nil
      freeze_time do
        listing.update!(status: :published)
        expect(listing.published_at).to eq(Time.current)
      end
    end
  end

  describe "price tracking" do
    let(:listing) { create(:listing, price: 500_000_000) }

    it "records a price change and alerts savers when the price drops" do
      expect { listing.update!(price: 480_000_000) }
        .to change(PriceChange, :count).by(1)
        .and have_enqueued_job(PriceDropNotificationJob).with(listing.id, 500_000_000, 480_000_000)
      expect(listing.last_price_drop.new_price).to eq(480_000_000)
    end

    it "does not alert anyone when the price goes up" do
      expect { listing.update!(price: 520_000_000) }.to change(PriceChange, :count).by(1)
      expect(PriceDropNotificationJob).not_to have_been_enqueued
    end
  end

  describe "geocoding" do
    it "geocodes in the background when the address changes without coordinates" do
      listing = create(:listing)
      expect { listing.update!(address: "12 Le Loi") }.to have_enqueued_job(GeocodeListingJob).with(listing.id)
    end

    it "skips the job when coordinates are given with the address" do
      expect { create(:listing, address: "12 Le Loi", latitude: 10.1, longitude: 106.1) }
        .not_to have_enqueued_job(GeocodeListingJob)
    end
  end

  describe ".featured" do
    it "includes only published listings whose boost has not expired" do
      live = create(:listing, :featured)
      create(:listing, featured_until: 1.day.ago)
      create(:listing, :draft, :featured)
      expect(described_class.featured).to contain_exactly(live)
    end
  end
end
