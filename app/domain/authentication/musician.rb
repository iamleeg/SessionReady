module Authentication
  class Musician
    attr_reader :id, :username, :credentials, :tunebook

    def initialize(username:, credentials:, tunebook: Music::Tunebook.new, id: nil)
      @id = id
      @username = username
      @credentials = credentials
      @tunebook = tunebook
      check_invariants!
    end

    def with_credentials(new_credentials)
      self.class.new(
        id: id,
        username: username,
        credentials: new_credentials,
        tunebook: tunebook
      )
    end

    private

    # OCL invariants from SessionReady model (Authentication::Musician):
    # - inv: self.username.size() > 0
    # - inv: self.credentials.size() > 0
    # - structural 1..1 composition with Music::Tunebook
    def check_invariants!
      unless username.is_a?(String) && username.strip.size > 0
        raise ContractError, "Invariant violated: Musician.username.size() > 0"
      end

      unless credentials.is_a?(String) && credentials.size > 0
        raise ContractError, "Invariant violated: Musician.credentials.size() > 0"
      end

      unless tunebook.is_a?(Music::Tunebook)
        raise ContractError, "Invariant violated: Musician must own a Music::Tunebook"
      end
    end
  end
end
