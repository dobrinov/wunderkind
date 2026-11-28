# Goals v2: a goal can ask several things at once („10 минути в 4 от 7 дни и
# поне 70% верни“), count only one parent assignment's sessions, and names the
# celebration the child sees when it is won (Goals, GoalAward#celebrated_at).
#
# Additive only, for the blue/green deploy: every new column is nullable, and a
# goal saved with conditions still fills the old metric/mode/target columns
# from its main condition, so the release still serving reads it as the goal
# it most resembles. Awards already earned are stamped as celebrated, or every
# child would be greeted by confetti for rewards handed over weeks ago.
class AddConditionsToGoals < ActiveRecord::Migration[8.1]
  def up
    add_column :goals, :criteria, :jsonb
    add_column :goals, :celebration, :string
    add_reference :goals, :parent_assignment, foreign_key: true, index: true
    add_column :goal_awards, :celebrated_at, :datetime

    execute "UPDATE goal_awards SET celebrated_at = earned_at"
  end

  def down
    remove_column :goal_awards, :celebrated_at
    remove_reference :goals, :parent_assignment, foreign_key: true, index: true
    remove_column :goals, :celebration
    remove_column :goals, :criteria
  end
end
