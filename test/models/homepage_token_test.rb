require "test_helper"

class HomepageTokenTest < ActiveSupport::TestCase
  test "issues separate random tokens and stores only their digests" do
    workspace = workspaces(:household)
    first = HomepageToken.issue!(workspace:, name: "Living room", time_zone: "Europe/Berlin")
    second = HomepageToken.issue!(workspace:, name: "Office", time_zone: "UTC")

    assert_match(/\A[0-9a-f]{64}\z/, first)
    refute_equal first, second
    first_record = workspace.homepage_tokens.find_by!(name: "Living room")
    assert_equal Digest::SHA256.hexdigest(first), first_record.token_digest
    assert_equal "Europe/Berlin", first_record.time_zone
    refute_includes first_record.attributes.values, first

    first_record.destroy!
    assert_nil HomepageToken.authenticate(first)
    assert_equal workspace, HomepageToken.authenticate(second).workspace
  end

  test "requires a household and a valid reporting timezone" do
    roaster = Workspace.create!(name: "Roaster", kind: :roaster, default_currency: "EUR")

    assert_raises(ActiveRecord::RecordInvalid) do
      HomepageToken.issue!(workspace: roaster, name: "Homepage", time_zone: "UTC")
    end
    assert_raises(ActiveRecord::RecordInvalid) do
      HomepageToken.issue!(workspace: workspaces(:household), name: "Homepage", time_zone: "Mars/City")
    end
  end

  test "integration names are unique per household" do
    HomepageToken.issue!(workspace: workspaces(:household), name: "Homepage", time_zone: "UTC")
    HomepageToken.issue!(workspace: workspaces(:other_household), name: "Homepage", time_zone: "UTC")

    assert_raises(ActiveRecord::RecordInvalid) do
      HomepageToken.issue!(workspace: workspaces(:household), name: "Homepage", time_zone: "UTC")
    end
  end

  test "deleting a household revokes its Homepage credential" do
    workspace = Workspace.create!(name: "Temporary household", kind: :household, default_currency: "EUR")
    token = HomepageToken.issue!(workspace:, name: "Homepage", time_zone: "UTC")

    workspace.destroy_with_history!

    assert_nil HomepageToken.authenticate(token)
  end
end
