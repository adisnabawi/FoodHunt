require "test_helper"

class CommentsTest < ActionDispatch::IntegrationTest
  setup { @recipe = recipes(:nasi_lemak) }

  test "anyone can comment on a restaurant" do
    assert_difference "@recipe.comments.count", 1 do
      post recipe_comments_path(@recipe), params: { comment: { user_name: "foodie", body: "Great!" } }
    end
    assert_redirected_to recipe_path(@recipe)
  end

  test "blank comments are rejected" do
    assert_no_difference "Comment.count" do
      post recipe_comments_path(@recipe), params: { comment: { user_name: "", body: "" } }
    end
    assert_redirected_to recipe_path(@recipe)
  end

  test "comments cannot be edited or deleted through the app" do
    comment = comments(:tasty)
    assert_raises(NoMethodError) { comment_path(comment) }
  end
end
