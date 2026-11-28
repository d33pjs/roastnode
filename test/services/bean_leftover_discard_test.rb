require "test_helper"

class BeanLeftoverDiscardTest < ActiveSupport::TestCase
  test "rolls back inventory, lifecycle and audit when snapshot refresh fails" do
    source = beans(:open_household)

    assert_no_difference [ -> { source.inventory_adjustments.count }, -> { ActivityEvent.count } ] do
      assert_raises(RuntimeError) do
        BeanLeftoverDiscard.call(source:, user: users(:one)) { raise "snapshot refresh failed" }
      end
    end

    assert_equal 150.to_d, source.reload.remaining_grams
    assert source.open?
  end
end
