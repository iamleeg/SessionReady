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
      # - post: self.tunes->includes(tune) and tune.lastPractised.oclIsUndefined() and tune.confidence.oclIsUndefined()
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

      def duplicate_title_for_other_tune?(tune_id, title)
        tunes.any? { |t| t.id != tune_id && t.title == title }
      end

      # Enforces Tunebook::updateTune OCL pre and postconditions:
      # - pre:  tune.title.size() > 0 and no other Tune in Tunebook shares tune.title
      # - post: result.title = tune.title and result.lastPractised = existing.lastPractised
      #         and result.confidence = existing.confidence
      def update_tune(existing_tune, updated_tune)
        unless existing_tune.is_a?(Music::Tune) && tunes.any? { |t| t.id == existing_tune.id }
          raise ContractError, "Precondition violated: Tunebook must contain the Tune to be updated"
        end

        if duplicate_title_for_other_tune?(existing_tune.id, updated_tune.title)
          raise ContractError, "Precondition violated: Tunebook.tunes->isUnique(t | t.title)"
        end

        saved = @tunebook_repository.update_tune(id, updated_tune)
        unless saved.is_a?(Music::Tune) &&
               saved.title == updated_tune.title &&
               saved.last_practised == existing_tune.last_practised &&
               saved.confidence == existing_tune.confidence
          raise ContractError, "Postcondition violated: updated Tune must preserve Last Practised and Confidence"
        end

        saved
      end

      private

      def check_postconditions!(saved_tune, expected_title)
        unless saved_tune.is_a?(Music::Tune) && !saved_tune.id.nil? && saved_tune.title == expected_title
          raise ContractError, "Postcondition violated: newly added Tune must be persisted"
        end

        unless saved_tune.last_practised.nil? && saved_tune.confidence.nil?
          raise ContractError, "Postcondition violated: new Tune must have no Last Practised and no Confidence"
        end
      end
    end
  end
end
