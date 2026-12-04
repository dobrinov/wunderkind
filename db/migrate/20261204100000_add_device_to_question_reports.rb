# What the reporter was using when they filed: the user agent, and what the
# page could see that the user agent hides (an iPad says it is a Mac; touch
# points, screen and window size tell them apart). Nullable and unread by the
# release before this one, so it is safe to run while that release serves.
class AddDeviceToQuestionReports < ActiveRecord::Migration[8.1]
  def change
    add_column :question_reports, :device, :jsonb
  end
end
