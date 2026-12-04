# Steps („крачки“), the Sprint's own currency (Steps), and the energy that
# limits them.
#
# step_events is an append-only ledger like xp_events: what an answer, a
# finished session or a duel paid in steps, and how much of the day's energy it
# spent. A day's energy is never stored; it is ENERGY_PER_DAY less what that
# day's rows spent, so it refills at midnight on its own.
#
# awards.steps is a medal's week in steps, from the first week the board is
# raced on them; earlier medals keep their XP in awards.xp.
#
# Additive only, for the blue/green deploy: the release still serving reads
# none of this.
class CreateStepEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :step_events do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.integer :amount, null: false
      t.integer :energy, null: false, default: 0
      t.string :reason, null: false
      t.references :source, polymorphic: true
      t.datetime :created_at, null: false
    end
    add_index :step_events, [ :user_id, :created_at ]
    add_index :step_events, :created_at

    add_column :awards, :steps, :integer
  end
end
