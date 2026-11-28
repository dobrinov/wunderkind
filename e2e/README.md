# Browser tests

RSpec covers what the server decides. These cover what the browser does with
it: Turbo navigations, Stimulus controllers, the duel screen that only moves
because a poll came back, a `<dialog>` that needs `showModal`, and a red frame
drawn over five different layouts. Nine specs, under thirty seconds.

```bash
yarn e2e:prepare     # once: create the e2e database and load the schema
yarn e2e             # run the suite
yarn e2e --headed    # watch it
yarn e2e --ui        # pick through it
```

`yarn e2e` boots its own Rails server on port 3101 against its own database
(`wunderkind_e2e`, via `DATABASE_URL`) and reseeds the fixture before every
run, so a run never touches development data and never fights the server you
have open. A failure leaves a screenshot, an accessibility snapshot and a trace
under `tmp/e2e/` — `yarn playwright show-trace tmp/e2e/<test>/trace.zip`.

## The fixture

`lib/tasks/e2e.rake` builds it: one topic, sixty published problems and an
account per journey. **One account per journey** is the rule that matters — the
home-page hero reads „Започни" the first time today and „Още една" after, so two
specs sharing a student is how the second one starts finding a page the first
one already changed.

| account | for |
| --- | --- |
| `student@e2e.test` | practice with `feedback_after_answer` off, and backing out of a duel lobby |
| `feedback@e2e.test` | the feedback card (`feedback_after_answer` on, the default) |
| `skip@e2e.test` | „не съм го учил" (feedback off, so a skip moves straight on) |
| `wrong@e2e.test` | /review — has one wrong answer, filed through AnswerSubmission |
| `duel-a@`, `duel-b@e2e.test` | the two sides of a duel |
| `rematch-a@`, `rematch-b@e2e.test` | strangers who have just finished a duel: both press „Реванш“ |
| `parent@e2e.test` | goals and rewards, manages Ния |
| `focus-parent@e2e.test` | „Какво упражнява": sets a focus for Мира and switches in to see it |
| `assign-parent@e2e.test` | „Задачи от теб": gives Рада an exercise, switches in and opens it from „Днес" |
| `celebrate-parent@e2e.test` | a goal already won for Лора: switches in and sees the celebration once |
| `admin@e2e.test` | impersonation |
| `behind@e2e.test` | the „Какво е новото" dialog |
| `feedback-ipad@`, `scratch-ipad@`, `suggest-ipad@e2e.test` | the `ipad` project (WebKit, iPad Pro 11 with touch): scratch paper drawn with a finger, editor keys tapped, the landscape layout |
| `newbie@e2e.test` | a just-placed student: the first-run tour, and a menu without „Двубой" (every other account is toured, introduced and has `show_all_features`) |
| `widget-<key>@`, `widget-<key>-wrong@`, `widget-<key>-phone@e2e.test` | `widgets.spec.mjs`: one of the seven "showing the working" widgets answered right, answered wrong, and tapped at phone width |
| `widget-equal_parts-<segments\|angles>-<svg\|chips\|extra\|fewer\|phone>@e2e.test` | `widgets.spec.mjs`: `equal_parts` in each mode — right by the figure, right by the buttons, one part too many, one too few, and the given-part / phone-width checks |

Password for all of them: `e2epassword`.

## Writing one

`support/helpers.mjs` has `signIn`, `startPractice` and `answerQuestion`.
`answerQuestion` waits for the answer's POST response and nothing more, which
is deliberate: with `feedback_after_answer` on the URL does not change (the
same question's page re-renders with the feedback card), and with sound on the
form posts by fetch and navigates from JavaScript only after the cue has
finished. The POST response is the one signal that means the same thing in all
four combinations. Everything after it is a question of what the screen says,
which Playwright's retrying expects already handle — so assert on the screen,
never `goto` into a race.

## What this deliberately does not cover

* **MathLive.** The fixture is all multiple choice. An exact-value answer is
  typed into a custom element with its own keyboard handling, and a suite meant
  to run after every change has to be boring. `answerQuestion` still handles
  typed and MathLive inputs, so a fixture that grows one later will not break
  the specs — but nothing asserts on it today.
* **The first twelve widgets.** Each has its own pointer handling and is demoed
  at `/design-system`. The seven added after them (`column_arithmetic`,
  `balance_scale`, `geoboard`, `unit_circle`, `find_mistake`, `number_hops`,
  `inequality_line`) *are* covered, in `widgets.spec.mjs`: each is answered
  right and wrong through its own controls, an unfinished answer is shown to
  be refused as blank, and the dense ones are tapped at phone width. Their
  questions are seeded `private_library` rather than published, so no other
  spec can be dealt one — see `seed_widgets` in `lib/tasks/e2e.rake`.
* **Sound.** The cue is synthesised in an AudioContext; a browser test can
  confirm the fetch path ran, not that anything was audible.
