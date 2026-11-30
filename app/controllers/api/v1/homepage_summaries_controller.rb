module Api
  module V1
    class HomepageSummariesController < ActionController::API
      def show
        no_store

        token = request.headers["Authorization"].to_s[/\A(?i:Bearer) +([0-9a-f]{64})\z/, 1]
        credential = HomepageToken.authenticate(token) if token
        workspace = credential&.workspace
        unless workspace&.household?
          response.headers["WWW-Authenticate"] = "Bearer"
          return render json: { error: "unauthorized" }, status: :unauthorized
        end

        if request.query_parameters.any?
          return render json: { error: "unexpected_query_parameters" }, status: :bad_request
        end

        now = Time.current.in_time_zone(credential.time_zone)
        render json: HomepageSummary.new(workspace:, now:).call
      end
    end
  end
end
