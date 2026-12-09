module Music
  module TuneType
    VALUES = %w[
      jig reel slip_jig hornpipe polka slide waltz
      march barndance strathspey three_two mazurka air other
    ].freeze

    LABELS = {
      "jig" => "Jig",
      "reel" => "Reel",
      "slip_jig" => "Slip Jig",
      "hornpipe" => "Hornpipe",
      "polka" => "Polka",
      "slide" => "Slide",
      "waltz" => "Waltz",
      "march" => "March",
      "barndance" => "Barndance",
      "strathspey" => "Strathspey",
      "three_two" => "3/2 Hornpipe",
      "mazurka" => "Mazurka",
      "air" => "Air",
      "other" => "Other"
    }.freeze

    DEFAULT_TIME_SIGNATURES = {
      "jig" => [ 6, 8 ],
      "reel" => [ 4, 4 ],
      "slip_jig" => [ 9, 8 ],
      "hornpipe" => [ 4, 4 ],
      "polka" => [ 4, 4 ],
      "slide" => [ 12, 8 ],
      "waltz" => [ 3, 4 ],
      "march" => [ 4, 4 ],
      "barndance" => [ 4, 4 ],
      "strathspey" => [ 4, 4 ],
      "three_two" => [ 3, 2 ],
      "mazurka" => [ 3, 4 ]
    }.freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    def self.default_time_signature(value)
      DEFAULT_TIME_SIGNATURES[value]
    end

    def self.options_for_select
      VALUES.map { |v| [ LABELS.fetch(v), v ] }
    end
  end
end
