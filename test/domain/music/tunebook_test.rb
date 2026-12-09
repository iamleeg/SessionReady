require "test_helper"

module Music
  class TunebookTest < ActiveSupport::TestCase
    test "constructs a Tunebook with unique Tune titles" do
      t1 = Music::Tune.new(title: "The Kesh Jig")
      t2 = Music::Tune.new(title: "The Banshee")
      tunebook = Music::Tunebook.new(id: 1, tunes: [ t1, t2 ])

      assert_not tunebook.empty?
      assert tunebook.includes_title?("The Kesh Jig")
      assert_not tunebook.includes_title?("Cooley's")
    end

    test "enforces OCL invariant tunes->isUnique(t | t.title)" do
      t1 = Music::Tune.new(title: "The Kesh Jig")
      t2 = Music::Tune.new(title: "The Kesh Jig")

      assert_raises(Music::ContractError) do
        Music::Tunebook.new(id: 1, tunes: [ t1, t2 ])
      end
    end
  end
end
