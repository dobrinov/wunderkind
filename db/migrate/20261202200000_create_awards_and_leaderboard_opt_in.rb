# The weekly board as a race with medals (Leaderboards, LeaderboardAwards).
#
# users.leaderboard_name is how a student takes part: NULL is not on the
# board, "name" shows the short name (Никола П.), "nickname" the nickname.
# Being on the board used to mean having a nickname, and most students never
# picked one, so most were never on it; everybody with a nickname today was on
# it and stays on it as their nickname.
#
# awards holds what a game hands out — the board's weekly medals and the cups
# ten gold medals make — with the numbers that say what each was for, so the
# „Награди“ page can still tell a child in a year which week a medal is from.
# award_settlements is one row per game and period settled: the marker that
# makes paying out idempotent and safe to attempt on any page view.
#
# Additive only, for the blue/green deploy: the release still serving reads
# none of this.
class CreateAwardsAndLeaderboardOptIn < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :leaderboard_name, :string
    add_column :users, :leaderboard_invite_dismissed_at, :datetime
    add_column :users, :leaderboard_seen_rank, :integer
    add_column :users, :leaderboard_seen_week, :date

    execute <<~SQL
      UPDATE users SET leaderboard_name = 'nickname'
      WHERE role = 0 AND nickname IS NOT NULL AND nickname <> ''
    SQL

    create_table :awards do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.string :game, null: false
      t.string :kind, null: false
      t.integer :tier
      t.integer :number
      t.date :period_start, null: false
      t.date :period_end, null: false
      t.integer :place
      t.integer :participants
      t.integer :xp
      t.references :cup, foreign_key: { to_table: :awards, on_delete: :nullify }
      t.datetime :celebrated_at
      t.timestamps
    end
    add_index :awards, %i[user_id game period_start], unique: true, where: "kind = 'medal'", name: "index_awards_one_medal_per_period"
    add_index :awards, %i[user_id game number], unique: true, where: "kind = 'cup'", name: "index_awards_cup_numbers"

    create_table :award_settlements do |t|
      t.string :game, null: false
      t.date :period_start, null: false
      t.timestamps
    end
    add_index :award_settlements, %i[game period_start], unique: true
  end

  def down
    drop_table :award_settlements
    drop_table :awards
    remove_column :users, :leaderboard_seen_week
    remove_column :users, :leaderboard_seen_rank
    remove_column :users, :leaderboard_invite_dismissed_at
    remove_column :users, :leaderboard_name
  end
end
