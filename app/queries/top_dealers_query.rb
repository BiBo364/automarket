# Dealer leaderboard written in plain SQL: listings, views and inquiries per dealer.
# Inquiries are pre-aggregated in a subquery so joining them does not multiply the listing rows.
class TopDealersQuery
  Row = Struct.new(:id, :dealer, :listings_count, :published_count, :views, :inquiries, keyword_init: true)

  SQL = <<~SQL.freeze
    SELECT users.id,
           COALESCE(NULLIF(users.dealership_name, ''), users.name) AS dealer,
           COUNT(listings.id) AS listings_count,
           SUM(CASE WHEN listings.status = :published THEN 1 ELSE 0 END) AS published_count,
           COALESCE(SUM(listings.views_count), 0) AS views,
           COALESCE(SUM(inq.inquiries), 0) AS inquiries
    FROM users
    INNER JOIN listings ON listings.user_id = users.id
    LEFT JOIN (
      SELECT listing_id, COUNT(*) AS inquiries
      FROM inquiries
      GROUP BY listing_id
    ) inq ON inq.listing_id = listings.id
    WHERE users.role = :dealer
    GROUP BY users.id, dealer
    ORDER BY inquiries DESC, views DESC
    LIMIT %<limit>d
  SQL

  def call(limit: 10)
    # Rails quotes bound numbers as strings on MySQL ('10'), which LIMIT rejects — so the limit is
    # formatted in as an Integer (%d), and only the WHERE values go through sanitize_sql_array.
    sql = ActiveRecord::Base.sanitize_sql_array([ format(SQL, limit: Integer(limit)), {
      published: Listing.statuses.fetch("published"), dealer: User.roles.fetch("dealer")
    } ])
    ActiveRecord::Base.connection.select_all(sql).map do |row|
      Row.new(**row.symbolize_keys.transform_values { |v| v.is_a?(BigDecimal) ? v.to_i : v })
    end
  end
end
