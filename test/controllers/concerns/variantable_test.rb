# frozen_string_literal: true

require "test_helper"

class VariantableTest < ActionDispatch::IntegrationTest
  test "users page shows the jQuery version when asked" do
    get users_url, params: { variant: "jquery" }

    assert_response :success
    assert_select "h1", "Users jQuery version"
  end

  test "users page shows the Turbo Frames version when the variant is unknown" do
    get users_url, params: { variant: "nope" }

    assert_response :success
    assert_select "h1", "Users Turbo Frames version"
  end

  test "the chosen version sticks on the next visit" do
    get users_url, params: { variant: "jquery" }
    get users_url

    assert_response :success
    assert_select "h1", "Users jQuery version"
  end
end
