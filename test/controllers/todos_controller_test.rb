require "test_helper"

class TodosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @todo = todos(:liked_by_sazae)
  end

  test "should get index" do
    get todos_url
    assert_response :success
  end

  test "should create todo" do
    with_variant(:streams) do
      assert_difference("Todo.count") do
        post todos_url, params: { todo: { completed_at: @todo.completed_at, title: @todo.title } },
                        headers: { accept: "text/vnd.turbo-stream.html" }
      end
    end

    assert_response :success
  end

  test "should get edit" do
    get edit_todo_url(@todo)
    assert_response :success
  end

  test "drive update redirects and sets the Turbo Drive notice" do
    with_variant(:drive) do
      patch todo_url(@todo), params: { todo: { title: "洗濯物を干す" } }
    end

    assert_redirected_to todo_url(@todo)
    assert_equal "Todo was successfully updated. (with Turbo Drive)", flash[:notice]
    assert_equal "洗濯物を干す", @todo.reload.title
  end

  test "streams update replaces the row and shows the Turbo Streams notice" do
    with_variant(:streams) do
      patch todo_url(@todo), params: { todo: { title: "洗濯物を干す" } },
                             headers: { accept: "text/vnd.turbo-stream.html" }
    end

    assert_equal "洗濯物を干す", @todo.reload.title
    assert_turbo_stream action: :replace, target: @todo
    assert_turbo_stream action: :replace, target: "global-notification" do
      assert_select "p", text: "Todo was successfully updated. (with Turbo Streams)"
    end
    assert_match %(id="#{dom_id(@todo, :like_button)}"), response.body
    assert_no_match "todo-likes", response.body
  end

  test "optimistic update replaces the row and shows the Turbo Streams notice" do
    with_variant(:optimistic) do
      patch todo_url(@todo), params: { todo: { title: "洗濯物を干す" } },
                             headers: { accept: "text/vnd.turbo-stream.html" }
    end

    assert_equal "洗濯物を干す", @todo.reload.title
    assert_turbo_stream action: :replace, target: @todo
    assert_turbo_stream action: :replace, target: "global-notification" do
      assert_select "p", text: "Todo was successfully updated. (with Turbo Streams)"
    end
    assert_match 'data-controller="todo-likes"', response.body
    assert_match "todo-likes#optimistic", response.body
  end

  test "should destroy todo" do
    assert_difference("Todo.count", -1) do
      delete todo_url(@todo)
    end

    assert_redirected_to todos_url
  end
end
