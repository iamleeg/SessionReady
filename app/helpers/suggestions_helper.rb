module SuggestionsHelper
  def format_practice_date(last_practiced)
    return nil if last_practiced.blank?

    Time.parse(last_practiced.to_s).strftime("%Y-%m-%d")
  rescue ArgumentError
    last_practiced.to_s
  end
end
