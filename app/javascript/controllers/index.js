import { Application } from "@hotwired/stimulus"
import { registerLazy } from "../lib/lazy_controllers"

import FlashController from "./flash_controller"
import FilePickerController from "./file_picker_controller"
import MenuController from "./menu_controller"
import AnswerFormController from "./answer_form_controller"
import ScrollShadowsController from "./scroll_shadows_controller"
import QuestionFormController from "./question_form_controller"
import PlainEditorController from "./plain_editor_controller"
import NumberPadController from "./number_pad_controller"
import CountdownController from "./countdown_controller"
import ReadAloudController from "./read_aloud_controller"
import NumberLineController from "./widgets/number_line_controller"
import OrderingController from "./widgets/ordering_controller"
import FractionBarsController from "./widgets/fraction_bars_controller"
import MultiSelectController from "./widgets/multi_select_controller"
import PictureChoiceController from "./widgets/picture_choice_controller"
import PictureLineController from "./widgets/picture_line_controller"
import BlanksController from "./widgets/blanks_controller"
import GridFillController from "./widgets/grid_fill_controller"
import OperationChainController from "./widgets/operation_chain_controller"
import BoxDiagramController from "./widgets/box_diagram_controller"
import GridShadeController from "./widgets/grid_shade_controller"
import CoordinatePlotController from "./widgets/coordinate_plot_controller"
import CategorizeController from "./widgets/categorize_controller"
import MatcherController from "./widgets/matcher_controller"
import AngleDialController from "./widgets/angle_dial_controller"
import ClockHandsController from "./widgets/clock_hands_controller"
import ColumnArithmeticController from "./widgets/column_arithmetic_controller"
import BalanceScaleController from "./widgets/balance_scale_controller"
import GeoboardController from "./widgets/geoboard_controller"
import UnitCircleController from "./widgets/unit_circle_controller"
import FindMistakeController from "./widgets/find_mistake_controller"
import NumberHopsController from "./widgets/number_hops_controller"
import InequalityLineController from "./widgets/inequality_line_controller"
import EqualPartsController from "./widgets/equal_parts_controller"
import HintsController from "./hints_controller"
import TourController from "./tour_controller"
import ScratchpadController from "./scratchpad_controller"
import ChallengeController from "./challenge_controller"
import CoinsController from "./coins_controller"
import InstallController from "./install_controller"
import PushController from "./push_controller"
import DisclosureController from "./disclosure_controller"
import RevealController from "./reveal_controller"
import SoundToggleController from "./sound_toggle_controller"
import SoundDemoController from "./sound_demo_controller"
import ChangelogController from "./changelog_controller"
import PollController from "./poll_controller"
import FocusFormController from "./focus_form_controller"
import InboxController from "./inbox_controller"
import ReviewKeysController from "./review_keys_controller"
import SettingsSwitchesController from "./settings_switches_controller"
import CelebrationController from "./celebration_controller"
import GoalFormController from "./goal_form_controller"
import SampleChoiceController from "./sample_choice_controller"
import PastPapersController from "./past_papers_controller"
import DialogController from "./dialog_controller"
import CellPadController from "./cell_pad_controller"
import DeviceInfoController from "./device_info_controller"

const application = Application.start()
application.register("flash", FlashController)
application.register("dialog", DialogController)
application.register("cell-pad", CellPadController)
application.register("device-info", DeviceInfoController)
application.register("file-picker", FilePickerController)
application.register("menu", MenuController)
application.register("answer-form", AnswerFormController)
application.register("scroll-shadows", ScrollShadowsController)
application.register("question-form", QuestionFormController)
application.register("plain-editor", PlainEditorController)
application.register("number-pad", NumberPadController)
application.register("countdown", CountdownController)
application.register("read-aloud", ReadAloudController)
application.register("widget-number-line", NumberLineController)
application.register("widget-ordering", OrderingController)
application.register("widget-fraction-bars", FractionBarsController)
application.register("widget-multi-select", MultiSelectController)
application.register("widget-picture-choice", PictureChoiceController)
application.register("picture-line", PictureLineController)
application.register("widget-blanks", BlanksController)
application.register("widget-grid-fill", GridFillController)
application.register("widget-operation-chain", OperationChainController)
application.register("widget-box-diagram", BoxDiagramController)
application.register("widget-grid-shade", GridShadeController)
application.register("widget-coordinate-plot", CoordinatePlotController)
application.register("widget-categorize", CategorizeController)
application.register("widget-matcher", MatcherController)
application.register("widget-angle-dial", AngleDialController)
application.register("widget-clock-hands", ClockHandsController)
application.register("widget-column-arithmetic", ColumnArithmeticController)
application.register("widget-balance-scale", BalanceScaleController)
application.register("widget-geoboard", GeoboardController)
application.register("widget-unit-circle", UnitCircleController)
application.register("widget-find-mistake", FindMistakeController)
application.register("widget-number-hops", NumberHopsController)
application.register("widget-inequality-line", InequalityLineController)
application.register("widget-equal-parts", EqualPartsController)
application.register("hints", HintsController)
application.register("challenge", ChallengeController)
application.register("coins", CoinsController)
application.register("install", InstallController)
application.register("push", PushController)
application.register("disclosure", DisclosureController)
application.register("reveal", RevealController)
application.register("sound-toggle", SoundToggleController)
application.register("sound-demo", SoundDemoController)
application.register("changelog", ChangelogController)
// The „Ново за теб" sheet is the same kind of dialog: shown once, and every way
// out of it is the form that records it was seen.
application.register("introduction", ChangelogController)
application.register("tour", TourController)
application.register("scratchpad", ScratchpadController)
application.register("poll", PollController)
application.register("focus-form", FocusFormController)
application.register("inbox", InboxController)
application.register("review-keys", ReviewKeysController)
application.register("settings-switches", SettingsSwitchesController)
application.register("celebration", CelebrationController)
application.register("goal-form", GoalFormController)
application.register("sample-choice", SampleChoiceController)
application.register("past-papers", PastPapersController)

// KaTeX is most of the bundle's weight, and most pages
// use none of it: each of these is fetched the first time a page has an
// element that asks for it, and connects once it arrives.
// The „Обяснено просто" playgrounds are here for the same reason: each is
// used on one public article and nowhere else.
registerLazy(application, {
  "math": () => import("./math_controller"),
  // The admin's topic pages, which no student ever opens.
  "topic-tree": () => import("./topic_tree_controller"),
  "topic-form": () => import("./topic_form_controller"),
  // The public content pages' own controls (formula sheets, printing): a
  // signed-in student never loads them.
  "list-filter": () => import("./list_filter_controller"),
  "grade-picker": () => import("./grade_picker_controller"),
  "site-nav": () => import("./site_nav_controller"),
  "print": () => import("./print_controller"),
  "calculator": () => import("./calculator_controller"),
  "test-progress": () => import("./test_progress_controller"),
  "times-table": () => import("./times_table_controller"),
  "times-drill": () => import("./times_drill_controller"),
  "explainer-prime-dots": () => import("./explainers/prime_dots_controller"),
  "explainer-sieve": () => import("./explainers/sieve_controller"),
  "explainer-pizza": () => import("./explainers/pizza_controller"),
  "explainer-equal-fractions": () => import("./explainers/equal_fractions_controller"),
  "explainer-shape-builder": () => import("./explainers/shape_builder_controller"),
  "explainer-fence": () => import("./explainers/fence_controller"),
  "explainer-wheel": () => import("./explainers/wheel_controller"),
  "explainer-circle-slices": () => import("./explainers/circle_slices_controller"),
  "explainer-pythagoras-squares": () => import("./explainers/pythagoras_squares_controller"),
  "explainer-right-angle-test": () => import("./explainers/right_angle_test_controller"),
  "explainer-parabola": () => import("./explainers/parabola_controller"),
  "explainer-vector-sum": () => import("./explainers/vector_sum_controller"),
  "explainer-balance": () => import("./explainers/balance_controller"),
  "explainer-place-shift": () => import("./explainers/place_shift_controller"),
  "explainer-square-of-sum": () => import("./explainers/square_of_sum_controller"),
  "explainer-percent-grid": () => import("./explainers/percent_grid_controller"),
  "explainer-number-line-jump": () => import("./explainers/number_line_jump_controller"),
  "explainer-dot-array": () => import("./explainers/dot_array_controller"),
  "explainer-bracket-order": () => import("./explainers/bracket_order_controller"),
  "explainer-place-value-blocks": () => import("./explainers/place_value_blocks_controller"),
  "explainer-bar-model": () => import("./explainers/bar_model_controller"),
  "explainer-divisibility-check": () => import("./explainers/divisibility_check_controller"),
  "explainer-common-multiples": () => import("./explainers/common_multiples_controller"),
  "explainer-remainder-groups": () => import("./explainers/remainder_groups_controller"),
  "explainer-logic-grid": () => import("./explainers/logic_grid_controller"),
  "explainer-arrangements": () => import("./explainers/arrangements_controller"),
  "explainer-angle-turn": () => import("./explainers/angle_turn_controller"),
  "explainer-congruence-build": () => import("./explainers/congruence_build_controller"),
  "explainer-scale-factor": () => import("./explainers/scale_factor_controller"),
  "explainer-cube-fill": () => import("./explainers/cube_fill_controller"),
  "explainer-prism-net": () => import("./explainers/prism_net_controller"),
  "explainer-cone-in-cylinder": () => import("./explainers/cone_in_cylinder_controller"),
  "explainer-two-travellers": () => import("./explainers/two_travellers_controller"),
  "explainer-two-taps": () => import("./explainers/two_taps_controller"),
  "explainer-power-growth": () => import("./explainers/power_growth_controller"),
  "explainer-two-lines": () => import("./explainers/two_lines_controller"),
  "explainer-inequality-axis": () => import("./explainers/inequality_axis_controller"),
  "explainer-line-graph": () => import("./explainers/line_graph_controller"),
  "explainer-vertex-form": () => import("./explainers/vertex_form_controller"),
  "explainer-paper-folding": () => import("./explainers/paper_folding_controller"),
  "explainer-log-steps": () => import("./explainers/log_steps_controller"),
  "explainer-tangent-slide": () => import("./explainers/tangent_slide_controller"),
  "explainer-solve-triangle": () => import("./explainers/solve_triangle_controller"),
  "explainer-staircase-sum": () => import("./explainers/staircase_sum_controller"),
  "explainer-bouncing-ball": () => import("./explainers/bouncing_ball_controller"),
  "explainer-dice-rolls": () => import("./explainers/dice_rolls_controller"),
  "explainer-data-points": () => import("./explainers/data_points_controller"),
  "explainer-unit-triangle": () => import("./explainers/unit_triangle_controller"),
  "explainer-tree-height": () => import("./explainers/tree_height_controller"),
  // The admin question browser and editor: one page each, behind a login no
  // student has.
  "question-browser": () => import("./question_browser_controller"),
  "unsaved-changes": () => import("./unsaved_changes_controller")
})
