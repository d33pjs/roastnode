namespace :roastnode do
  namespace :homepage do
    desc "Issue a Homepage bearer token for a household (prints the token once)"
    task :issue, [ :workspace_id, :name, :time_zone ] => :environment do |_task, args|
      if args.values_at(:workspace_id, :name, :time_zone).any?(&:blank?)
        abort "Usage: bin/rails roastnode:homepage:issue[workspace_id,name,time_zone]"
      end

      workspace = Workspace.household.find(Integer(args.fetch(:workspace_id), 10))
      puts HomepageToken.issue!(workspace:, name: args.fetch(:name), time_zone: args.fetch(:time_zone))
    end

    desc "Revoke a Homepage bearer token by household and integration name"
    task :revoke, [ :workspace_id, :name ] => :environment do |_task, args|
      if args.values_at(:workspace_id, :name).any?(&:blank?)
        abort "Usage: bin/rails roastnode:homepage:revoke[workspace_id,name]"
      end

      workspace = Workspace.find(Integer(args.fetch(:workspace_id), 10))
      workspace.homepage_tokens.find_by!(name: args.fetch(:name)).destroy!
    end
  end
end
