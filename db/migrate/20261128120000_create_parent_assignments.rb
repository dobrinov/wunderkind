# What a parent asks a child to practise on top of the daily session: a few
# exercises (config/exercises.yml), so many problems, once or on a schedule
# (ParentAssignment). Each day it is due becomes an ordinary session of
# `kind: :parent`, linked back here so the parent can see how it went.
#
# Additive only: the new column on assignments is nullable and nothing reads
# it before this release, so the release still serving during a blue/green
# deploy is unaffected.
class CreateParentAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :parent_assignments do |t|
      t.references :child, null: false, foreign_key: { to_table: :users }
      t.references :parent, null: false, foreign_key: { to_table: :users }
      t.string :exercises, array: true, null: false, default: []
      t.integer :question_count, null: false
      t.integer :level, null: false, default: 1
      t.integer :schedule, null: false, default: 0
      t.integer :weekdays, array: true, null: false, default: []
      t.date :starts_on, null: false
      t.date :ends_on
      t.integer :available_from_minute
      t.datetime :archived_at
      t.timestamps
    end
    add_index :parent_assignments, :child_id, where: "archived_at IS NULL", name: "index_parent_assignments_active_by_child"

    add_reference :assignments, :parent_assignment, foreign_key: true, index: true
  end
end
