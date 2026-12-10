# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

require "test_helper"

module Music
  class TuneTest < ActiveSupport::TestCase
    test "constructs a valid Tune with enum key signature, type, integer time signature, and length" do
      tune = Music::Tune.new(
        title: "The Kesh Jig",
        key_tonic: "G",
        key_mode: "major",
        tune_type: "jig",
        beats_per_bar: 6,
        beat_unit: 8,
        length: 32,
        dots: "G3 GAB|ABA ABd|"
      )

      assert_equal "The Kesh Jig", tune.title
      assert_equal "G", tune.key_tonic
      assert_equal "major", tune.key_mode
      assert_equal "jig", tune.tune_type
      assert_equal 6, tune.beats_per_bar
      assert_equal 8, tune.beat_unit
      assert_equal 32, tune.length
      assert_equal "G3 GAB|ABA ABd|", tune.dots
      assert_nil tune.last_practised
      assert_nil tune.confidence
    end

    test "enforces OCL invariant title.size() > 0" do
      assert_raises(Music::ContractError) { Music::Tune.new(title: "") }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "   ") }
      assert_raises(Music::ContractError) { Music::Tune.new(title: nil) }
    end

    test "enforces OCL invariant length.oclIsUndefined() or length > 0" do
      assert_nil Music::Tune.new(title: "The Kesh Jig", length: nil).length
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", length: 0) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", length: -8) }
    end

    test "enforces OCL invariant keyTonic and keyMode must be both present or both absent, and valid enums" do
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", key_tonic: "G", key_mode: nil) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", key_tonic: nil, key_mode: "major") }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", key_tonic: "H", key_mode: "major") }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", key_tonic: "G", key_mode: "blues") }
    end

    test "enforces valid TuneType enum" do
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", tune_type: "disco") }
    end

    test "enforces OCL invariants on beatsPerBar and beatUnit" do
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", beats_per_bar: 6, beat_unit: nil) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", beats_per_bar: nil, beat_unit: 8) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", beats_per_bar: 0, beat_unit: 8) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", beats_per_bar: 6, beat_unit: 0) }
    end

    test "enforces OCL invariant confidence is nil or between 1 and 3" do
      assert_nil Music::Tune.new(title: "The Kesh Jig", confidence: nil).confidence
      assert_equal 1, Music::Tune.new(title: "The Kesh Jig", confidence: 1).confidence
      assert_equal 2, Music::Tune.new(title: "The Kesh Jig", confidence: 2).confidence
      assert_equal 3, Music::Tune.new(title: "The Kesh Jig", confidence: 3).confidence
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", confidence: 0) }
      assert_raises(Music::ContractError) { Music::Tune.new(title: "The Kesh Jig", confidence: 4) }
    end
  end
end
