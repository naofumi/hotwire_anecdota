require "test_helper"

class MembershipsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @membership = memberships(:namihei)
  end

  test "should get index" do
    get memberships_url
    assert_response :success
  end

  test "should get new" do
    get new_membership_url
    assert_response :success
  end

  test "should create membership" do
    assert_difference("Membership.count") do
      post memberships_url,
           params: { membership: { company_name: @membership.company_name, email: "new@example.com",
                                   membership_type: @membership.membership_type, name: @membership.name,
                                   valid_from: @membership.valid_from, valid_to: @membership.valid_to } }
    end

    assert_redirected_to membership_url(Membership.last)
  end

  test "should show membership" do
    get membership_url(@membership)
    assert_response :success
  end

  test "should get edit" do
    get edit_membership_url(@membership)
    assert_response :success
  end

  test "should update membership" do
    patch membership_url(@membership),
          params: { membership: { company_name: @membership.company_name, email: @membership.email,
                                  membership_type: @membership.membership_type, name: @membership.name,
                                  valid_from: @membership.valid_from, valid_to: @membership.valid_to } }
    assert_redirected_to membership_url(@membership)
  end

  test "should destroy membership" do
    assert_difference("Membership.count", -1) do
      delete membership_url(@membership)
    end

    assert_redirected_to memberships_url
  end
end
