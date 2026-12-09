# When the problem was first shown, stamped by the server. The Sprint's speed
# bonus (Steps) is measured from it, never from a time the browser sends,
# because a bonus is worth faking.
class AddServedAtToAssignmentQuestions < ActiveRecord::Migration[8.1]
  def change
    add_column :assignment_questions, :served_at, :datetime
  end
end
