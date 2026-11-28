class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    return unless authenticated?

    if current_workspace && Current.user.default_landing_log_espresso?
      return redirect_to new_brew_path
    end

    render_dashboard
  end

  def dashboard
    return redirect_to root_path unless authenticated?

    render_dashboard
  end

  private
    def render_dashboard
      if current_workspace
        load_dashboard
        render "workspaces/show"
      else
        @workspace = Workspace.new(kind: :household, default_currency: "EUR")
        render "workspace_onboardings/new"
      end
    end

    def load_dashboard
      @dashboard_metrics = DashboardMetrics.new(workspace: current_workspace).call
      @open_bean_cockpit_entries = OpenBeanCockpit.new(workspace: current_workspace).call
      @stock_bean_shelf_entries = StockBeanShelf.new(workspace: current_workspace).call
      @open_beans = @open_bean_cockpit_entries.map(&:bean)
      @recent_brews = recent_dashboard_brews
      @recent_activity = Activity::Query.new(
        workspace: current_workspace, membership: current_membership, user: Current.user
      ).recent_events(limit: 8)
    end

    def recent_dashboard_brews
      current_workspace.brews.includes(
        :grinder, :machine, :brew_preparation_tools,
        primary_photo_record: :blob,
        photos_attachments: :blob,
        bean: [ { primary_photo_record: :blob }, { photos_attachments: :blob } ],
        user: { avatar_attachment: :blob },
        recipient_user: { avatar_attachment: :blob }
      ).order(occurred_at: :desc, created_at: :desc, id: :desc).limit(2).to_a
    end
end
