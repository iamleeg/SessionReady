module Music
  module Contexts
    # DCI Context for UC09 — View Tunebook.
    # Supports sorting by any Tunebook column (default: last_practiced) and pagination (default: 100/page).
    class ViewTunebookContext
      DEFAULT_PER_PAGE = 100

      Result = Data.define(:status, :tunebook, :tunes, :total_count, :page, :per_page, :total_pages, :sort_by, :direction) do
        def empty_tunebook?
          status == :empty_tunebook
        end

        def success?
          status == :success
        end

        def self.empty_tunebook(tunebook:, sort_by:, direction:, per_page:)
          new(
            status: :empty_tunebook,
            tunebook: tunebook,
            tunes: [],
            total_count: 0,
            page: 1,
            per_page: per_page,
            total_pages: 1,
            sort_by: sort_by,
            direction: direction
          )
        end

        def self.success(tunebook:, page_result:, sort_by:, direction:)
          new(
            status: :success,
            tunebook: tunebook,
            tunes: page_result.tunes,
            total_count: page_result.total_count,
            page: page_result.page,
            per_page: page_result.per_page,
            total_pages: page_result.total_pages,
            sort_by: sort_by,
            direction: direction
          )
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
      end

      # Enforces UC09 OCL preconditions:
      # - pre: Authentication::SignIn.allInstances()->notEmpty()
      # - pre: page >= 1 and perPage > 0
      def call(sort_by: TunebookSortField::DEFAULT, direction: SortDirection::DEFAULT, page: 1, per_page: DEFAULT_PER_PAGE)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Authentication::SignIn.allInstances()->notEmpty()"
        end

        unless page.is_a?(Integer) && page >= 1 && per_page.is_a?(Integer) && per_page > 0
          raise ContractError, "Precondition violated: page >= 1 and perPage > 0"
        end

        effective_sort = TunebookSortField.valid?(sort_by) ? sort_by : TunebookSortField::DEFAULT
        effective_direction = SortDirection.valid?(direction) ? direction : SortDirection::DEFAULT

        tunebook = current_sign_in.musician.tunebook
        page_result = @tunebook_repository.list_tunes(
          tunebook.id,
          sort_by: effective_sort,
          direction: effective_direction,
          page: page,
          per_page: per_page
        )

        if page_result.total_count.zero?
          return Result.empty_tunebook(
            tunebook: tunebook,
            sort_by: effective_sort,
            direction: effective_direction,
            per_page: per_page
          )
        end

        Result.success(
          tunebook: tunebook,
          page_result: page_result,
          sort_by: effective_sort,
          direction: effective_direction
        )
      end
    end
  end
end
