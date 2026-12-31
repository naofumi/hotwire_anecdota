require "test_helper"

class StaticsControllerTest < ActionDispatch::IntegrationTest
  test "benchmark page renders" do
    get benchmark_statics_path

    assert_response :success
    assert_select "h1", text: "Benchmarks"
  end
end
