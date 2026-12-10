require "delegate"

module Music
  module Roles
    # DCI Role played by Music::Tunebook during UC03 (Add Tune to Tunebook).
    class TunebookCollection < SimpleDelegator
      def initialize(tunebook, tunebook_repository:)
        super(tunebook)
        @tunebook_repository = tunebook_repository
      end

      def duplicate_title?(title)
        includes_title?(title)
      end

      # Enforces Tunebook::addTune OCL pre and postconditions:
      # - pre:  not self.tunes->exists(t | t.title = tune.title)
      # - post: self.tunes->includes(tune) and tune.lastPracticed.oclIsUndefined() and tune.confidence.oclIsUndefined()
      def add_tune(tune)
        if includes_title?(tune.title)
          raise ContractError, "Precondition violated: not self.tunes->exists(t | t.title = tune.title)"
        end

        saved_tune = @tunebook_repository.add_tune(id, tune)
        check_postconditions!(saved_tune, tune.title)
        saved_tune
      end

      # Enforces Tunebook::removeTune OCL pre and postconditions:
      # - pre:  self.tunes->includes(tune)
      # - post: self.tunes->excludes(tune)
      def remove_tune(tune)
        unless tune.is_a?(Music::Tune) && tunes.any? { |t| t.id == tune.id }
          raise ContractError, "Precondition violated: self.tunes->includes(tune)"
        end

        removed = @tunebook_repository.remove_tune(id, tune.id)
        unless removed
          raise ContractError, "Postcondition violated: self.tunes->excludes(tune)"
        end

        tune
      end

      private

      def check_postconditions!(saved_tune, expected_title)
        unless saved_tune.is_a?(Music::Tune) && !saved_tune.id.nil? && saved_tune.title == expected_title
          raise ContractError, "Postcondition violated: newly added Tune must be persisted"
        end

        unless saved_tune.last_practiced.nil? && saved_tune.confidence.nil?
          raise ContractError, "Postcondition violated: new Tune must have no Last Practiced and no Confidence"
        end
      end
    end
  end
end
