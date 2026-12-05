Rails.application.routes.draw do
  get "sign-up", to: "users#new"
  # The Discord invite by a fixed address of our own (see CommunityController),
  # so the static error pages and the mail can link to it while the invite
  # itself lives in the environment.
  get "discord", to: "community#show", as: :discord
  post "sign-up", to: "users#create"
  get "sign-in", to: "sessions#new"
  post "sign-in", to: "sessions#create"
  delete "sign-out", to: "sessions#destroy"

  get "verify-email/:token", to: "email_verifications#show", as: :verify_email
  post "verify-email", to: "email_verifications#create", as: :email_verifications
  resources :password_resets, only: [ :new, :create, :edit, :update ], param: :token

  # A second parent's way into the family — see FamilyInvitation. Public: the
  # person opening the link usually has no account yet.
  get "family/invitations/:token", to: "family_invitations#show", as: :family_invitation
  post "family/invitations/:token/accept", to: "family_invitations#accept", as: :accept_family_invitation

  post "switch-child/:id", to: "child_sessions#create", as: :switch_child
  delete "switch-child", to: "child_sessions#destroy", as: :switch_back
  resource :profile_pin, only: [ :update, :destroy ], path: "settings/pin"

  # Not under /overseer: starting one needs an admin, but *stopping* one is
  # pressed from inside a student's session, where the admin area is closed.
  post "impersonate/:id", to: "impersonations#create", as: :impersonate
  delete "impersonate", to: "impersonations#destroy", as: :stop_impersonating

  get "assignments", to: "assignments#index"
  post "assignments", to: "assignments#create"
  post "assignments/daily", to: "assignments#create_daily", as: :daily_assignment
  get "assignments/:id", to: "assignments#show", as: :assignment
  get "assignments/:id/summary", to: "assignments#summary", as: :assignment_summary
  # Today's session of what a parent asked for (ParentAssignment), opened from
  # its card on „Днес“.
  post "from-parent/:parent_assignment_id/start", to: "parent_assignment_sessions#create", as: :start_parent_assignment
  get "questions/:id", to: "assignment_questions#show", as: :question
  get "questions/:question_id/answer", to: "answers#show", as: :question_answer
  post "questions/:question_id/answer", to: "answers#create"
  post "questions/:question_id/skip", to: "answers#skip", as: :question_skip
  post "questions/:question_id/hint", to: "hint_reveals#create", as: :question_hint_reveal
  post "questions/:question_id/report", to: "question_reports#create", as: :question_report
  resources :reports, only: [ :index, :show ] do
    member do
      post :respond
      post :archive
      delete :archive, action: :unarchive
    end
    # „Опитай задачата“: the reported problem to play with; nothing is
    # graded for the child or stored.
    resource :try, only: [ :show, :create ], controller: "report_tries"
  end

  resource :profile, only: [ :show, :update ] do
    post :link_code
    patch :password, to: "passwords#update"
    # Its own endpoint rather than a profile update: the speaker button is
    # pressed mid-question, and #update answers with a redirect and a „Успешно
    # обновление!" toast that would land on the next problem.
    patch :sound, to: "sound_settings#update"
  end

  # The account forms, behind the avatar: the profile („Аз") is about the
  # child, this is about the login.
  resource :settings, only: [ :show ]
  # This device's duel-invitation notifications (WebPushDelivery).
  resource :push_subscription, only: [ :show, :create, :destroy ], defaults: { format: :json }

  # Eight questions that find a new student's level, and the screen that tells
  # them where they landed.
  resources :placements, only: [ :new, :create, :show ]

  # „Упражнения": every way to practise in one list — see PracticesController.
  resource :practice, only: [ :show ]
  # „Наръчник": the formulas, articles and multiplication table inside the
  # app, on the student's own grade — see HandbookController.
  get "handbook", to: "handbook#show", as: :handbook
  get "handbook/times-table", to: "handbook#times_table", as: :handbook_times_table
  get "handbook/explained/:slug", to: "handbook#article", as: :handbook_article
  # „Тренирай тема": a session of one topic the student picks (TopicPractice).
  get "practice/topics", to: "topic_practices#index", as: :topic_practices
  post "practice/topics/:topic_id", to: "topic_practices#create", as: :topic_practice
  # „Типови задачи": practice by the kind of problem (ProblemTypes).
  get "practice/types", to: "problem_types#index", as: :problem_types
  get "practice/types/:slug", to: "problem_types#show", as: :problem_type
  post "practice/types/:slug", to: "problem_types#create", as: :problem_type_practice

  # Answering a „Ново за теб" sheet (FeatureVisibility) and finishing the
  # first-run tour.
  patch "introductions/:feature", to: "introductions#update", as: :introduction
  resource :tour, only: [ :update ]

  # The student's own record of what they got wrong and what they said they
  # were never taught, plus the session built out of the first list.
  get "review", to: "reviews#show", as: :review
  post "review/practice", to: "reviews#practice", as: :practice_review

  # What changed since you were last here: the dialog's one button is the
  # update, the page is for going back and reading it again.
  resource :changelog, only: [ :show, :update ]

  # Which emails to receive, from the link in an email (no sign-in: the token
  # is the proof). Unsubscribing from one kind is a page with a button, and
  # the same URL POSTed by a mail client's one-click button (RFC 8058).
  get "emails/:token", to: "email_preferences#show", as: :email_preferences
  patch "emails/:token", to: "email_preferences#update"
  get "emails/:token/unsubscribe/:kind", to: "email_preferences#confirm_unsubscribe", as: :email_unsubscribe
  post "emails/:token/unsubscribe/:kind", to: "email_preferences#unsubscribe"

  # The misses behind one day of the answer stats on the student home page.
  get "stats/:date", to: "stats#day", as: :stats_day

  # The student's home page. It was /calendar while it held a month grid; the
  # old address stays as a permanent redirect for bookmarks and home-screen
  # shortcuts.
  resource :home, only: [ :show ], controller: "home" do
    get ":date/assignments", to: "assignments#index", as: :daily_assignments
  end
  get "calendar", to: redirect("/home")
  get "calendar/:date/assignments", to: redirect("/home/%{date}/assignments")

  resources :friends, only: [ :index, :create, :destroy ], controller: "friendships" do
    member do
      patch :accept
      # Inviting this friend to a duel. Under the friendship rather than under
      # challenges, because you invite a person and not a room: `duel` is the
      # screen where the format is chosen, `invite` sends it.
      get :duel
      post :invite
    end
  end

  resources :challenges, only: [ :index, :create, :show, :destroy ] do
    collection do
      # The lobby list on its own, so the browser can refresh itself without
      # reloading the page under a student who is reading it.
      get :lobbies
      # Invitations addressed to this student, polled the same way, so a friend
      # asking for a duel shows up without the page being reloaded.
      get :invites
    end
    member do
      get :state
      post :ready
      post :join
      post :accept_invite
      # Another go with the same opponent, from the result screen. The GET is
      # the screen's buttons, polled so an opponent's „Реванш" shows up on it.
      get :rematch, action: :rematch_offer
      post :rematch
    end
    resources :answers, only: [ :create ], controller: "challenge_answers"
    resources :reports, only: [ :create ], controller: "challenge_reports"
  end

  # Anyone signed in — student, parent or admin — can propose a problem for
  # the bank; it becomes a ticket in the admin inbox, and its author can
  # change it while it waits.
  resources :suggestions, only: [ :index, :new, :create, :edit, :update ]

get "leaderboard", to: "leaderboards#show", as: :leaderboard
# Taking part in the weekly board, by name or by nickname (LeaderboardJoinsController).
scope "leaderboard" do
  resource :join, only: [ :new, :create, :destroy ], controller: "leaderboard_joins", as: :leaderboard_join
  post "join/later", to: "leaderboard_joins#later", as: :later_leaderboard_join
end
# „Награди“: the medals and cups a student has won (Award).
resources :awards, only: [ :index ]
# What other children see a student called — asked before the first social page.
resource :nickname, only: [ :new, :create ]

# Private leaderboards among friends (Leagues). In by being added by the
# owner or by the league's code; out by leaving or being taken out.
resources :leagues, only: [ :index, :new, :create, :show, :destroy ] do
  post :join, on: :collection
  delete :leave, on: :member
  patch :rotate_code, on: :member
  delete "members/:user_id", action: :remove_member, on: :member, as: :remove_member
end

  # The competitions a student has said they will enter, and the sessions that
  # prepare for one. The calendar itself is public, at /sastezaniya.
  resources :competitions, only: [ :index ], param: :slug do
    resource :entry, only: [ :create, :destroy ], controller: "competition_entries"
    resource :practice, only: [ :create ], controller: "competition_practices"
    # „Пробен изпит": a timed paper for an exam (MockExam).
    resource :mock, only: [ :new, :create ], controller: "mock_exams"
    # „Минали теми": the real past papers of this competition (PastPapers).
    resources :papers, only: [ :index, :new, :create ], controller: "past_papers"
  end

  namespace :parents do
    # The child page is the parent's whole view of a student: how they are
    # doing, what has been asked of them, and what they have earned.
    resources :children, only: [ :index, :new, :create, :show ] do
      # `preview` is the line under the form: what the child will read on
      # „Днес", drawn by the same partial their home page uses.
      resources :goals, only: [ :new, :create ] do
        get :preview, on: :collection
      end
      resource :league_permission, only: [ :update ]
      resource :features, only: [ :update ]
      resource :daily_minutes, only: [ :update ]
      # Name, birth year and school start, after the child was added: the
      # grade hold reads the birth year, and the only way to fix one used to
      # be switching into the child's own Настройки.
      resource :profile, only: [ :edit, :update ], controller: "child_profiles"
      # General practice or a focus — one form, so one endpoint whichever way
      # it is set. Saving archives the focus in play and sets a new one.
      resource :practice_focus, only: [ :update ]
      # „Задачи от теб“: exercises on top of the daily session (ParentAssignment),
      # and how each went. Stopped from the top-level route below; never edited.
      resources :parent_assignments, only: [ :new, :create, :show ], path: "assignments"
      get "stats/:date", action: :stats_day, on: :member, as: :stats_day
      # The child's reports of broken questions: the parent follows the
      # conversation with the team and can write in it.
      resources :reports, only: [ :show ] do
        post :comment, on: :member
      end
    end
    resources :goals, only: [ :destroy ]
    resources :parent_assignments, only: [ :destroy ]
    # „Не сега“ on Monday's Sprint card on „Семейство“.
    post "sprint/later", to: "sprint_pitches#later", as: :later_sprint_pitch
    # Inviting another parent (by email or by a code read out loud), and the
    # code box for the parent on the other end.
    resources :family_invitations, only: [ :create, :destroy ], param: :token do
      collection do
        post :code
        post :redeem
      end
    end
    # „Как да те наричат децата?"
    resource :name_for_children, only: [ :update ], controller: "names_for_children"
    resources :rewards, only: [ :show, :update ]
    resources :focus_rewards, only: [ :update ]
  end

  get "design-system", to: "design_system#show", as: :design_system
  resource :admin_landing, only: [ :update ]

  namespace :overseer do
    # The competition calendar: competitions, their yearly editions and rounds.
    resources :competitions, only: [ :index, :new, :create, :edit, :update ], param: :slug do
      member { post :next_edition }
      resources :editions, only: [ :new, :create, :edit, :update, :destroy ], controller: "competition_editions"
    end
    resources :questions, except: [ :show, :destroy ] do
      member do
        get :preview
        # The same problem on the real practice screen, full page.
        get :play
        # An answer tried in the preview: graded, shown, never stored.
        post :try
        post :hide
        post :retire
        post :restore
      end
      # The ladder is edited inline in the question editor now; the old page
      # redirects there, and its form's PATCH still saves.
      resource :hint, only: [ :show, :update ], controller: "hints"
    end
    # Reports and suggestions are one inbox of tickets. Review mode is the
    # inbox's suggestions one at a time. The old addresses lead there: the
    # reviews page, and the reports list with whatever filter it was given.
    get "inbox", to: "inbox#index", as: :inbox
    get "inbox/review", to: "reviews#show", as: :inbox_review
    get "reviews", to: redirect("/overseer/inbox/review"), as: :reviews
    resources :question_reports, only: [ :index, :show ] do
      member do
        post :comment
        post :transition
        post :withdraw
        post :accept
        post :decline
      end
    end
    resources :users, only: [ :index, :show, :destroy ] do
      member do
        # The confirmation screen for deleting, which says who goes with them.
        get :delete
        post :password_reset
        post :verification
      end
      # Taking one child off a parent's account (the parent_links row).
      delete "children/:child_id", to: "users#unlink", as: :child
    end
    resource :stats, only: [ :show ]
    get "stats/:date", to: "stats#day", as: :stats_day
    resources :topics, only: [ :index, :new, :create, :edit, :update, :destroy ] do
      post :merge, on: :member
    end

    root to: "dashboard#show", as: :root
  end

  get "up" => "health#show", as: :rails_health_check

  # The installable-app half: app/views/pwa/. The worker must be served from the
  # root so its scope covers the whole site.
  get "manifest.webmanifest", to: "rails/pwa#manifest", as: :pwa_manifest, format: false, defaults: { format: :json }
  get "service-worker.js", to: "rails/pwa#service_worker", as: :pwa_service_worker, format: false, defaults: { format: :js }

  # The public, crawlable half of the app. Latin slugs because a path is read by
  # a parent as well as a crawler, and Cyrillic percent-encodes to noise.
  get "matematika", to: "curriculum#index", as: :curriculum
  get "matematika/programa", to: "curriculum#coverage", as: :curriculum_coverage
  get "matematika/tema/:slug", to: "curriculum#topic", as: :curriculum_topic
  # „Обяснено просто": one idea per page, with something to play with.
  get "matematika/obyasneno", to: "explainers#index", as: :explainers
  get "matematika/obyasneno/:slug", to: "explainers#show", as: :explainer
  # The formula sheets (Formulas): all of them, or one grade's or one exam's.
  get "matematika/formuli", to: "formulas#index", as: :formulas
  get "matematika/formuli/:view", to: "formulas#show", as: :formula_sheet,
      constraints: { view: /\d{1,2}-klas|nvo-\d{1,2}-klas|matura/ }
  # A calculator for one figure or solid (Calculators): the slugs a formula
  # may name, each a page once its file exists.
  get "matematika/formuli/:slug", to: "calculators#show", as: :calculator,
      constraints: { slug: Regexp.union(Formulas::CALCULATORS) }
  # The multiplication table: the table, its rows, and a quick check.
  get "matematika/tablitsa-za-umnozhenie", to: "times_tables#show", as: :times_table
  get "matematika/:grade", to: "curriculum#grade", as: :curriculum_grade,
      constraints: { grade: /\d{1,2}-klas/ }
  # A grade's test: ten problems, marked on the server, nothing stored.
  get "matematika/:grade/test", to: "grade_tests#show", as: :grade_test, constraints: { grade: /\d{1,2}-klas/ }
  post "matematika/:grade/test", to: "grade_tests#create", constraints: { grade: /\d{1,2}-klas/ }
  # A worksheet to print, of a grade or of one topic in it (WorksheetsController).
  get "matematika/:grade/raboten-list", to: "worksheets#show", as: :curriculum_grade_worksheet,
      constraints: { grade: /\d{1,2}-klas/ }
  get "matematika/:grade/:slug/raboten-list", to: "worksheets#show", as: :curriculum_grade_topic_worksheet,
      constraints: { grade: /\d{1,2}-klas/ }
  # One topic in one grade — „текстови задачи за 2 клас" is its own search.
  get "matematika/:grade/:slug", to: "curriculum#grade_topic", as: :curriculum_grade_topic,
      constraints: { grade: /\d{1,2}-klas/ }

  # The competition and exam calendar. Two prefixes over one controller because
  # they are two queries: „състезания по математика" and „матура по математика"
  # are typed by different parents in different months.
  get "sastezaniya", to: "competition_pages#index", as: :competition_calendar
  get "sastezaniya/:slug", to: "competition_pages#show", as: :competition_page
  get "izpiti", to: "competition_pages#exams", as: :exams
  get "izpiti/:slug", to: "competition_pages#show", as: :exam_page

  # „Опитай без профил": a few real problems before the sign-up (Trial).
  get "opitay", to: "trials#index", as: :trial
  # :deck is a grade, a topic or a competition (Trial::Deck).
  scope "opitay/:deck", constraints: { deck: /[a-z0-9-]+/ } do
    get "/", to: "trials#start", as: :trial_deck
    get "rezultat", to: "trials#result", as: :trial_result
    get ":position", to: "trials#show", as: :trial_question, constraints: { position: /\d+/ }
    post ":position", to: "trials#answer", constraints: { position: /\d+/ }
  end

  # Generated rather than kept in public/, so neither can go stale behind a
  # topic that was added after them.
  get "robots.txt", to: "sitemaps#robots", format: false
  get "sitemap.xml", to: "sitemaps#sitemap", format: false

  # What the landing page used to say at length: how it works, for a parent.
  get "za-roditeli", to: "static_pages#parents", as: :for_parents

  root "static_pages#landingpage"
end
