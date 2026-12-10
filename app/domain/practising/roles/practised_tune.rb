require "delegate"

module Practising
  module Roles
    # DCI Role played by Music::Tune during UC06 (Record Practice).
    # Enforces OCL pre/postconditions on PractisedTune::recordPractice:
    # - pre:  confidence.oclIsUndefined() or (confidence >= 1 and confidence <= 3)
    # - post: result.lastPractised = practisedAt and (confidence.oclIsUndefined() or result.confidence = confidence)
    class PractisedTune < SimpleDelegator
      def initialize(tune, tunebook_id:, tunebook_repository:)
        super(tune)
        @tunebook_id = tunebook_id
        @tunebook_repository = tunebook_repository
      end

      def record_practice(practised_at:, confidence: nil)
        unless practised_at.is_a?(String) && !practised_at.strip.empty?
          raise ContractError, "Precondition violated: practisedAt must be a non-empty timestamp"
        end

        unless confidence.nil? || (confidence.is_a?(Integer) && confidence >= 1 && confidence <= 3)
          raise ContractError, "Precondition violated: confidence.oclIsUndefined() or (confidence >= 1 and confidence <= 3)"
        end

        effective_confidence = confidence.nil? ? self.confidence : confidence
        updated = @tunebook_repository.record_practice(
          @tunebook_id,
          id,
          last_practised: practised_at,
          confidence: effective_confidence
        )

        unless updated.is_a?(Music::Tune) &&
               updated.last_practised == practised_at &&
               updated.confidence == effective_confidence
          raise ContractError, "Postcondition violated: result.lastPractised = practisedAt and confidence updated appropriately"
        end

        updated
      end
    end
  end
end
