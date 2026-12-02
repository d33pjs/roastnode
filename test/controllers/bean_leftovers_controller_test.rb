require "test_helper"

class BeanLeftoversControllerTest < ActionDispatch::IntegrationTest
  test "HEAD on finish is read only" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    assert_no_difference -> { ActivityEvent.count } do
      head finish_bean_path(source)
    end
    assert_response :success
    assert_nil source.reload.finished_at
    assert_equal 150.to_d, source.remaining_grams
  end

  test "finish page suggests only matching workspace bags and shows leftover amount" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    destination = source.duplicate_for_new_bag!
    get finish_bean_path(source)
    assert_response :success
    assert_select "[data-testid=bean-finish-remaining]", text: /150/
    assert_select "option[value=?]", destination.id.to_s
    assert_select "option[value=new]", text: "Move leftovers to a new bag"
    assert_select 'option[value=""]', text: "Finish and record leftover weight"
    assert_select "option[value=discard]", count: 0
    assert_select "option[value=?]", beans(:other_workspace_open).id.to_s, count: 0
    assert_select "option[value=?]", beans(:second_open_household).id.to_s, count: 0
  end

  test "finishing with recorded leftover weight preserves it for statistics" do
    sign_in_as(users(:one))
    source = beans(:open_household)

    assert_no_difference -> { source.inventory_adjustments.count } do
      patch finish_bean_path(source), params: { destination: "" }
    end

    assert_redirected_to bean_path(source)
    assert source.reload.finished?
    assert_equal 150.to_d, source.remaining_grams
    assert_equal 100.to_d, source.finished_used_grams

    get statistics_path
    assert_select "[data-testid=statistics-waste-leftovers]", text: /150g/
  end

  test "discarding leftovers finishes the bag and records only the actual waste once" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    events = assert_activity_events(actions: %w[inventory_adjustment.created bean.finished], workspace: source.workspace, actor: users(:one)) do
      assert_difference -> { source.inventory_adjustments.count }, 1 do
        patch finish_bean_path(source), params: { destination: "discard" }
      end
    end
    assert_redirected_to bean_path(source)

    adjustment = source.inventory_adjustments.find_by!(reason: "discard")
    assert_equal adjustment, events.find { |event| event.action == "inventory_adjustment.created" }.subject
    assert_equal(-150.to_d, adjustment.delta_grams)
    assert_nil adjustment.brew
    assert_equal 0.to_d, source.reload.remaining_grams
    assert_equal "finished", source.bag_status
    assert_equal 100.to_d, source.finished_used_grams

    exported = WorkspaceExportBuilder.new(source.workspace).call[:inventory_adjustments].find { |row| row[:id] == adjustment.id }
    assert_equal "discard", exported[:reason]
    assert_equal(-150.to_d, exported[:delta_grams].to_d)

    assert_no_difference -> { source.inventory_adjustments.count } do
      patch finish_bean_path(source), params: { destination: "discard" }
    end
    assert_response :unprocessable_entity
  end

  test "discarding leftovers from a finished bag preserves its finish time" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    finished_at = 2.days.ago.change(usec: 0)
    source.update!(finished_at:)

    patch finish_bean_path(source), params: { destination: "discard" }

    assert_redirected_to bean_path(source)
    assert_equal 0.to_d, source.reload.remaining_grams
    assert_equal finished_at, source.finished_at
  end

  test "an empty discarded bag can reopen only after an inventory correction" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    BeanLeftoverDiscard.call(source:, user: users(:one))
    get bean_path(source)
    assert_select "form[action=?]", reopen_bean_path(source), count: 0

    assert_no_difference -> { ActivityEvent.count } do
      patch reopen_bean_path(source)
    end
    assert_redirected_to bean_path(source)
    assert_equal I18n.t("beans.reopen.discarded_empty"), flash[:alert]
    assert source.reload.finished?
    assert_equal 0.to_d, source.remaining_grams

    post bean_inventory_adjustments_path(source), params: { inventory_adjustment: { adjustment_mode: "set_remaining", target_remaining_grams: "12.5" } }
    assert_redirected_to bean_path(source)
    patch reopen_bean_path(source)
    assert_redirected_to bean_path(source)
    assert source.reload.open?
    assert_equal 12.5.to_d, source.remaining_grams
  end

  test "editing an empty discarded bag cannot refill it from the original bag size" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    BeanLeftoverDiscard.call(source:, user: users(:one))

    [ { bag_status: "open", remaining_grams: "0" }, { bag_status: "stock", remaining_grams: "" } ].each do |attributes|
      patch bean_path(source), params: { bean: attributes }
      assert_response :unprocessable_entity
      assert source.reload.finished?
      assert_equal 0.to_d, source.remaining_grams
    end

    patch bean_path(source), params: { bean: { bag_status: "finished", remaining_grams: "" } }
    assert_redirected_to bean_path(source)
    assert_equal 0.to_d, source.reload.remaining_grams

    patch bean_path(source), params: { bean: { bag_status: "open", remaining_grams: "20" } }
    assert_redirected_to bean_path(source)
    assert source.reload.open?
    assert_equal 20.to_d, source.remaining_grams
  end

  test "discarding rejects stock and archived bags" do
    sign_in_as(users(:one))
    stock = beans(:open_household).duplicate_for_new_bag!
    archived = beans(:archived_household)
    archived.update!(remaining_grams: 10)

    [ stock, archived ].each do |bean|
      assert_no_changes -> { bean.reload.remaining_grams } do
        assert_no_difference -> { bean.inventory_adjustments.count } do
          patch finish_bean_path(bean), params: { destination: "discard" }
        end
      end
      assert_response :unprocessable_entity
    end
  end

  test "writer transfers leftovers and repeated request cannot duplicate inventory" do
    sign_in_as(users(:one))
    source = beans(:open_household)
    destination = source.duplicate_for_new_bag!
    patch finish_bean_path(source), params: { destination: destination.id }
    assert_redirected_to bean_path(destination)
    assert_equal 400.to_d, destination.reload.remaining_grams
    assert_equal 0.to_d, source.reload.remaining_grams
    assert_no_difference -> { InventoryAdjustment.count } do
      patch finish_bean_path(source), params: { destination: destination.id }
    end
    assert_response :unprocessable_entity
    assert_equal 400.to_d, destination.reload.remaining_grams
  end

  test "viewer cannot use finish page or transfers" do
    memberships(:member).update!(role: "viewer")
    users(:two).update!(active_workspace: workspaces(:household))
    sign_in_as(users(:two))
    source = beans(:open_household)
    get finish_bean_path(source)
    assert_redirected_to root_path
    assert_no_difference -> { InventoryAdjustment.count } do
      patch finish_bean_path(source), params: { destination: "new" }
    end
    assert_redirected_to root_path
    assert_no_difference -> { InventoryAdjustment.count } do
      patch finish_bean_path(source), params: { destination: "discard" }
    end
    assert_redirected_to root_path
  end

  test "foreign source and destination are inaccessible" do
    sign_in_as(users(:one))
    get finish_bean_path(beans(:other_workspace_open))
    assert_response :not_found
    patch finish_bean_path(beans(:open_household)), params: { destination: beans(:other_workspace_open).id }
    assert_response :not_found
    assert_no_difference -> { InventoryAdjustment.count } do
      patch finish_bean_path(beans(:other_workspace_open)), params: { destination: "discard" }
    end
    assert_response :not_found
  end
end
