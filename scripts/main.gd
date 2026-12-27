extends Control

# 인벤토리 정리 화면이 완전히 닫혔을 때 발생
signal inventory_arrange_closed(closing_mode)

# onready 변수 모음
@onready var background = $Background
@onready var footstep_sound = $FootstepSound
@onready var fade = $Fade
@onready var bag_button = $BagButton
@onready var atmosphere_fade = $AtmosphereFade
@onready var arrow_up = $ArrowUp
@onready var arrow_down = $ArrowDown
@onready var arrow_left = $ArrowLeft
@onready var arrow_right = $ArrowRight
@onready var locked_sound = $LockedSound
@onready var choice_box = $DialogueBox/ChoiceBox
@onready var choice_labels = [
	$DialogueBox/ChoiceBox/Choice1,
	$DialogueBox/ChoiceBox/Choice2,
	$DialogueBox/ChoiceBox/Choice3,
	$DialogueBox/ChoiceBox/Choice4
]
@onready var choice_sound = $ChoiceSound
@onready var unlocked_sound = $UnLockedSound
@onready var move_arrows = {
	"up": arrow_up,
	"down": arrow_down,
	"left": arrow_left,
	"right": arrow_right
}
@onready var interaction_buttons = $InteractionButtons
@onready var inventory_ui = $InventoryUI
@onready var bag_open_sound = $BagOpenSound
@onready var inventory_slots = $InventoryUI/InventorySlots
@onready var selected_item_image = $InventoryUI/SelectedItemImage
@onready var selected_item_description = $InventoryUI/SelectedItemDescription
@onready var item_sound = $ItemSound
@onready var slot_highlight = $InventoryUI/SlotHighlight
@onready var inventory_context_menu = $InventoryUI/InventoryContextMenu
@onready var use_button = $InventoryUI/InventoryContextMenu/MenuTexts/UseButton
@onready var equip_button = $InventoryUI/InventoryContextMenu/MenuTexts/EquipButton
@onready var drop_button = $InventoryUI/InventoryContextMenu/MenuTexts/DropButton
@onready var rotate_button = $InventoryUI/InventoryContextMenu/MenuTexts/RotateButton
@onready var equipped_weapon_text = $InventoryUI/EquippedWeaponText
@onready var healing_sound = $HealingSound
@onready var player_hp_text = $InventoryUI/PlayerHpText
@onready var equip_sound = $EquipSound
@onready var save_ui_open_sound = $SaveUiOpenSound
@onready var save_ui_close_sound = $SaveUiCloseSound
@onready var save_complete_sound = $SaveCompleteSound
@onready var speaker_portrait = $DialogueBox/SpeakerPortrait
@onready var speaker_name = $DialogueBox/SpeakerName
@onready var story_standing = $StoryStanding
@onready var bgm_player = $BGMPlayer
@onready var encounter_danger_overlay = $EncounterDangerOverlay
@onready var encounter_heartbeat_sound = $EncounterHeartbeatSound
@onready var inventory_arrange_ui = $InventoryArrangeUI
@onready var arrange_background = $InventoryArrangeUI/ArrangeBackground
@onready var arrange_left_items = $InventoryArrangeUI/ArrangeLeftItems
@onready var arrange_right_items = $InventoryArrangeUI/ArrangeRightItems
@onready var dialogue_box = $DialogueBox
@onready var arrange_discard_notice_label = $InventoryArrangeUI/ArrangeDiscardNoticeLabel
@onready var arrange_selected_item_image = $InventoryArrangeUI/ArrangeSelectedItemImage
@onready var arrange_selected_item_text = $InventoryArrangeUI/ArrangeSelectedItemText
@onready var arrange_slot_highlight_container = $InventoryArrangeUI/ArrangeSlotHighlightContainer
@onready var arrange_selected_focus_container = $InventoryArrangeUI/ArrangeSelectedFocusContainer
@onready var inventory_portrait = get_node_or_null("InventoryUI/InventoryPortrait")
@onready var result_sound = $ResultSound
@onready var dialogue_type_sound = $ChoiceSound

# 왼쪽 창고 / 상점 목록 페이지 이동 버튼
@onready var arrange_left_page_prev_button = $InventoryArrangeUI/ArrangeLeftPagePrevButton
@onready var arrange_left_page_next_button = $InventoryArrangeUI/ArrangeLeftPageNextButton

@onready var battle_loading_label = $BattleLoadingLabel

@onready var inventory_background = $InventoryUI/InventoryBackground

# ============================================================
# 인벤토리 / 상점 / 창고 UI 리소스
# ============================================================

@export_group("상점 / 창고 UI 배경")

@export var shop_background_4x4: Texture2D = preload("res://imgs/ui/상점_4x4_1920x1080.png")
@export var shop_background_4x5: Texture2D = preload("res://imgs/ui/상점_4x5_1920x1080.png")

@export var storage_background_4x4: Texture2D = preload("res://imgs/ui/창고_4x4_1920x1080.png")
@export var storage_background_4x5: Texture2D = preload("res://imgs/ui/창고_4x5_1920x1080.png")

# 일반 인벤토리 배경
const INVENTORY_BACKGROUND_4X4 = preload("res://imgs/ui/인벤토리_4x4_1920x1080.png")
const INVENTORY_BACKGROUND_4X5 = preload("res://imgs/ui/인벤토리_4x5_1920x1080.png")

# 전리품 정리 화면 배경
const ARRANGE_LOOT_BACKGROUND_4X4 = preload("res://imgs/ui/인벤토리_정리_4x4_1920x1080.png")
const ARRANGE_LOOT_BACKGROUND_4X5 = preload("res://imgs/ui/인벤토리_정리_4x5_1920x1080.png")

# 가방 버튼 이미지
const BAG_BUTTON_TEXTURE = preload("res://imgs/ui/bag200x300.png")
const BAG_BIG_BUTTON_TEXTURE = preload("res://imgs/ui/bag_big200x300.png")

# 가방 업그레이드 설정
const BAG_UPGRADE_ITEM_ID = "bag_big"
const BAG_UPGRADE_FLAG = "bag_big_upgraded"
const INVENTORY_DEFAULT_ROWS = 4
const INVENTORY_UPGRADED_ROWS = 5

# 가방 구매 전용 암전 오버레이 (연출 중 입력 차단에도 사용)
var bag_upgrade_fade: ColorRect = null

# 일반 변수 모음
var arrow_time = 0.0

# 창고 / 상점 페이지 화살표 애니메이션용
var arrange_page_arrow_time = 0.0
var arrange_page_arrow_base_positions = {}

var is_moving = false
var current_room = "classroom_01"
var current_difficulty = "normal"
var rooms = {}

# 방 이름 표시 UI
var room_name_panel = null
var room_name_label = null

# 현재 재생 중인 방 이름 Tween
var room_name_tween = null

# 이전 연출이 늦게 끝나 새 연출을 숨기는 문제 방지용 번호
var room_name_show_serial = 0

var is_choosing = false
var choice_index = 0
var current_choices = []
var is_interacting = false

# 빠른 연타로 오래된 상호작용 버튼이 다시 실행되는 것을 막기 위한 실행 번호
var interaction_run_serial = 0
var active_interaction_id = ""

var is_dialogue_showing = false
var dialogue_finished = false
var is_typing = false
var typing_finished = false

# 대사 함수가 동시에 두 개 이상 실행되지 않도록 직렬화할 때 사용
var dialogue_run_serial = 0
var inventory = []
var flags = {}
var arrow_base_positions = {}
var is_inventory_open = false
var items = {}
var reward_pools = {}
var rare_item_flash_active = false
var shops = {}
# 기존 인벤토리 변수
var inventory_slot_size = 150
var inventory_slot_gap = 5
var inventory_cols = 4
var inventory_rows = 4
var selected_inventory_item = null
var dragged_item = null
var dragged_item_button = null
var dragged_item_original_position = Vector2.ZERO
var is_dragging_item = false
# 일반 가방 연속 교환: 실제 인벤토리는 마지막 배치 전까지 변경하지 않는다.
var inventory_exchange_items = []
var inventory_exchange_original = []
var inventory_exchange_refs = []
var held_inventory_index = -1
var held_inventory_icon: TextureButton = null
var pressed_item = null
var pressed_item_button = null
var pressed_mouse_position = Vector2.ZERO
# 동일한 소지품을 실제로 두 번 클릭한 경우에만 장착/해제한다.
var last_weapon_click_item = null
var last_weapon_click_source = ""
var weapon_double_click_pending = false
var context_menu_item = null
var equipped_weapon = null
var player_hp = 100
var player_max_hp = 100
var characters = {}
var story_events = {}
var is_story_playing = false

# ============================================================
# 스토리 고속 진행
# ============================================================

# Ctrl을 누르고 있는 동안 스토리를 고속 진행 중인지 여부
var is_story_fast_forwarding = false

# 스토리 고속 진행 배속
const STORY_FAST_FORWARD_SCALE := 8.0

var enemies = {}
var battle_scene = null
var is_battle_starting = false
var pause_ui_scene = null
var is_game_paused = false

# ============================================================
# 게임 진행 통계
# ============================================================

# 현재 플레이의 누적 플레이 시간(초)
var total_play_time_seconds = 0.0

# 현재 플레이에서 처치한 적의 총 수
var defeated_enemy_count = 0

# 실제 게임 플레이 시간이 시작된 상태인지 여부
# 데이터 로딩 시간 등은 플레이 시간에 포함하지 않기 위해 사용한다.
var is_play_time_tracking = false

# Pause UI ESC 입력이 같은 프레임에 다시 열리는 것을 막는 잠금
var pause_input_locked = false

# 메인 메뉴로 나가는 중인지 확인
var is_quitting_to_title = false

var current_bgm_base_volume_db = -5.0
# 스토리 연출용 단일색 화면 오버레이
var story_color_overlay = null
# 스토리 카메라 연출 트윈
var story_camera_tween = null

# 스토리 스탠딩 CG 여러 명 표시용 변수
# key: character_id, value: TextureRect
var active_story_standings = {}

# key: position_name(left/center/right), value: character_id
var active_story_standing_positions = {}

# 방 대기 화면 미세 이동 변수
var room_idle_motion_enabled = false
var room_idle_motion_time = 0.0
var room_idle_motion_base_position = Vector2.ZERO
var room_idle_motion_scale = 1.0
var room_idle_motion_amplitude_x = 0.0
var room_idle_motion_amplitude_y = 0.0
var room_idle_motion_speed = 0.3

# 방 분위기 오버레이 변수
var room_ambient_overlay = null
var room_ambient_overlay_frames = []
var room_ambient_overlay_frame_index = 0
var room_ambient_overlay_frame_timer = 0.0
var room_ambient_overlay_fps = 6.0

# 방 분위기 루프 사운드 변수
var room_ambient_sound_player = null
var current_room_ambient_sound_path = ""

var projectiles = {}
var encounters = {}
var encounter_events = {}
var encounter_overlay_tween = null
# 도주 후 여유 시간 변수
var random_encounter_cooldown_steps = 0
# 가방에 넣지 못한 임시 획득 아이템 목록
var pending_loot = []
# 인벤토리 정리 화면 관련 변수
var is_inventory_arrange_open = false
var inventory_arrange_mode = ""
var arrange_left_inventory = []

# 인벤토리 정리 화면 모드 상수
const ARRANGE_MODE_LOOT = "loot"
const ARRANGE_MODE_OFFERING = "shadow_offering"
const SHADOW_CURRENCY = "wolf_blood_feather"
const OFFERING_VALUES = {"consumable": 1, "weapon": 5, "relic": 10}
var last_offering_amount = 0
# 공물로 받은 검우만 누적한다. 계약 선물과 상점 지출은 제외한다.
var shadow_affinity = 0
const ARRANGE_MODE_STORAGE = "storage"
const ARRANGE_MODE_SHOP = "shop"

# 왼쪽 3x6 목록 페이지 상태
# 창고와 상점은 왼쪽 목록이 18칸을 넘을 수 있으므로 별도 페이지를 사용한다.
var arrange_left_page = 0
var arrange_left_page_count = 1

# 기존 전리품 정리 화면에서 사용하던 배경을 기억해둔다.
# 상점/창고를 닫거나 전리품 화면을 열 때 원래 배경으로 되돌리기 위해 필요하다.
var arrange_loot_background_texture: Texture2D = null

# 창고 데이터
# 예: { "school_storage_01": [아이템 목록] }
var storage_inventories = {}
var current_storage_id = ""
# -1은 무제한, 양수는 창고의 최대 페이지 수
var current_storage_max_pages = -1

# 까마귀 원격 수납: 해금 플래그 및 개발자가 지정한 목적지
const REMOTE_STORAGE_UNLOCK_FLAG = "open_remote_storage_system"
const REMOTE_STORAGE_ID = "albus_room_01_box_01"

# 상점 구매 상태
# 예: 품절된 1회 구매 상품의 남은 재고 등을 저장한다.
var shop_states = {}
var current_shop_id = ""

# 인벤토리 정리 UI 좌표 설정
var arrange_left_grid_position = Vector2(63, 60)
var arrange_right_grid_position = Vector2(1200, 190)
var arrange_slot_size = 150
var arrange_left_cols = 3
var arrange_left_rows = 6
var arrange_right_cols = 4
var arrange_right_rows = 4
var arrange_slot_gap = 5
# 인벤토리 정리 화면 드래그 변수
var arrange_pressed_item = null
var arrange_pressed_button = null
var arrange_pressed_source = ""
var arrange_pressed_mouse_position = Vector2.ZERO
var arrange_dragged_item = null
var arrange_dragged_button = null
var arrange_dragged_source = ""
var arrange_dragged_original_slot = -1
var arrange_dragged_original_global_position = Vector2.ZERO
var is_arrange_dragging_item = false
# 정리 화면 선택 포커스 변수
var selected_arrange_item = null
var selected_arrange_source = ""
# 정리 화면 전용 원격 수납 메뉴 (기존 일반 가방 메뉴와 분리)
var arrange_remote_storage_button: Button = null
var arrange_remote_storage_item = null
var arrange_remote_storage_source = ""

# 정리 화면 연속 교환: 실제 좌우 목록은 마지막 배치까지 변경하지 않는다.
var arrange_exchange_left_items = []
var arrange_exchange_right_items = []
var arrange_exchange_records = []
var arrange_exchange_left_refs = []
var arrange_exchange_right_refs = []
var arrange_exchange_mode = ""
var arrange_exchange_storage_id = ""
var arrange_exchange_shop_id = ""
var arrange_exchange_page = -1
var arrange_exchange_max_pages = -1
var held_arrange_item = null
var held_arrange_icon: TextureButton = null
var equipped_weapon_text_scroll = null
var selected_item_description_scroll = null
var arrange_selected_item_text_scroll = null
# 상점 구매 실패 안내 (설명창과 독립된 Label)
var shop_purchase_message_label: Label = null
var shop_purchase_message_tween: Tween = null

# 스토리 이벤트가 중간에 전투 시작 등으로 현재 events 루프를 멈춰야 하는지 여부
var story_event_should_stop = false

# 현재 room 조건 스토리 체인을 검사 중인지 여부
var is_checking_room_story_chain = false

# 현재 방에서 이미 시작한 enter story 기록 (세이브하지 않는 런타임 상태)
# 실제 방이 바뀌면 apply_room_change()에서 초기화한다.
var room_enter_story_checked: Dictionary = {}

# 문서 이미지 팝업 UI
var document_popup_layer = null
var document_popup_dim = null
var document_popup_image = null
var is_document_popup_open = false

# 입력 프롬프트 UI
var input_prompt_layer = null
var input_prompt_panel = null
var input_prompt_message_label = null
var input_prompt_line_edit = null
var input_prompt_help_label = null

var is_input_prompt_open = false
var input_prompt_allow_letters = true
var input_prompt_allow_numbers = true
var input_prompt_max_length = 0
var is_filtering_input_prompt_text = false

# 현재 전투가 어떤 방식으로 시작되었는지 기록하는 정보
# 일반 전투 / 스토리 전투 / 패배 이벤트 분기 등에 사용
var current_battle_context = {}

# 마우스 포인터 이미지 캐시
var mouse_cursor_textures = {}

# 현재 적용 중인 마우스 포인터 타입
var current_mouse_cursor_type = ""

# ============================================================
# 방 이름 표시 연출 설정
# ============================================================

# 방 이름에 사용할 폰트
const ROOM_NAME_FONT_PATH = "res://fonts/SB 어그로 L.ttf"

# 방 이름 연출 시간
const ROOM_NAME_FADE_IN_TIME = 0.25
const ROOM_NAME_HOLD_TIME = 1.60
const ROOM_NAME_FADE_OUT_TIME = 0.40

# 디버그 관련 상수 변수 모음
# false
# true
# consumable_test
# my_test
# combined_candle_students_phase_01
# candle_student
const DEBUG_ADD_START_ITEMS = false
const DEBUG_OPEN_PENDING_LOOT_TEST = false
const DEBUG_OPEN_SHOP_TEST = false
const DEBUG_START_BATTLE_TEST = false
const DEBUG_TEST_BATTLE_ENEMY_ID = "ghost"
const DEBUG_BATTLE_START_DELAY = 1.0
const DEBUG_START_ITEM_PRESET = "rare_consumable_test"
# 이벤트 json 연결 부분 <-- 검색용

# 랜덤 인카운터 발생 시 콘솔에 선택된 적 / 확률 정보 출력
const DEBUG_PRINT_RANDOM_ENCOUNTER_INFO = true

# 즉시 저장 디버그 키 (F8은 Godot 실행 중지 단축키)
const DEBUG_QUICK_SAVE_KEY = KEY_K

# 시작 흐름 완료 여부 / 전투 종료 후처리 중 중복 저장 차단
var debug_quick_save_ready = false
var battle_result_processing_count = 0

# 상호작용 클릭 영역 디버그 변수
var click_rect_debug_enabled = false
var click_rect_debug_dragging = false
var click_rect_debug_start_pos = Vector2.ZERO
var click_rect_debug_preview = null

# 현재 재생 중인 ID 기반 스토리 사운드
#
# key   : sound 이벤트의 id
# value : 생성된 AudioStreamPlayer
var active_story_sounds = {}

# 현재 BGMPlayer에 들어 있는 실제 BGM 경로
var current_bgm_path = ""

# 현재 화면에 표시할 첫 번째 선택지 인덱스
var choice_scroll_start = 0

# 상수 변수 모음
const MSG_NO_FORWARD = "더 이상 앞으로 갈 수 없다..."
const MSG_NO_BACK = "더 이상 뒤로 갈 수 없다..."
const MSG_NO_LEFT = "그쪽으로는 갈 수 없다..."
const MSG_NO_RIGHT = "그쪽으로는 갈 수 없다..."
const MSG_DOOR_LOCKED = "갈 수 없다..."
const MSG_DOOR_UNLOCK = "길이 열렸다."
const MSG_ITEM_GAINED_SUFFIX = "을 얻었다."
const BATTLE_SCENE_PATH = "res://scenes/battle_scene.tscn"
const GAME_OVER_SCENE_PATH = "res://scenes/game_over_scene.tscn"
const PAUSE_UI_SCENE_PATH = "res://scenes/pause_ui_scene.tscn"
const MAIN_MENU_SCENE_PATH = "res://scenes/main_menu_scene.tscn"
const ENDING_CREDITS_SCENE_PATH = "res://scenes/ending_credits_scene.tscn"
const STAT_GOOD_COLOR = "#55ff77"
const STAT_BAD_COLOR = "#ff5555"
const STAT_INFO_COLOR = "#88ccff"
# 게임 처음 시작 스토리 이벤트 # prologue_part_01
const PROLOGUE_STORY_EVENT_ID = "prologue_part_01"
# 만능 열쇠
const DEFAULT_MASTER_KEY_ID = "master_key"
# 마우스 포인터
const CURSOR_BASIC_PATH = "res://imgs/ui/cursors/basic_point.png"
const CURSOR_HOLD_PATH = "res://imgs/ui/cursors/hold_point.png"
const CURSOR_INTERACT_PATH = "res://imgs/ui/cursors/interact_point.png"
const CURSOR_MOVE_PATH = "res://imgs/ui/cursors/move_point.png"

const MOUSE_CURSOR_BASIC = "basic"
const MOUSE_CURSOR_HOLD = "hold"
const MOUSE_CURSOR_INTERACT = "interact"
const MOUSE_CURSOR_MOVE = "move"

# 이동 화살표 마우스 판정 기본값
# 실제 arrow_forward.png 기준 크기
const MOVE_ARROW_HITBOX_FALLBACK_SIZE = Vector2(100, 74)

# 너무 딱 맞으면 불편하니 약간 여유
const MOVE_ARROW_HITBOX_PADDING = 8

# 상점 구매 성공 효과음
const SHOP_PURCHASE_SOUND_PATH = "res://sounds/coin.mp3"

const SHOP_PURCHASE_FAIL_SOUND_PATH = "res://sounds/fail.mp3"
const SHOP_PURCHASE_MESSAGE_HOLD_TIME = 2.5
const SHOP_PURCHASE_MESSAGE_FADE_TIME = 0.4
const SHOP_PURCHASE_MESSAGE_POSITION = Vector2(590, 420)
const SHOP_PURCHASE_MESSAGE_SIZE = Vector2(500, 90)

# 탐색 화면 기본 BGM
const DEFAULT_ROOM_BGM_PATH = "res://sounds/school.mp3"
const DEFAULT_ROOM_BGM_VOLUME_DB = -5.0

# 랜덤 인카운터 선택지에서 도주 선택지가 등장할 기본 확률
# encounter_events.json의 각 테이블에 escape_choice_chance를 넣으면 개별 조정 가능
const RANDOM_ENCOUNTER_ESCAPE_CHOICE_CHANCE = 40.0

# 인카운터 도주 또는 전투 종료 뒤 보장되는 안전 이동 횟수
const RANDOM_ENCOUNTER_COOLDOWN_STEPS = 2

# 한 화면에 표시할 선택지 수
const CHOICE_VISIBLE_COUNT = 4

# 기본 분위기: 검은색 60%
const DEFAULT_ATMOSPHERE_COLOR = Color(0.0, 0.0, 0.0, 0.6)

# ============================================================
# 게임 시작 관련 함수 모음
# ============================================================

# 새 게임용 게임 진행 통계 초기화 함수
func reset_game_statistics():
	total_play_time_seconds = 0.0
	defeated_enemy_count = 0

	print("게임 진행 통계 초기화")

# 현재 스토리 고속 진행을 사용할 수 있는 상태인지 확인
func can_story_fast_forward() -> bool:
	# 스토리 이벤트 중이 아니면 사용하지 않는다.
	if not is_story_playing:
		return false

	# 선택지에서는 자동 진행 금지
	if is_choosing:
		return false

	# 전투가 시작되었으면 사용 금지
	if battle_scene != null:
		return false

	# 숫자/문자 입력창에서는 사용 금지
	if is_input_prompt_open:
		return false

	# 문서 팝업에서는 사용 금지
	if is_document_popup_open:
		return false

	# 인벤토리 관련 UI에서는 사용 금지
	if is_inventory_open:
		return false

	if is_inventory_arrange_open:
		return false

	# Pause 중에는 사용 금지
	if is_game_paused:
		return false

	return true
# Ctrl 홀드 상태에 따라 스토리 고속 진행을 시작/종료한다.
func update_story_fast_forward() -> void:
	var should_fast_forward = (
		can_story_fast_forward()
		and Input.is_key_pressed(KEY_CTRL)
	)

	# 상태가 바뀌지 않았다면 아무것도 하지 않는다.
	if should_fast_forward == is_story_fast_forwarding:
		return

	is_story_fast_forwarding = should_fast_forward

	if is_story_fast_forwarding:
		TimeController.set_time_scale_factor(STORY_FAST_FORWARD_SCALE)
	else:
		TimeController.reset_time_scale()

# 프레임 마다 실행 함수
func _process(delta):
	# 실제 게임 플레이 중일 때만 플레이 시간을 누적한다.
	# Pause 상태에서는 SceneTree 자체가 paused 상태가 되므로
	# 이 함수도 멈춰 Pause 시간은 자동으로 제외된다.
	if is_play_time_tracking:
		total_play_time_seconds += delta

	# 연속 교환은 일반 가방 입력보다 우선 처리한다.
	if held_inventory_index >= 0:
		if (not is_inventory_open or not inventory_ui.is_visible_in_tree()
			or is_inventory_arrange_open or is_game_paused or battle_scene != null
			or is_story_playing or bag_upgrade_fade != null):
			cancel_inventory_exchange()
			return
		if Input.is_action_just_pressed("esc") or Input.is_action_just_pressed("ui_cancel"):
			cancel_inventory_exchange()
			return
		update_held_inventory_icon_position()
		update_slot_highlight()
		return

	# 정리 화면 연속 교환은 페이지/ESC/일반 드래그보다 먼저 처리한다.
	if held_arrange_item != null:
		if not is_arrange_exchange_context_valid():
			cancel_arrange_exchange()
			return
		if Input.is_action_just_pressed("esc") or Input.is_action_just_pressed("ui_cancel"):
			cancel_arrange_exchange()
			return
		update_held_arrange_icon_position()
		update_arrange_drag_slot_highlight()
		return

	# 가방 구매 암전 중에는 키보드/드래그 등의 일반 조작 차단
	if bag_upgrade_fade != null:
		return
		
	update_room_idle_motion(delta)
	update_room_ambient_overlay_animation(delta)
	update_mouse_cursor()
	update_arrange_page_arrow_animation(delta)
	
	update_pause_input_lock()
	
	# Ctrl 홀드 스토리 고속 진행 상태 갱신
	update_story_fast_forward()

	# ESC / ui_cancel은 선택지, 대사, 스토리 차단보다 먼저 검사한다.
	# Pause UI를 ESC로 닫은 직후 같은 입력으로 다시 열리는 것은 pause_input_locked로 방지한다.
	if is_pause_input_just_pressed() and not pause_input_locked:
		if can_open_pause_ui():
			open_pause_ui()
			return

	# 입력 우선순위:
	# 1. 선택지 조작
	# 2. 대사 넘기기
	# 3. 스토리 이벤트 중 일반 조작 차단
	# 4. 인벤토리 오픈시 상호작용 차단
	# 5. 이동/상호작용 차단
	# 6. 일반 이동 입력
	
	# 선택지 중이면 선택지만 처리하고 종료
	if is_choosing:
		if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("move_back"):
			choice_index += 1
			if choice_index >= current_choices.size():
				choice_index = 0
			update_choice_ui()
			choice_sound.play()
	
		if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("move_forward"):
			choice_index -= 1
			if choice_index < 0:
				choice_index = current_choices.size() - 1
			update_choice_ui()
			choice_sound.play()

		if Input.is_action_just_pressed("ui_accept"):
			choice_sound.play()
			is_choosing = false

		return
		
	# 대사 타이핑중이면 빠르게 넘기기 및 종료
	if is_dialogue_showing:
		# --------------------------------------------------------
		# Ctrl 스토리 고속 진행
		# --------------------------------------------------------
		# Ctrl을 누르고 있는 동안 기존 Enter/Space 연타를
		# 자동으로 수행하는 것과 같은 방식으로 대사를 진행한다.
		if is_story_fast_forwarding:
			if is_typing:
				# 현재 문장의 타이핑을 즉시 끝낸다.
				typing_finished = true
			else:
				# 이미 문장이 전부 표시되었다면 다음 대사로 넘어간다.
				dialogue_finished = true

			return

		# --------------------------------------------------------
		# 기존 수동 대사 진행
		# --------------------------------------------------------
		if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("mouse_left"):
			if is_typing:
				typing_finished = true
			else:
				dialogue_finished = true

		return
		
	# 전투 씬이 떠 있으면 main.gd의 탐색 입력은 전부 막는다.
	# 전투 중 방향키 입력이 뒤쪽 방 이동/막힌 길 대사로 처리되는 문제 방지.
	if battle_scene != null:
		return	
	
	# 스토리 이벤트 중이면 일반 조작 차단
	if is_story_playing:
		return
		
	# 인벤토리 정리 화면이 열려 있으면 정리 화면 입력만 처리
	if is_inventory_arrange_open:
		# 창고 / 상점에서 방향키 좌우 또는 A/D로 페이지 이동
		if handle_arrange_page_keyboard_input():
			return

		if not is_arrange_dragging_item:
			if arrange_pressed_item != null and arrange_pressed_button != null:
				var distance = get_global_mouse_position().distance_to(
					arrange_pressed_mouse_position
				)

				if distance > 12:
					start_arrange_drag_item(
						arrange_pressed_item,
						arrange_pressed_button,
						arrange_pressed_source
					)

		if is_arrange_dragging_item and arrange_dragged_button != null:
			arrange_dragged_button.global_position = (
				get_global_mouse_position()
				- Vector2.ONE * arrange_slot_size / 2.0
			)

			update_arrange_drag_slot_highlight()

		if Input.is_action_just_pressed("esc"):
			close_inventory_arrange()

		return

	# 인벤토리가 열려 있으면 게임 이동/상호작용 입력을 막음
	if is_inventory_open:
		# 클릭 후 일정 거리 이상 움직이면 드래그 시작
		if not is_dragging_item:
			if pressed_item != null and pressed_item_button != null:

				var distance = get_global_mouse_position().distance_to(
					pressed_mouse_position
				)

				# 12픽셀 이상 움직이면 드래그 시작
				if distance > 12:
					start_drag_item(pressed_item, pressed_item_button)
		if is_dragging_item and dragged_item_button != null:
			dragged_item_button.global_position = get_global_mouse_position() - Vector2.ONE * inventory_slot_size / 2.0
			update_slot_highlight()

		if Input.is_action_just_pressed("esc"):
			close_inventory()

		return
		
	# 이동 중이면 아무 입력도 받지 않음
	if is_moving:
		return

	# 대사/상호작용 중이면 맵 이동 금지
	if is_interacting:
		return
		
	# 이동 화살표 마우스 클릭 처리
	var clicked_move_arrow = await handle_move_arrow_mouse_click()

	if clicked_move_arrow:
		return

	# 여기부터 일반 맵 이동 입력
	if Input.is_action_just_pressed("move_forward"):
		await try_move_to_exit("up")

	if Input.is_action_just_pressed("move_back"):
		await try_move_to_exit("down")

	if Input.is_action_just_pressed("move_left"):
		await try_move_to_exit("left")

	if Input.is_action_just_pressed("move_right"):
		await try_move_to_exit("right")

	# 화살표 애니메이션
	arrow_time += delta

	for dir in move_arrows.keys():
		var arrow = move_arrows[dir]

		if not arrow.visible:
			continue

		if not arrow_base_positions.has(dir):
			continue

		var base_pos = arrow_base_positions[dir]
		var offset = sin(arrow_time * 2.0) * 6

		if dir == "up":
			arrow.position = base_pos + Vector2(0, offset)

		elif dir == "down":
			arrow.position = base_pos + Vector2(0, -offset)

		elif dir == "left":
			arrow.position = base_pos + Vector2(offset, 0)

		elif dir == "right":
			arrow.position = base_pos + Vector2(-offset, 0)
# 게임 시작 시 UI의 기본 표시 상태를 초기화하는 함수
func setup_initial_ui_state():
	inventory_ui.visible = false
	inventory_arrange_ui.visible = false

	background.scale = Vector2(1, 1)
	
	story_standing.visible = false
	story_standing.texture = null
	story_standing.mouse_filter = Control.MOUSE_FILTER_IGNORE

	encounter_danger_overlay.color = Color(1, 0, 0, 0)
	# start_random_encounter_effect()에서 다시 visible = true를 해주기 때문에 문제 없음
	encounter_danger_overlay.visible = false
	encounter_danger_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	arrange_discard_notice_label.visible = false
	
	# 창고 / 상점을 열기 전에는 페이지 버튼을 숨긴다.
	arrange_left_page_prev_button.visible = false
	arrange_left_page_next_button.visible = false

	arrange_selected_item_image.texture = null
	arrange_selected_item_image.visible = false

	if arrange_selected_item_text is RichTextLabel:
		arrange_selected_item_text.clear()
	else:
		arrange_selected_item_text.text = ""

	arrange_selected_item_text.visible = false
# 게임 시작 시 UI 레이어 순서를 초기화하는 함수
func setup_initial_z_index():
	atmosphere_fade.z_index = 1

	arrow_down.z_index = 2
	arrow_up.z_index = 2
	arrow_left.z_index = 2
	arrow_right.z_index = 2
	bag_button.z_index = 2

	story_standing.z_index = 5
	arrange_slot_highlight_container.z_index = 5

	# 인벤토리 정리 아이템 아이콘 레이어
	arrange_left_items.z_index = 10
	arrange_right_items.z_index = 10

	arrange_selected_focus_container.z_index = 20
	dialogue_box.z_index = 20

	inventory_ui.z_index = 30
	inventory_arrange_ui.z_index = 31

	inventory_context_menu.z_index = 100
	inventory_context_menu.mouse_filter = Control.MOUSE_FILTER_STOP

	encounter_danger_overlay.z_index = 4095

	# Fade는 최상단
	fade.z_index = 4096

# ============================================================
# 방 이름 표시 연출
# ============================================================

# 방 데이터에서 표시할 이름 가져오기 함수
func get_room_display_name(room):
	if room == null:
		return ""

	if typeof(room) != TYPE_DICTIONARY:
		return ""

	var display_name = str(
		room.get(
			"display_name",
			""
		)
	).strip_edges()

	return display_name
# 현재 방 이름 연출을 실행할 수 있는 상태인지 확인
func can_show_room_name():
	if not is_inside_tree():
		return false

	if room_name_panel == null:
		return false

	if room_name_label == null:
		return false

	# 스토리 진행 중에는 표시하지 않음
	if is_story_playing:
		return false

	# 전투 중에는 표시하지 않음
	if battle_scene != null:
		return false

	# 인벤토리나 정리 화면 위에는 표시하지 않음
	if is_inventory_open:
		return false

	return true
# 화면 중앙에 방 이름을 잠시 표시하는 함수
func show_room_name(room):
	if not can_show_room_name():
		return false

	if room == null:
		return false

	if typeof(room) != TYPE_DICTIONARY:
		return false

	var display_name = get_room_display_name(room)

	# display_name이 없는 방은 표시하지 않음
	if display_name == "":
		return false

	# JSON에서 개별적으로 비활성화할 수도 있음
	if not bool(room.get("show_display_name", true)):
		return false

	# 이전 Tween이 남아 있다면 중단
	if room_name_tween != null:
		if room_name_tween.is_valid():
			room_name_tween.kill()

	room_name_show_serial += 1
	var current_serial = room_name_show_serial

	room_name_label.text = display_name

	room_name_panel.visible = true
	room_name_panel.modulate.a = 0.0

	room_name_tween = create_tween()

	# 나타남
	room_name_tween.tween_property(
		room_name_panel,
		"modulate:a",
		1.0,
		ROOM_NAME_FADE_IN_TIME
	)

	# 잠시 유지
	room_name_tween.tween_interval(
		ROOM_NAME_HOLD_TIME
	)

	# 사라짐
	room_name_tween.tween_property(
		room_name_panel,
		"modulate:a",
		0.0,
		ROOM_NAME_FADE_OUT_TIME
	)

	await room_name_tween.finished

	# 연출 도중 다른 방 이름 표시가 시작되었다면
	# 이전 연출이 새 패널을 숨기지 않게 한다.
	if current_serial != room_name_show_serial:
		return true

	if room_name_panel != null:
		if is_instance_valid(room_name_panel):
			room_name_panel.visible = false

	return true
# 현재 방 이름 연출 즉시 종료
func hide_room_name_immediately():
	room_name_show_serial += 1

	if room_name_tween != null:
		if room_name_tween.is_valid():
			room_name_tween.kill()

	room_name_tween = null

	if room_name_panel == null:
		return

	if not is_instance_valid(room_name_panel):
		return

	room_name_panel.modulate.a = 0.0
	room_name_panel.visible = false

# 방 이름 표시 UI 생성 함수
func setup_room_name_ui():
	# 중복 생성 방지
	if room_name_panel != null:
		if is_instance_valid(room_name_panel):
			return

	# 검은색 배경
	room_name_panel = ColorRect.new()
	room_name_panel.name = "RoomNamePanel"

	# 화면 중앙 기준 배치
	room_name_panel.set_anchors_preset(
		Control.PRESET_CENTER
	)

	# 1920×1080 기준
	room_name_panel.offset_left = -380.0
	room_name_panel.offset_top = -160.0
	room_name_panel.offset_right = 380.0
	room_name_panel.offset_bottom = -50.0

	# 약간 투명한 검은 배경
	room_name_panel.color = Color(
		0.0,
		0.0,
		0.0,
		0.45
	)

	# 마우스 입력을 막지 않음
	room_name_panel.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	# 일반 탐색 UI보다는 위,
	# 화면 전체 Fade보다는 아래
	room_name_panel.z_index = 1000

	# 처음에는 숨김
	room_name_panel.visible = false
	room_name_panel.modulate.a = 0.0

	add_child(room_name_panel)

	# 흰색 방 이름 라벨
	room_name_label = Label.new()
	room_name_label.name = "RoomNameLabel"

	room_name_label.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	room_name_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	room_name_label.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)

	room_name_label.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	room_name_label.add_theme_font_size_override(
		"font_size",
		38
	)

	# 폰트 파일이 존재할 때만 적용
	if ResourceLoader.exists(ROOM_NAME_FONT_PATH):
		var room_name_font = load(
			ROOM_NAME_FONT_PATH
		)

		if room_name_font != null:
			room_name_label.add_theme_font_override(
				"font",
				room_name_font
			)
	else:
		push_warning(
			"방 이름 폰트 파일 없음: "
			+ ROOM_NAME_FONT_PATH
		)

	room_name_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	room_name_panel.add_child(room_name_label)
# 게임 시작 시 UI 보조 기능과 버튼 연결을 초기화하는 함수pp
func setup_initial_ui_helpers():
	setup_equipped_weapon_text_scroll()
	setup_selected_item_description_scrolls()
	setup_shop_purchase_message_label()
	
	# 방 이름 표시 UI 생성
	setup_room_name_ui()

	# 스토리 연출용 단일색 화면 오버레이 생성
	setup_story_color_overlay()

	# 방 분위기 오버레이 생성
	setup_room_ambient_overlay()
	
	# 방 분위기 루프 사운드 플레이어 생성
	setup_room_ambient_sound_player()

	encounter_heartbeat_sound.stop()

	connect_inventory_context_menu_buttons()
	
	# 창고 / 상점 왼쪽 목록 페이지 버튼 연결
	connect_arrange_left_page_buttons()
	
	# 페이지 버튼 원래 위치 기록 및 애니메이션 초기화
	setup_arrange_page_arrow_animation()

	# 버튼이 키보드 포커스를 가져가지 않게 설정
	# Space를 눌렀을 때 버튼이 다시 눌리는 문제 방지
	bag_button.focus_mode = Control.FOCUS_NONE
# 처음에 한번 실행 함수
func _ready():
	# 시작 시 기본 탐색 BGM 실행
	play_bgm(
		DEFAULT_ROOM_BGM_PATH,
		DEFAULT_ROOM_BGM_VOLUME_DB,
		true
	)

	# 게임 시작 시 UI의 기본 표시 상태를 초기화하는 함수
	setup_initial_ui_state()
	
	# 기존 전리품 정리 화면 배경 보관
	arrange_loot_background_texture = arrange_background.texture
	
	# 기본 가방 상태 적용
	apply_bag_upgrade_state()

	# 게임 시작 시 UI 레이어 순서를 초기화하는 함수
	setup_initial_z_index()

	# 게임 시작 시 UI 보조 기능과 버튼 연결을 초기화하는 함수
	setup_initial_ui_helpers()

	# 마우스 포인터 초기화
	setup_mouse_cursors()

	# 이동 화살표 마우스 클릭 연결
	#setup_move_arrow_mouse_input()

	# 효과음 기본 볼륨 저장 및 현재 SFX 설정 적용
	register_sfx_base_volumes()
	apply_sfx_volume_to_all()
	
	# 게임 시작 데이터 로드
	if not load_startup_game_data():
		return

	# GameSession에 저장된 시작 모드에 따라 새 게임/이어하기 분기
	await start_game_from_session()

	# 새 게임/이어하기의 초기 처리까지 끝나야 즉시 저장을 허용한다.
	debug_quick_save_ready = is_play_time_tracking
# GameSession 정보에 따라 새 게임 또는 이어하기를 시작하는 함수
func start_game_from_session():
	# 메인 메뉴에서 선택한 난이도를 main.gd에도 저장한다.
	current_difficulty = GameSession.difficulty

	print("게임 시작 모드: " + str(GameSession.start_mode))
	print("현재 난이도: " + GameSession.get_difficulty_name())

	# 이어하기 모드라면 저장 파일을 불러온다.
	if GameSession.start_mode == GameSession.START_MODE_LOAD:
		await start_loaded_game_from_session()
		return

	# 그 외에는 새 게임으로 시작한다.
	await start_new_game_from_session()
# 새 게임 시작 시 프롤로그 스토리 이벤트를 실행하는 함수
func run_new_game_prologue():
	# prologue 이벤트가 없으면 조용히 넘어간다.
	if not story_events.has(PROLOGUE_STORY_EVENT_ID):
		push_warning("프롤로그 스토리 이벤트가 없음: " + PROLOGUE_STORY_EVENT_ID)
		return

	print("프롤로그 실행 시작")

	await run_story_event(PROLOGUE_STORY_EVENT_ID)

	print("프롤로그 실행 종료")
# 새 게임 시작 함수
func start_new_game_from_session():
	# 새 게임이므로 이전 진행 통계를 초기화한다.
	reset_game_statistics()

	# 실제 게임 플레이 시간 측정을 시작한다.
	# 프롤로그도 플레이 시간에 포함한다.
	is_play_time_tracking = true

	# 새 게임일 때는 GameSession의 난이도를 현재 난이도로 사용한다.
	current_difficulty = GameSession.difficulty

	print("새 게임 시작")
	print("난이도: " + GameSession.get_difficulty_name())

	# 디버그 아이템 테스트
	# 개발 중에는 기존 테스트 흐름을 유지한다.
	await add_debug_start_items()

	# 방 갱신 함수 호출
	# 프롤로그가 끝난 뒤 show_game_ui()에서 update_room()을 다시 호출하므로,
	# 먼저 현재 방을 세팅해둔다.
	update_room()

	# 새 게임 시작 시 프롤로그 실행
	await run_new_game_prologue()

	# 디버그 방 갱신 전 개발 테스트 흐름, 아이템 정리 화면 테스트
	# 프롤로그 테스트 중에는 DEBUG_OPEN_PENDING_LOOT_TEST가 true이면
	# 프롤로그 이후 인벤토리 정리 화면이 열릴 수 있다.
	await run_debug_before_room_update_flow()

	# 디버그 방 갱신 후 개발 테스트 흐름, 적 배틀 테스트
	await run_debug_after_room_update_flow()
# 이어하기 시작 함수
func start_loaded_game_from_session():
	var slot_index = GameSession.save_slot_index

	print("이어하기 시작")
	print("세이브 슬롯: " + str(slot_index))

	var success = await load_game(slot_index)

	if not success:
		push_error("이어하기 실패. 저장 파일을 불러올 수 없음.")
		return

	# 세이브 데이터 불러오기가 완료된 시점부터
	# 다시 실제 플레이 시간을 누적한다.
	is_play_time_tracking = true

	print("이어하기 완료")
	
	# 이어하기에서도 개발 테스트 흐름을 실행하고 싶을 때 사용
	await add_debug_start_items()
	await run_debug_before_room_update_flow()
	await run_debug_after_room_update_flow()
# 게임 시작에 필요한 데이터 로드 함수
func load_startup_game_data():
	var load_steps = [
		{
			"loader": Callable(self, "load_rooms"),
			"error": "방 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_items"),
			"error": "아이템 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_reward_pools"),
			"error": "보상 풀 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_shops"),
			"error": "상점 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_characters"),
			"error": "캐릭터 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_story_events"),
			"error": "스토리 이벤트 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_enemies"),
			"error": "적 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_projectiles"),
			"error": "투사체 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_encounters"),
			"error": "인카운터 데이터 로드 실패로 게임 초기화 중단"
		},
		{
			"loader": Callable(self, "load_encounter_events"),
			"error": "인카운터 이벤트 데이터 로드 실패로 게임 초기화 중단"
		}
	]

	for step in load_steps:
		var loader = step["loader"]
		var success = loader.call()

		if success != true:
			push_error(step["error"])
			return false

	return true

# ============================================================
# 전투 관련 함수 모음
# ============================================================

# enemy_id 기준으로 적 데이터 가져오기 함수
func get_enemy_data_by_id(enemy_id, show_error = true):
	if enemy_id == "":
		if show_error:
			push_error("적 ID가 비어있음")
		return {}

	if not enemies.has(enemy_id):
		if show_error:
			push_error("존재하지 않는 적: " + str(enemy_id))
		return {}

	var enemy_data = enemies[enemy_id]

	if typeof(enemy_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("적 데이터가 Dictionary가 아님: " + str(enemy_id))
		return {}

	return enemy_data
# 전투 시작 함수
func start_battle(enemy_id, first_turn = "", battle_context = {}):
	# 전투가 이미 시작 중이거나 전투 씬이 존재하면 중복 실행 방지
	if is_battle_starting:
		return

	if battle_scene != null:
		return
		
	var enemy_data = get_enemy_data_by_id(enemy_id)

	if enemy_data.is_empty():
		return

	var skip_flag = enemy_data.get("skip_if_flag", "")

	if skip_flag != "" and has_flag(skip_flag):
		print("이미 처치한 적이라 전투 스킵: " + enemy_id)
		return
	
	# 여기부터 실제 전투 진입 시작
	is_battle_starting = true
	
	# 이번 전투의 시작 정보를 저장한다.
	# 일반 전투라면 빈 Dictionary가 들어오고,
	# 스토리 전투라면 lose_story 같은 정보가 들어온다.
	current_battle_context = battle_context.duplicate(true)
	
	hide_room_name_immediately()
		
	stop_room_idle_motion(true)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()
	
	is_story_playing = true
	hide_game_ui()
	
	# --------------------------------------------------------
	# 전투 로딩 화면
	# --------------------------------------------------------

	# 먼저 화면을 완전히 검게 만든다.
	await show_battle_loading_screen()
	
	# 전투 진입 시 모든 스탠딩 이미지 제거
	await hide_all_story_standings()
	
	# 스토리에서 검은 화면 등을 사용했더라도
	# 전투 씬으로 넘어갈 때는 자동으로 투명하게 초기화한다.
	reset_story_color_overlay_for_battle()

	# 탐색 BGM 종료
	if bgm_player.playing:
		bgm_player.stop()

	# --------------------------------------------------------
	# 여기부터 무거운 전투 초기화
	# 유저에게는 NOW LOADING... 화면이 보이는 상태
	# --------------------------------------------------------

	var battle_scene_resource = load(BATTLE_SCENE_PATH)
	
	if battle_scene_resource == null:
		push_error("전투 씬 로드 실패: " + BATTLE_SCENE_PATH)

		await hide_battle_loading_screen()

		is_battle_starting = false
		is_story_playing = false
		return
	
	battle_scene = battle_scene_resource.instantiate()

	add_child(battle_scene)
	
	battle_scene.battle_finished.connect(end_battle)
	
	var effective_stats = get_player_effective_stats()
	var battle_player_max_hp = int(effective_stats.get("max_hp", player_max_hp))
	var battle_player_hp = min(player_hp, battle_player_max_hp)

	# 전투신으로 넘겨줄 로드한 데이터들 모음
	var battle_data = {
		"enemy_id": enemy_id,
		"enemy_data": enemy_data,
		"enemies": enemies,
		"player_hp": battle_player_hp,
		"player_max_hp": battle_player_max_hp,
		"player_effective_stats": effective_stats,
		"player_portraits": get_character_portrait_data_by_id("protagonist"),
		"items": items,
		"equipped_weapon": equipped_weapon,
		"inventory": inventory,
		"duplicate_item_gain_checker": Callable(self, "should_block_duplicate_item_gain"),
		"projectiles": projectiles,
		"flags": flags,
		"first_turn": first_turn,

		# 현재 선택된 난이도를 전투 씬으로 전달
		"battle_difficulty": current_difficulty
	}
	
	# 이 부분에서 실제로 탄막/이미지/풀 등이 준비된다.
	#
	# setup_battle() 내부에서 첫 await에 도달하기 전까지
	# 무거운 초기화가 동기적으로 실행된다.
	battle_scene.setup_battle(battle_data)
	
	# setup_battle의 초기 준비가 끝났으므로
	# 전투 화면 공개
	await hide_battle_loading_screen()

	is_battle_starting = false
# 전투 종료 함수
func end_battle(result_data):
	# 연속 전투의 후처리가 겹쳐도 모든 보상/스토리 처리가 끝날 때까지 저장 차단.
	battle_result_processing_count += 1
	await process_battle_result(result_data)
	battle_result_processing_count -= 1
# 기존 전투 종료 처리 함수
func process_battle_result(result_data):
	var result_type = str(result_data.get("result", ""))

	# 전투 종료 시 이동/상호작용 잠금이 남지 않게 정리
	is_moving = false
	is_interacting = false

	# 전투 중 영약으로 증가한 기본 최대 체력만 영구 반영한다.
	# 전투 스냅샷의 성물/주물 보정치나 임시 버프는 전달하지 않는다.
	var permanent_gain = maxi(0, int(result_data.get("permanent_max_hp_gain", 0)))
	player_max_hp += permanent_gain
	player_hp = result_data.get("player_hp", player_hp)
	if permanent_gain > 0:
		clamp_player_hp_to_current_max()

	print("전투 종료 결과: " + result_type)

	# 게임오버 결과인 경우
	if result_type == "game_over":
		# 특정 스토리 전투는 패배해도 게임오버가 아니라
		# 지정된 패배 스토리 이벤트로 이어진다.
		if should_handle_story_battle_lose_event():
			await handle_story_battle_lose_result(result_data)
		else:
			await handle_battle_game_over_result(result_data)

		return
	
	# 실제 전투에서 최종 승리했을 때만 적 처치 수를 1 증가시킨다.
	# 적 도주, 플레이어 도주, 패배, 보스 페이즈 전환은 포함되지 않는다.
	if result_type == "win":
		defeated_enemy_count += 1
		print("누적 적 처치 수: " + str(defeated_enemy_count))

	# 승리/도주 직후 다음 방에서 바로 다시 랜덤 인카운터가
	# 발생하지 않도록 안전 이동 횟수를 부여한다.
	if result_type == "win" or result_type == "escaped":
		set_random_encounter_cooldown(
			RANDOM_ENCOUNTER_COOLDOWN_STEPS
		)

	# 승리 보상 플래그 적용
	for flag_id in result_data.get("reward_flags", []):
		set_flag(flag_id)

	var battle_rewards = result_data.get("rewards", [])

	# 일회성 보상 플래그 적용
	for reward in battle_rewards:
		if reward.has("once_flag"):
			set_flag(reward["once_flag"])

	# 전투 씬 제거
	if battle_scene != null:
		battle_scene.queue_free()
		battle_scene = null

	# 인게임 화면 복귀
	is_story_playing = false
	await show_game_ui()

	# ============================================================
	# 전투 보상 처리
	# ============================================================

	# 먼저 보상 아이템을 실제 가방에 넣는다.
	#
	# 가방에 들어가는 아이템은 즉시 inventory에 추가되고,
	# 공간 부족으로 들어가지 못한 아이템은 pending_loot에 저장된다.
	#
	# 여기서는 아직 인벤토리 정리 화면을 열지 않는다.
	await give_items_with_pending_loot(battle_rewards)

	# 일반 전투 종료 후 컨텍스트 초기화
	clear_current_battle_context()

	# ============================================================
	# 전투 후 스토리 처리
	# ============================================================

	# 전투 승리 후 reward_flags 등으로 조건이 열린
	# 현재 방의 후속 스토리를 먼저 전부 실행한다.
	if result_type == "win":
		await check_room_enter_story()

	# 후속 스토리 도중 또 다른 전투가 시작된 경우에는
	# 인벤토리 정리 화면을 전투 위에 띄우면 안 된다.
	#
	# pending_loot는 그대로 남아 있으므로
	# 새 전투까지 끝난 뒤 다시 처리할 수 있다.
	if battle_scene != null:
		return

	# ============================================================
	# 전투 후 전리품 정리
	# ============================================================

	# 모든 후속 스토리가 끝난 뒤에야
	# 공간 부족으로 받지 못했던 전리품 정리 화면을 연다.
	#
	# 함수 내부에서 inventory_arrange_closed를 기다리므로
	# 플레이어가 정리 화면을 닫을 때까지 여기서 대기한다.
	await open_inventory_arrange_if_pending_loot(ARRANGE_MODE_LOOT)
# 전투 게임오버 결과 처리 함수
@warning_ignore("unused_parameter")
func handle_battle_game_over_result(result_data):
	# 전투 씬 제거
	if battle_scene != null:
		battle_scene.queue_free()
		battle_scene = null

	# 하드코어 모드라면 사망 즉시 세이브 파일 삭제
	if current_difficulty == GameSession.DIFFICULTY_HARDCORE:
		print("하드코어 사망: 세이브 파일 삭제 시도")
		GameSession.delete_save_file(1)

	# 게임오버 화면으로 이동하기 전 상태 정리
	is_story_playing = false

	# 메인 씬의 BGM이 다시 재생되지 않도록 정지
	if bgm_player.playing:
		bgm_player.stop()

	clear_current_battle_context()
	
	# 게임오버 씬으로 이동
	get_tree().change_scene_to_file(GAME_OVER_SCENE_PATH)
# 현재 전투 컨텍스트 초기화 함수
func clear_current_battle_context():
	current_battle_context.clear()
# 스토리 전투 컨텍스트 생성 함수
func make_story_battle_context(event):
	return {
		"is_story_battle": true,

		# true면 기존처럼 패배 시 게임오버.
		# false면 게임오버 대신 lose_story 실행.
		"game_over_on_lose": bool(event.get("game_over_on_lose", true)),

		# 패배 후 실행할 스토리 이벤트 ID
		"lose_story": str(event.get("lose_story", "")),

		# 패배 후 플레이어 체력 보정값
		"defeat_player_hp": int(event.get("defeat_player_hp", 1)),

		# 패배 시 설정할 선택 플래그
		"lose_flag": str(event.get("lose_flag", ""))
	}
# 현재 전투가 패배 이벤트 처리 대상인지 확인하는 함수
func should_handle_story_battle_lose_event():
	if current_battle_context.is_empty():
		return false

	if not bool(current_battle_context.get("is_story_battle", false)):
		return false

	# game_over_on_lose가 false인 스토리 전투만 게임오버를 우회한다.
	if bool(current_battle_context.get("game_over_on_lose", true)):
		return false

	return true
# 스토리 전투 패배 이벤트 처리 함수
func handle_story_battle_lose_result(result_data):
	# 전투 종료 시 체력 반영
	player_hp = int(result_data.get("player_hp", player_hp))

	var lose_story_id = str(current_battle_context.get("lose_story", ""))
	var lose_flag = str(current_battle_context.get("lose_flag", ""))
	var defeat_player_hp = int(current_battle_context.get("defeat_player_hp", 1))

	# 패배 이벤트 후 바로 죽은 상태가 되지 않도록 체력 보정
	player_hp = max(defeat_player_hp, 1)
	clamp_player_hp_to_current_max()
	update_player_status_ui()

	if lose_flag != "":
		set_flag(lose_flag)

	# 전투 씬 제거
	if battle_scene != null:
		battle_scene.queue_free()
		battle_scene = null

	# 전투 컨텍스트 초기화
	clear_current_battle_context()

	# run_story_event()는 is_story_playing이 true면 실행되지 않으므로,
	# 패배 후 스토리 이벤트를 시작하기 전에 false로 풀어준다.
	is_story_playing = false

	# 패배 후 스토리 이벤트가 있으면 실행
	if lose_story_id != "":
		await run_story_event(lose_story_id)
		return

	# lose_story가 없으면 일반 탐색으로 복귀
	await show_game_ui()
# 전투 진입 로딩 화면 표시
func show_battle_loading_screen():
	# Fade를 항상 사용할 수 있게 표시
	fade.visible = true

	# 암전이 완료되기 전에는 로딩 문구 숨김
	battle_loading_label.visible = false

	var tween = create_tween()

	tween.tween_property(
		fade,
		"color:a",
		1.0,
		0.25
	)

	await tween.finished

	# 완전히 검어진 뒤 로딩 표시
	battle_loading_label.visible = true

	# 매우 중요:
	# 로딩 문구가 실제 화면에 한 프레임 그려질 시간을 준다.
	await get_tree().process_frame
# 전투 진입 로딩 화면 종료
func hide_battle_loading_screen():
	battle_loading_label.visible = false

	var tween = create_tween()

	tween.tween_property(
		fade,
		"color:a",
		0.0,
		0.35
	)

	await tween.finished

	fade.color.a = 0.0

# =================================s===========================
# 디버그 관련 함수 모음
# ============================================================

# 개발 테스트용 시작 아이템 추가 함수
func add_debug_start_items():
	if not OS.is_debug_build():
		return

	if not DEBUG_ADD_START_ITEMS:
		return

	var debug_item_ids = get_debug_start_item_ids()

	for item_id in debug_item_ids:
		if get_item_data_by_id(item_id).is_empty():
			push_warning("테스트 시작 아이템이 items.json에 없음: " + str(item_id))
			continue

		await add_item(item_id)
# 방 갱신 전에 실행할 개발 테스트 흐름
func run_debug_before_room_update_flow():
	if not OS.is_debug_build():
		return

	# 전리품 정리 화면 테스트
	if DEBUG_OPEN_PENDING_LOOT_TEST:
		open_inventory_arrange(
			ARRANGE_MODE_LOOT,
			[
				{
					"id": "beverage_a",
					"count": 3
				},
				{
					"id": "tranquilizer_a",
					"count": 2
				},
				{
					"id": "concentrated_heal",
					"count": 1
				},
				{
					"id": "mysterious_elixir",
					"count": 1
				},
				{
					"id": "special_tranquilizer",
					"count": 2
				},
				{
					"id": "mysterious_stimulant",
					"count": 2
				},
				{
					"id": "steroid_syringe",
					"count": 2
				},
				{
					"id": "black_feather",
					"count": 2
				},
				{
					"id": "broken_hourglass",
					"count": 2
				},
				{
					"id": "blessed_feather",
					"count": 2
				}
			]
		)

	# 상점 화면 테스트
	if DEBUG_OPEN_SHOP_TEST:
		# 테스트용 코인 지급
		await add_item("unknown_coin", 50, false)

		open_shop("debug_shop_01")
# 방 갱신 후 실행할 개발 테스트 흐름
func run_debug_after_room_update_flow():
	if not OS.is_debug_build():
		return

	if DEBUG_START_BATTLE_TEST:
		await get_tree().create_timer(DEBUG_BATTLE_START_DELAY).timeout
		start_battle(DEBUG_TEST_BATTLE_ENEMY_ID)
# 개발 테스트용 시작 아이템 프리셋 반환 함수
func get_debug_start_item_ids():
	match DEBUG_START_ITEM_PRESET:
		"none":
			return []

		"basic":
			return [
				"holy_sword",
				"beverage_a",
				"beverage_a"
			]

		"relic_basic":
			return [
				"holy_sword",
				"old_water_ball",
				"old_abacus",
				"cube_relic",
				"torn_eyepatch",
				"dice_relic"
			]

		"relic_full":
			return [
				"holy_sword",
				"old_water_ball",
				"old_abacus",
				"cube_relic",
				"torn_eyepatch",
				"dice_relic",
				"broken_headset_relic",
				"teddy_bear_relic",
				"character_figure_relic",
				"music_box_relic",
				"cross_relic",
				"holy_grail_relic",

				"bible_fetish",
				"metal_syringe",
				"rosary_fetish",
				"sneakers_fetish",
				"dumbbell_fetish",
				"sandbag_fetish",
				"lung_model_fetish",
				"first_aid_box_fetish",
				"hourglass_fetish",
				"hand_bone_fetish",
				"skull_model_fetish",
				"small_frame_fetish",
				"hand_candlestick_fetish",
				"brain_model_fetish",
				"heart_model_fetish"
			]

		"consumable_test":
			return [
				"skull_model_fetish",
				"holy_sword",
				"hand_candlestick_fetish",
				"beverage_a",
				"beverage_a",
				"beverage_a",
				"beverage_a",
				"beverage_a",
				"hand_bone_fetish",
				"beverage_a",
				"tranquilizer_a",
				"tranquilizer_a",
				"tranquilizer_a",
				"character_figure_relic",
				"heart_model_fetish",
				#"lung_model_fetish",
				#"holy_grail_relic",
				#"music_box_relic",
				"cross_relic",
				"razor",
				"razor",
				#"cutter_knife"
			]

		# 신규 소모품 및 중복 버프 테스트용 (기존 기본 프리셋은 변경하지 않음)
		"rare_consumable_test":
			return [
				"razor",
				"concentrated_heal",
				"special_tranquilizer",
				"special_tranquilizer",
				"mysterious_stimulant",
				"mysterious_stimulant",
				"steroid_syringe",
				"steroid_syringe",
				"black_feather",
				"black_feather",
				"broken_hourglass",
				"broken_hourglass",
				"blessed_feather",
				"blessed_feather",
				"mysterious_elixir"
			]

		"weapon_count_test":
			return [
				"holy_sword",
				"razor",
				"cutter_knife",
				"cross_relic"
			]
			
		"my_test":
			return [
				"holy_grail_relic",
				"old_abacus",
				"old_water_ball",
				"metal_syringe",
				"brain_model_fetish",
				"torn_eyepatch",
				"hourglass_fetish",
				"character_figure_relic",
				"skull_model_fetish",
				"cutter_knife",
				"bible_fetish",
				"classic_camera_fetish",
				"broken_headset_relic",
				"hand_bone_fetish",
				"heart_model_fetish"
			]

		_:
			push_warning("알 수 없는 DEBUG_START_ITEM_PRESET: " + str(DEBUG_START_ITEM_PRESET))
			return []
# 디버그 입력 처리 함수
func _input(event):
	if held_arrange_item != null:
		handle_held_arrange_input(event)
		return

	# 연속 교환 중에는 GUI/디버그 입력으로 전달하지 않는다.
	if held_inventory_index >= 0:
		handle_held_inventory_input(event)
		return

	# 가방 구매 암전 중에는 GUI 및 디버그 입력도 차단
	if bag_upgrade_fade != null:
		get_viewport().set_input_as_handled()
		return

	# 다른 클릭(우클릭 포함)은 이전 장착 더블클릭 후보를 무효화한다.
	if event is InputEventMouseButton and event.pressed:
		if event.button_index != MOUSE_BUTTON_LEFT or not event.double_click:
			clear_weapon_click_state()

	# 정리 화면의 수납 메뉴 밖을 클릭하면 메뉴만 닫고 기존 입력을 유지한다.
	if is_inventory_arrange_open:
		handle_arrange_remote_storage_menu_input(event)

	if not OS.is_debug_build():
		# 인벤토리 우클릭은 디버그 전용 기능이 아니다.
		handle_inventory_right_click(event)
		return

	# 키를 길게 눌러도 한 번만 저장한다.
	if event is InputEventKey:
		if event.pressed and not event.echo and (
			event.keycode == DEBUG_QUICK_SAVE_KEY
			or event.physical_keycode == DEBUG_QUICK_SAVE_KEY
		) and not (event.ctrl_pressed or event.alt_pressed or event.shift_pressed or event.meta_pressed):
			# 저장 불가 상태에서는 입력을 소비하지 않는다.
			# 특히 입력 프롬프트에서 K 문자를 정상적으로 입력할 수 있어야 한다.
			if run_debug_quick_save():
				get_viewport().set_input_as_handled()
			return

	handle_click_rect_debug_input(event)
	handle_inventory_right_click(event)
# 기존 인벤토리 우클릭 입력 처리 함수
func handle_inventory_right_click(event):
	if held_inventory_index >= 0:
		return
	if not is_inventory_open:
		return

	if is_inventory_arrange_open or is_game_paused:
		return

	if click_rect_debug_enabled:
		return

	if is_document_popup_open or is_input_prompt_open:
		return

	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_RIGHT:
		return

	get_viewport().set_input_as_handled()

	if not event.pressed:
		return

	# 드래그 중 우클릭 방지
	if is_dragging_item or pressed_item != null:
		return

	# 기존 우클릭 메뉴 닫기
	close_context_menu()

	# 가방 영역 밖 클릭 방지
	var local_mouse = inventory_slots.get_local_mouse_position()

	if local_mouse.x < 0 or local_mouse.y < 0:
		return

	# 마우스 위치 기준 슬롯 찾기
	var target_slot = get_slot_from_mouse_position()

	if target_slot == -1:
		return

	# 해당 슬롯의 아이템 찾기
	var item_index = find_inventory_item_index_at_slot(target_slot)

	if item_index == -1:
		return

	var inventory_item = inventory[item_index]

	item_sound.play()

	# 아이템 선택 및 UI 갱신
	select_inventory_item(inventory_item)

	# 새롭게 선택한 아이템의 메뉴 표시
	open_context_menu(inventory_item)
# 디버그 즉시 저장 가능 여부 확인
func can_debug_quick_save():
	if not OS.is_debug_build():
		return false

	if not debug_quick_save_ready or not is_play_time_tracking or not is_inside_tree():
		return false

	# 기존 탐색 입력 차단 조건 재사용 (전투/이동/스토리/대사/선택지 등).
	if not can_click_move_arrow():
		return false

	# 전투 종료 직후에는 battle_scene이 null이어도 보상 처리 중일 수 있다.
	if (
		is_battle_starting
		or battle_result_processing_count > 0
		or is_checking_room_story_chain
		or is_document_popup_open
		or is_input_prompt_open
		or is_quitting_to_title
		or pause_ui_scene != null
		or get_tree().paused
		or not pending_loot.is_empty()
		or player_hp <= 0
		or not bag_button.is_visible_in_tree()
		or get_current_room_data(false).is_empty()
	):
		return false

	return true
# 디버그 전용 즉시 저장 함수
func run_debug_quick_save():
	if not OS.is_debug_build():
		return false

	if not can_debug_quick_save():
		# 문자 입력이 필요한 상태에서는 불필요한 로그도 생략한다.
		if not is_input_prompt_open:
			print("[DEBUG] 현재 저장할 수 없는 상태입니다.")
		return false

	# 기존 저장 포인트와 동일한 1번 슬롯에 저장한다.
	var success = save_game(1)

	if success:
		if save_complete_sound != null:
			save_complete_sound.play()

		print("[DEBUG] 즉시 저장 완료: " + current_room)
	else:
		push_error("[DEBUG] 즉시 저장 실패")

	# 실제로 저장을 시도한 키 입력만 처리 완료로 표시한다.
	return true
# 클릭 영역 디버그 입력 처리 함수
func handle_click_rect_debug_input(event):
	if not OS.is_debug_build():
		return

	# 전투가 떠 있는 동안 F7은 battle_scene.gd의 적 hitbox 제작 도구가 처리한다.
	# queue_free()된 이전 전투 씬 참조가 남아 있는 경우까지 안전하게 제외한다.
	if battle_scene != null and is_instance_valid(battle_scene):
		return

	# Input Map에 별도 액션을 등록하지 않아도 항상 동작하도록 F7 키를 직접 확인한다.
	if event is InputEventKey:
		if event.pressed and not event.echo and (
			event.keycode == KEY_F7
			or event.physical_keycode == KEY_F7
		):
			toggle_click_rect_debug()
			get_viewport().set_input_as_handled()
			return

	if not click_rect_debug_enabled:
		return

	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return

		if event.pressed:
			start_click_rect_debug_drag(event.position)
			get_viewport().set_input_as_handled()
			return

		if click_rect_debug_dragging:
			finish_click_rect_debug_drag(event.position)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion:
		if click_rect_debug_dragging:
			update_click_rect_debug_preview(event.position)
			get_viewport().set_input_as_handled()
# 클릭 영역 디버그 모드 전환 함수
func toggle_click_rect_debug():
	click_rect_debug_enabled = not click_rect_debug_enabled
	click_rect_debug_dragging = false

	if click_rect_debug_preview != null:
		click_rect_debug_preview.queue_free()
		click_rect_debug_preview = null

	if click_rect_debug_enabled:
		stop_room_idle_motion(true)
		update_room()
		print("클릭 영역 디버그 ON: 마우스로 드래그하면 click_rect 값이 출력됩니다.")
	else:
		update_room()
		print("클릭 영역 디버그 OFF")
# 클릭 영역 디버그 드래그 시작 함수
func start_click_rect_debug_drag(mouse_position):
	click_rect_debug_dragging = true
	click_rect_debug_start_pos = get_interaction_buttons_local_mouse_position(mouse_position)

	if click_rect_debug_preview == null:
		click_rect_debug_preview = ColorRect.new()
		click_rect_debug_preview.name = "ClickRectDebugPreview"
		click_rect_debug_preview.color = Color(1, 0, 0, 0.25)
		click_rect_debug_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		click_rect_debug_preview.z_index = 999
		interaction_buttons.add_child(click_rect_debug_preview)

	click_rect_debug_preview.position = click_rect_debug_start_pos
	click_rect_debug_preview.size = Vector2.ZERO
	click_rect_debug_preview.visible = true
# 클릭 영역 디버그 드래그 갱신 함수
func update_click_rect_debug_preview(mouse_position):
	if click_rect_debug_preview == null:
		return

	var current_pos = get_interaction_buttons_local_mouse_position(mouse_position)
	var rect = make_positive_rect(click_rect_debug_start_pos, current_pos)

	click_rect_debug_preview.position = rect.position
	click_rect_debug_preview.size = rect.size
# 클릭 영역 디버그 드래그 종료 함수
func finish_click_rect_debug_drag(mouse_position):
	click_rect_debug_dragging = false

	var end_pos = get_interaction_buttons_local_mouse_position(mouse_position)
	var rect = make_positive_rect(click_rect_debug_start_pos, end_pos)

	var x = int(round(rect.position.x))
	var y = int(round(rect.position.y))
	var w = int(round(rect.size.x))
	var h = int(round(rect.size.y))

	print("")
	print("click_rect 복사용:")
	print("\"click_rect\": [")
	print("\t" + str(x) + ",")
	print("\t" + str(y) + ",")
	print("\t" + str(w) + ",")
	print("\t" + str(h))
	print("]")
	print(",")

	if click_rect_debug_preview != null:
		click_rect_debug_preview.position = Vector2(x, y)
		click_rect_debug_preview.size = Vector2(w, h)
# InteractionButtons 기준 마우스 좌표 반환 함수
func get_interaction_buttons_local_mouse_position(viewport_mouse_position):
	var inverse_transform = interaction_buttons.get_global_transform().affine_inverse()
	return inverse_transform * viewport_mouse_position
# 시작점/끝점으로 양수 크기 Rect 생성 함수
func make_positive_rect(start_pos, end_pos):
	var x = min(start_pos.x, end_pos.x)
	var y = min(start_pos.y, end_pos.y)
	var w = abs(end_pos.x - start_pos.x)
	var h = abs(end_pos.y - start_pos.y)

	return Rect2(x, y, w, h)

# ============================================================
# 성물/주물 관련 함수 모음
# ============================================================

# ------------------------------------------------------------
# 성물/주물 능력치 계산
# ------------------------------------------------------------

# 현재 장착 무기 기준 기본/적용 능력치 계산 함수
func get_player_effective_stats():
	var weapon_id = "fist"

	if equipped_weapon != null:
		weapon_id = equipped_weapon.get("id", "fist")

	var weapon_data = get_item_data_by_id(weapon_id)

	var attack_min = int(weapon_data.get("attack_min", weapon_data.get("attack", 1)))
	var attack_max = int(weapon_data.get("attack_max", weapon_data.get("attack", attack_min)))
	var critical_chance = float(weapon_data.get("critical_chance", 0.01))
	var critical_multiplier = float(weapon_data.get("critical_multiplier", 2.0))
	var parry_window = float(weapon_data.get("parry_window", 0.1))
	var attack_swing_speed = float(weapon_data.get("attack_swing_speed", 3.0))
	var defense_move_speed = float(weapon_data.get("defense_move_speed", 500.0))

	var stats = {
		"weapon_id": weapon_id,

		"attack_min_base": attack_min,
		"attack_max_base": attack_max,
		"critical_chance_base": critical_chance,
		"critical_multiplier_base": critical_multiplier,
		"parry_window_base": parry_window,
		"attack_swing_speed_base": attack_swing_speed,
		"defense_move_speed_base": defense_move_speed,
		"max_hp_base": int(player_max_hp),

		"attack_min": attack_min,
		"attack_max": attack_max,
		"critical_chance": critical_chance,
		"critical_multiplier": critical_multiplier,
		"parry_window": parry_window,
		"attack_swing_speed": attack_swing_speed,
		"defense_move_speed": defense_move_speed,
		"max_hp": int(player_max_hp),

		"damage_taken_multiplier": 1.0,
		"turn_player_hp_delta": 0,
		"turn_enemy_hp_delta": 0,
		"turn_start_player_damage": 0,
		"turn_start_player_heal": 0,
		"turn_start_enemy_damage": 0,
		"piercing": bool(weapon_data.get("piercing", false)),
		"cannot_die": false,

		"applied_relic_ids": [],
		"applied_relic_names": []
	}
	
	# 성물/주물 효과 적용 부분
	apply_relic_and_fetish_effects(stats)
	
	# 성물 테스트 용도
	#print("적용 효과: ", stats.get("applied_relic_names", []))
	#print("공격력: ", stats.get("attack_min"), " ~ ", stats.get("attack_max"))
	#print("치명타 확률: ", stats.get("critical_chance"))
	#print("치명타 배율: ", stats.get("critical_multiplier"))
	#print("패링 범위: ", stats.get("parry_window"))
	#print("스윙 속도: ", stats.get("attack_swing_speed"))
	#print("받는 피해 배율: ", stats.get("damage_taken_multiplier"))
	#print("관통 여부: ", stats.get("piercing"))
	#print("최대 체력: ", stats.get("max_hp"))
	#print("장착 무기 주변 슬롯: ", get_equipped_weapon_adjacent_slots())
	
	# 모든 성물/주물 계산이 끝난 뒤,
	# 심장 모형이 적용 중이고 최종 최대 체력이 30 이하인지 검사한다.
	#
	# 이렇게 해야 심장 모형보다 뒤에서 모래주머니, 손 뼈 모형,
	# 해골 모형 등이 최대 체력을 낮춰도 죽지 않음 효과가 정상 발동한다.
	apply_heart_model_cannot_die_condition(stats)
	# 최저 1로 보정되기 전 값도 보관해 영약 사용 시 정확하게 재계산한다.
	stats["max_hp_unclamped"] = int(stats["max_hp"])

	return clamp_player_effective_stats(stats)
# 심장 모형 죽지 않음 조건 최종 계산 함수
func apply_heart_model_cannot_die_condition(stats):
	var applied_relic_ids = stats.get(
		"applied_relic_ids",
		[]
	)

	if not applied_relic_ids.has("heart_model_fetish"):
		stats["cannot_die"] = false
		return

	var final_max_hp = int(
		stats.get("max_hp", player_max_hp)
	)

	stats["cannot_die"] = final_max_hp <= 30
# 성물/주물 효과 적용 함수
func apply_relic_and_fetish_effects(stats):
	for inventory_item in inventory:
		var item_id = inventory_item.get("id", "")

		if item_id == "":
			continue

		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty():
			continue

		var item_type = item_data.get("type", "")
		var effect_scope = item_data.get("effect_scope", "")

		if item_type != "relic":
			continue

		if effect_scope == "adjacent_weapon":
			if not is_inventory_item_adjacent_to_equipped_weapon(inventory_item):
				continue

		elif effect_scope != "inventory":
			continue

		match item_id:
			"black_wolf_ring", "black_claw_blessing", "golden_wing_blessing", "white_mask":
				add_applied_relic_to_stats(stats, item_id)
			# 오래된 워터볼 : 장착한 무기 최소 공격력 3 증가(합연산)
			"old_water_ball":
				stats["attack_min"] = int(stats.get("attack_min", 1)) + 3
				add_applied_relic_to_stats(stats, item_id)
			# 낡은 주판 : 장착한 무기 최대 공격력 3 증가(합연산)
			"old_abacus":
				stats["attack_max"] = int(stats.get("attack_max", 1)) + 3
				add_applied_relic_to_stats(stats, item_id)
			# 큐브 : 최대 체력 30 증가(합연산)
			"cube_relic":
				stats["max_hp"] = int(stats.get("max_hp", player_max_hp)) + 30
				add_applied_relic_to_stats(stats, item_id)
			# 찢어진 안대 : 치명타 확률 30% 증가(합연산)
			"torn_eyepatch":
				stats["critical_chance"] = float(stats.get("critical_chance", 0.01)) + 0.3
				add_applied_relic_to_stats(stats, item_id)
			# 주사위 : 패링 범위 30% 증가(곱연산)
			"dice_relic":
				stats["parry_window"] = float(stats.get("parry_window", 0.1)) * 1.3
				add_applied_relic_to_stats(stats, item_id)
			# 성경책 : 장착한 무기 최소 공격력 5 증가(합연산)
			"bible_fetish":
				stats["attack_min"] = int(stats.get("attack_min", 1)) + 5
				add_applied_relic_to_stats(stats, item_id)
			# 금속 주사기 : 장착한 무기 최대 공격력 5 증가(합연산)
			"metal_syringe":
				stats["attack_max"] = int(stats.get("attack_max", 1)) + 5
				add_applied_relic_to_stats(stats, item_id)
			# 묵주 : 받는 피해 50% 감소(곱연산), 최대 공격력 5 하락(합연산)
			"rosary_fetish":
				stats["damage_taken_multiplier"] = float(stats.get("damage_taken_multiplier", 1.0)) * 0.5
				stats["attack_max"] = int(stats.get("attack_max", 1)) - 5
				add_applied_relic_to_stats(stats, item_id)
			# 운동화 : 방어 모드 이동 속도 50% 증가, 스윙 속도 30% 증가
			"sneakers_fetish":
				stats["defense_move_speed"] = float(stats.get("defense_move_speed", 500.0)) * 1.5
				stats["attack_swing_speed"] = float(stats.get("attack_swing_speed", 3.0)) * 1.3
				add_applied_relic_to_stats(stats, item_id)
			# 아령 : 스윙 속도 50% 감소
			"dumbbell_fetish":
				stats["attack_swing_speed"] = float(stats.get("attack_swing_speed", 3.0)) * 0.5
				add_applied_relic_to_stats(stats, item_id)
			# 모래 주머니 : 최대 체력 50 하락
			"sandbag_fetish":
				stats["max_hp"] = int(stats.get("max_hp", player_max_hp)) - 50
				add_applied_relic_to_stats(stats, item_id)
			# 폐 모형 : 소모품 총개수 * 5 만큼 최대 체력 증가, 치명타 확률 50% 감소(합연산)
			"lung_model_fetish":
				var consumable_count = get_inventory_consumable_total_count()
				stats["max_hp"] = int(stats.get("max_hp", player_max_hp)) + consumable_count * 5
				stats["critical_chance"] = float(stats.get("critical_chance", 0.01)) - 0.5
				add_applied_relic_to_stats(stats, item_id)						
			# 오르골 : 플레이어 턴 시작 시 현재 체력 3 회복
			"music_box_relic":
				stats["turn_start_player_heal"] = int(stats.get("turn_start_player_heal", 0)) + 3
				add_applied_relic_to_stats(stats, item_id)
			# 구급 상자 : 플레이어 턴 시작 시 현재 체력 5 회복, 최소 공격력 5 하락
			"first_aid_box_fetish":
				stats["turn_start_player_heal"] = int(stats.get("turn_start_player_heal", 0)) + 5
				stats["attack_min"] = int(stats.get("attack_min", 1)) - 5
				add_applied_relic_to_stats(stats, item_id)
			# 클래식 카메라 : 인접 시 최소/최대 공격력 5 증가, 플레이어 턴 시작 시 현재 체력 3 감소
			"classic_camera_fetish":
				stats["attack_min"] = int(stats.get("attack_min", 1)) + 5
				stats["attack_max"] = int(stats.get("attack_max", 1)) + 5
				stats["turn_start_player_damage"] = int(stats.get("turn_start_player_damage", 0)) + 3
				add_applied_relic_to_stats(stats, item_id)
			# 모래 시계 : 플레이어 턴 시작 시 플레이어/적 본체/적 파츠 현재 체력 10 감소
			"hourglass_fetish":
				stats["turn_start_player_damage"] = int(stats.get("turn_start_player_damage", 0)) + 10
				stats["turn_start_enemy_damage"] = int(stats.get("turn_start_enemy_damage", 0)) + 10
				add_applied_relic_to_stats(stats, item_id)
			# 망가진 헤드셋 : 치명타 배율 30% 증가
			"broken_headset_relic":
				stats["critical_multiplier"] = float(stats.get("critical_multiplier", 2.0)) * 1.3
				add_applied_relic_to_stats(stats, item_id)
			# 곰인형 : 최소 공격력 5 증가
			"teddy_bear_relic":
				stats["attack_min"] = int(stats.get("attack_min", 1)) + 5
				add_applied_relic_to_stats(stats, item_id)
			# 캐릭터 피규어 : 최대 공격력 5 증가
			"character_figure_relic":
				stats["attack_max"] = int(stats.get("attack_max", 1)) + 5
				add_applied_relic_to_stats(stats, item_id)
			# 손 뼈 모형 : 치명타 확률 50% 증가, 최대 체력 30 하락 -> 40 하락
			"hand_bone_fetish":
				stats["critical_chance"] = float(stats.get("critical_chance", 0.01)) + 0.5
				stats["max_hp"] = int(stats.get("max_hp", player_max_hp)) - 40
				add_applied_relic_to_stats(stats, item_id)
			# 해골 모형 : 치명타 배율 50% 증가, 최대 체력 50 하락
			"skull_model_fetish":
				stats["critical_multiplier"] = float(stats.get("critical_multiplier", 2.0)) * 1.5
				stats["max_hp"] = int(stats.get("max_hp", player_max_hp)) - 50
				add_applied_relic_to_stats(stats, item_id)
			# 작은 액자 : 패링 범위 50% 증가, 스윙 속도 30% 증가
			"small_frame_fetish":
				stats["parry_window"] = float(stats.get("parry_window", 0.1)) * 1.5
				stats["attack_swing_speed"] = float(stats.get("attack_swing_speed", 3.0)) * 1.3
				add_applied_relic_to_stats(stats, item_id)
			# 손 모양 촛대 : 관통 효과 부여, 받는 피해 50% 증가
			"hand_candlestick_fetish":
				stats["piercing"] = true
				stats["damage_taken_multiplier"] = float(stats.get("damage_taken_multiplier", 1.0)) * 1.5
				add_applied_relic_to_stats(stats, item_id)
			# 십자가 : 인벤토리 내 무기 타입 아이템이 3개 이상이면 최대 공격력 +10
			"cross_relic":
				if get_inventory_weapon_total_count() >= 3:
					stats["attack_max"] = int(stats.get("attack_max", 1)) + 10
					add_applied_relic_to_stats(stats, item_id)
			# 성배 : 인벤토리 내 소모품 타입 아이템 총개수가 0개이면 관통 효과 부여
			"holy_grail_relic":
				if get_inventory_consumable_total_count() <= 0:
					stats["piercing"] = true
					add_applied_relic_to_stats(stats, item_id)
			# 뇌 모형 : 인벤토리가 꽉 찼을 경우 최대 공격력 +10
			"brain_model_fetish":
				if is_inventory_full():
					stats["attack_max"] = int(stats.get("attack_max", 1)) + 10
					add_applied_relic_to_stats(stats, item_id)
			# 심장 모형 : 최대 체력 -30
			# 죽지 않음 조건은 모든 성물/주물 계산이 끝난 뒤 최종 최대 체력으로 검사한다.
			"heart_model_fetish":
				stats["max_hp"] = int(
					stats.get("max_hp", player_max_hp)
				) - 30

				add_applied_relic_to_stats(stats, item_id)
			_:
				pass
# 적용된 성물/주물 목록에 아이템 추가 함수
func add_applied_relic_to_stats(stats, item_id):
	if item_id == "":
		return

	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return

	if not stats.has("applied_relic_ids"):
		stats["applied_relic_ids"] = []

	if not stats.has("applied_relic_names"):
		stats["applied_relic_names"] = []

	if stats["applied_relic_ids"].has(item_id):
		return

	stats["applied_relic_ids"].append(item_id)
	stats["applied_relic_names"].append(get_item_name(item_id))
# 적용 능력치 최종 제한값 보정 함수
func clamp_player_effective_stats(stats):
	stats["max_hp"] = max(1, int(stats.get("max_hp", player_max_hp)))
	stats["attack_min"] = max(1, int(stats.get("attack_min", 1)))
	stats["attack_max"] = max(1, int(stats.get("attack_max", stats["attack_min"])))

	# 최소 공격력이 최대 공격력보다 커지면 최소 공격력을 최대 공격력에 맞춤
	if int(stats["attack_min"]) > int(stats["attack_max"]):
		stats["attack_min"] = int(stats["attack_max"])

	stats["critical_chance"] = clamp(float(stats.get("critical_chance", 0.01)), 0.01, 1.0)
	stats["critical_multiplier"] = max(1.1, float(stats.get("critical_multiplier", 1.1)))
	stats["parry_window"] = max(0.01, float(stats.get("parry_window", 0.1)))
	stats["attack_swing_speed"] = max(0.01, float(stats.get("attack_swing_speed", 3.0)))
	stats["defense_move_speed"] = max(1.0, float(stats.get("defense_move_speed", 500.0)))
	stats["damage_taken_multiplier"] = max(0.01, float(stats.get("damage_taken_multiplier", 1.0)))

	if not stats.has("applied_relic_ids"):
		stats["applied_relic_ids"] = []

	if not stats.has("applied_relic_names"):
		stats["applied_relic_names"] = []

	return stats
# 현재 성물/주물 효과가 적용된 최대 체력 반환 함수
func get_current_player_max_hp():
	var effective_stats = get_player_effective_stats()
	return int(effective_stats.get("max_hp", player_max_hp))
# 현재 체력이 적용 최대 체력을 넘지 않도록 보정하는 함수
func clamp_player_hp_to_current_max():
	var current_max_hp = get_current_player_max_hp()

	if player_hp > current_max_hp:
		player_hp = current_max_hp

	if player_hp < 0:
		player_hp = 0

	return current_max_hp

# ------------------------------------------------------------
# 성물/주물 조건 계산
# ------------------------------------------------------------

# 인벤토리 안의 소모품 총개수 계산 함수
func get_inventory_consumable_total_count():
	var total_count = 0

	for inventory_item in inventory:
		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		var item_id = inventory_item.get("id", "")
		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty():
			continue

		if item_data.get("type", "") != "consumable":
			continue

		total_count += int(inventory_item.get("count", 1))

	return total_count
# 인벤토리 안의 무기 타입 아이템 개수 계산 함수
func get_inventory_weapon_total_count():
	var total_count = 0

	for inventory_item in inventory:
		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		var item_id = inventory_item.get("id", "")
		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty():
			continue

		if item_data.get("type", "") != "weapon":
			continue

		total_count += int(inventory_item.get("count", 1))

	return total_count
# 현재 인벤토리에 빈칸이 있는지 확인하는 함수
func has_empty_inventory_slot():
	var used_slots = []

	for inventory_item in inventory:
		var occupied_slots = get_inventory_item_occupied_slots(inventory_item)

		for slot in occupied_slots:
			if not used_slots.has(slot):
				used_slots.append(slot)

	var total_slots = inventory_cols * inventory_rows

	return used_slots.size() < total_slots
# 인벤토리가 꽉 찼는지 확인하는 함수
func is_inventory_full():
	return not has_empty_inventory_slot()

# ------------------------------------------------------------
# 인벤토리 슬롯 / 장착 무기 인접 판정
# ------------------------------------------------------------

# item_id 기준으로 아이템 데이터 반환 함수
func get_item_data_by_id(item_id):
	if item_id == "":
		return {}

	if not items.has(item_id):
		return {}

	return items[item_id]
# 플레이어가 직접 버릴 수 있는 아이템인지 확인하는 함수
# discardable 속성이 없으면 기존과 동일하게 버리기 허용
func can_discard_item(inventory_item):
	if inventory_item == null or typeof(inventory_item) != TYPE_DICTIONARY:
		return false

	var item_data = get_item_data_by_id(inventory_item.get("id", ""))

	if item_data.is_empty():
		return false

	return bool(item_data.get("discardable", true))
# item_id 기준으로 아이템 이미지 경로 반환 함수
func get_item_image_path_by_id(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return ""

	return item_data.get("image", "")
# inventory_item 기준으로 아이템 이미지 경로 반환 함수
func get_item_image_path_from_inventory_item(inventory_item):
	if inventory_item == null:
		return ""

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return ""

	var item_id = inventory_item.get("id", "")

	return get_item_image_path_by_id(item_id)
# item_id 기준으로 items.json의 인벤토리 크기 반환 함수
# 앞으로 아이템 크기가 필요하면 직접 items[item_id]["width"]를 읽지 않고 이 함수를 사용
func get_item_grid_size_by_id(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return Vector2i(0, 0)

	var item_width = int(item_data.get("width", 1))
	var item_height = int(item_data.get("height", 1))

	if item_width < 1:
		item_width = 1

	if item_height < 1:
		item_height = 1

	return Vector2i(item_width, item_height)
# inventory_item 기준으로 아이템 인벤토리 크기 반환 함수
# 앞으로 아이템 크기가 필요하면 직접 items[item_id]["width"]를 읽지 않고 이 함수를 사용
func get_inventory_item_grid_size(inventory_item):
	if inventory_item == null:
		return Vector2i(0, 0)

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return Vector2i(0, 0)

	var item_id = inventory_item.get("id", "")

	return get_item_grid_size_by_id(item_id)
# 시작 슬롯, 크기, 가로 칸 수를 기준으로 차지 슬롯 목록 생성 함수
func get_grid_slots_from_size(start_slot, item_width, item_height, cols = -1):
	if cols <= 0:
		cols = inventory_cols

	if start_slot < 0:
		return []

	var start_col = int(start_slot) % int(cols)
	var start_row = floori(int(start_slot) / float(cols))

	var slots = []

	for y in range(int(item_height)):
		for x in range(int(item_width)):
			var slot = (start_row + y) * int(cols) + (start_col + x)
			slots.append(slot)

	return slots
# 인벤토리 아이템이 차지하는 슬롯 목록 반환 함수
func get_inventory_item_occupied_slots(inventory_item):
	if inventory_item == null:
		return []

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return []

	if not inventory_item.has("slot"):
		return []

	var item_size = get_inventory_item_grid_size(inventory_item)

	if item_size.x <= 0 or item_size.y <= 0:
		return []

	var start_slot = int(inventory_item.get("slot", -1))

	return get_grid_slots_from_size(
		start_slot,
		item_size.x,
		item_size.y,
		inventory_cols
	)
# 장착 무기 인벤토리 아이템 찾기 함수
func get_equipped_weapon_inventory_item():
	if equipped_weapon == null:
		return null

	if typeof(equipped_weapon) != TYPE_DICTIONARY:
		return null

	var equipped_weapon_id = str(equipped_weapon.get("id", ""))
	var equipped_weapon_slot = int(equipped_weapon.get("slot", -1))

	if equipped_weapon_id == "":
		return null

	# 런타임에서는 equipped_weapon이 실제 인벤토리 Dictionary를 가리킨다.
	# 같은 ID 무기가 여러 개 있어도 해당 객체를 우선 사용한다.
	for inventory_item in inventory:
		if inventory_item == equipped_weapon:
			return inventory_item

	# 세이브 복구나 외부 데이터 갱신으로 참조가 달라진 경우에는
	# ID뿐 아니라 슬롯까지 함께 일치하는 무기를 찾는다.
	for inventory_item in inventory:
		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		if str(inventory_item.get("id", "")) != equipped_weapon_id:
			continue

		if int(inventory_item.get("slot", -1)) != equipped_weapon_slot:
			continue

		return inventory_item

	return null
# 장착 무기 주변 1칸 슬롯 목록 반환 함수
func get_equipped_weapon_adjacent_slots():
	var adjacent_slots = []
	var equipped_inventory_item = get_equipped_weapon_inventory_item()

	if equipped_inventory_item == null:
		return adjacent_slots

	var weapon_slots = get_inventory_item_occupied_slots(equipped_inventory_item)

	for slot in weapon_slots:
		var col = slot % inventory_cols
		var row = floori(slot / float(inventory_cols))

		for y in range(-1, 2):    
			for x in range(-1, 2):
				if x == 0 and y == 0:
					continue

				var check_col = col + x
				var check_row = row + y

				if check_col < 0:
					continue

				if check_col >= inventory_cols:
					continue

				if check_row < 0:
					continue

				if check_row >= inventory_rows:
					continue

				var check_slot = check_row * inventory_cols + check_col

				if weapon_slots.has(check_slot):
					continue

				if not adjacent_slots.has(check_slot):
					adjacent_slots.append(check_slot)

	return adjacent_slots
# 해당 아이템이 장착 무기 주변 1칸에 인접해 있는지 확인 함수
func is_inventory_item_adjacent_to_equipped_weapon(inventory_item):
	if inventory_item == null:
		return false

	var item_slots = get_inventory_item_occupied_slots(inventory_item)

	if item_slots.size() == 0:
		return false

	var adjacent_slots = get_equipped_weapon_adjacent_slots()

	for slot in item_slots:
		if adjacent_slots.has(slot):
			return true

	return false

# ============================================================
# 로드 함수 모음
# ============================================================

# Dictionary 구조 JSON 파일 공통 로드 함수
func load_json_dictionary(path, file_label):
	if not FileAccess.file_exists(path):
		push_error(file_label + " 파일을 찾을 수 없음: " + path)
		return null

	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error(file_label + " 파일 열기 실패: " + path)
		return null

	var json_text = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(json_text)

	if error != OK:
		push_error(file_label + " 파싱 실패: " + json.get_error_message())
		push_error("오류 위치 line: " + str(json.get_error_line()))
		return null

	if typeof(json.data) != TYPE_DICTIONARY:
		push_error(file_label + " 최상위 구조는 Dictionary여야 함")
		return null

	return json.data
# 방 로드 및 예외 처리 함수
func load_rooms():
	var data = load_json_dictionary(
		"res://data/rooms.json",
		"rooms.json"
	)

	if data == null:
		return false

	rooms = data

	if not rooms.has(current_room):
		push_error("현재 방이 rooms.json에 없음: " + current_room)
		return false

	print("rooms.json 로드 성공")
	return true
# 아이템 데이터 로드 및 예외 처리 함수
func load_items():
	var data = load_json_dictionary(
		"res://data/items.json",
		"items.json"
	)

	if data == null:
		return false

	items = data
	print("items.json 로드 성공")
	return true
# 공통 랜덤 보상 풀 데이터 로드 (다른 지역에서도 재사용 가능)
func load_reward_pools():
	var data = load_json_dictionary("res://data/reward_pools.json", "reward_pools.json")
	if data == null:
		return false
	reward_pools = data
	return true
# 상점 데이터 로드 함수
func load_shops():
	var data = load_json_dictionary(
		"res://data/shops.json",
		"shops.json"
	)

	if data == null:
		return false

	shops = data
	print("shops.json 로드 성공")
	return true
# NPC 캐릭터 데이터 로드 및 예외 처리 함수
func load_characters():
	var data = load_json_dictionary(
		"res://data/characters.json",
		"characters.json"
	)

	if data == null:
		return false

	characters = data
	print("characters.json 로드 성공")
	return true
# 스토리 이벤트 데이터 로드 함수
func load_story_events():
	var data = load_json_dictionary(
		"res://data/story_events.json",
		"story_events.json"
	)

	if data == null:
		return false

	story_events = data
	print("story_events.json 로드 성공")
	return true
# 적 데이터 로드 및 예외 처리 함수
func load_enemies():
	var data = load_json_dictionary(
		"res://data/enemies.json",
		"enemies.json"
	)

	if data == null:
		return false

	enemies = data
	print("enemies.json 로드 성공")
	return true
# 투사체 데이터 로드 및 예외 처리 함수
func load_projectiles():
	var data = load_json_dictionary(
		"res://data/projectiles.json",
		"projectiles.json"
	)

	if data == null:
		return false

	projectiles = data
	print("projectiles.json 로드 성공")
	return true
# 랜덤 인카운터 데이터 로드 및 예외 처리 함수
func load_encounters():
	var data = load_json_dictionary(
		"res://data/encounters.json",
		"encounters.json"
	)

	if data == null:
		return false

	encounters = data
	print("encounters.json 로드 성공")
	return true
# 인카운터 이벤트 데이터 로드 및 예외 처리 함수
func load_encounter_events():
	var data = load_json_dictionary(
		"res://data/encounter_events.json",
		"encounter_events.json"
	)

	if data == null:
		return false

	encounter_events = data
	print("encounter_events.json 로드 성공")
	return true

# ============================================================
# 방 함수 모음
# ============================================================

# ============================================================
# 문 잠금 해제 이벤트 함수 모음
# ============================================================

# unlock_exit 이벤트에서 사용할 출구 데이터 가져오기
func get_unlock_exit_target_data(event):
	var room = get_current_room_data()

	if room.is_empty():
		return {}

	var direction = str(event.get("direction", ""))

	if direction == "":
		push_error("unlock_exit 이벤트에 direction 값이 없음")
		return {}

	var exit_data = get_exit_data_from_room(room, direction, true)

	if exit_data.is_empty():
		push_error("unlock_exit 대상 exit가 없음: " + current_room + " / " + direction)
		return {}

	return exit_data
# unlock_exit 이벤트에서 실제로 설정할 플래그 ID 가져오기
# 출구의 open_flag 배열은 '모두 만족해야 하는 조건'이므로 직접 설정하지 않는다.
# 배열을 사용하는 출구에서 열쇠로 조건 하나를 해제하려면
# 이벤트의 open_flag(문자열) 또는 출구의 unlock_flag(문자열)를 지정한다.
func get_unlock_exit_open_flag(event, exit_data):
	var event_flag = event.get("open_flag", "")

	if typeof(event_flag) == TYPE_STRING and event_flag.strip_edges() != "":
		return event_flag.strip_edges()

	var exit_flag = exit_data.get("open_flag", "")

	# 기존 단일 문자열 open_flag 지원
	if typeof(exit_flag) == TYPE_STRING:
		return exit_flag.strip_edges()

	# 배열 open_flag인 경우 키로 설정할 플래그를 명시적으로 지정해야 한다.
	var unlock_flag = exit_data.get("unlock_flag", "")

	if typeof(unlock_flag) == TYPE_STRING:
		return unlock_flag.strip_edges()

	return ""
# unlock_exit 이벤트에서 사용할 전용 열쇠 ID 가져오기
func get_unlock_exit_required_item(event, exit_data):
	# 이벤트에 빈 문자열을 명시한 경우에는 출구의 구형 required_item을 사용하지 않는다.
	# 속성 자체가 없는 구형 이벤트에서만 exits.required_item을 읽는다.
	if event.has("required_item"):
		return str(event.get("required_item", "")).strip_edges()

	return str(exit_data.get("required_item", "")).strip_edges()
# unlock_exit 이벤트에서 사용할 만능 열쇠 후보 목록 가져오기
func get_unlock_exit_master_key_ids(event):
	var result = []

	# 명시적 빈 문자열은 만능 열쇠 사용 금지.
	# 기존 JSON에서 속성이 아예 없던 경우는 아래에서 기본 master_key를 허용한다.
	if event.has("master_key"):
		var master_key = str(event.get("master_key", "")).strip_edges()

		if master_key != "":
			result.append(master_key)

	# 기존 master_keys 배열 기능 유지: 등록된 후보만 사용한다.
	if event.has("master_keys"):
		var master_keys = event["master_keys"]

		if typeof(master_keys) == TYPE_ARRAY:
			for key_id in master_keys:
				var key_text = str(key_id).strip_edges()

				if key_text != "" and not result.has(key_text):
					result.append(key_text)

	# master_key 필드 자체가 없는 기존 이벤트의 하위 호환성 유지.
	# master_keys에 후보가 명시되어 있다면 기본 키를 추가하지 않는다.
	if result.is_empty() and not event.has("master_key"):
		result.append(DEFAULT_MASTER_KEY_ID)

	return result
# 사용할 만능 열쇠 ID 찾기
func find_owned_master_key_id(event):
	var master_key_ids = get_unlock_exit_master_key_ids(event)

	for key_id in master_key_ids:
		if has_item(key_id):
			return key_id

	return ""
# unlock_exit에 실제 사용할 열쇠 결정
func get_unlock_exit_used_key_info(event, exit_data):
	var required_item = get_unlock_exit_required_item(event, exit_data)
	var master_key_ids = get_unlock_exit_master_key_ids(event)

	# 전용 열쇠와 사용 가능한 만능 열쇠 후보가 모두 비어 있으면 열쇠 없이 연다.
	# (기존 이벤트에서 master_key 자체를 생략한 경우는 기본 만능 열쇠 후보가 있다.)
	if required_item == "" and master_key_ids.is_empty():
		return {
			"item_id": "",
			"key_type": "none"
		}

	# 1순위: 전용 열쇠
	if required_item != "" and has_item(required_item):
		return {
			"item_id": required_item,
			"key_type": "required"
		}

	# 2순위: 만능 열쇠. master_key=""로 명시되었다면 탐색하지 않는다.
	var master_key_id = find_owned_master_key_id(event)

	if master_key_id != "":
		return {
			"item_id": master_key_id,
			"key_type": "master"
		}

	return {
		"item_id": "",
		"key_type": ""
	}
# unlock_exit 성공 대사 생성
func make_unlock_exit_success_text(event, key_info):
	var item_id = str(key_info.get("item_id", ""))
	var key_type = str(key_info.get("key_type", ""))
	var text = ""

	if key_type == "required":
		text = str(event.get("required_key_success_text", ""))
	elif key_type == "master":
		text = str(event.get("master_key_success_text", ""))
	elif key_type == "none":
		text = str(event.get("no_key_success_text", ""))

	if text == "":
		text = str(event.get("success_text", ""))

	if text == "":
		if key_type == "none":
			text = MSG_DOOR_UNLOCK
		else:
			text = "{item_name}로 문을 열었다."

	# 열쇠 없는 문은 아이템 이름을 조회할 필요가 없다.
	if key_type == "none":
		return text

	return text.replace("{item_name}", get_item_name(item_id))
# unlock_exit 실패 대사 가져오기
func get_unlock_exit_fail_text(event):
	return str(event.get("fail_text", MSG_DOOR_LOCKED))
# unlock_exit 이미 열림 대사 가져오기
func get_unlock_exit_already_open_text(event):
	return str(event.get("already_open_text", "이미 문이 열려 있다."))
# unlock_exit 성공 시 열쇠 소모 처리
func consume_unlock_exit_key_if_needed(event, key_info):
	var item_id = str(key_info.get("item_id", ""))
	var key_type = str(key_info.get("key_type", ""))

	if item_id == "":
		return

	if key_type == "required":
		if bool(event.get("consume_required_key", true)):
			consume_item_by_id(item_id)

	elif key_type == "master":
		if bool(event.get("consume_master_key", false)):
			consume_item_by_id(item_id)
# 잠긴 문 효과음 재생 함수 (unlock_exit와 exits 클릭 처리에서 공통 사용)
# 우선순위: unlock_exit 이벤트 옵션 -> exits 옵션 -> 씬의 기본 효과음 노드
# 옵션: locked_sound_path / unlocked_sound_path, 각각 *_volume_db
func play_unlock_exit_sound(event, exit_data, is_success):
	var sound_key = "unlocked_sound" if is_success else "locked_sound"
	var path_key = sound_key + "_path"
	var volume_key = sound_key + "_volume_db"

	var sound_path = str(event.get(path_key, exit_data.get(path_key, ""))).strip_edges()
	var volume_db = float(event.get(volume_key, exit_data.get(volume_key, 0.0)))

	if sound_path != "":
		if ResourceLoader.exists(sound_path):
			# 기존 sound 이벤트 구현을 재사용해 SFX 설정, 재생 후 노드 정리를 유지한다.
			play_story_sound(sound_path, volume_db, false)
			return

		push_warning("문 효과음 파일이 없음. 기본 효과음을 사용함: " + sound_path)

	var default_player = unlocked_sound if is_success else locked_sound

	if default_player != null:
		default_player.play()
# unlock_exit 성공 연출 처리
func run_unlock_exit_success_effect(event):
	var success_effect = str(event.get("success_effect", "fade"))

	if success_effect == "fade":
		await effect(false, false, true, "")
	elif success_effect == "none":
		return
	else:
		# 알 수 없는 값이면 일단 페이드 처리
		await effect(false, false, true, "")
# unlock_exit 이벤트 실행 함수
func run_unlock_exit_event(event):
	var exit_data = get_unlock_exit_target_data(event)

	if exit_data.is_empty():
		return

	var is_array_exit = typeof(exit_data.get("open_flag", "")) == TYPE_ARRAY

	# 배열 조건의 출구가 이미 완전히 열렸다면 열쇠를 사용하지 않는다.
	# 단일 문자열 출구의 기존 이벤트 플래그 우선순위는 변경하지 않는다.
	if is_array_exit and is_exit_unlocked(exit_data):
		await show_dialogue(get_unlock_exit_already_open_text(event))
		return

	var open_flag = get_unlock_exit_open_flag(event, exit_data)

	if open_flag == "":
		push_error("unlock_exit에 설정할 문자열 플래그가 없음. open_flag 배열을 사용하는 출구라면 이벤트의 open_flag 또는 출구의 unlock_flag를 문자열로 지정하세요.")
		return

	# 배열 조건에 포함되지 않은 플래그를 열쇠로 설정하지 않도록 방지한다.
	if is_array_exit and not exit_data["open_flag"].has(open_flag):
		push_error("unlock_exit 플래그가 open_flag 배열 안에 없음: " + open_flag)
		return

	# 키로 해제할 조건만 이미 만족했고 다른 조건이 남은 경우
	if has_flag(open_flag):
		if is_array_exit:
			await show_dialogue(str(event.get("already_done_text", "이 잠금장치는 이미 해제되어 있다.")))
		else:
			await show_dialogue(get_unlock_exit_already_open_text(event))
		return

	var key_info = get_unlock_exit_used_key_info(event, exit_data)
	var key_type = str(key_info.get("key_type", ""))

	# key_type="none"은 의도적인 열쇠 없는 문으로 성공 처리한다.
	# ""만 열쇠가 필요한데 보유하지 않은 실패 상태다.
	if key_type == "":
		play_unlock_exit_sound(event, exit_data, false)
		await show_dialogue(get_unlock_exit_fail_text(event))
		return

	# --------------------------------------------------------
	# 만능키 사용 여부 확인
	# 전용 열쇠를 사용하거나 열쇠가 필요 없는 경우에는 실행하지 않는다.
	# --------------------------------------------------------
	if key_type == "master":
		var prompt = "만능키를 사용해 문을 열까?"

		# 전용 열쇠가 존재하지만 현재 보유하지 않은 경우
		if get_unlock_exit_required_item(event, exit_data) != "":
			prompt = "이 문에 맞는 열쇠가 없다. " + prompt

		await show_dialogue(prompt)

		# 타이틀 화면으로 이동 중이면 중단
		if is_quitting_to_title:
			return

		# 실수로 만능키를 사용하지 않도록 취소를 기본 선택지로 설정
		var selected = await show_choices([
			{"text": "그만둔다."},
			{"text": "만능키를 사용한다."}
		])

		# 만능키 사용을 명시적으로 선택한 경우에만 진행
		if selected != 1 or is_quitting_to_title:
			return

	# 지정된 단일 플래그만 설정한다. 배열의 다른 조건은 자동 완료하지 않는다.
	play_unlock_exit_sound(event, exit_data, true)

	set_flag(open_flag)
	consume_unlock_exit_key_if_needed(event, key_info)

	# 배열 조건이 일부만 충족됐으면 문을 열었다고 안내하지 않는다.
	if is_array_exit and not is_exit_unlocked(exit_data):
		await show_dialogue(str(event.get("partial_unlock_text", "잠금장치 하나를 해제했다.")))
	else:
		await show_dialogue(make_unlock_exit_success_text(event, key_info))

	await run_unlock_exit_success_effect(event)

	# 플래그가 변경되었으므로 배경과 이동 화살표 갱신
	update_room()

	# 플래그 변화로 조건 스토리가 열렸을 수 있으니 검사
	await check_room_enter_story()
# room_id 기준으로 방 데이터 가져오기 함수
func get_room_data_by_id(room_id, show_error = true):
	if room_id == "":
		if show_error:
			push_error("방 ID가 비어있음")
		return {}

	if not rooms.has(room_id):
		if show_error:
			push_error("존재하지 않는 방: " + str(room_id))
		return {}

	var room_data = rooms[room_id]

	if typeof(room_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("방 데이터가 Dictionary가 아님: " + str(room_id))
		return {}

	return room_data
# 현재 방 데이터 가져오기 함수
func get_current_room_data(show_error = true):
	return get_room_data_by_id(current_room, show_error)
# 방 데이터에서 특정 방향 출구 데이터 가져오기 함수
func get_exit_data_from_room(room, direction, show_error = false):
	if room.is_empty():
		return {}

	if not room.has("exits"):
		return {}

	var exits = room["exits"]

	if typeof(exits) != TYPE_DICTIONARY:
		if show_error:
			push_error("exits 데이터가 Dictionary가 아님: " + str(current_room))
		return {}

	if not exits.has(direction):
		return {}

	var exit_data = exits[direction]

	if typeof(exit_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("출구 데이터가 Dictionary가 아님: " + str(current_room) + " / " + str(direction))
		return {}

	return exit_data
# 출구가 잠긴 상태인지 확인하는 함수
func is_exit_locked(exit_data):
	if exit_data.is_empty():
		return false

	return bool(exit_data.get("locked", false))
# 잠긴 출구가 플래그로 열렸는지 확인하는 함수
# 문자열은 기존처럼 단일 플래그 검사, 배열은 모든 플래그가 있어야 열린다(AND).
func is_exit_unlocked(exit_data):
	if exit_data.is_empty():
		return false

	var open_flag = exit_data.get("open_flag", "")

	if typeof(open_flag) == TYPE_STRING:
		var flag_id = open_flag.strip_edges()
		return flag_id != "" and has_flag(flag_id)

	if typeof(open_flag) == TYPE_ARRAY:
		# 빈 배열이 잠금 해제 조건을 통과하지 못하도록 한다.
		if open_flag.is_empty():
			return false

		for flag_value in open_flag:
			# 잘못된 요소나 빈 문자열도 미충족으로 처리한다.
			if typeof(flag_value) != TYPE_STRING:
				return false

			var flag_id = flag_value.strip_edges()

			if flag_id == "" or not has_flag(flag_id):
				return false

		return true

	return false
# 현재 이동 입력으로 지나갈 수 없는 출구인지 확인하는 함수
func is_exit_blocked_for_movement(exit_data):
	return is_exit_locked(exit_data) and not is_exit_unlocked(exit_data)
# 출구 이동 시 흔들림 효과를 사용할지 확인하는 함수
func should_use_exit_shake(exit_data):
	if exit_data.is_empty():
		return true

	var move_effect = str(exit_data.get("move_effect", "default"))

	# enter는 문/입장 연출용. 흔들림 없이 암전만 사용한다.
	if move_effect == "enter":
		return false

	# fade도 같은 의미로 쓸 수 있게 예비 지원
	if move_effect == "fade":
		return false

	return true
# 방향별 기본 막힌 길 대사 반환 함수
func get_default_no_exit_message(direction):
	match direction:
		"up":
			return MSG_NO_FORWARD
		"down":
			return MSG_NO_BACK
		"left":
			return MSG_NO_LEFT
		"right":
			return MSG_NO_RIGHT
		_:
			return "그쪽으로는 갈 수 없다."
# 방별/방향별 막힌 길 대사 반환 함수
func get_no_exit_message(room, direction):
	var default_message = get_default_no_exit_message(direction)

	if room.is_empty():
		return default_message

	if not room.has("no_exit_messages"):
		return default_message

	var no_exit_messages = room["no_exit_messages"]

	if typeof(no_exit_messages) != TYPE_DICTIONARY:
		push_warning("no_exit_messages 데이터가 Dictionary가 아님: " + str(current_room))
		return default_message

	if not no_exit_messages.has(direction):
		return default_message

	var custom_message = str(no_exit_messages.get(direction, ""))

	if custom_message == "":
		return default_message

	return custom_message
# 모든 이동 화살표 숨김 함수
func hide_all_move_arrows():
	for direction in move_arrows.keys():
		move_arrows[direction].visible = false
# 현재 방 배경 경로 결정 함수
func get_room_background_path(room):
	if room.is_empty():
		return ""

	var background_path = room.get("background", "")

	if background_path == "":
		push_error(current_room + "에 background 값이 없음")
		return ""

	# ------------------------------------------------------------
	# 0순위: background_by_flags
	# ------------------------------------------------------------
	# 여러 flag 조합에 따라 배경을 바꾸기 위한 구조.
	#
	# 예:
	# "background_by_flags": [
	#     {
	#         "flags": ["opened_left", "opened_right"],
	#         "path": "res://imgs/backgrounds/both_open.png"
	#     },
	#     {
	#         "flags": ["opened_left"],
	#         "path": "res://imgs/backgrounds/left_open.png"
	#     }
	# ]
	#
	# 위에서부터 순서대로 검사하므로,
	# 여러 flag 조합 조건은 단일 flag 조건보다 위에 둬야 한다.
	if room.has("background_by_flags"):
		var background_by_flags = room["background_by_flags"]

		if typeof(background_by_flags) == TYPE_ARRAY:
			for background_rule in background_by_flags:
				if typeof(background_rule) != TYPE_DICTIONARY:
					continue

				var rule_flags = background_rule.get("flags", [])
				var rule_path = str(background_rule.get("path", ""))

				if rule_path == "":
					continue

				if typeof(rule_flags) != TYPE_ARRAY:
					continue

				var all_flags_matched = true

				for flag_id in rule_flags:
					var flag_text = str(flag_id)

					if flag_text == "":
						all_flags_matched = false
						break

					if not has_flag(flag_text):
						all_flags_matched = false
						break

				if all_flags_matched:
					return rule_path

	# ------------------------------------------------------------
	# 1순위: background_by_flag
	# ------------------------------------------------------------
	# 여러 문이 있는 방에서 특정 flag에 따라 다른 배경을 보여주기 위한 구조.
	#
	# 예:
	# "background_by_flag": {
	#     "opened_classroom_2": "res://imgs/backgrounds/hallway_open.png",
	#     "opened_storage": "res://imgs/backgrounds/hallway_storage_open.png"
	# }
	#
	# 해당 flag가 켜져 있으면 그 배경을 사용한다.
	if room.has("background_by_flag"):
		var background_by_flag = room["background_by_flag"]

		if typeof(background_by_flag) == TYPE_DICTIONARY:
			# 선택 사항:
			# 여러 flag가 동시에 켜졌을 때 우선순위를 명확히 하고 싶으면
			# background_flag_priority 배열을 사용할 수 있다.
			if room.has("background_flag_priority"):
				var background_flag_priority = room["background_flag_priority"]

				if typeof(background_flag_priority) == TYPE_ARRAY:
					for flag_id in background_flag_priority:
						var flag_text = str(flag_id)

						if background_by_flag.has(flag_text) and has_flag(flag_text):
							return str(background_by_flag[flag_text])

			# priority가 없으면 background_by_flag에 등록된 순서대로 검사한다.
			for flag_id in background_by_flag.keys():
				var flag_text = str(flag_id)

				if has_flag(flag_text):
					return str(background_by_flag[flag_text])

	# ------------------------------------------------------------
	# 2순위: 기존 opened_background
	# ------------------------------------------------------------
	# 기존 방식 유지:
	# exits 중 하나라도 open_flag로 열린 상태라면 opened_background 사용.
	if not room.has("exits"):
		return background_path

	var exits = room["exits"]

	if typeof(exits) != TYPE_DICTIONARY:
		return background_path

	for direction in exits.keys():
		var exit_data = get_exit_data_from_room(room, direction)

		if exit_data.is_empty():
			continue

		if is_exit_unlocked(exit_data) and room.has("opened_background"):
			return str(room["opened_background"])

	# ------------------------------------------------------------
	# 3순위: 기본 background
	# ------------------------------------------------------------
	return background_path
# 현재 방 배경 이미지 갱신 함수
func update_room_background(room):
	var background_path = get_room_background_path(room)

	if background_path == "":
		return

	background.texture = load(background_path)
# 현재 방 이동 화살표 갱신 함수
func update_room_move_arrows(room):
	hide_all_move_arrows()

	if room.is_empty():
		return

	if not room.has("exits"):
		return

	var exits = room["exits"]

	if typeof(exits) != TYPE_DICTIONARY:
		return

	for direction in exits.keys():
		var exit_data = get_exit_data_from_room(room, direction)

		if exit_data.is_empty():
			continue

		# 잠겨 있고 아직 열리지 않은 출구는 화살표 표시 안 함
		if is_exit_blocked_for_movement(exit_data):
			continue

		if not move_arrows.has(direction):
			continue

		var arrow = move_arrows[direction]
		arrow.visible = true

		if exit_data.has("position"):
			arrow.position = Vector2(
				exit_data["position"][0],
				exit_data["position"][1]
			)
			arrow_base_positions[direction] = arrow.position
# 현재 방에서 사용할 BGM 설정 반환
#
# bgm이 없으면 기본 탐색 BGM을 사용한다.
# "stop": true이면 해당 방에서는 BGM을 재생하지 않는다.
func get_room_bgm_data(room):
	var result = {
		"path": DEFAULT_ROOM_BGM_PATH,
		"volume_db": DEFAULT_ROOM_BGM_VOLUME_DB,
		"loop": true,
		"stop": false
	}

	if room.is_empty():
		return result

	if not room.has("bgm"):
		return result

	var bgm_data = room["bgm"]

	# 간단히 문자열 경로만 지정하는 방식도 지원
	#
	# "bgm": "res://sounds/bgm17.mp3"
	if typeof(bgm_data) == TYPE_STRING:
		var simple_path = str(bgm_data).strip_edges()

		if simple_path != "":
			result["path"] = simple_path

		return result

	if typeof(bgm_data) != TYPE_DICTIONARY:
		push_warning(
			"room의 bgm 값이 Dictionary 또는 String이 아님: "
			+ current_room
		)
		return result

	if bool(bgm_data.get("stop", false)):
		result["stop"] = true
		result["path"] = ""
		return result

	var bgm_path = str(
		bgm_data.get(
			"path",
			DEFAULT_ROOM_BGM_PATH
		)
	).strip_edges()

	if bgm_path == "":
		bgm_path = DEFAULT_ROOM_BGM_PATH

	result["path"] = bgm_path
	result["volume_db"] = float(
		bgm_data.get(
			"volume_db",
			DEFAULT_ROOM_BGM_VOLUME_DB
		)
	)
	result["loop"] = bool(bgm_data.get("loop", true))

	return result
# 현재 방 데이터에 맞게 탐색 BGM 갱신
func update_room_bgm(room):
	if room.is_empty():
		return

	# 스토리 진행 중에는 story_events.json의 bgm 연출을 우선한다.
	# 스토리가 끝나고 update_room()이 다시 호출되면 방 BGM으로 복구된다.
	if is_story_playing:
		return

	# 전투 중에는 battle_scene의 전투 BGM을 사용한다.
	if battle_scene != null:
		return

	var bgm_data = get_room_bgm_data(room)

	# BGM이 없는 무음 방
	if bool(bgm_data.get("stop", false)):
		if bgm_player != null and bgm_player.playing:
			bgm_player.stop()

		current_bgm_path = ""
		return

	var target_path = str(bgm_data.get("path", "")).strip_edges()
	var target_volume_db = float(
		bgm_data.get(
			"volume_db",
			DEFAULT_ROOM_BGM_VOLUME_DB
		)
	)
	var target_loop = bool(bgm_data.get("loop", true))

	if target_path == "":
		return

	# 같은 음악을 사용하는 방끼리 이동할 때는
	# 음악을 처음부터 다시 시작하지 않고 볼륨만 갱신한다.
	if (
		current_bgm_path == target_path
		and bgm_player.stream != null
	):
		current_bgm_base_volume_db = target_volume_db
		apply_bgm_volume()

		if not bgm_player.playing:
			bgm_player.play()

		return

	# 다른 BGM으로 변경
	play_bgm(
		target_path,
		target_volume_db,
		target_loop
	)
# 현재 방 UI 갱신 함수
func update_room():
	# 전투 씬은 main 씬 위에 자식으로 추가된다.
	# 상호작용/스토리의 바깥쪽 await가 전투 시작 후 다시 이어져
	# update_room()을 호출하더라도 탐색 화살표와 투명 버튼을 재생성하지 않는다.
	if battle_scene != null:
		hide_all_move_arrows()
		set_interaction_buttons_disabled(true)
		return

	var room = get_current_room_data()

	if room.is_empty():
		return

	update_room_background(room)

	# 방별 탐색 BGM 갱신
	update_room_bgm(room)

	update_room_ambient_overlay(room)
	update_room_ambient_sound(room)
	update_room_idle_motion_setting(room)
	update_room_move_arrows(room)
	update_room_atmosphere(room)

	create_interaction_buttons(room)
	create_exit_buttons(room)
# 현재 방 분위기 갱신
func update_room_atmosphere(room):
	var target_color = DEFAULT_ATMOSPHERE_COLOR

	var data = room.get("atmosphere", {})

	if typeof(data) == TYPE_DICTIONARY:
		if not data.is_empty():
			var color_text = str(data.get("color", "#000000"))

			target_color = Color.from_string(
				color_text,
				Color.BLACK
			)

			target_color.a = clampf(
				float(data.get("alpha", 0.6)),
				0.0,
				1.0
			)

	atmosphere_fade.color = target_color
# 현재 방 idle motion 설정 갱신 함수
func update_room_idle_motion_setting(room):
	stop_room_idle_motion(true)

	if click_rect_debug_enabled:
		return

	if not room.has("idle_motion"):
		return

	var idle_data = room["idle_motion"]

	if typeof(idle_data) != TYPE_DICTIONARY:
		return

	room_idle_motion_enabled = bool(idle_data.get("enabled", true))

	if not room_idle_motion_enabled:
		return

	room_idle_motion_scale = max(float(idle_data.get("scale", 1.012)), 1.0)
	room_idle_motion_amplitude_x = float(idle_data.get("amplitude_x", 4.0))
	room_idle_motion_amplitude_y = float(idle_data.get("amplitude_y", 1.0))
	room_idle_motion_speed = max(float(idle_data.get("speed", 0.28)), 0.01)
	room_idle_motion_time = randf_range(0.0, 100.0)
	room_idle_motion_base_position = get_room_idle_motion_base_position(room_idle_motion_scale)

	background.scale = Vector2(room_idle_motion_scale, room_idle_motion_scale)
	background.position = room_idle_motion_base_position
# idle motion 기준 위치 계산 함수
func get_room_idle_motion_base_position(scale_value):
	var visual_size = background.size

	if visual_size.x <= 0.0 or visual_size.y <= 0.0:
		visual_size = get_viewport_rect().size

	return Vector2(
		-visual_size.x * (scale_value - 1.0) * 0.5,
		-visual_size.y * (scale_value - 1.0) * 0.5
	)
# idle motion 실행 가능 상태 확인 함수
func can_update_room_idle_motion():
	if click_rect_debug_enabled:
		return false

	if not room_idle_motion_enabled:
		return false

	if is_game_paused:
		return false

	if get_tree().paused:
		return false

	if is_moving:
		return false

	if is_interacting:
		return false

	if is_story_playing:
		return false

	if battle_scene != null:
		return false

	if is_inventory_open:
		return false

	if is_inventory_arrange_open:
		return false

	if is_document_popup_open:
		return false

	if is_input_prompt_open:
		return false

	if is_choosing:
		return false

	if fade.color.a > 0.01:
		return false

	return true
# idle motion 갱신 함수
func update_room_idle_motion(delta):
	if not can_update_room_idle_motion():
		return

	room_idle_motion_time += delta

	var offset = Vector2(
		sin(room_idle_motion_time * room_idle_motion_speed) * room_idle_motion_amplitude_x,
		sin(room_idle_motion_time * room_idle_motion_speed * 0.7) * room_idle_motion_amplitude_y
	)

	background.scale = Vector2(room_idle_motion_scale, room_idle_motion_scale)
	background.position = room_idle_motion_base_position + offset
# idle motion 정지 함수
func stop_room_idle_motion(reset_background):
	room_idle_motion_enabled = false
	room_idle_motion_time = 0.0

	if reset_background:
		background.scale = Vector2(1.0, 1.0)
		background.position = Vector2.ZERO
# 이동 화살표 마우스 입력 연결 함수
func setup_move_arrow_mouse_input():
	for direction in move_arrows.keys():
		var arrow = move_arrows[direction]

		if arrow == null:
			continue

		# TextureRect/Control이 마우스 입력을 받을 수 있게 설정
		arrow.mouse_filter = Control.MOUSE_FILTER_STOP

		var move_direction = str(direction)

		arrow.gui_input.connect(
			func(event):
				await handle_move_arrow_gui_input(event, move_direction)
		)
# 이동 화살표 클릭 처리 함수
func handle_move_arrow_gui_input(event, direction):
	if not event is InputEventMouseButton:
		return

	if not event.pressed:
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if not can_click_move_arrow():
		return

	get_viewport().set_input_as_handled()

	await try_move_to_exit(direction)
# 이동 화살표 클릭 가능 상태 확인 함수
func can_click_move_arrow():
	if battle_scene != null:
		return false

	if is_story_playing:
		return false

	if is_dialogue_showing:
		return false

	if is_choosing:
		return false

	if is_inventory_open:
		return false

	if is_inventory_arrange_open:
		return false

	if is_moving:
		return false

	if is_interacting:
		return false

	if is_game_paused:
		return false

	return true
# 방 분위기 오버레이 생성 함수
func setup_room_ambient_overlay():
	if room_ambient_overlay != null:
		return

	room_ambient_overlay = TextureRect.new()
	room_ambient_overlay.name = "RoomAmbientOverlay"
	room_ambient_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	room_ambient_overlay.offset_left = 0
	room_ambient_overlay.offset_top = 0
	room_ambient_overlay.offset_right = 0
	room_ambient_overlay.offset_bottom = 0
	room_ambient_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room_ambient_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	room_ambient_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room_ambient_overlay.visible = false
	room_ambient_overlay.z_index = 1

	# Background 자식으로 넣어서 배경 미세 이동/확대와 같이 움직이게 한다.
	background.add_child(room_ambient_overlay)
# 현재 방 분위기 오버레이 갱신 함수
func update_room_ambient_overlay(room):
	setup_room_ambient_overlay()
	clear_room_ambient_overlay()

	if not room.has("ambient_overlay"):
		return

	var overlay_data = room["ambient_overlay"]

	if typeof(overlay_data) != TYPE_DICTIONARY:
		return

	room_ambient_overlay_fps = max(float(overlay_data.get("fps", 6.0)), 0.1)
	room_ambient_overlay.modulate.a = clamp(float(overlay_data.get("alpha", 1.0)), 0.0, 1.0)

	var frame_paths = get_room_ambient_overlay_frame_paths(overlay_data)

	for frame_path in frame_paths:
		var path_text = str(frame_path)

		if path_text == "":
			continue

		if not ResourceLoader.exists(path_text):
			push_warning("방 분위기 오버레이 이미지 없음: " + path_text)
			continue

		var texture = load(path_text)

		if texture == null:
			push_warning("방 분위기 오버레이 이미지 로드 실패: " + path_text)
			continue

		room_ambient_overlay_frames.append(texture)

	if room_ambient_overlay_frames.is_empty():
		return

	room_ambient_overlay_frame_index = 0
	room_ambient_overlay_frame_timer = 0.0
	room_ambient_overlay.texture = room_ambient_overlay_frames[0]
	room_ambient_overlay.visible = true
# 방 분위기 오버레이 프레임 경로 목록 생성 함수
func get_room_ambient_overlay_frame_paths(overlay_data):
	var result = []

	if overlay_data.has("frames"):
		var frames = overlay_data["frames"]

		if typeof(frames) != TYPE_ARRAY:
			return result

		for frame_path in frames:
			var path_text = str(frame_path)

			if path_text != "":
				result.append(path_text)

		return result

	if overlay_data.has("frame_pattern"):
		var frame_pattern = str(overlay_data.get("frame_pattern", ""))
		var frame_start = int(overlay_data.get("frame_start", 1))
		var frame_count = int(overlay_data.get("frame_count", 0))

		if frame_pattern == "" or frame_count <= 0:
			return result

		for i in range(frame_count):
			result.append(frame_pattern % int(frame_start + i))

		return result

	if overlay_data.has("path"):
		var single_path = str(overlay_data.get("path", ""))

		if single_path != "":
			result.append(single_path)

	return result
# 방 분위기 오버레이 초기화 함수
func clear_room_ambient_overlay():
	room_ambient_overlay_frames.clear()
	room_ambient_overlay_frame_index = 0
	room_ambient_overlay_frame_timer = 0.0

	if room_ambient_overlay == null:
		return

	room_ambient_overlay.texture = null
	room_ambient_overlay.visible = false
	room_ambient_overlay.modulate.a = 1.0
# 방 분위기 오버레이 애니메이션 가능 상태 확인 함수
func can_update_room_ambient_overlay():
	if room_ambient_overlay == null:
		return false

	if not room_ambient_overlay.visible:
		return false

	if is_story_playing:
		return false

	if battle_scene != null:
		return false

	if get_tree().paused:
		return false

	return true
# 방 분위기 오버레이 애니메이션 갱신 함수
func update_room_ambient_overlay_animation(delta):
	if not can_update_room_ambient_overlay():
		return

	if room_ambient_overlay_frames.size() <= 1:
		return

	room_ambient_overlay_frame_timer += delta

	var frame_time = 1.0 / room_ambient_overlay_fps

	if room_ambient_overlay_frame_timer < frame_time:
		return

	room_ambient_overlay_frame_timer = 0.0
	room_ambient_overlay_frame_index += 1

	if room_ambient_overlay_frame_index >= room_ambient_overlay_frames.size():
		room_ambient_overlay_frame_index = 0

	room_ambient_overlay.texture = room_ambient_overlay_frames[room_ambient_overlay_frame_index]
# 방 분위기 루프 사운드 플레이어 생성 함수
func setup_room_ambient_sound_player():
	if room_ambient_sound_player != null:
		return

	room_ambient_sound_player = AudioStreamPlayer.new()
	room_ambient_sound_player.name = "RoomAmbientSoundPlayer"
	room_ambient_sound_player.volume_db = -24.0
	room_ambient_sound_player.set_meta("base_volume_db", -24.0)

	add_child(room_ambient_sound_player)
# 현재 방 분위기 사운드 갱신 함수
func update_room_ambient_sound(room):
	setup_room_ambient_sound_player()

	if not room.has("ambient_sound"):
		stop_room_ambient_sound()
		return

	var sound_data = room["ambient_sound"]

	if typeof(sound_data) != TYPE_DICTIONARY:
		stop_room_ambient_sound()
		return

	var sound_path = str(sound_data.get("path", ""))

	if sound_path == "":
		stop_room_ambient_sound()
		return

	var volume_db = float(sound_data.get("volume_db", -24.0))
	var loop = bool(sound_data.get("loop", true))

	# 같은 방 분위기음이 이미 재생 중이면 다시 처음부터 재생하지 않고 볼륨만 갱신한다.
	if current_room_ambient_sound_path == sound_path and room_ambient_sound_player.playing:
		room_ambient_sound_player.set_meta("base_volume_db", volume_db)
		apply_sfx_volume_to_player(room_ambient_sound_player)
		return

	if not ResourceLoader.exists(sound_path):
		push_warning("방 분위기 사운드 파일 없음: " + sound_path)
		stop_room_ambient_sound()
		return

	var stream = load(sound_path)

	if stream == null:
		push_warning("방 분위기 사운드 로드 실패: " + sound_path)
		stop_room_ambient_sound()
		return

	# 다른 곳에서 같은 리소스를 쓸 수도 있으니 복제해서 loop 설정을 적용한다.
	stream = stream.duplicate()

	if stream is AudioStreamMP3:
		stream.loop = loop
	elif stream is AudioStreamOggVorbis:
		stream.loop = loop

	current_room_ambient_sound_path = sound_path
	room_ambient_sound_player.stream = stream
	room_ambient_sound_player.set_meta("base_volume_db", volume_db)
	apply_sfx_volume_to_player(room_ambient_sound_player)
	room_ambient_sound_player.play()
# 방 분위기 사운드 정지 함수
func stop_room_ambient_sound():
	current_room_ambient_sound_path = ""

	if room_ambient_sound_player == null:
		return

	room_ambient_sound_player.stop()
	room_ambient_sound_player.stream = null
# 현재 방을 변경하고 방 UI를 갱신하는 함수
func apply_room_change(target_room):
	# 방이 실제로 바뀔 때만 enter story 중복 실행 방지 기록을 초기화한다.
	# 같은 방의 UI를 새로 고치는 경우에는 초기화하지 않는다.
	if current_room != target_room:
		room_enter_story_checked.clear()

	current_room = target_room
	update_room()
# 방 이동 후 방 진입 스토리 이벤트를 처리하는 함수
#
# 실제 진입 스토리가 하나라도 실행되었다면 true,
# 실행되지 않았다면 false를 반환한다.
func handle_room_enter_story_after_move():
	var ran_enter_story = await check_room_enter_story()

	return bool(ran_enter_story)
# 랜덤 인카운터 안전 이동 횟수 설정 함수
# 기존 쿨다운보다 작은 값으로 덮어쓰지 않는다.
func set_random_encounter_cooldown(steps):
	var safe_steps = max(int(steps), 0)

	random_encounter_cooldown_steps = max(
		random_encounter_cooldown_steps,
		safe_steps
	)
# 방 이동 후 랜덤 인카운터를 처리하는 함수
# 랜덤 인카운터가 시작되면 true 반환
func handle_random_encounter_after_move():
	if random_encounter_cooldown_steps > 0:
		random_encounter_cooldown_steps -= 1
		return false

	if is_story_playing:
		return false

	var encounter_started = await check_random_encounter()

	if encounter_started:
		return true

	return false
# 방 이동 후 이동 입력 잠금을 해제하는 함수
func finish_room_move_input_lock(
	wait_time = 1.5
):
	if not is_inside_tree():
		return

	var safe_wait_time = max(
		float(wait_time),
		0.0
	)

	if safe_wait_time > 0.0:
		await get_tree().create_timer(
			safe_wait_time
		).timeout

	if not is_inside_tree():
		return

	is_moving = false
# 방 이동 함수
func move_to_room(target_room, use_shake, direction):
	if get_room_data_by_id(target_room).is_empty():
		return

	# 이동 중에는 추가 입력을 막음
	is_moving = true
	
	# 현재 방/출구 기준 걷기 사운드 데이터 가져오기
	var room = get_current_room_data()
	var exit_data = get_exit_data_from_room(room, direction)
	var footstep_data = get_move_footstep_data(room, exit_data)

	# use_shake가 true면 흔들림 사용, false면 암전만 사용
	await effect(true, use_shake, true, direction, footstep_data)
	
	# 실제 방 변경 및 UI 갱신
	apply_room_change(target_room)

	# 방 진입 시 스토리 이벤트 확인
	#
	# 실제 스토리가 실행되었는지를 받아서,
	# 스토리가 실행되지 않은 방에서만 이름을 표시한다.
	var ran_enter_story = (
		await handle_room_enter_story_after_move()
	)

	# 방 진입 스토리가 실행되지 않았을 때만
	# 현재 방 이름을 화면 중앙에 표시한다.
	var showed_room_name = false

	if not ran_enter_story:
		var entered_room = get_current_room_data()

		showed_room_name = await show_room_name(
			entered_room
		)
	
	# 방 진입 스토리 도중 게임오버/전투/씬 전환이 발생했으면
	# 이후 방 이동 후처리를 진행하지 않는다.
	if not is_inside_tree():
		return

	if story_event_should_stop:
		is_moving = false
		return

	if battle_scene != null:
		is_moving = false
		return
	
	# 랜덤 인카운터 체크
	var encounter_started = await handle_random_encounter_after_move()

	if encounter_started:
		is_moving = false
		return
	
	# 방 이름 연출을 이미 기다렸다면 추가 잠금은 짧게 한다.
	if showed_room_name:
		await finish_room_move_input_lock(0.2)
	else:
		await finish_room_move_input_lock(1.5)
# 방향키 입력을 받아 exits 데이터 기준으로 방 이동하는 함수
func try_move_to_exit(direction):
	var room = get_current_room_data()

	if room.is_empty():
		return

	var exit_data = get_exit_data_from_room(room, direction)

	# 현재 방에 해당 방향 출구가 없으면 방별/방향별 막힌 길 대사 출력
	if exit_data.is_empty():
		await show_dialogue(get_no_exit_message(room, direction))
		return

	# 잠겨 있고 아직 열리지 않은 출구는 방향키로 처리하지 않음
	# 잠긴 문은 마우스 클릭으로만 상호작용
	if is_exit_blocked_for_movement(exit_data):
		return

	var target_room = get_exit_target_room(exit_data)

	if target_room == "":
		push_error("출구 target 값이 없음: " + current_room + " / " + str(direction))
		return

	var use_shake = should_use_exit_shake(exit_data)

	await move_to_room(target_room, use_shake, direction)
# 현재 방에 생성된 상호작용 버튼들을 전부 제거
func clear_interaction_buttons():
	# queue_free()만 호출하면 노드는 현재 프레임이 끝날 때까지 트리에 남아 있다.
	# 그 사이 update_room() 뒤에서 버튼이 다시 활성화되면,
	# 이미 사라져야 할 상호작용이 빠른 연타로 한 번 더 실행될 수 있다.
	for child in interaction_buttons.get_children():
		if child is BaseButton:
			child.disabled = true

		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

		# 트리에서 즉시 분리해 같은 프레임의 추가 GUI 입력도 받지 못하게 한다.
		interaction_buttons.remove_child(child)
		child.queue_free()
# 방 데이터에서 interactions Dictionary 가져오기 함수
func get_interactions_from_room(room, show_error = false):
	if room.is_empty():
		return {}

	if not room.has("interactions"):
		return {}

	var interactions = room["interactions"]

	if typeof(interactions) != TYPE_DICTIONARY:
		if show_error:
			push_error("interactions 데이터가 Dictionary가 아님: " + str(current_room))
		return {}

	return interactions
# 방 데이터에서 특정 interaction 데이터 가져오기 함수
func get_interaction_data_from_room(room, interaction_id, show_error = false):
	var interactions = get_interactions_from_room(room, show_error)

	if interactions.is_empty():
		return {}

	if not interactions.has(interaction_id):
		if show_error:
			push_error("존재하지 않는 interaction: " + str(current_room) + " / " + str(interaction_id))
		return {}

	var interaction_data = interactions[interaction_id]

	if typeof(interaction_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("interaction 데이터가 Dictionary가 아님: " + str(current_room) + " / " + str(interaction_id))
		return {}

	return interaction_data
# interaction 조건용 flag 목록 가져오기 함수
func get_interaction_condition_flags(interaction, key_name):
	var result = []

	if interaction == null:
		return result

	if typeof(interaction) != TYPE_DICTIONARY:
		return result

	if not interaction.has(key_name):
		return result

	var value = interaction[key_name]

	if typeof(value) == TYPE_STRING:
		var flag_id = str(value)

		if flag_id != "":
			result.append(flag_id)

	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value)

			if flag_id != "":
				result.append(flag_id)

	return result
# interaction 버튼을 현재 상태에서 보여줄지 확인하는 함수
func should_show_interaction(interaction):
	if interaction == null:
		return false

	if typeof(interaction) != TYPE_DICTIONARY:
		return false

	# 특정 flag가 있으면 숨김
	# 예: "hide_if_flag": "opened_classroom_2"
	for flag_id in get_interaction_condition_flags(interaction, "hide_if_flag"):
		if has_flag(flag_id):
			return false

	# 특정 flag가 있어야만 표시
	# 예: "show_if_flag": "some_flag"
	var show_if_flags = get_interaction_condition_flags(interaction, "show_if_flag")

	if show_if_flags.size() > 0:
		var has_any_required_flag = false

		for flag_id in show_if_flags:
			if has_flag(flag_id):
				has_any_required_flag = true
				break

		if not has_any_required_flag:
			return false

	# 특정 flag가 없을 때만 표시
	# 예: "required_flag_missing": "opened_classroom_2"
	for flag_id in get_interaction_condition_flags(interaction, "required_flag_missing"):
		if has_flag(flag_id):
			return false

	# 특정 flag가 있을 때만 표시
	# 예: "required_flag": "prologue_part_2_done"
	for flag_id in get_interaction_condition_flags(interaction, "required_flag"):
		if not has_flag(flag_id):
			return false

	return true
# 방 데이터에서 진입 스토리 이벤트 ID 가져오기 함수
func get_room_enter_story_id(room):
	if room.is_empty():
		return ""

	if not room.has("enter_story"):
		return ""

	var enter_story = room["enter_story"]

	# 새/단순 구조:
	# "enter_story": "story_event_id"
	if typeof(enter_story) == TYPE_STRING:
		return enter_story

	# 기존/상세 구조:
	# "enter_story": {
	#     "event": "story_event_id",
	#     "required_flag_missing": "..."
	# }
	if typeof(enter_story) == TYPE_DICTIONARY:
		return str(enter_story.get("event", ""))

	push_error("enter_story 데이터 타입이 올바르지 않음: " + str(current_room))
	return ""
# 방 진입 스토리 이벤트 실행 조건 확인 함수
func can_run_room_enter_story(room):
	if room.is_empty():
		return false

	if not room.has("enter_story"):
		return false

	var enter_story = room["enter_story"]

	# enter_story가 문자열이면 별도 조건 없음
	if typeof(enter_story) == TYPE_STRING:
		return true

	if typeof(enter_story) != TYPE_DICTIONARY:
		return false

	# 특정 플래그가 있을 때만 실행
	if enter_story.has("required_flag"):
		var required_flag = str(enter_story.get("required_flag", ""))

		if required_flag != "" and not has_flag(required_flag):
			return false

	# 특정 플래그가 없을 때만 실행
	if enter_story.has("required_flag_missing"):
		var missing_flag = str(enter_story.get("required_flag_missing", ""))

		if missing_flag != "" and has_flag(missing_flag):
			return false

	return true

# ============================================================
# 대사, 상호작용, 이벤트 함수 모음
# ============================================================

# story_event_id 기준으로 스토리 이벤트 데이터 가져오기 함수
func get_story_event_data_by_id(story_event_id, show_error = true):
	if typeof(story_event_id) != TYPE_STRING:
		if show_error:
			push_error("스토리 이벤트 ID가 String이 아님: " + str(story_event_id))
		return {}

	if story_event_id == "":
		if show_error:
			push_error("스토리 이벤트 ID가 비어있음")
		return {}

	if not story_events.has(story_event_id):
		if show_error:
			push_error("존재하지 않는 스토리 이벤트: " + str(story_event_id))
		return {}

	var story_event_data = story_events[story_event_id]

	if typeof(story_event_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("스토리 이벤트 데이터가 Dictionary가 아님: " + str(story_event_id))
		return {}

	return story_event_data
# 대사 글자 출력 사운드 재생 함수
func play_dialogue_type_sound():
	# 현재는 ChoiceSound의 오디오 파일을 글자 출력 사운드로 재사용한다.
	if dialogue_type_sound == null:
		return

	if dialogue_type_sound.stream == null:
		return

	# 같은 AudioStreamPlayer를 계속 play()하면 소리가 끊기거나 재시작되어
	# 글자마다 "딱딱딱" 들리지 않을 수 있다.
	# 그래서 임시 AudioStreamPlayer를 만들어 겹쳐 재생한다.
	var temp_player = AudioStreamPlayer.new()
	temp_player.stream = dialogue_type_sound.stream
	temp_player.volume_db = dialogue_type_sound.volume_db
	temp_player.pitch_scale = dialogue_type_sound.pitch_scale
	
	# 현재 SFX 볼륨 설정 적용
	apply_sfx_volume_to_player(temp_player)

	add_child(temp_player)

	temp_player.play()

	# 사운드 재생이 끝나면 임시 노드 제거
	temp_player.finished.connect(
		func():
			temp_player.queue_free()
	)
# 대사 출력 함수
func show_dialogue(text, mode = "normal"):
	# - 글자를 한 글자씩 출력
	# - 출력 중 입력하면 전체 문장 즉시 표시
	# - 출력 완료 후 입력하면 대사창 종료
	
	# 빠른 연타나 잘못 겹친 이벤트가 show_dialogue()를 동시에 호출하더라도
	# 공유 변수(is_dialogue_showing/dialogue_finished)가 서로 덮어쓰이지 않게
	# 앞의 대사가 완전히 끝날 때까지 다음 대사를 대기시킨다.
	while is_dialogue_showing:
		if not is_inside_tree() or is_quitting_to_title:
			return

		await get_tree().process_frame

	dialogue_run_serial += 1
	var current_dialogue_run_serial = dialogue_run_serial

	# 대화창 레이아웃 변경
	set_dialogue_layout(mode)

	if mode != "npc" and mode != "story":
		clear_speaker_ui()

	is_dialogue_showing = true
	dialogue_finished = false
	is_typing = true
	typing_finished = false

	$DialogueBox.visible = true
	$DialogueBox/DialogueText.text = ""

	var current_text = ""
	
	for i in text.length():
		if typing_finished:
			break
			
		if not is_inside_tree() or is_quitting_to_title:
			return

		current_text += text[i]
		$DialogueBox/DialogueText.text = current_text

		# 글자마다 타이핑 사운드 재생
		play_dialogue_type_sound()

		# 타이핑 속도 0.04
		await get_tree().create_timer(0.05).timeout
		
		if not is_inside_tree() or is_quitting_to_title:
			return

	$DialogueBox/DialogueText.text = text
	is_typing = false
	typing_finished = true

	while not dialogue_finished:
		if not is_inside_tree() or is_quitting_to_title:
			return

		# 다른 코드가 현재 대사 세션을 강제로 교체한 경우
		# 이전 세션이 공용 상태를 정리하지 않게 한다.
		if current_dialogue_run_serial != dialogue_run_serial:
			return

		await get_tree().process_frame

	if current_dialogue_run_serial != dialogue_run_serial:
		return

	$DialogueBox.visible = false
	is_dialogue_showing = false
	dialogue_finished = false
# 현재 선택된 항목이 화면에 보이도록 시작 위치 조절
func update_choice_scroll():
	if choice_index < choice_scroll_start:
		choice_scroll_start = choice_index

	if choice_index >= choice_scroll_start + CHOICE_VISIBLE_COUNT:
		choice_scroll_start = (
			choice_index
			- CHOICE_VISIBLE_COUNT
			+ 1
		)

	var max_scroll_start = max(
		current_choices.size() - CHOICE_VISIBLE_COUNT,
		0
	)

	choice_scroll_start = clamp(
		choice_scroll_start,
		0,
		max_scroll_start
	)
# 선택지 함수
func show_choices(choices):
	set_dialogue_layout("choice")

	is_choosing = true
	choice_index = 0
	choice_scroll_start = 0
	current_choices = choices

	$DialogueBox.visible = true
	choice_box.visible = true

	update_choice_ui()

	while is_choosing:
		if not is_inside_tree() or is_quitting_to_title:
			return -1

		await get_tree().process_frame

	choice_box.visible = false
	$DialogueBox.visible = false

	return choice_index
# 선택지 목록 표시 갱신 함수
func update_choice_ui():
	update_choice_scroll()

	for label_index in choice_labels.size():
		var choice_data_index = (
			choice_scroll_start
			+ label_index
		)

		if choice_data_index < current_choices.size():
			choice_labels[label_index].visible = true
			choice_labels[label_index].text = get_choice_text(
				choice_data_index
			)
		else:
			choice_labels[label_index].visible = false
			choice_labels[label_index].text = ""
# 현재 선택된 선택지 앞에 화살표를 붙이는 함수
func get_choice_text(index):
	if index < 0:
		return ""

	if index >= current_choices.size():
		return ""

	var choice = current_choices[index]
	var choice_text = get_choice_data_text(choice)

	if choice_text == "":
		return ""

	if index == choice_index:
		return "▶ " + choice_text

	return "  " + choice_text
# 상호작용 실행 함수
func run_interaction(interaction_id):
	# 같은 프레임의 중복 클릭뿐 아니라 대사/이동/스토리 중 남아 있는
	# 오래된 투명 버튼의 입력도 모두 차단한다.
	if (
		is_interacting
		or is_dialogue_showing
		or is_choosing
		or is_moving
		or is_story_playing
		or is_inventory_open
		or is_inventory_arrange_open
		or is_document_popup_open
		or is_input_prompt_open
	):
		return

	var room = get_current_room_data()

	if room.is_empty():
		return

	var interaction = get_interaction_data_from_room(
		room,
		interaction_id,
		true
	)

	if interaction.is_empty():
		return

	# 버튼이 생성된 뒤 flag가 바뀌었을 수 있으므로 실행 직전에도 조건을 재검사한다.
	# hide_if_flag가 이미 켜진 일회성 사물함 같은 상호작용의 재실행을 막는다.
	if not should_show_interaction(interaction):
		return

	interaction_run_serial += 1
	var current_interaction_run_serial = interaction_run_serial

	active_interaction_id = str(interaction_id)
	is_interacting = true
	set_interaction_buttons_disabled(true)

	if interaction.has("events"):
		await run_events(interaction["events"])
	else:
		push_error("events가 없는 interaction: " + str(interaction_id))

	# 이후 다른 상호작용 실행으로 교체된 경우 이전 실행이 잠금을 풀지 않게 한다.
	if current_interaction_run_serial != interaction_run_serial:
		return

	if not is_inside_tree() or is_quitting_to_title:
		return

	# unlock_exit 같은 일반 상호작용 안에서 enter_story가 실행되고,
	# 그 스토리가 전투를 시작하면 await가 끝난 뒤 이 함수로 다시 돌아온다.
	# 이때 update_room()을 호출하면 전투 위에 탐색 화살표가 다시 표시된다.
	if battle_scene != null or is_story_playing:
		is_interacting = false
		active_interaction_id = ""
		return

	# 먼저 실행 잠금을 해제한 뒤 방 UI를 새로 만든다.
	# 새로 생성된 버튼은 기본 enabled 상태이며,
	# 제거 예약된 옛 버튼을 다시 활성화하는 과정이 생기지 않는다.
	is_interacting = false
	active_interaction_id = ""

	update_room()
	set_interaction_buttons_disabled(false)

	# 상호작용 결과로 flag가 켜졌을 수 있으므로,
	# 현재 room의 enter_stories 조건을 다시 검사한다.
	await check_room_enter_story()
# 상호작용 중 버튼 클릭 안되게 막는 함수
func set_interaction_buttons_disabled(disabled):
	for child in interaction_buttons.get_children():
		if not is_instance_valid(child):
			continue

		if child.is_queued_for_deletion():
			continue

		if child is BaseButton:
			child.disabled = disabled
# 플래그 보유 여부 확인 함수
func has_flag(flag_id):
	return flags.has(flag_id) and flags[flag_id] == true
# 플래그 제거 함수
func clear_flag(flag_id):
	var flag_text = str(flag_id).strip_edges()

	if flag_text == "":
		return

	if flags.has(flag_text):
		flags.erase(flag_text)
		print("플래그 제거: " + flag_text)
# 플래그 설정 함수
func set_flag(flag_id):
	flags[flag_id] = true
	print("플래그 설정: " + flag_id)
# rooms.json의 interactions 데이터를 읽어서 클릭 영역 버튼을 자동 생성
func create_interaction_buttons(room):
	clear_interaction_buttons()

	var interactions = get_interactions_from_room(room)

	if interactions.is_empty():
		return

	for interaction_id in interactions.keys():
		var interaction = get_interaction_data_from_room(room, interaction_id)

		if interaction.is_empty():
			continue
			
		# 현재 flag 조건상 표시되지 않아야 하는 상호작용은 버튼 생성하지 않음
		if not should_show_interaction(interaction):
			continue

		# click_rect가 없는 상호작용은 버튼 생성하지 않음
		if not interaction.has("click_rect"):
			continue

		var rect = interaction["click_rect"]

		if typeof(rect) != TYPE_ARRAY:
			continue

		if rect.size() < 4:
			continue

		var button = Button.new()

		# 투명 상호작용 버튼이 Space 입력으로 다시 눌리지 않게 함
		button.focus_mode = Control.FOCUS_NONE
		button.position = Vector2(rect[0], rect[1])
		button.size = Vector2(rect[2], rect[3])

		# 투명 버튼처럼 사용
		button.text = ""
		if click_rect_debug_enabled:
			button.modulate.a = 0.25
		else:
			button.modulate.a = 0.0
		button.mouse_filter = Control.MOUSE_FILTER_STOP

		var target_interaction_id = str(interaction_id)

		button.pressed.connect(
			func():
				await run_interaction(target_interaction_id)
		)

		interaction_buttons.add_child(button)
# exits 데이터를 읽어서 잠긴 문 클릭 버튼 생성
func create_exit_buttons(room):
	if room.is_empty():
		return

	if not room.has("exits"):
		return

	var exits = room["exits"]

	if typeof(exits) != TYPE_DICTIONARY:
		return

	for direction in exits.keys():
		var exit_data = get_exit_data_from_room(room, direction)

		if exit_data.is_empty():
			continue

		# click_rect 없는 출구는 클릭 버튼 생성 안 함
		if not exit_data.has("click_rect"):
			continue

		# 잠겨 있고 아직 열리지 않은 출구만 마우스 클릭 버튼 생성
		if not is_exit_blocked_for_movement(exit_data):
			continue

		var rect = exit_data["click_rect"]

		if rect.size() < 4:
			continue

		var button = Button.new()
		button.focus_mode = Control.FOCUS_NONE

		button.position = Vector2(rect[0], rect[1])
		button.size = Vector2(rect[2], rect[3])

		button.text = ""
		button.modulate.a = 0.0
		button.mouse_filter = Control.MOUSE_FILTER_STOP

		var exit_direction = str(direction)

		button.pressed.connect(
			func():
				await run_exit_interaction(exit_direction)
		)

		interaction_buttons.add_child(button)
# 잠긴 문 상호작용 실행 함수
func run_exit_interaction(direction):
	if is_interacting or is_dialogue_showing or is_moving:
		return

	var room = get_current_room_data()

	if room.is_empty():
		return

	var exit_data = get_exit_data_from_room(room, direction)

	if exit_data.is_empty():
		return

	# 이미 열린 출구이거나 잠겨 있지 않은 출구면 바로 이동
	if not is_exit_blocked_for_movement(exit_data):
		var target_room = get_exit_target_room(exit_data)

		if target_room == "":
			push_error("출구 target 값이 없음: " + current_room + " / " + str(direction))
			return

		var use_shake = should_use_exit_shake(exit_data)

		await move_to_room(target_room, use_shake, direction)
		return

	is_interacting = true
	set_interaction_buttons_disabled(true)

	var required_item = str(exit_data.get("required_item", ""))
	var open_flag = exit_data.get("open_flag", "")
	var flag_to_set = ""

	if typeof(open_flag) == TYPE_STRING:
		# 기존: required_item을 쓰면 단일 open_flag를 설정한다.
		flag_to_set = open_flag.strip_edges()
	elif typeof(open_flag) == TYPE_ARRAY:
		# 배열은 조건 목록이다. 열쇠로 설정할 플래그 하나를 별도로 명시한다.
		var unlock_flag = exit_data.get("unlock_flag", "")

		if typeof(unlock_flag) == TYPE_STRING:
			flag_to_set = unlock_flag.strip_edges()

		# 잘못 설정된 unlock_flag로 열쇠가 소모되지 않게 방지한다.
		if flag_to_set != "" and not open_flag.has(flag_to_set):
			push_error("unlock_flag가 open_flag 배열 안에 없음: " + flag_to_set)
			flag_to_set = ""

	# 필요한 아이템과 설정할 플래그가 있고, 아직 그 플래그가 없는 경우만 사용
	if required_item != "" and has_item(required_item) and flag_to_set != "" and not has_flag(flag_to_set):
		play_unlock_exit_sound({}, exit_data, true)
		set_flag(flag_to_set)
		consume_item_by_id(required_item)

		if is_exit_unlocked(exit_data):
			await show_dialogue(MSG_DOOR_UNLOCK)
		else:
			await show_dialogue("잠금장치 하나를 해제했다.")

		await effect(false, false, true, "")
		update_room()

		set_interaction_buttons_disabled(false)
		is_interacting = false
		return

	# 조건이 부족하면 문이 잠긴 상태를 유지하고 열쇠는 소모하지 않는다.
	play_unlock_exit_sound({}, exit_data, false)
	await show_dialogue(MSG_DOOR_LOCKED)

	set_interaction_buttons_disabled(false)
	is_interacting = false
# 대화창 레이아웃 변경 함수
func set_dialogue_layout(mode):
	
	# choice
	if mode == "choice":
		speaker_portrait.visible = false
		speaker_name.visible = false
	
		$DialogueBox/DialogueText.position = Vector2(50, 40)
		$DialogueBox/DialogueText.size = Vector2(1600, 100)

		choice_box.visible = true
		choice_box.position = Vector2(50, 140)
		choice_box.size = Vector2(1600, 140)
	# npc
	elif mode == "npc":
		speaker_portrait.visible = true
		speaker_name.visible = true
		
		speaker_name.position = Vector2(280, 20)
		speaker_name.size = Vector2(400, 40)

		$DialogueBox/DialogueText.position = Vector2(290, 70)
		$DialogueBox/DialogueText.size = Vector2(1360, 180)

		choice_box.visible = false
	# stroy	
	elif mode == "story":
		speaker_portrait.visible = false
		speaker_name.visible = true

		speaker_name.position = Vector2(50, 25)
		speaker_name.size = Vector2(400, 40)

		$DialogueBox/DialogueText.position = Vector2(50, 80)
		$DialogueBox/DialogueText.size = Vector2(1600, 180)

		choice_box.visible = false
	# normal
	else:
		speaker_portrait.visible = false
		speaker_name.visible = false
		
		$DialogueBox/DialogueText.position = Vector2(50, 40)
		$DialogueBox/DialogueText.size = Vector2(1600, 220)

		choice_box.visible = false	
# NPC 대화 UI 초기화 함수
func clear_speaker_ui():
	speaker_portrait.visible = false
	speaker_name.visible = false
# character_id 기준으로 캐릭터 데이터 가져오기 함수
func get_character_data_by_id(character_id, show_error = true):
	if character_id == "":
		if show_error:
			push_error("캐릭터 ID가 비어있음")
		return {}

	if not characters.has(character_id):
		if show_error:
			push_error("존재하지 않는 캐릭터: " + str(character_id))
		return {}

	var character_data = characters[character_id]

	if typeof(character_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("캐릭터 데이터가 Dictionary가 아님: " + str(character_id))
		return {}

	return character_data
# character_id 기준으로 캐릭터 이름 가져오기 함수
func get_character_name_by_id(character_id):
	var character_data = get_character_data_by_id(character_id, false)

	if character_data.is_empty():
		return str(character_id)

	return str(character_data.get("name", character_id))
# character_id 기준으로 portrait Dictionary 가져오기 함수
func get_character_portrait_data_by_id(character_id):
	var character_data = get_character_data_by_id(character_id, false)

	if character_data.is_empty():
		return {}

	var portrait_data = character_data.get("portrait", {})

	if typeof(portrait_data) != TYPE_DICTIONARY:
		return {}

	return portrait_data
# character_id / emotion 기준으로 초상화 이미지 경로 가져오기 함수
func get_character_portrait_path(character_id, emotion = "normal"):
	var portrait_data = get_character_portrait_data_by_id(character_id)

	if portrait_data.is_empty():
		return ""

	return str(portrait_data.get(emotion, ""))
# character_id / emotion 기준으로 스탠딩 이미지 경로 가져오기 함수
func get_character_standing_path(character_id, emotion = "normal"):
	var character_data = get_character_data_by_id(character_id, false)

	if character_data.is_empty():
		return ""

	var standing_data = character_data.get("standing", {})

	if typeof(standing_data) != TYPE_DICTIONARY:
		return ""

	return str(standing_data.get(emotion, ""))
# NPC 대화 출력 함수
func show_npc_dialogue(character_id, emotion, text):
	var character_data = get_character_data_by_id(character_id)

	if character_data.is_empty():
		return

	speaker_name.text = get_character_name_by_id(character_id)
	
	var portrait_path = get_character_portrait_path(character_id, emotion)

	if portrait_path != "":
		speaker_portrait.texture = load(portrait_path)
	else:
		speaker_portrait.texture = null

	await show_dialogue(text, "npc")

# ============================================================
# 조건부 이벤트 분기 함수 모음
# ============================================================

# 조건부 이벤트에서 사용할 플래그 목록 가져오기 
# 문자열 1개 또는 배열을 모두 지원한다.
func get_conditional_event_flags(condition_data, key_name):
	var result = []

	if condition_data == null:
		return result

	if typeof(condition_data) != TYPE_DICTIONARY:
		return result

	if not condition_data.has(key_name):
		return result

	var value = condition_data[key_name]

	# 플래그 하나만 지정한 경우
	if typeof(value) == TYPE_STRING:
		var flag_id = str(value).strip_edges()

		if flag_id != "":
			result.append(flag_id)

	# 플래그 여러 개를 배열로 지정한 경우
	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value).strip_edges()

			if flag_id != "":
				result.append(flag_id)

	return result
# 조건부 이벤트 branch가 현재 플래그와 아이템 조건에 일치하는지 확인
func is_conditional_event_branch_matched(branch):
	if branch == null:
		return false

	if typeof(branch) != TYPE_DICTIONARY:
		return false

	# required_flag에 등록된 플래그는 전부 있어야 한다.
	#
	# "required_flag": "flag_a"
	# "required_flag": ["flag_a", "flag_b"]
	for flag_id in get_conditional_event_flags(
		branch,
		"required_flag"
	):
		if not has_flag(flag_id):
			return false

	# required_flag_missing에 등록된 플래그는 전부 없어야 한다.
	#
	# "required_flag_missing": "flag_a"
	# "required_flag_missing": ["flag_a", "flag_b"]
	for flag_id in get_conditional_event_flags(
		branch,
		"required_flag_missing"
	):
		if has_flag(flag_id):
			return false

	# required_item은 가방에 있는지 확인만 한다. 실제 소모는 item_payment에서 처리한다.
	# 문자열은 한 종류, 배열은 각 종류를 모두 1개 이상 보유해야 한다.
	if branch.has("required_item"):
		var required_items = get_conditional_event_flags(branch, "required_item")
		if required_items.is_empty():
			return false
		for item_id in required_items:
			if get_inventory_item_count(item_id) < 1:
				return false

	return true
# 조건부 이벤트 branch의 events 배열 가져오기
func get_conditional_event_branch_events(branch):
	if branch == null:
		return []

	if typeof(branch) != TYPE_DICTIONARY:
		return []

	var branch_events = branch.get("events", [])

	if typeof(branch_events) != TYPE_ARRAY:
		return []

	return branch_events
# 조건부 이벤트 실행
#
# branches를 위에서부터 검사하며,
# 처음 조건이 맞는 branch 하나만 실행한다.
#
# 조건에 맞는 branch가 없으면 default_events를 실행한다.
func run_conditional_events(event, is_story = false):
	if event == null:
		return

	if typeof(event) != TYPE_DICTIONARY:
		return

	var branches = event.get("branches", [])

	if typeof(branches) == TYPE_ARRAY:
		for branch in branches:
			if not is_conditional_event_branch_matched(branch):
				continue

			var branch_events = get_conditional_event_branch_events(
				branch
			)

			if branch_events.size() > 0:
				if is_story:
					await run_story_events(branch_events)
				else:
					await run_events(branch_events)

			# 조건이 맞는 첫 번째 branch만 실행
			return

	# 어떤 branch 조건에도 맞지 않은 경우
	var default_events = event.get("default_events", [])

	if typeof(default_events) != TYPE_ARRAY:
		return

	if default_events.size() > 0:
		if is_story:
			await run_story_events(default_events)
		else:
			await run_events(default_events)
# 일반 이벤트 1개 실행 함수 (상호작용 이벤트 json 연결 부분)
func run_single_event(event):
	if event == null:
		return

	if typeof(event) != TYPE_DICTIONARY:
		push_error("일반 이벤트 데이터가 Dictionary가 아님: " + str(event))
		return

	var event_type = event.get("type", "")

	if event_type == "text":
		var speaker_name_text = str(event.get("name", ""))
		var dialogue_text = str(event.get("text", ""))

		# name 값이 있으면 이름이 표시되는 대사로 출력
		if speaker_name_text != "":
			await show_story_dialogue(
				speaker_name_text,
				dialogue_text
			)
		else:
			await show_dialogue(dialogue_text)
		
	elif event_type == "sound":
		await play_story_sound(
			event.get("path", ""),
			float(event.get("volume_db", 0.0)),
			bool(event.get("wait", false)),
			event.get(
				"id",
				event.get("sound_id", "")
			),
			bool(event.get("loop", false))
		)

	elif event_type == "stop_sound":
		await run_stop_story_sound_event(event)	
	
	elif event_type == "document_popup":
		await run_document_popup_event(event)
		
	elif event_type == "document_dialogue":
		await run_document_dialogue_event(event)
		
	elif event_type == "input_prompt":
		await run_input_prompt_event(event)
		
	elif event_type == "open_storage":
		# initial_items는 해당 창고가 처음 생성될 때만 적용된다.
		# 이미 한 번 열었던 storage_id라면 기존 저장 내용을 그대로 사용한다.
		var storage_id = str(event.get("storage_id", ""))
		var initial_items = event.get("initial_items", event.get("items", []))
		var max_pages = int(event.get("max_pages", -1))

		var was_arrange_open = is_inventory_arrange_open

		open_storage(storage_id, initial_items, max_pages)

		# 창고가 정상적으로 열렸다면 창고를 닫을 때까지 대기한다.
		if (
			not was_arrange_open
			and is_inventory_arrange_open
			and inventory_arrange_mode == ARRANGE_MODE_STORAGE
		):
			await inventory_arrange_closed
		
	elif event_type == "shadow_offering":
		if not is_inventory_arrange_open and has_flag("shadow_contract"):
			last_offering_amount = 0
			open_inventory_arrange(ARRANGE_MODE_OFFERING, [])
			await inventory_arrange_closed
			if last_offering_amount > 0:
				await show_npc_dialogue("shadow", "normal", "네 정성을 받았다. 약속한 대가다.")
				play_battle_result_sound()
				await show_dialogue("늑대 피의 검우 %d개를 받았다." % last_offering_amount)

	elif event_type == "open_shop":
		# shops.json에 등록된 shop_id의 상점을 연다.
		var shop_id = str(event.get("shop_id", ""))

		open_shop(shop_id)

	elif event_type == "story_dialogue":
		await show_story_dialogue(
			event.get("name", ""),
			event.get("text", "")
		)
	
	elif event_type == "portrait":
		await show_npc_dialogue(
			event.get("character", ""),
			event.get("emotion", "normal"),
			event.get("text", "")
		)

	elif event_type == "save":
		await run_save_point()
	
	elif event_type == "save_to_slot":
		await run_event_save_to_slot(event)	

	elif event_type == "item_payment":
		await run_item_payment_event(event)
		
	elif event_type == "heal_player":
		await run_player_heal_event(event)

	elif event_type == "increase_max_hp":
		await run_increase_player_max_hp_event(event)
		
	elif event_type == "set_player_hp":
		if event.get("full_heal", false) == true:
			player_hp = get_current_player_max_hp()
		else:
			player_hp = int(event.get("hp", player_hp))
		player_hp = clamp(player_hp, 1, get_current_player_max_hp())
		update_player_status_ui()
		
	elif event_type == "item":
		var item_id = event.get("item", "")
		var count = int(event.get("count", 1))

		# 명시적으로 대체 보상 풀이 지정된 경우에만 중복 보상을 교체한다.
		var pool_id = str(event.get("fallback_pool", ""))
		if pool_id != "" and not get_item_data_by_id(item_id).is_empty() and should_block_duplicate_item_gain(item_id):
			var fallback_id = roll_weighted_reward(pool_id)
			if fallback_id != "":
				await show_dialogue(str(event.get("fallback_text", "이미 같은 보물을 가지고 있다. 대신 다른 것을 받았다.")))
				item_id = fallback_id
				count = 1

		var reward_results = await give_items_with_pending_loot([
			{
				"item": item_id,
				"count": count
			}
		])

		var gained_count = 0
		var duplicate_blocked = false

		for reward_result in reward_results:
			gained_count += int(reward_result.get("added", 0))
			gained_count += int(reward_result.get("remaining", 0))

			if bool(reward_result.get("duplicate_blocked", false)):
				duplicate_blocked = true

		# 정상 획득 또는 가방 공간 부족으로 정리 화면에 보낸 경우
		if gained_count > 0:
			play_battle_result_sound()

			if item_id == SHADOW_CURRENCY:
				await show_dialogue("%s %d개를 얻었다." % [get_item_name(item_id), gained_count])
			elif gained_count > 1:
				await show_dialogue(
					get_item_name(item_id)
					+ " "
					+ str(gained_count)
					+ "개"
					+ MSG_ITEM_GAINED_SUFFIX
				)
			else:
				await show_dialogue(
					get_item_name(item_id)
					+ MSG_ITEM_GAINED_SUFFIX
				)

		# 이미 소지한 비중첩 아이템이라 획득하지 못한 경우
		elif duplicate_blocked:
			var duplicate_text = str(
				event.get("duplicate_text", "")
			)

			if duplicate_text == "":
				duplicate_text = (
					get_item_name(item_id)
					+ " 은(는) 더 이상 획득할 수 없습니다."
				)

			await show_dialogue(duplicate_text)

		await open_inventory_arrange_if_pending_loot("loot")

	elif event_type == "flag":
		set_flag(event.get("flag", ""))
		
	elif event_type == "clear_flag":
		clear_flag(event.get("flag", ""))
	
	elif event_type == "conditional_events":
		await run_conditional_events(event)

	elif event_type == "choices":
		await run_event_choices(event.get("choices", []))
		
	elif event_type == "game_over":
		await run_story_game_over_event(event)
		
	elif event_type == "unlock_exit":
		await run_unlock_exit_event(event)

	else:
		push_error("알 수 없는 event type: " + str(event_type))
# 풀 데이터 검증: 잘못된 아이템 ID나 가중치로 금화만 소모되는 상황 방지
func get_valid_weighted_reward_entries(pool_id):
	var pool = reward_pools.get(pool_id, [])
	if typeof(pool) != TYPE_ARRAY or pool.is_empty():
		return []
	for entry in pool:
		if typeof(entry) != TYPE_DICTIONARY:
			return []
		var reward_id = str(entry.get("item", ""))
		var reward_data = get_item_data_by_id(reward_id)
		var weight = entry.get("weight", 0)
		if reward_data.is_empty() or reward_data.get("type", "") != "consumable":
			return []
		if not bool(reward_data.get("stackable", false)):
			return []
		if typeof(weight) != TYPE_INT and typeof(weight) != TYPE_FLOAT:
			return []
		if not is_finite(float(weight)) or float(weight) <= 0.0:
			return []
	return pool
# 가중치 합을 기준으로 아이템 하나를 추첨한다. 가중치는 합계 100일 필요가 없다.
func roll_weighted_reward(pool_id):
	var entries = get_valid_weighted_reward_entries(pool_id)
	if entries.is_empty():
		push_error("잘못된 보상 풀: " + str(pool_id))
		return ""
	var total = 0.0
	for entry in entries:
		total += float(entry["weight"])
	var roll = randf() * total
	for entry in entries:
		roll -= float(entry["weight"])
		if roll < 0.0:
			return str(entry["item"])
	return str(entries.back()["item"])
# 금화 소모 전에 직접 연결된 대체 보상 이벤트의 데이터 검증
func validate_payment_fallback_rewards(events):
	if typeof(events) != TYPE_ARRAY:
		return true
	for reward in events:
		if typeof(reward) != TYPE_DICTIONARY or reward.get("type", "") != "item":
			continue
		var pool_id = str(reward.get("fallback_pool", ""))
		if pool_id == "":
			continue
		if get_item_data_by_id(str(reward.get("item", ""))).is_empty() or get_valid_weighted_reward_entries(pool_id).is_empty():
			return false
	return true
# 아이템 지불 이벤트에서 요구 아이템 ID 가져오기
func get_item_payment_item_id(event):
	return str(event.get("item", event.get("item_id", "")))
# 아이템 지불 이벤트에서 요구 개수 가져오기
func get_item_payment_count(event):
	var count = int(event.get("count", event.get("amount", 1)))

	if count < 1:
		count = 1

	return count
# 아이템 지불 실패 대사 생성
func make_item_payment_fail_text(event, item_id, count):
	var fail_text = str(event.get("fail_text", ""))
	play_battle_result_sound()

	if fail_text != "":
		return fail_text

	var item_name = get_item_name(item_id)
	
	return item_name + " " + str(count) + "개가 부족하다."
# 아이템 지불 성공 대사 생성
func make_item_payment_success_text(event, item_id, count):
	var success_text = str(event.get("success_text", ""))
	play_battle_result_sound()

	if success_text != "":
		return success_text

	var item_name = get_item_name(item_id)
	
	return item_name + " " + str(count) + "개를 바쳤다."
# 아이템 일정 개수 요구/소모 후 성공/실패 이벤트 실행 함수
func run_item_payment_event(event):
	var item_id = get_item_payment_item_id(event)
	var required_count = get_item_payment_count(event)

	if item_id == "":
		push_error("item_payment 이벤트에 item 값이 없음")
		return

	var owned_count = get_inventory_item_count(item_id)

	# 아이템 부족
	if owned_count < required_count:
		var fail_events = event.get("fail_events", [])

		if typeof(fail_events) == TYPE_ARRAY and fail_events.size() > 0:
			await run_events(fail_events)
		else:
			await show_dialogue(make_item_payment_fail_text(event, item_id, required_count))

		return

	# 보상 풀 설정 오류가 발생했다면 거래를 완료하거나 금화를 차감하지 않는다.
	if not validate_payment_fallback_rewards(event.get("success_events", [])):
		push_error("item_payment 대체 보상 설정 오류")
		await show_dialogue("지금은 거래할 수 없다.")
		return

	# 아이템 충분함: 요구 개수만큼 제거
	var removed_count = remove_inventory_item_count_by_id(item_id, required_count)

	if removed_count < required_count:
		push_error("item_payment 소모 실패: " + str(item_id))
		return

	# 성공 효과음
	if item_sound != null:
		item_sound.play()

	# 성공 대사를 자동으로 출력할지 여부
	if bool(event.get("show_success_text", true)):
		await show_dialogue(make_item_payment_success_text(event, item_id, required_count))

	# 성공 후 이벤트 실행
	var success_events = event.get("success_events", [])

	if typeof(success_events) == TYPE_ARRAY and success_events.size() > 0:
		await run_events(success_events)
# 전투 결과 사운드 재생 함수
func play_battle_result_sound():
	if result_sound != null:
		result_sound.play()
# events 배열을 순서대로 실행하는 함수
func run_events(events):
	if typeof(events) != TYPE_ARRAY:
		push_error("일반 events 데이터가 Array가 아님")
		return

	for event in events:
		await run_single_event(event)
		
		# 게임오버 등 현재 이벤트 흐름 중단을 요청한 경우
		# 뒤쪽 이벤트는 실행하지 않는다.
		if story_event_should_stop:
			break
# 선택지 Dictionary에서 표시 텍스트 가져오기 함수
func get_choice_data_text(choice):
	if choice == null:
		return ""

	if typeof(choice) != TYPE_DICTIONARY:
		return ""

	return str(choice.get("text", ""))
# 선택지 Dictionary에서 실행 events 가져오기 함수
func get_choice_data_events(choice):
	if choice == null:
		return []

	if typeof(choice) != TYPE_DICTIONARY:
		return []

	var events = choice.get("events", [])

	if typeof(events) != TYPE_ARRAY:
		return []

	return events
# 선택지 Dictionary에서 이미 실행된 경우의 events 가져오기 함수
func get_choice_data_already_events(choice):
	if choice == null:
		return []

	if typeof(choice) != TYPE_DICTIONARY:
		return []

	var events = choice.get("already_events", [])

	if typeof(events) != TYPE_ARRAY:
		return []

	return events
# 선택지 Dictionary에서 flag 값 가져오기 함수
func get_choice_data_flag(choice):
	if choice == null:
		return ""

	if typeof(choice) != TYPE_DICTIONARY:
		return ""

	return str(choice.get("flag", ""))
# 선택지 데이터가 유효한지 확인하는 함수
func is_valid_choice_data(choice):
	if choice == null:
		return false

	if typeof(choice) != TYPE_DICTIONARY:
		return false

	if get_choice_data_text(choice) == "":
		return false

	return true
# 선택지가 현재 플래그 조건에서 표시 가능한지 확인
#
# required_flag:
# - 등록된 플래그를 모두 가지고 있어야 표시
#
# required_flag_missing:
# - 등록된 플래그를 모두 가지고 있지 않아야 표시
#
# 조건이 없으면 기존처럼 항상 표시한다.
func can_show_choice_data(choice):
	if not is_valid_choice_data(choice):
		return false

	# required_flag는 전부 있어야 한다.
	#
	# 문자열 하나:
	# "required_flag": "got_key"
	#
	# 배열:
	# "required_flag": ["got_key", "met_npc"]
	for flag_id in get_conditional_event_flags(
		choice,
		"required_flag"
	):
		if not has_flag(flag_id):
			return false

	# required_flag_missing은 전부 없어야 한다.
	#
	# 문자열 하나:
	# "required_flag_missing": "already_received"
	#
	# 배열:
	# "required_flag_missing": [
	#     "already_received",
	#     "quest_failed"
	# ]
	for flag_id in get_conditional_event_flags(
		choice,
		"required_flag_missing"
	):
		if has_flag(flag_id):
			return false

	return true
# 일반 이벤트 선택지 실행 함수
func run_event_choices(choices):
	if typeof(choices) != TYPE_ARRAY:
		push_error("선택지 데이터가 Array가 아님")
		return

	var valid_choices = []

	for choice in choices:
		if can_show_choice_data(choice):
			valid_choices.append(choice)

	if valid_choices.size() == 0:
		return

	var selected_index = await show_choices(valid_choices)

	if selected_index < 0:
		return

	if selected_index >= valid_choices.size():
		return

	var selected_choice = valid_choices[selected_index]
	var choice_flag = get_choice_data_flag(selected_choice)

	if choice_flag != "" and has_flag(choice_flag):
		var already_events = get_choice_data_already_events(selected_choice)

		if already_events.size() > 0:
			await run_events(already_events)

		return

	var choice_events = get_choice_data_events(selected_choice)

	if choice_events.size() > 0:
		await run_events(choice_events)

	if choice_flag != "":
		set_flag(choice_flag)
# 스토리 스탠딩 위치 이름을 실제 좌표로 변환하는 함수
func get_default_story_standing_position(position_name):
	match str(position_name):
		"left":
			return Vector2(100, 200)

		"right":
			return Vector2(1300, 200)

		"center":
			return Vector2(800, 200)

		_:
			push_warning("알 수 없는 standing position: " + str(position_name) + " / center로 처리")
			return Vector2(800, 200)
# JSON 배열 [x, y]를 Vector2로 변환하는 함수
func get_vector2_from_json_array(value, default_value = Vector2.ZERO):
	if typeof(value) != TYPE_ARRAY:
		return default_value

	if value.size() < 2:
		return default_value

	return Vector2(
		float(value[0]),
		float(value[1])
	)
# 캐릭터별 standing_layout 데이터 가져오기
func get_character_standing_layout(character_id):
	var character_data = get_character_data_by_id(character_id, false)

	if character_data.is_empty():
		return {}

	var layout = character_data.get("standing_layout", {})

	if typeof(layout) != TYPE_DICTIONARY:
		return {}

	return layout
# 캐릭터별/표정별/위치별 스탠딩 보정값 가져오기
func get_character_standing_offset(character_id, emotion, position_name):
	var layout = get_character_standing_layout(character_id)

	if layout.is_empty():
		return Vector2.ZERO

	var result = Vector2.ZERO
	var position_key = str(position_name)
	var emotion_key = str(emotion)

	# 캐릭터 공통 위치 보정
	var offsets = layout.get("offsets", {})

	if typeof(offsets) == TYPE_DICTIONARY:
		if offsets.has(position_key):
			result += get_vector2_from_json_array(offsets[position_key])

	# 특정 표정 위치 보정
	var emotion_offsets = layout.get("emotion_offsets", {})

	if typeof(emotion_offsets) == TYPE_DICTIONARY:
		if emotion_offsets.has(emotion_key):
			var emotion_data = emotion_offsets[emotion_key]

			if typeof(emotion_data) == TYPE_DICTIONARY:
				if emotion_data.has(position_key):
					result += get_vector2_from_json_array(emotion_data[position_key])

	return result
# 캐릭터별 보정까지 적용한 스탠딩 위치 반환 함수
func get_story_standing_position(character_id, emotion, position_name):
	var base_position = get_default_story_standing_position(position_name)
	var offset = get_character_standing_offset(character_id, emotion, position_name)

	return base_position + offset
# 스토리 스탠딩 노드 생성 함수
func create_story_standing_node(character_id, standing_path, position_name, emotion):
	var node = TextureRect.new()

	node.name = "StoryStanding_" + str(character_id)
	node.texture = load(standing_path)
	node.position = get_story_standing_position(character_id, emotion, position_name)

	node.size = story_standing.size
	node.expand_mode = story_standing.expand_mode
	node.stretch_mode = story_standing.stretch_mode
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.z_index = story_standing.z_index
	node.visible = true
	node.modulate.a = 0.0

	add_child(node)

	return node
# 특정 스탠딩 노드 페이드아웃 후 제거 함수
func fade_out_and_remove_story_standing_node(node):
	if node == null:
		return

	if not is_instance_valid(node):
		return

	var tween = create_tween()
	tween.tween_property(
		node,
		"modulate:a",
		0.0,
		0.25
	)

	await tween.finished

	if is_instance_valid(node):
		node.queue_free()
# 특정 캐릭터 스탠딩 숨김 함수
func hide_story_standing_by_character(character_id):
	var character_key = str(character_id)

	if character_key == "":
		return

	if not active_story_standings.has(character_key):
		return

	var node = active_story_standings[character_key]

	active_story_standings.erase(character_key)

	for position_key in active_story_standing_positions.keys():
		if active_story_standing_positions[position_key] == character_key:
			active_story_standing_positions.erase(position_key)
			break

	await fade_out_and_remove_story_standing_node(node)
# 특정 위치 스탠딩 숨김 함수
func hide_story_standing_at_position(position_name):
	var position_key = str(position_name)

	if position_key == "":
		return

	if not active_story_standing_positions.has(position_key):
		return

	var character_id = str(active_story_standing_positions[position_key])

	await hide_story_standing_by_character(character_id)
# 모든 스토리 스탠딩 숨김 함수
func hide_all_story_standings():
	var character_ids = active_story_standings.keys()

	for character_id in character_ids:
		await hide_story_standing_by_character(character_id)

	active_story_standings.clear()
	active_story_standing_positions.clear()
# 스토리 스탠딩 CG 표시 함수
func show_story_standing(character_id, emotion, position_name = "center"):
	var character_key = str(character_id)
	var position_key = str(position_name)

	var character_data = get_character_data_by_id(character_key)

	if character_data.is_empty():
		return

	var standing_path = get_character_standing_path(character_key, emotion)

	if standing_path == "":
		push_error("존재하지 않는 standing emotion: " + character_key + " / " + str(emotion))
		return

	# 같은 캐릭터는 화면에 중복으로 존재할 수 없으므로 기존 스탠딩 제거
	if active_story_standings.has(character_key):
		await hide_story_standing_by_character(character_key)

	# 같은 위치에 다른 캐릭터가 있으면 겹치지 않게 기존 위치 스탠딩 제거
	if active_story_standing_positions.has(position_key):
		var old_character_id = str(active_story_standing_positions[position_key])

		if old_character_id != character_key:
			await hide_story_standing_by_character(old_character_id)

	var node = create_story_standing_node(
		character_key,
		standing_path,
		position_key,
		emotion
	)

	active_story_standings[character_key] = node
	active_story_standing_positions[position_key] = character_key

	var tween = create_tween()
	tween.tween_property(
		node,
		"modulate:a",
		1.0,
		0.25
	)

	await tween.finished
# 스토리 스탠딩 CG 숨김 함수
# character_id와 position_name이 비어 있으면 전체 제거
func hide_story_standing(character_id = "", position_name = ""):
	var character_key = str(character_id)
	var position_key = str(position_name)

	if character_key != "":
		await hide_story_standing_by_character(character_key)
		return

	if position_key != "":
		await hide_story_standing_at_position(position_key)
		return

	await hide_all_story_standings()
# 스토리 이벤트 중 게임 UI 숨김 함수
func hide_game_ui():
	$BagButton.visible = false

	stop_room_idle_motion(false)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()

	for dir in move_arrows.keys():
		move_arrows[dir].visible = false

	set_interaction_buttons_disabled(true)
# 스토리 이벤트 종료 후 게임 UI 복구 함수 
func show_game_ui():
	# 전투 중에는 탐색 UI를 절대 복구하지 않는다.
	# 정상적인 전투 종료 흐름에서는 battle_scene을 null로 만든 뒤 호출된다.
	if battle_scene != null:
		hide_game_ui()
		return

	await hide_story_standing()

	$BagButton.visible = true

	update_room()

	set_interaction_buttons_disabled(false)
# 스토리 이벤트 실행 함수
func run_story_event(event_id, auto_check_next_story = true):
	if is_story_playing:
		return

	var story_data = get_story_event_data_by_id(event_id)

	if story_data.is_empty():
		return

	if story_data.has("start_flag") and has_flag(story_data["start_flag"]):
		return

	if not story_data.has("events"):
		push_error("events가 없는 스토리 이벤트: " + str(event_id))
		return

	var events = story_data["events"]

	if typeof(events) != TYPE_ARRAY:
		push_error("스토리 이벤트 events가 Array가 아님: " + str(event_id))
		return
		
	hide_room_name_immediately()

	stop_room_idle_motion(true)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()

	is_story_playing = true
	story_event_should_stop = false
	set_interaction_buttons_disabled(true)

	await run_story_events(events)

	var stopped_by_battle = story_event_should_stop

	story_event_should_stop = false

	# 전투로 넘어간 경우에는 전투가 끝날 때까지
	# main.gd의 일반 탐색 입력을 계속 막아야 한다.
	# is_story_playing은 end_battle()에서 false로 돌린다.
	if stopped_by_battle:
		return

	is_story_playing = false

	# 스토리 도중 flag/change_room/show_game_ui 순서에 따라
	# 상호작용 조건이 늦게 열릴 수 있으므로,
	# 게임 UI가 이미 복구된 상태라면 방 UI를 한 번 더 갱신한다.
	if bag_button.visible and battle_scene == null:
		update_room()
		set_interaction_buttons_disabled(false)

	# 일반 스토리 종료 후 현재 room + flag 조건으로 이어지는 스토리가 있으면 실행한다.
	if auto_check_next_story:
		await check_room_enter_story()
# 스토리 이벤트 1개 실행 함수 (스토리 이벤트 json 연결 부분)
func run_single_story_event(event):
	if event == null:
		return

	if typeof(event) != TYPE_DICTIONARY:
		push_error("스토리 이벤트 데이터가 Dictionary가 아님: " + str(event))
		return

	var event_type = event.get("type", "")

	if event_type == "hide_game_ui":
		hide_game_ui()

	elif event_type == "show_game_ui":
		await show_game_ui()

	elif event_type == "fade":
		await effect(false, false, true, "")
		
	elif event_type == "wait":
		await run_story_wait_event(event)

	elif event_type == "screen_color":
		await run_story_screen_color_event(event)

	elif event_type == "screen_color_clear":
		await run_story_screen_color_clear_event(event)

	elif event_type == "camera_zoom":
		await run_story_camera_zoom_event(event)

	elif event_type == "camera_pan":
		await run_story_camera_pan_event(event)

	elif event_type == "camera_reset":
		await run_story_camera_reset_event(event)
			
	elif event_type == "bgm":
		play_bgm(
			event.get("path", ""),
			float(event.get("volume_db", -5.0)),
			bool(event.get("loop", true))
		)

	elif event_type == "sound":
		await play_story_sound(
			event.get("path", ""),
			float(event.get("volume_db", 0.0)),
			bool(event.get("wait", false)),
			event.get(
				"id",
				event.get("sound_id", "")
			),
			bool(event.get("loop", false))
		)

	elif event_type == "stop_sound":
		await run_stop_story_sound_event(event)
		
	elif event_type == "heal_player":
		await run_player_heal_event(event)

	elif event_type == "increase_max_hp":
		await run_increase_player_max_hp_event(event)
		
	elif event_type == "set_player_hp":
		if event.get("full_heal", false) == true:
			player_hp = get_current_player_max_hp()
		else:
			player_hp = int(event.get("hp", player_hp))
		player_hp = clamp(player_hp, 1, get_current_player_max_hp())
		update_player_status_ui()
			
	elif event_type == "stop_bgm":
		stop_bgm()
			
	elif event_type == "change_room":
		change_room_by_story(event.get("room", ""))
		
	elif event_type == "background":
		change_background(event.get("path", ""))		

	elif event_type == "standing":
		await show_story_standing(
			event.get("character", ""),
			event.get("emotion", "normal"),
			event.get("position", "center")
		)
		
	elif event_type == "standing_clear":
		await hide_story_standing(
			event.get("character", ""),
			event.get("position", "")
		)
		
	elif event_type == "portrait":
		await show_npc_dialogue(
			event.get("character", ""),
			event.get("emotion", "normal"),
			event.get("text", "")
		)	

	elif event_type == "story_dialogue":
		await show_story_dialogue(
			event.get("name", ""),
			event.get("text", "")
		)

	elif event_type == "choices":
		await run_story_choices(event.get("choices", []))
		
	elif event_type == "start_battle":
		await run_story_start_battle_event(event)
		
	elif event_type == "game_over":
		await run_story_game_over_event(event)

	elif event_type == "ending_credits":
		run_story_ending_credits_event(event)

	elif event_type == "auto_save":
		await run_story_auto_save_event(event)
		
	elif event_type == "unlock_exit":
		await run_unlock_exit_event(event)	

	elif event_type == "flag":
		set_flag(event.get("flag", ""))

	elif event_type == "clear_flag":
		clear_flag(event.get("flag", ""))
		
	elif event_type == "conditional_events":
		await run_conditional_events(event, true)

	elif event_type in ["text", "item"]:
		# 일반 텍스트와 아이템 지급은 상호작용 처리 로직을 재사용한다.
		await run_single_event(event)

	else:
		push_error("알 수 없는 story event type: " + str(event_type))
# 스토리 events 배열 실행 함수
func run_story_events(events):
	if typeof(events) != TYPE_ARRAY:
		push_error("스토리 events 데이터가 Array가 아님")
		return

	for event in events:
		await run_single_story_event(event)

		# start_battle 같은 이벤트가 현재 스토리 흐름 중단을 요청하면
		# 뒤쪽 이벤트는 실행하지 않는다.
		if story_event_should_stop:
			break
# 스토리 이벤트 선택지 실행 함수
func run_story_choices(choices):
	if typeof(choices) != TYPE_ARRAY:
		push_error("스토리 선택지 데이터가 Array가 아님")
		return

	var valid_choices = []

	for choice in choices:
		if can_show_choice_data(choice):
			valid_choices.append(choice)

	if valid_choices.size() == 0:
		return

	var selected_index = await show_choices(valid_choices)

	if selected_index < 0:
		return

	if selected_index >= valid_choices.size():
		return

	var selected_choice = valid_choices[selected_index]
	var choice_flag = get_choice_data_flag(selected_choice)

	if choice_flag != "" and has_flag(choice_flag):
		var already_events = get_choice_data_already_events(selected_choice)

		if already_events.size() > 0:
			await run_story_events(already_events)

		return

	var choice_events = get_choice_data_events(selected_choice)

	if choice_events.size() > 0:
		await run_story_events(choice_events)

	if choice_flag != "":
		set_flag(choice_flag)
# 스토리 대화 출력 함수
func show_story_dialogue(speaker, text):
	set_dialogue_layout("normal")

	speaker_name.visible = true
	speaker_name.text = speaker

	$DialogueBox/DialogueText.position = Vector2(50, 80)
	$DialogueBox/DialogueText.size = Vector2(1600, 180)

	await show_dialogue(text, "story")
# room 데이터에서 실행 가능한 스토리 후보 목록 가져오기
func get_room_enter_story_candidates(room):
	var candidates = []

	if room.is_empty():
		return candidates

	# 새 구조: 여러 개의 조건부 스토리
	if room.has("enter_stories"):
		var enter_stories = room["enter_stories"]

		if typeof(enter_stories) == TYPE_ARRAY:
			for enter_story in enter_stories:
				candidates.append(enter_story)
		elif typeof(enter_stories) == TYPE_STRING or typeof(enter_stories) == TYPE_DICTIONARY:
			candidates.append(enter_stories)

	# 기존 구조도 계속 지원
	if room.has("enter_story"):
		candidates.append(room["enter_story"])

	return candidates
# enter_story 후보에서 story event id 가져오기
func get_enter_story_candidate_event_id(candidate):
	if typeof(candidate) == TYPE_STRING:
		return str(candidate)

	if typeof(candidate) == TYPE_DICTIONARY:
		return str(candidate.get("event", ""))

	return ""
# enter_story 조건용 flag 목록 가져오기 함수
func get_enter_story_condition_flags(candidate, key_name):
	var result = []

	if candidate == null:
		return result

	if typeof(candidate) != TYPE_DICTIONARY:
		return result

	if not candidate.has(key_name):
		return result

	var value = candidate[key_name]

	if typeof(value) == TYPE_STRING:
		var flag_id = str(value)

		if flag_id != "":
			result.append(flag_id)

	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value)

			if flag_id != "":
				result.append(flag_id)

	return result
# enter_story 후보가 현재 flag 조건에 맞는지 확인
func can_run_enter_story_candidate(candidate):
	var story_event_id = get_enter_story_candidate_event_id(candidate)

	if story_event_id == "":
		return false

	var story_event_data = get_story_event_data_by_id(story_event_id, false)

	if story_event_data.is_empty():
		return false

	# story_events.json의 start_flag가 이미 있으면 실행하지 않음
	var start_flag = str(story_event_data.get("start_flag", ""))

	if start_flag != "" and has_flag(start_flag):
		return false

	# 세이브용 flag 대신 현재 방의 임시 실행 기록을 확인한다.
	# 반복을 허용한 스토리만 같은 방에서 다음 조작 때 다시 판정한다.
	# 한 번의 연쇄 실행 중 중복은 check_room_enter_story()에서 계속 막는다.
	if room_enter_story_checked.has(story_event_id) and not bool(story_event_data.get("repeat_in_room", false)):
		return false

	# 문자열 구조면 별도 조건 없음
	if typeof(candidate) == TYPE_STRING:
		return true

	if typeof(candidate) != TYPE_DICTIONARY:
		return false

	# 특정 플래그들이 모두 있을 때만 실행
	# 예:
	# "required_flag": "story_a_done"
	# "required_flag": ["story_a_done", "story_b_done"]
	for flag_id in get_enter_story_condition_flags(candidate, "required_flag"):
		if not has_flag(flag_id):
			return false

	# 특정 플래그들이 모두 없을 때만 실행
	# 예:
	# "required_flag_missing": "story_a_done"
	# "required_flag_missing": ["story_a_done", "story_b_done"]
	for flag_id in get_enter_story_condition_flags(candidate, "required_flag_missing"):
		if has_flag(flag_id):
			return false

	return true
# 현재 room에서 다음으로 실행 가능한 스토리 이벤트 ID 찾기
func get_next_runnable_room_enter_story_id():
	var room = get_current_room_data()

	if room.is_empty():
		return ""

	var candidates = get_room_enter_story_candidates(room)

	for candidate in candidates:
		if can_run_enter_story_candidate(candidate):
			return get_enter_story_candidate_event_id(candidate)

	return ""
# 방 진입/현재 방 조건 스토리 이벤트 확인 함수
func check_room_enter_story():
	# 이미 체인 검사 중이거나 별도 스토리 실행 중이면 재진입하지 않는다.
	# 실행 중인 다른 스토리 때문에 run_story_event()가 무시되는 상황도 예방한다.
	if is_checking_room_story_chain or is_story_playing:
		return false

	is_checking_room_story_chain = true

	var ran_any_story = false
	var safety_count = 0
	var max_chain_count = 20

	# 하나의 체인 안에서 방을 왕복해도 같은 이벤트를 두 번 실행하지 않도록 한다.
	var checked_in_this_chain: Dictionary = {}

	while safety_count < max_chain_count:
		var story_event_id = get_next_runnable_room_enter_story_id()

		if story_event_id == "":
			break

		if checked_in_this_chain.has(story_event_id):
			push_warning("room enter story 체인에서 동일 이벤트 재선택 중단: " + story_event_id)
			break

		checked_in_this_chain[story_event_id] = true

		# 스토리가 await 동안 재검사되더라도 반복 실행되지 않게 먼저 기록한다.
		# 이 값은 flags에 넣지 않으므로 세이브 파일에는 저장되지 않는다.
		room_enter_story_checked[story_event_id] = true

		await run_story_event(story_event_id, false)

		ran_any_story = true
		safety_count += 1

		# 전투 진입 준비 중이거나 전투가 시작된 경우
		# 후속 스토리 검사를 중단한다.
		# 전투 종료 후 end_battle()에서 다시 검사한다.
		if battle_scene != null or is_battle_starting or is_story_playing:
			break

	if safety_count >= max_chain_count:
		push_warning("room enter story chain이 너무 길어서 중단됨")

	is_checking_room_story_chain = false

	return ran_any_story
# 스토리 이벤트용 방 변경 함수
func change_room_by_story(room_id):
	if get_room_data_by_id(room_id).is_empty():
		return

	apply_room_change(room_id)
# 스토리 이벤트에서 전투를 시작하는 함수
func run_story_start_battle_event(event):
	var enemy_id = str(event.get("enemy", event.get("enemy_id", "")))
	var first_turn = str(event.get("first_turn", ""))

	if enemy_id == "":
		push_error("start_battle 이벤트에 enemy 값이 없음")
		return

	# 현재 스토리 events 루프는 여기서 멈춘다.
	# start_battle 이벤트는 story_events.json에서 마지막 이벤트로 사용하는 것을 권장한다.
	story_event_should_stop = true

	# 방 이동 중 진입 스토리에서 전투가 시작될 수 있으므로
	# 이동 잠금이 남지 않게 정리한다.
	is_moving = false
	is_interacting = false

	var battle_context = make_story_battle_context(event)

	start_battle(enemy_id, first_turn, battle_context)
# 스토리 이벤트용 자동 저장 함수
func run_story_auto_save_event(event):
	var slot_index = int(event.get("slot", 1))
	var show_message = bool(event.get("show_message", false))
	var play_sound = bool(event.get("play_sound", false))

	var success = save_game(slot_index)

	if success:
		if play_sound and save_complete_sound != null:
			save_complete_sound.play()

		print("스토리 자동 저장 완료: slot " + str(slot_index))

		if show_message:
			await show_dialogue("저장 완료.")
	else:
		push_error("스토리 자동 저장 실패: slot " + str(slot_index))

		if show_message:
			await show_dialogue("저장에 실패했다.")
# 스토리 이벤트에서 게임오버로 이동하는 함수
func run_story_game_over_event(_event):
	story_event_should_stop = true

	# 방 이동/상호작용/스토리 상태 정리
	is_moving = false
	is_interacting = false
	is_story_playing = false

	# 방 연출/사운드 정리
	stop_room_idle_motion(true)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()

	if bgm_player != null and bgm_player.playing:
		bgm_player.stop()

	# 하드코어 모드라면 사망 즉시 세이브 파일 삭제
	if current_difficulty == GameSession.DIFFICULTY_HARDCORE:
		print("하드코어 스토리 사망: 세이브 파일 삭제 시도")
		GameSession.delete_save_file(1)

	get_tree().change_scene_to_file(GAME_OVER_SCENE_PATH)

# ============================================================
# 엔딩 관련 함수 모음
# ============================================================

# 엔딩 크레딧에 표시할 적별 처치 결과 생성 함수
func make_ending_enemy_results():
	var merged_results = {}
	var result_order = []

	for enemy_id in enemies.keys():
		var enemy_data = enemies.get(enemy_id, {})

		if typeof(enemy_data) != TYPE_DICTIONARY:
			continue

		# enemies.json에서 명시적으로 크레딧 표시 대상으로
		# 지정한 적만 결과에 포함한다.
		if not bool(enemy_data.get("show_in_credits", false)):
			continue

		# 기본적으로 enemies.json의 name을 사용한다.
		# 추후 같은 이름의 적을 크레딧에서 따로 표시하고 싶을 경우
		# credits_name을 별도로 지정할 수도 있다.
		var display_name = str(
			enemy_data.get(
				"credits_name",
				enemy_data.get("name", enemy_id)
			)
		)

		var defeat_flags = enemy_data.get("defeat_flags", [])
		var defeated = false

		# 판정 기준은 오직 defeat_flags이다.
		if typeof(defeat_flags) == TYPE_ARRAY:
			for flag_id in defeat_flags:
				if has_flag(str(flag_id)):
					defeated = true
					break

		# 같은 이름의 난이도 변형 적이 있을 경우
		# 크레딧에서는 하나의 항목으로 합친다.
		if not merged_results.has(display_name):
			merged_results[display_name] = {
				"name": display_name,
				"defeated": defeated
			}

			result_order.append(display_name)

		# 같은 이름의 다른 변형을 처치했다면
		# 기존 항목 역시 처치 완료로 변경한다.
		elif defeated:
			var existing_result = merged_results[display_name]
			existing_result["defeated"] = true
			merged_results[display_name] = existing_result

	var enemy_results = []

	# enemies.json에 등장하는 순서를 최대한 유지한다.
	for display_name in result_order:
		enemy_results.append(
			merged_results[display_name].duplicate(true)
		)

	return enemy_results
# 스토리 이벤트에서 엔딩 크레딧으로 이동하는 함수
func run_story_ending_credits_event(_event):
	# ending_credits 뒤에 있는 다른 스토리 이벤트가
	# 계속 실행되지 않도록 현재 이벤트 흐름을 중단한다.
	story_event_should_stop = true

	# 크레딧 진입 시점부터 플레이 시간 측정을 종료한다.
	is_play_time_tracking = false

	# enemies.json과 현재 보유 플래그를 비교해서
	# 크레딧에 사용할 적별 처치 결과를 만든다.
	var enemy_results = make_ending_enemy_results()

	# main.gd는 씬 전환과 함께 사라지므로,
	# 최종 결과를 AutoLoad인 GameSession에 임시 보관한다.
	GameSession.setup_ending_result(
		total_play_time_seconds,
		defeated_enemy_count,
		enemy_results
	)

	print("엔딩 크레딧 진입")
	print("최종 플레이 시간(초): " + str(total_play_time_seconds))
	print("최종 적 처치 수: " + str(defeated_enemy_count))

	# 방 이동/상호작용/스토리 상태 정리
	is_moving = false
	is_interacting = false
	is_story_playing = false

	# 방 연출/사운드 정리
	stop_room_idle_motion(true)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()

	# 기존 게임 BGM 정지
	if bgm_player != null and bgm_player.playing:
		bgm_player.stop()

	# 엔딩 크레딧 씬으로 이동
	get_tree().change_scene_to_file(
		ENDING_CREDITS_SCENE_PATH
	)

# ============================================================
# 일시정지 UI 관련 함수 모음
# ============================================================

# Pause UI에서 BGM 볼륨 슬라이더가 변경되었을 때 호출
@warning_ignore("unused_parameter")
func _on_pause_bgm_volume_changed(value):
	apply_bgm_volume()
# Pause UI에서 SFX 볼륨 슬라이더가 변경되었을 때 호출 
func _on_pause_sfx_volume_changed(value):
	print("SFX 볼륨 변경 요청: " + str(int(value)) + "%")

	# main.gd의 모든 효과음에 즉시 적용
	apply_sfx_volume_to_all()
# 현재 일시정지 UI를 열 수 있는 상태인지 확인하는 함수
func can_open_pause_ui():
	if is_quitting_to_title:
		return false

	if pause_input_locked:
		return false

	if is_game_paused:
		return false

	if pause_ui_scene != null:
		return false

	# 전투 중에는 Pause UI를 열지 않는다.
	if battle_scene != null:
		return false

	# 문서 팝업은 ESC로 문서 닫기를 우선한다.
	if is_document_popup_open:
		return false

	# 입력 프롬프트는 ESC 취소를 우선한다.
	if is_input_prompt_open:
		return false

	# 인벤토리/정리 화면은 각 UI의 ESC 닫기 처리를 우선한다.
	if is_inventory_open:
		return false

	if is_inventory_arrange_open:
		return false

	# 일반 대사/선택지 중에는 Pause 금지.
	# 단, 스토리 이벤트 중 대사/선택지는 Pause 허용.
	if not is_story_playing:
		if is_dialogue_showing:
			return false

		if is_choosing:
			return false

	# 일반 이동/상호작용 중에는 Pause 금지.
	# 단, 스토리 이벤트가 이동/상호작용에서 이어진 경우는 Pause 허용.
	if not is_story_playing:
		if is_moving:
			return false

		if is_interacting:
			return false

	return true
# 일시정지 UI 열기 함수
func open_pause_ui():
	if not can_open_pause_ui():
		return

	var pause_scene_resource = load(PAUSE_UI_SCENE_PATH)

	if pause_scene_resource == null:
		push_error("Pause UI 씬 로드 실패: " + PAUSE_UI_SCENE_PATH)
		return

	pause_ui_scene = pause_scene_resource.instantiate()

	# 같은 ESC 입력으로 닫았다가 다시 열리는 것을 방지
	lock_pause_input()

	# Pause UI는 게임이 paused 상태여도 입력을 받아야 한다.
	pause_ui_scene.process_mode = Node.PROCESS_MODE_ALWAYS

	# Pause UI는 최상단에 보여야 한다.
	pause_ui_scene.z_index = 4096

	add_child(pause_ui_scene)

	# Pause UI 시그널 연결
	pause_ui_scene.resume_requested.connect(close_pause_ui)
	pause_ui_scene.quit_to_title_requested.connect(quit_to_title_from_pause)
	
	pause_ui_scene.bgm_volume_changed.connect(_on_pause_bgm_volume_changed)
	pause_ui_scene.sfx_volume_changed.connect(_on_pause_sfx_volume_changed)

	is_game_paused = true
	
	# Pause UI에서는 탐색용 커서가 남지 않도록 기본 커서로 되돌린다.
	set_mouse_cursor(MOUSE_CURSOR_BASIC)

	# 트리 일시정지
	# PauseUIScene은 process_mode = ALWAYS라서 paused 상태에서도 입력 가능하다.
	get_tree().paused = true

	print("일시정지 UI 열림")
# 일시정지 UI 닫기 함수
func close_pause_ui():
	# ESC로 닫힌 직후 같은 입력으로 다시 열리는 것을 방지
	lock_pause_input()

	if pause_ui_scene != null:
		pause_ui_scene.queue_free()
		pause_ui_scene = null

	is_game_paused = false
	get_tree().paused = false

	set_mouse_cursor(MOUSE_CURSOR_BASIC)

	print("일시정지 UI 닫힘")
# 일시정지 UI에서 메인 메뉴로 이동하는 함수
func quit_to_title_from_pause():
	if is_quitting_to_title:
		return

	is_quitting_to_title = true

	# 씬 이동 전에 반드시 paused를 풀어야 한다.
	get_tree().paused = false
	is_game_paused = false

	# 진행 중인 대사/선택지/스토리 루프가 더 진행되지 않게 정리
	story_event_should_stop = true
	dialogue_finished = true
	typing_finished = true
	is_typing = false
	is_dialogue_showing = false
	is_choosing = false
	is_document_popup_open = false
	is_input_prompt_open = false
	is_moving = false
	is_interacting = false
	is_story_playing = false

	if pause_ui_scene != null:
		pause_ui_scene.queue_free()
		pause_ui_scene = null

	if document_popup_layer != null:
		document_popup_layer.visible = false

	if input_prompt_layer != null:
		input_prompt_layer.visible = false

	kill_story_camera_tween()
	clear_room_ambient_overlay()
	stop_room_ambient_sound()
	stop_room_idle_motion(true)

	# 탐색 BGM 정지
	if bgm_player != null and bgm_player.playing:
		bgm_player.stop()

	print("일시정지 UI에서 메인 메뉴로 이동")

	# show_dialogue() 같은 await 루프가 정리될 시간을 아주 짧게 준다.
	await get_tree().create_timer(0.08).timeout

	if not is_inside_tree():
		return

	get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)
# Pause 입력이 현재 눌려 있는지 확인하는 함수
func is_pause_input_pressed():
	return Input.is_action_pressed("esc") or Input.is_action_pressed("ui_cancel")
# Pause 입력이 방금 눌렸는지 확인하는 함수
func is_pause_input_just_pressed():
	return Input.is_action_just_pressed("esc") or Input.is_action_just_pressed("ui_cancel")
# Pause 입력 잠금 함수
func lock_pause_input():
	pause_input_locked = true
# ESC를 뗐을 때 Pause 입력 잠금을 해제하는 함수
func update_pause_input_lock():
	if not pause_input_locked:
		return

	if not is_pause_input_pressed():
		pause_input_locked = false


# ============================================================
# 오디오 설정 관련 함수 모음
# ============================================================

# main.gd에서 사용하는 효과음 AudioStreamPlayer 목록 반환 함수
func get_main_sfx_players():
	return [
		footstep_sound,
		locked_sound,
		choice_sound,
		unlocked_sound,
		bag_open_sound,
		item_sound,
		healing_sound,
		equip_sound,
		save_ui_open_sound,
		save_ui_close_sound,
		save_complete_sound,
		encounter_heartbeat_sound,
		result_sound,
		room_ambient_sound_player
	]
# 효과음들의 기본 볼륨을 저장하는 함수
func register_sfx_base_volumes():
	for player in get_main_sfx_players():
		if player == null:
			continue

		if not player.has_meta("base_volume_db"):
			player.set_meta("base_volume_db", player.volume_db)
# 특정 효과음 플레이어에 SFX 볼륨 설정을 적용하는 함수
func apply_sfx_volume_to_player(player):
	if player == null:
		return

	var base_volume_db = 0.0

	if player.has_meta("base_volume_db"):
		base_volume_db = float(player.get_meta("base_volume_db"))
	else:
		base_volume_db = player.volume_db
		player.set_meta("base_volume_db", base_volume_db)

	var setting_volume_db = GameSession.get_sfx_volume_db()

	player.volume_db = base_volume_db + setting_volume_db
# 모든 효과음에 SFX 볼륨 설정을 적용하는 함수
func apply_sfx_volume_to_all():
	for player in get_main_sfx_players():
		apply_sfx_volume_to_player(player)

# ============================================================
# 스토리 화면 연출 함수 모음
# ============================================================

# 스토리 연출용 단일색 화면 오버레이 생성 함수
func setup_story_color_overlay():
	if story_color_overlay != null:
		return

	story_color_overlay = ColorRect.new()
	story_color_overlay.name = "StoryColorOverlay"

	# 화면 전체를 덮는 ColorRect
	story_color_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	story_color_overlay.offset_left = 0
	story_color_overlay.offset_top = 0
	story_color_overlay.offset_right = 0
	story_color_overlay.offset_bottom = 0

	# 처음에는 완전 투명
	story_color_overlay.color = Color(0, 0, 0, 0)
	story_color_overlay.visible = true

	# 입력은 막지 않음
	story_color_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 배경/스탠딩보다 위, 대화창보다 아래에 표시
	# dialogue_box.z_index = 20 이므로 19로 둔다.
	story_color_overlay.z_index = 19

	add_child(story_color_overlay)
# 스토리 이벤트 대기 함수
func run_story_wait_event(event):
	var wait_time = float(event.get("time", 1.0))

	if wait_time <= 0.0:
		return

	await get_tree().create_timer(wait_time).timeout
# 스토리 단일색 화면 표시 함수
func run_story_screen_color_event(event):
	setup_story_color_overlay()

	var color_text = str(event.get("color", "#000000"))
	var target_alpha = clamp(float(event.get("alpha", 1.0)), 0.0, 1.0)
	var duration = max(float(event.get("duration", 0.0)), 0.0)
	var should_wait = bool(event.get("wait", true))

	var target_color = Color(color_text)
	target_color.a = target_alpha

	story_color_overlay.visible = true

	if duration <= 0.0:
		story_color_overlay.color = target_color
		return

	var tween = create_tween()
	tween.tween_property(
		story_color_overlay,
		"color",
		target_color,
		duration
	)

	if should_wait:
		await tween.finished
# 화면 전체에 짧은 색상 플래시를 보여주는 함수
func run_screen_flash(color_text = "#66ff99", alpha = 0.22, fade_in = 0.25, hold = 0.12, fade_out = 0.6, should_wait = true):
	setup_story_color_overlay()

	var target_color = Color(str(color_text))
	target_color.a = clamp(float(alpha), 0.0, 1.0)

	var clear_color = target_color
	clear_color.a = 0.0

	story_color_overlay.visible = true

	var tween = create_tween()

	tween.tween_property(
		story_color_overlay,
		"color",
		target_color,
		max(float(fade_in), 0.0)
	)

	if float(hold) > 0.0:
		tween.tween_interval(float(hold))

	tween.tween_property(
		story_color_overlay,
		"color",
		clear_color,
		max(float(fade_out), 0.0)
	)

	if should_wait:
		await tween.finished
# 플레이어 체력 회복 이벤트 실행 함수
func run_player_heal_event(event):
	var heal_to_full = bool(event.get("full", false))
	var heal_amount = int(event.get("amount", event.get("heal", 0)))

	if not heal_to_full and heal_amount <= 0:
		return

	var current_max_hp = get_current_player_max_hp()
	var before_hp = int(player_hp)

	if heal_to_full:
		player_hp = current_max_hp
	else:
		player_hp = min(int(player_hp) + heal_amount, current_max_hp)

	clamp_player_hp_to_current_max()
	update_player_status_ui()

	var recovered_amount = int(player_hp) - before_hp
	print("플레이어 체력 회복: +" + str(recovered_amount) + " / 현재 체력: " + str(int(player_hp)))

	if bool(event.get("play_sound", true)):
		var sound_path = str(event.get("sound", ""))

		if sound_path != "":
			play_one_shot_sfx(
				sound_path,
				float(event.get("sound_volume_db", 0.0))
			)
		elif healing_sound != null:
			healing_sound.play()

	if bool(event.get("flash", true)):
		await run_screen_flash(
			str(event.get("color", "#66ff99")),
			float(event.get("alpha", 0.22)),
			float(event.get("fade_in", 0.25)),
			float(event.get("hold", 0.12)),
			float(event.get("fade_out", 0.6)),
			bool(event.get("wait", true))
		)
# 플레이어 기본 최대 체력 영구 증가 이벤트
# player_max_hp는 세이브 데이터에 이미 포함되므로 저장/불러오기에도 유지된다.
func run_increase_player_max_hp_event(event):
	var amount = int(event.get("amount", 0))

	if amount <= 0:
		return

	var before_max_hp = int(player_max_hp)
	player_max_hp += amount

	# 필요할 때만 현재 체력도 함께 회복할 수 있다.
	# 기본값은 최대 체력만 증가하고 현재 체력은 그대로 유지한다.
	if bool(event.get("heal_to_full", false)):
		player_hp = get_current_player_max_hp()
	else:
		var heal_amount = max(int(event.get("heal_amount", 0)), 0)

		if heal_amount > 0:
			player_hp += heal_amount

	clamp_player_hp_to_current_max()
	update_player_status_ui()
	update_equipped_weapon_ui()

	print(
		"플레이어 기본 최대 체력 영구 증가: ",
		before_max_hp,
		" -> ",
		player_max_hp
	)

	var result_text = str(event.get("text", ""))

	if result_text != "":
		await show_dialogue(result_text)

	if bool(event.get("flash", false)):
		await run_screen_flash(
			str(event.get("color", "#66ff99")),
			float(event.get("alpha", 0.22)),
			float(event.get("fade_in", 0.25)),
			float(event.get("hold", 0.12)),
			float(event.get("fade_out", 0.6)),
			bool(event.get("wait", true))
		)
# 스토리 단일색 화면 제거 함수
func run_story_screen_color_clear_event(event):
	setup_story_color_overlay()

	var duration = max(float(event.get("duration", 0.0)), 0.0)
	var should_wait = bool(event.get("wait", true))

	var target_color = story_color_overlay.color
	target_color.a = 0.0

	if duration <= 0.0:
		story_color_overlay.color = target_color
		return

	var tween = create_tween()
	tween.tween_property(
		story_color_overlay,
		"color",
		target_color,
		duration
	)

	if should_wait:
		await tween.finished
# 전투 시작 전 스토리 단일색 화면을 즉시 투명하게 초기화
func reset_story_color_overlay_for_battle():
	setup_story_color_overlay()

	if story_color_overlay == null:
		return

	var clear_color = story_color_overlay.color
	clear_color.a = 0.0

	story_color_overlay.color = clear_color
	story_color_overlay.visible = true
# 스토리 카메라 트윈 정리 함수
func kill_story_camera_tween():
	if story_camera_tween != null and story_camera_tween.is_valid():
		story_camera_tween.kill()

	story_camera_tween = null
# 특정 배경 좌표가 화면 중앙에 오도록 background.position 계산
func get_story_camera_background_position(target_point, zoom_value):
	var viewport_size = get_viewport_rect().size
	var screen_center = viewport_size / 2.0

	return screen_center - target_point * zoom_value
# 스토리 카메라 이동/줌 공통 함수
func tween_story_camera_to(target_point, zoom_value, duration, should_wait = true):
	kill_story_camera_tween()

	zoom_value = max(float(zoom_value), 0.01)
	duration = max(float(duration), 0.0)

	var target_scale = Vector2(zoom_value, zoom_value)
	var target_position = get_story_camera_background_position(target_point, zoom_value)

	if duration <= 0.0:
		background.scale = target_scale
		background.position = target_position
		return

	story_camera_tween = create_tween()
	story_camera_tween.set_parallel(true)

	story_camera_tween.tween_property(
		background,
		"scale",
		target_scale,
		duration
	)

	story_camera_tween.tween_property(
		background,
		"position",
		target_position,
		duration
	)

	if should_wait:
		await story_camera_tween.finished
# 스토리 카메라 줌 이벤트
func run_story_camera_zoom_event(event):
	var target_point = Vector2(
		float(event.get("x", 960.0)),
		float(event.get("y", 540.0))
	)

	var zoom_value = float(event.get("zoom", 1.0))
	var duration = float(event.get("duration", 1.0))
	var should_wait = bool(event.get("wait", true))

	await tween_story_camera_to(
		target_point,
		zoom_value,
		duration,
		should_wait
	)
# 스토리 카메라 이동 이벤트
func run_story_camera_pan_event(event):
	var target_point = Vector2(
		float(event.get("x", 960.0)),
		float(event.get("y", 540.0))
	)

	# 현재 확대 상태를 유지한 채 위치만 이동
	var current_zoom = background.scale.x
	var duration = float(event.get("duration", 1.0))
	var should_wait = bool(event.get("wait", true))

	await tween_story_camera_to(
		target_point,
		current_zoom,
		duration,
		should_wait
	)
# 스토리 카메라 원위치 이벤트
func run_story_camera_reset_event(event):
	var duration = float(event.get("duration", 1.0))
	var should_wait = bool(event.get("wait", true))

	kill_story_camera_tween()

	if duration <= 0.0:
		background.scale = Vector2(1.0, 1.0)
		background.position = Vector2.ZERO
		return

	story_camera_tween = create_tween()
	story_camera_tween.set_parallel(true)

	story_camera_tween.tween_property(
		background,
		"scale",
		Vector2(1.0, 1.0),
		duration
	)

	story_camera_tween.tween_property(
		background,
		"position",
		Vector2.ZERO,
		duration
	)

	if should_wait:
		await story_camera_tween.finished

# ============================================================
# 문서 팝업 함수 모음
# ============================================================

# 문서 팝업 UI 생성 함수
func setup_document_popup_ui():
	if document_popup_layer != null:
		return

	document_popup_layer = Control.new()
	document_popup_layer.name = "DocumentPopupLayer"
	document_popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	document_popup_layer.offset_left = 0
	document_popup_layer.offset_top = 0
	document_popup_layer.offset_right = 0
	document_popup_layer.offset_bottom = 0
	document_popup_layer.visible = false

	# 인벤토리보다 위, Fade보다 아래
	document_popup_layer.z_index = 200
	document_popup_layer.mouse_filter = Control.MOUSE_FILTER_STOP

	document_popup_dim = ColorRect.new()
	document_popup_dim.name = "DocumentDim"
	document_popup_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	document_popup_dim.offset_left = 0
	document_popup_dim.offset_top = 0
	document_popup_dim.offset_right = 0
	document_popup_dim.offset_bottom = 0
	document_popup_dim.color = Color(0, 0, 0, 0.72)
	document_popup_dim.mouse_filter = Control.MOUSE_FILTER_STOP

	document_popup_image = TextureRect.new()
	document_popup_image.name = "DocumentImage"

	# 1920x1080 기준 중앙 배치.
	# 문서 이미지가 너무 크면 이 영역 안에서 비율 유지로 표시된다.
	document_popup_image.position = Vector2(460, 90)
	document_popup_image.size = Vector2(1000, 900)
	document_popup_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	document_popup_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	document_popup_image.mouse_filter = Control.MOUSE_FILTER_IGNORE

	document_popup_layer.add_child(document_popup_dim)
	document_popup_layer.add_child(document_popup_image)

	add_child(document_popup_layer)
# 문서 팝업 사운드 재생 함수
func play_document_popup_sound(event):
	var sound_path = str(event.get("sound", ""))

	if sound_path == "":
		return

	await play_story_sound(
		sound_path,
		float(event.get("sound_volume_db", 0.0)),
		false
	)
# 문서 이미지 경로가 실제로 존재하는지 확인하는 함수
func document_image_exists(path):
	if path == "":
		return false

	return ResourceLoader.exists(path)
# 문서 팝업 이미지 표시 함수
func set_document_popup_image(path):
	if not document_image_exists(path):
		push_warning("문서 이미지가 없음: " + str(path))
		return false

	var texture = load(path)

	if texture == null:
		push_warning("문서 이미지 로드 실패: " + str(path))
		return false

	document_popup_image.texture = texture
	return true
# next_pattern과 page 번호로 문서 이미지 경로 만들기
func get_document_popup_page_path(pattern, page):
	if pattern == "":
		return ""

	# 예:
	# "res://imgs/documents/school_document_01_%02d.png"
	# page 2 -> school_document_01_02.png
	return pattern % int(page)
# 다음 문서 페이지 경로 가져오기
func get_next_document_popup_page_path(event, next_page):
	var pattern = str(event.get("next_pattern", ""))

	if pattern == "":
		return ""

	var next_path = get_document_popup_page_path(pattern, next_page)

	if not document_image_exists(next_path):
		return ""

	return next_path
# 문서 팝업을 닫은 입력이 다음 대사로 전달되지 않도록
# Space, 마우스 클릭, ESC 입력이 완전히 해제될 때까지 기다린다.
func wait_for_document_popup_input_release():
	while (
		Input.is_action_pressed("ui_accept")
		or Input.is_action_pressed("mouse_left")
		or Input.is_action_pressed("esc")
		or Input.is_action_pressed("ui_cancel")
	):
		await get_tree().process_frame

	# 입력이 해제된 다음 한 프레임을 추가로 기다린다.
	await get_tree().process_frame
# 문서 팝업 표시 상태 초기화
func close_document_popup():
	if document_popup_layer != null:
		document_popup_layer.visible = false

	if document_popup_image != null:
		document_popup_image.texture = null

	is_document_popup_open = false
# 일반 문서 팝업 이벤트 실행 함수
#
# 기존 기능:
# - 문서 이미지만 표시
# - 다음 문서 이미지가 있으면 넘김
# - 마지막 페이지에서 close_on_last_page가 true면 닫음
# - ESC로 언제든 닫을 수 있음
func run_document_popup_event(event):
	setup_document_popup_ui()

	var first_path = str(event.get("path", ""))
	var current_page = int(event.get("start_page", 1))
	var close_on_last_page = bool(
		event.get("close_on_last_page", true)
	)

	if first_path == "":
		push_error("document_popup 이벤트에 path 값이 없음")
		return

	if not set_document_popup_image(first_path):
		return

	is_document_popup_open = true
	document_popup_layer.visible = true

	# 문서를 처음 열 때 사운드 재생
	await play_document_popup_sound(event)

	# 문서를 열게 한 직전 입력이 문서 넘기기로 사용되지 않게 한다.
	await wait_for_document_popup_input_release()

	while is_document_popup_open:
		await get_tree().process_frame

		# ESC로 문서 닫기
		if (
			Input.is_action_just_pressed("esc")
			or Input.is_action_just_pressed("ui_cancel")
		):
			await play_document_popup_sound(event)
			break

		# Space 또는 마우스 왼쪽 클릭으로 다음 장
		if (
			Input.is_action_just_pressed("ui_accept")
			or Input.is_action_just_pressed("mouse_left")
		):
			var next_page = current_page + 1
			var next_path = get_next_document_popup_page_path(
				event,
				next_page
			)

			# 다음 페이지가 있으면 이미지 변경
			if next_path != "":
				current_page = next_page

				await play_document_popup_sound(event)
				set_document_popup_image(next_path)

				# 같은 입력이 다시 사용되는 것을 방지
				await wait_for_document_popup_input_release()
				continue

			# 다음 페이지가 없고 자동 닫기가 켜져 있으면 닫기
			if close_on_last_page:
				await play_document_popup_sound(event)
				break

	# 팝업 종료
	close_document_popup()

	# 팝업을 닫은 입력이 다음 text 이벤트를 넘기지 않도록 한다.
	await wait_for_document_popup_input_release()
# 문서 이미지를 화면에 계속 표시하면서
# 내부의 대사 이벤트를 순서대로 실행하는 함수
#
# document_events 안에서는 주로 다음 이벤트를 사용한다.
# - text
# - portrait
# - story_dialogue
# - sound
func run_document_dialogue_event(event):
	setup_document_popup_ui()

	var document_path = str(event.get("path", ""))
	var document_events = event.get("document_events", [])

	if document_path == "":
		push_error("document_dialogue 이벤트에 path 값이 없음")
		return

	if typeof(document_events) != TYPE_ARRAY:
		push_error(
			"document_dialogue의 document_events가 Array가 아님"
		)
		return

	if not set_document_popup_image(document_path):
		return

	is_document_popup_open = true
	document_popup_layer.visible = true

	# 문서 이미지보다 대화창이 위에 보이도록 잠시 z_index를 올린다.
	var original_dialogue_z_index = dialogue_box.z_index

	dialogue_box.z_index = document_popup_layer.z_index + 1

	# 문서를 처음 열 때 종이 효과음 재생
	await play_document_popup_sound(event)

	# 문서를 열게 한 입력이 첫 대사로 전달되지 않도록 한다.
	await wait_for_document_popup_input_release()

	# 문서 이미지를 유지한 채 내부 대사 실행
	if document_events.size() > 0:
		await run_events(document_events)

	# 대화창 레이어 원상 복구
	dialogue_box.z_index = original_dialogue_z_index

	# 내부 대사가 모두 끝나면 문서 이미지도 닫음
	close_document_popup()

	# 마지막 대사를 닫은 입력이 다음 외부 이벤트로 전달되지 않게 한다.
	await wait_for_document_popup_input_release()

# ============================================================
# 입력 프롬프트 함수 모음
# ============================================================

# 입력 프롬프트 UI 생성 함수
func setup_input_prompt_ui():
	if input_prompt_layer != null:
		return

	input_prompt_layer = Control.new()
	input_prompt_layer.name = "InputPromptLayer"
	input_prompt_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	input_prompt_layer.offset_left = 0
	input_prompt_layer.offset_top = 0
	input_prompt_layer.offset_right = 0
	input_prompt_layer.offset_bottom = 0
	input_prompt_layer.visible = false
	input_prompt_layer.z_index = 210
	input_prompt_layer.mouse_filter = Control.MOUSE_FILTER_STOP

	var dim = ColorRect.new()
	dim.name = "InputPromptDim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.offset_left = 0
	dim.offset_top = 0
	dim.offset_right = 0
	dim.offset_bottom = 0
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP

	input_prompt_panel = Panel.new()
	input_prompt_panel.name = "InputPromptPanel"
	input_prompt_panel.position = Vector2(560, 350)
	input_prompt_panel.size = Vector2(800, 360)
	input_prompt_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.02, 0.02, 0.02, 0.92)
	panel_style.border_color = Color(0.75, 0.75, 0.75, 0.45)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24
	input_prompt_panel.add_theme_stylebox_override("panel", panel_style)

	var font = load("res://fonts/x12y12pxMaruMinyaHangul.ttf")

	input_prompt_message_label = Label.new()
	input_prompt_message_label.name = "MessageLabel"
	input_prompt_message_label.position = Vector2(40, 36)
	input_prompt_message_label.size = Vector2(720, 80)
	input_prompt_message_label.text = ""
	input_prompt_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	input_prompt_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	input_prompt_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	input_prompt_message_label.add_theme_color_override("font_color", Color("#d8d0c8"))
	input_prompt_message_label.add_theme_font_override("font", font)
	input_prompt_message_label.add_theme_font_size_override("font_size", 28)

	input_prompt_line_edit = LineEdit.new()
	input_prompt_line_edit.name = "InputLineEdit"
	input_prompt_line_edit.position = Vector2(100, 145)
	input_prompt_line_edit.size = Vector2(600, 54)
	input_prompt_line_edit.placeholder_text = ""
	input_prompt_line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input_prompt_line_edit.clear_button_enabled = true
	input_prompt_line_edit.add_theme_font_override("font", font)
	input_prompt_line_edit.add_theme_font_size_override("font_size", 28)

	input_prompt_help_label = Label.new()
	input_prompt_help_label.name = "HelpLabel"
	input_prompt_help_label.position = Vector2(40, 230)
	input_prompt_help_label.size = Vector2(720, 80)
	input_prompt_help_label.text = "Enter/Space : 확인    ESC : 취소"
	input_prompt_help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	input_prompt_help_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	input_prompt_help_label.add_theme_color_override("font_color", Color("#a8a0a0"))
	input_prompt_help_label.add_theme_font_override("font", font)
	input_prompt_help_label.add_theme_font_size_override("font_size", 22)

	input_prompt_panel.add_child(input_prompt_message_label)
	input_prompt_panel.add_child(input_prompt_line_edit)
	input_prompt_panel.add_child(input_prompt_help_label)

	input_prompt_layer.add_child(dim)
	input_prompt_layer.add_child(input_prompt_panel)

	add_child(input_prompt_layer)

	if not input_prompt_line_edit.text_changed.is_connected(_on_input_prompt_text_changed):
		input_prompt_line_edit.text_changed.connect(_on_input_prompt_text_changed)
# 입력 프롬프트에서 허용되는 글자인지 확인하는 함수
func is_allowed_input_prompt_character(character_text):
	if character_text == "":
		return false

	var code = character_text.unicode_at(0)

	# 숫자 0~9
	if input_prompt_allow_numbers:
		if code >= 48 and code <= 57:
			return true

	# 영문 A~Z / a~z
	if input_prompt_allow_letters:
		if code >= 65 and code <= 90:
			return true

		if code >= 97 and code <= 122:
			return true

	return false
# 입력 프롬프트 문자열 필터링 함수
func filter_input_prompt_text(text):
	var result = ""

	for i in range(text.length()):
		var character_text = text.substr(i, 1)

		if is_allowed_input_prompt_character(character_text):
			result += character_text

		if input_prompt_max_length > 0 and result.length() >= input_prompt_max_length:
			break

	return result
# 입력값이 변경될 때 허용 문자만 남기는 함수
func _on_input_prompt_text_changed(new_text):
	if is_filtering_input_prompt_text:
		return

	var filtered_text = filter_input_prompt_text(new_text)

	if filtered_text != new_text:
		is_filtering_input_prompt_text = true
		input_prompt_line_edit.text = filtered_text
		input_prompt_line_edit.caret_column = filtered_text.length()
		is_filtering_input_prompt_text = false

	# 입력 프롬프트가 열린 상태에서 실제 입력 변화가 있을 때 효과음 재생
	if is_input_prompt_open:
		if choice_sound != null:
			choice_sound.play()
# 입력 프롬프트 표시 함수
func show_input_prompt(event):
	setup_input_prompt_ui()

	input_prompt_allow_letters = bool(event.get("allow_letters", true))
	input_prompt_allow_numbers = bool(event.get("allow_numbers", true))
	input_prompt_max_length = int(event.get("max_length", 0))

	#var min_length = int(event.get("min_length", 0))
	var message = str(event.get("message", "값을 입력하세요."))
	var placeholder = str(event.get("placeholder", ""))

	input_prompt_message_label.text = message
	is_filtering_input_prompt_text = true
	input_prompt_line_edit.text = ""
	is_filtering_input_prompt_text = false
	input_prompt_line_edit.placeholder_text = placeholder
	input_prompt_line_edit.max_length = input_prompt_max_length
	input_prompt_line_edit.secret = bool(event.get("secret", false))

	input_prompt_help_label.text = make_input_prompt_help_text(event)

	input_prompt_layer.visible = true
	is_input_prompt_open = true

	input_prompt_line_edit.grab_focus()

	# 직전 Space/마우스 입력이 바로 확인으로 처리되는 것 방지
	await get_tree().process_frame
	await get_tree().process_frame

	while is_input_prompt_open:
		await get_tree().process_frame

		if Input.is_action_just_pressed("esc") or Input.is_action_just_pressed("ui_cancel"):
			is_input_prompt_open = false
			input_prompt_layer.visible = false

			return {
				"confirmed": false,
				"text": ""
			}

		if Input.is_action_just_pressed("ui_accept"):
			var input_text = input_prompt_line_edit.text.strip_edges()

			#if input_text.length() < min_length:
				#input_prompt_help_label.text = "최소 " + str(min_length) + "글자 이상 입력해야 한다."
				#continue

			is_input_prompt_open = false
			input_prompt_layer.visible = false

			return {
				"confirmed": true,
				"text": input_text
			}

	input_prompt_layer.visible = false

	return {
		"confirmed": false,
		"text": ""
	}
# 입력 프롬프트 도움말 텍스트 생성 함수
func make_input_prompt_help_text(_event):
	#var allow_letters = bool(event.get("allow_letters", true))
	#var allow_numbers = bool(event.get("allow_numbers", true))
	#var min_length = int(event.get("min_length", 0))
	#var max_length = int(event.get("max_length", 0))

	#var type_text = ""
#
	#if allow_letters and allow_numbers:
		#type_text = "영문/숫자"
	#elif allow_letters:
		#type_text = "영문"
	#elif allow_numbers:
		#type_text = "숫자"
	#else:
		#type_text = "입력 불가"
#
	#var length_text = ""
#
	#if min_length > 0 and max_length > 0:
		#length_text = " / " + str(min_length) + "~" + str(max_length) + "글자"
	#elif min_length > 0:
		#length_text = " / 최소 " + str(min_length) + "글자"
	#elif max_length > 0:
		#length_text = " / 최대 " + str(max_length) + "글자"

	return "\nEnter/Space : 확인"
# 입력값 비교용 정규화 함수
func normalize_input_prompt_answer(text, case_sensitive):
	var result = str(text).strip_edges()

	if not case_sensitive:
		result = result.to_lower()

	return result
# 입력값이 정답인지 확인하는 함수
func is_input_prompt_answer_correct(event, input_text):
	var case_sensitive = bool(event.get("case_sensitive", false))
	var normalized_input = normalize_input_prompt_answer(input_text, case_sensitive)

	# answers 배열이 있으면 여러 정답 허용
	if event.has("answers"):
		var answers = event["answers"]

		if typeof(answers) == TYPE_ARRAY:
			for answer_value in answers:
				var normalized_array_answer = normalize_input_prompt_answer(
					str(answer_value),
					case_sensitive
				)

				if normalized_input == normalized_array_answer:
					return true

			return false

	# answer 하나만 있는 경우
	var single_answer = str(event.get("answer", ""))

	# answer가 비어 있으면 입력이 유효한 것만으로 성공 처리
	if single_answer == "":
		return true

	var normalized_single_answer = normalize_input_prompt_answer(
		single_answer,
		case_sensitive
	)

	return normalized_input == normalized_single_answer
# input_prompt 이벤트 실행 함수
func run_input_prompt_event(event):
	var result = await show_input_prompt(event)

	if not bool(result.get("confirmed", false)):
		var cancel_events = event.get("cancel_events", [])

		if typeof(cancel_events) == TYPE_ARRAY and cancel_events.size() > 0:
			await run_events(cancel_events)

		return

	var input_text = str(result.get("text", ""))
	var is_correct = is_input_prompt_answer_correct(event, input_text)

	if is_correct:
		var success_flag = str(event.get("success_flag", ""))

		if success_flag != "":
			set_flag(success_flag)

		var success_events = event.get("success_events", [])

		if typeof(success_events) == TYPE_ARRAY and success_events.size() > 0:
			await run_events(success_events)

	else:
		var fail_flag = str(event.get("fail_flag", ""))

		if fail_flag != "":
			set_flag(fail_flag)

		var fail_events = event.get("fail_events", [])

		if typeof(fail_events) == TYPE_ARRAY and fail_events.size() > 0:
			await run_events(fail_events)

# ============================================================
# 기타 함수 모음
# ============================================================

# 이동 화살표의 로컬 기준 판정 크기 반환 함수
func get_move_arrow_local_hitbox_size(arrow):
	var hitbox_size = MOVE_ARROW_HITBOX_FALLBACK_SIZE

	# TextureRect의 실제 size가 설정되어 있으면 그걸 우선 사용
	if arrow is Control:
		if arrow.size.x > 0 and arrow.size.y > 0:
			hitbox_size = arrow.size

	# size가 이상하면 texture 원본 크기 사용
	if arrow is TextureRect:
		if arrow.texture != null:
			if hitbox_size.x <= 0 or hitbox_size.y <= 0:
				hitbox_size = arrow.texture.get_size()

	if hitbox_size.x <= 0 or hitbox_size.y <= 0:
		hitbox_size = MOVE_ARROW_HITBOX_FALLBACK_SIZE

	return hitbox_size
# 회전/스케일까지 반영된 이동 화살표 판정 Rect 반환 함수
func get_move_arrow_hitbox_rect(direction):
	if not move_arrows.has(direction):
		return Rect2()

	var arrow = move_arrows[direction]

	if arrow == null:
		return Rect2()

	if not arrow.visible:
		return Rect2()

	var hitbox_size = get_move_arrow_local_hitbox_size(arrow)
	var transform = arrow.get_global_transform()

	# 화살표 로컬 사각형의 네 꼭짓점을 실제 화면 좌표로 변환
	var p1 = transform * Vector2(0, 0)
	var p2 = transform * Vector2(hitbox_size.x, 0)
	var p3 = transform * Vector2(0, hitbox_size.y)
	var p4 = transform * Vector2(hitbox_size.x, hitbox_size.y)

	var min_x = min(min(p1.x, p2.x), min(p3.x, p4.x))
	var max_x = max(max(p1.x, p2.x), max(p3.x, p4.x))
	var min_y = min(min(p1.y, p2.y), min(p3.y, p4.y))
	var max_y = max(max(p1.y, p2.y), max(p3.y, p4.y))

	var hitbox_rect = Rect2(
		Vector2(min_x, min_y),
		Vector2(max_x - min_x, max_y - min_y)
	)

	return hitbox_rect.grow(MOVE_ARROW_HITBOX_PADDING)
# 현재 마우스가 올라간 이동 방향 반환
func get_mouse_over_move_arrow_direction():
	var mouse_pos = get_global_mouse_position()

	for direction in move_arrows.keys():
		var hitbox_rect = get_move_arrow_hitbox_rect(direction)

		if hitbox_rect.has_point(mouse_pos):
			return str(direction)

	return ""
# 현재 마우스가 이동 화살표 위에 있는지 확인
func is_mouse_over_visible_move_arrow():
	return get_mouse_over_move_arrow_direction() != ""
# 현재 마우스가 상호작용 가능 버튼 위에 있는지 확인
func is_mouse_over_interaction_button():
	var mouse_pos = get_global_mouse_position()

	for child in interaction_buttons.get_children():
		if not child is Button:
			continue

		if not child.visible:
			continue

		if child.disabled:
			continue

		if child.get_global_rect().has_point(mouse_pos):
			return true

	return false
# 탐색 화면에서 마우스 포인터를 바꿔도 되는 상태인지 확인
func can_use_explore_mouse_cursor():
	if battle_scene != null:
		return false

	if is_story_playing:
		return false

	if is_dialogue_showing:
		return false

	if is_choosing:
		return false

	if is_moving:
		return false

	if is_interacting:
		return false

	if is_game_paused:
		return false

	return true
# 현재 상태에 맞춰 마우스 포인터 갱신
func update_mouse_cursor():
	# 인벤토리/정리 화면에서 아이템을 들고 있으면 최우선
	if is_dragging_item or is_arrange_dragging_item:
		set_mouse_cursor(MOUSE_CURSOR_HOLD)
		return

	# 일반 탐색 상태가 아니면 기본 포인터
	if not can_use_explore_mouse_cursor():
		set_mouse_cursor(MOUSE_CURSOR_BASIC)
		return

	# 인벤토리나 정리 화면이 열려 있을 때는
	# 드래그 중이 아니면 기본 포인터 유지
	if is_inventory_open or is_inventory_arrange_open:
		set_mouse_cursor(MOUSE_CURSOR_BASIC)
		return

	# 이동 화살표 위
	if is_mouse_over_visible_move_arrow():
		set_mouse_cursor(MOUSE_CURSOR_MOVE)
		return

	# 상호작용 가능 영역 위
	if is_mouse_over_interaction_button():
		set_mouse_cursor(MOUSE_CURSOR_INTERACT)
		return

	set_mouse_cursor(MOUSE_CURSOR_BASIC)
# 마우스 포인터 이미지들을 미리 로드하는 함수
func setup_mouse_cursors():
	mouse_cursor_textures.clear()

	load_mouse_cursor_texture(MOUSE_CURSOR_BASIC, CURSOR_BASIC_PATH)
	load_mouse_cursor_texture(MOUSE_CURSOR_HOLD, CURSOR_HOLD_PATH)
	load_mouse_cursor_texture(MOUSE_CURSOR_INTERACT, CURSOR_INTERACT_PATH)
	load_mouse_cursor_texture(MOUSE_CURSOR_MOVE, CURSOR_MOVE_PATH)

	set_mouse_cursor(MOUSE_CURSOR_BASIC)
# 마우스 포인터 이미지 1개 로드 함수
func load_mouse_cursor_texture(cursor_type, path):
	if path == "":
		return

	if not ResourceLoader.exists(path):
		push_warning("마우스 포인터 이미지 없음: " + str(path))
		return

	var texture = load(path)

	if texture == null:
		push_warning("마우스 포인터 이미지 로드 실패: " + str(path))
		return

	mouse_cursor_textures[cursor_type] = texture
# 마우스 포인터 기준점 반환 함수
func get_mouse_cursor_hotspot(cursor_type):
	# 현재 이미지들이 화살표/손가락처럼 왼쪽 위 끝을 기준으로 찍는 구조라면
	# 이 값이 가장 무난하다.
	# 96x96 기준 대략 왼쪽 위쪽 포인터 끝.
	match cursor_type:
		MOUSE_CURSOR_BASIC:
			return Vector2(20, 10)

		MOUSE_CURSOR_HOLD:
			return Vector2(8, 6)

		MOUSE_CURSOR_INTERACT:
			return Vector2(8, 6)

		MOUSE_CURSOR_MOVE:
			return Vector2(8, 6)

		_:
			return Vector2(0, 0)
# 실제 마우스 포인터 변경 함수
func set_mouse_cursor(cursor_type):
	if current_mouse_cursor_type == cursor_type:
		return

	if not mouse_cursor_textures.has(cursor_type):
		return

	current_mouse_cursor_type = cursor_type

	Input.set_custom_mouse_cursor(
		mouse_cursor_textures[cursor_type],
		Input.CURSOR_ARROW,
		get_mouse_cursor_hotspot(cursor_type)
	)
# 이동 화살표 마우스 클릭 처리 함수
func handle_move_arrow_mouse_click():
	if not Input.is_action_just_pressed("mouse_left"):
		return false

	if not can_click_move_arrow():
		return false

	var move_direction = get_mouse_over_move_arrow_direction()

	if move_direction == "":
		return false

	get_viewport().set_input_as_handled()

	await try_move_to_exit(move_direction)

	return true
# 이펙트 효과 함수
func effect(sound_effect, shake_effect, fade_effect, direction, footstep_data = {}):
	# 이동 이펙트 시작 시 강제 OFF
	stop_room_idle_motion(true)
	
	# 발소리 효과
	if sound_effect:
		play_move_footstep_sound(footstep_data)
		
	if shake_effect:
		var shake_tween = create_tween()
		if direction == "up":
			# 화면 앞뒤 흔들림
			shake_tween.tween_property(
				background,
				"scale",
				Vector2(1.35, 1.35),
				0.22
			)
			
			# 화면 좌우 흔들림
			shake_tween.tween_property(
				background,
				"position",
				Vector2(40, 0),
				0.06
			)

			shake_tween.tween_property(
				background,
				"position",
				Vector2(-40, 0),
				0.06
			)
			
			shake_tween.tween_property(
				background,
				"position",
				Vector2(0, 0),
				0.06
			)
			
			shake_tween.tween_property(
				background,
				"scale",
				Vector2(1.0, 1.0),
				0.28
			)
		elif direction == "down" or direction == "left" or direction == "right":
						
			# 화면 좌우 흔들림
			shake_tween.tween_property(
				background,
				"position",
				Vector2(40, 0),
				0.06
			)

			shake_tween.tween_property(
				background,
				"position",
				Vector2(-40, 0),
				0.06
			)
			
			shake_tween.tween_property(
				background,
				"position",
				Vector2(0, 0),
				0.06
			)
		else:
			print("no effect")
	
	if fade_effect:
		# 암전 처리
		var fade_tween = create_tween()
		
		# 화면을 즉시 어둡게 만듦
		fade_tween.tween_property(
			fade,
			"color:a",
			1,
			0
		)
		
		# 천천히 다시 밝아짐
		fade_tween.tween_property(
			fade,
			"color:a",
			0.0,
			2.5
		)
	
	await get_tree().create_timer(0.3).timeout
# 플레이어 체력 UI 갱신 함수
func update_player_status_ui():
	var display_max_hp = clamp_player_hp_to_current_max()

	player_hp_text.text = str(int(player_hp)) + " / " + str(int(display_max_hp))
# ID 기반 스토리 사운드 Dictionary 등록 해제
#
# 같은 ID로 새로운 사운드가 재생된 경우,
# 이전 사운드의 finished 신호가 새 사운드 등록까지 지우지 않도록
# 저장된 플레이어가 동일할 때만 제거한다.
func unregister_story_sound(sound_id, sound):
	var sound_key = str(sound_id).strip_edges()

	if sound_key == "":
		return

	if not active_story_sounds.has(sound_key):
		return

	if active_story_sounds[sound_key] == sound:
		active_story_sounds.erase(sound_key)
# 재생이 끝난 스토리 사운드 노드 정리
func cleanup_story_sound_player(sound_id, sound):
	unregister_story_sound(sound_id, sound)

	if sound == null:
		return

	if not is_instance_valid(sound):
		return

	sound.queue_free()
# 특정 ID의 스토리 사운드 정지
func stop_story_sound_by_id(sound_id, fade_time = 0.0):
	var sound_key = str(sound_id).strip_edges()

	if sound_key == "":
		return

	if not active_story_sounds.has(sound_key):
		print("정지할 스토리 사운드가 없음: " + sound_key)
		return

	var sound = active_story_sounds[sound_key]

	# 정지 요청과 동시에 Dictionary에서는 먼저 제거한다.
	# 같은 ID의 새로운 사운드가 곧바로 재생될 수도 있기 때문이다.
	active_story_sounds.erase(sound_key)

	if sound == null:
		return

	if not is_instance_valid(sound):
		return

	# 페이드 도중 자연 종료 finished 신호가 발생해도
	# 노드가 먼저 제거되지 않도록 표시한다.
	sound.set_meta("manual_stop", true)

	var safe_fade_time = max(float(fade_time), 0.0)

	if safe_fade_time > 0.0 and sound.playing:
		var tween = create_tween()

		tween.tween_property(
			sound,
			"volume_db",
			-80.0,
			safe_fade_time
		)

		await tween.finished

	if sound != null and is_instance_valid(sound):
		sound.stop()
		sound.queue_free()
# 현재 ID로 등록된 모든 스토리 사운드 정지
func stop_all_story_sounds(fade_time = 0.0):
	var sounds = []

	# Dictionary를 순회하면서 바로 erase하면 문제가 생길 수 있으므로
	# 먼저 재생 노드 목록을 따로 복사한다.
	for sound_id in active_story_sounds.keys():
		var sound = active_story_sounds[sound_id]

		if sound == null:
			continue

		if not is_instance_valid(sound):
			continue

		sound.set_meta("manual_stop", true)
		sounds.append(sound)

	active_story_sounds.clear()

	if sounds.size() == 0:
		return

	var safe_fade_time = max(float(fade_time), 0.0)

	if safe_fade_time > 0.0:
		var tween = create_tween()
		tween.set_parallel(true)

		var has_fade_target = false

		for sound in sounds:
			if sound == null or not is_instance_valid(sound):
				continue

			if not sound.playing:
				continue

			has_fade_target = true

			tween.tween_property(
				sound,
				"volume_db",
				-80.0,
				safe_fade_time
			)

		if has_fade_target:
			await tween.finished

	for sound in sounds:
		if sound == null or not is_instance_valid(sound):
			continue

		sound.stop()
		sound.queue_free()
# stop_sound JSON 이벤트 실행
func run_stop_story_sound_event(event):
	var fade_time = max(
		float(event.get("fade_time", 0.0)),
		0.0
	)

	# 등록된 스토리 사운드 전부 정지
	if bool(event.get("all", false)):
		await stop_all_story_sounds(fade_time)
		return

	# 특정 ID 사운드 정지
	var sound_id = str(
		event.get(
			"id",
			event.get("sound_id", "")
		)
	).strip_edges()

	if sound_id == "":
		push_warning(
			"stop_sound 이벤트에 id 또는 all 값이 없음"
		)
		return

	await stop_story_sound_by_id(
		sound_id,
		fade_time
	)
# 스토리 이벤트용 효과음 재생 함수
#
# sound_id가 비어 있으면:
# - 기존처럼 일반 단발 효과음
# - 재생이 끝나면 자동 제거
#
# sound_id가 있으면:
# - active_story_sounds에 저장
# - stop_sound 이벤트로 정지 가능
#
# loop가 true이면 반드시 sound_id를 지정해야 한다.
func play_story_sound(
	path,
	volume_db = 0.0,
	wait_until_finished = false,
	sound_id = "",
	loop = false
):
	var sound_path = str(path).strip_edges()
	var sound_key = str(sound_id).strip_edges()
	var should_loop = bool(loop)
	var should_wait = bool(wait_until_finished)

	if sound_path == "":
		return

	if not ResourceLoader.exists(sound_path):
		push_error(
			"스토리 효과음 파일이 없음: "
			+ sound_path
		)
		return

	# 반복 사운드는 finished 신호가 발생하지 않으므로
	# 반드시 ID가 있어야 나중에 정지할 수 있다.
	if should_loop and sound_key == "":
		push_warning(
			"loop가 true인 sound 이벤트에는 id가 필요함: "
			+ sound_path
		)

		# ID가 없는 무한 루프 노드가 남지 않도록 반복을 해제한다.
		should_loop = false

	# 반복 사운드를 기다리면 다음 이벤트가 영원히 진행되지 않는다.
	if should_loop and should_wait:
		push_warning(
			"loop가 true인 sound 이벤트는 wait를 사용할 수 없음: "
			+ sound_key
		)

		should_wait = false

	# 같은 ID의 사운드가 이미 재생 중이면 기존 사운드를 먼저 정지
	if sound_key != "" and active_story_sounds.has(sound_key):
		await stop_story_sound_by_id(
			sound_key,
			0.0
		)

	var stream = load(sound_path)

	if stream == null:
		push_error(
			"스토리 효과음 로드 실패: "
			+ sound_path
		)
		return

	# 다른 곳에서 같은 AudioStream 리소스를 사용할 수 있으므로
	# 복사본에만 loop 설정을 적용한다.
	stream = stream.duplicate()

	if stream is AudioStreamMP3:
		stream.loop = should_loop

	elif stream is AudioStreamOggVorbis:
		stream.loop = should_loop

	var sound = AudioStreamPlayer.new()

	sound.stream = stream
	sound.volume_db = float(volume_db)
	sound.set_meta(
		"base_volume_db",
		float(volume_db)
	)
	sound.set_meta("manual_stop", false)

	# 현재 SFX 설정 적용
	apply_sfx_volume_to_player(sound)

	add_child(sound)

	# ID가 있는 사운드만 정지 가능한 사운드로 등록
	if sound_key != "":
		active_story_sounds[sound_key] = sound

	# wait가 false인 사운드는 재생이 끝났을 때 자동으로 정리
	if not should_wait:
		sound.finished.connect(
			func():
				if sound == null:
					return

				if not is_instance_valid(sound):
					return

				# stop_sound에서 페이드 정지 중이라면
				# 정지 함수가 직접 노드를 제거한다.
				if bool(
					sound.get_meta(
						"manual_stop",
						false
					)
				):
					return

				cleanup_story_sound_player(
					sound_key,
					sound
				)
		)

	sound.play()

	# wait가 true이면 재생 종료까지 현재 이벤트를 대기
	if should_wait:
		await sound.finished

		cleanup_story_sound_player(
			sound_key,
			sound
		)
# 단발 효과음 재생 함수
func play_one_shot_sfx(path, volume_db = 0.0):
	if path == "":
		return

	if not ResourceLoader.exists(path):
		push_warning("단발 효과음 파일 없음: " + str(path))
		return

	var stream = load(path)

	if stream == null:
		push_warning("단발 효과음 로드 실패: " + str(path))
		return

	stream = stream.duplicate()

	if stream is AudioStreamMP3:
		stream.loop = false
	elif stream is AudioStreamOggVorbis:
		stream.loop = false

	var sound = AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = float(volume_db)
	sound.set_meta("base_volume_db", float(volume_db))

	apply_sfx_volume_to_player(sound)

	add_child(sound)
	sound.play()

	sound.finished.connect(
		func():
			sound.queue_free()
	)
# footstep_sound 값을 Dictionary 형태로 정리하는 함수
func normalize_footstep_sound_data(value):
	if typeof(value) == TYPE_DICTIONARY:
		return value

	if typeof(value) == TYPE_STRING:
		var path_text = str(value)

		if path_text == "":
			return {}

		return {
			"path": path_text
		}

	return {}
# 현재 방/출구 기준 걷기 사운드 데이터 가져오기
func get_move_footstep_data(room, exit_data):
	var result = {}

	# 방 전체 기본 걷기 사운드
	if not room.is_empty() and room.has("footstep_sound"):
		result = normalize_footstep_sound_data(room["footstep_sound"])

	# 특정 출구 걷기 사운드가 있으면 우선 적용
	if not exit_data.is_empty() and exit_data.has("footstep_sound"):
		result = normalize_footstep_sound_data(exit_data["footstep_sound"])

	return result
# 이동용 걷기 사운드 재생 함수
func play_move_footstep_sound(footstep_data):
	if typeof(footstep_data) == TYPE_DICTIONARY:
		var sound_path = str(footstep_data.get("path", ""))

		if sound_path != "":
			play_one_shot_sfx(
				sound_path,
				float(footstep_data.get("volume_db", 0.0))
			)
			return

	# 별도 지정이 없으면 기존 FootstepSound 사용
	if footstep_sound != null:
		footstep_sound.play()
# BGM 재생 함수
func play_bgm(path, volume_db = -5.0, loop = true):
	var bgm_path = str(path).strip_edges()

	if bgm_path == "":
		return

	if not ResourceLoader.exists(bgm_path):
		push_warning("BGM 파일이 없음: " + bgm_path)
		return

	var stream = load(bgm_path)

	if stream == null:
		push_warning("BGM 로드 실패: " + bgm_path)
		return

	# 다른 곳에서 동일한 AudioStream 리소스를 사용할 수 있으므로
	# 복사본에만 loop 설정을 적용한다.
	stream = stream.duplicate()

	if stream is AudioStreamMP3:
		stream.loop = bool(loop)

	elif stream is AudioStreamOggVorbis:
		stream.loop = bool(loop)

	current_bgm_path = bgm_path
	current_bgm_base_volume_db = float(volume_db)

	bgm_player.stream = stream
	apply_bgm_volume()
	bgm_player.play()
# 현재 설정값을 BGMPlayer에 적용하는 함수
func apply_bgm_volume():
	if bgm_player == null:
		return

	# GameSession의 BGM 설정값을 dB로 변환한다.
	# 예: 100% = 0db, 50% = 약 -6db, 0% = -80db
	var setting_volume_db = GameSession.get_bgm_volume_db()

	bgm_player.volume_db = current_bgm_base_volume_db + setting_volume_db
# BGM 정지 함수
func stop_bgm():
	bgm_player.stop()
# 배경 변경 함수
func change_background(path):
	if path == "":
		return

	stop_room_idle_motion(true)
	clear_room_ambient_overlay()
	stop_room_ambient_sound()	

	background.texture = load(path)

# ============================================================
# 랜덤 출구 목적지 처리
# ============================================================

# 랜덤 출구 규칙에서 required_flag / required_flag_missing 목록 가져오기
# 문자열 1개 또는 배열 모두 지원한다.
func get_random_exit_rule_flags(rule, key_name):
	var result = []

	if rule == null:
		return result

	if typeof(rule) != TYPE_DICTIONARY:
		return result

	if not rule.has(key_name):
		return result

	var value = rule[key_name]

	if typeof(value) == TYPE_STRING:
		var flag_id = str(value).strip_edges()

		if flag_id != "":
			result.append(flag_id)

	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value).strip_edges()

			if flag_id != "":
				result.append(flag_id)

	return result
# 랜덤 목적지 규칙이 현재 플래그 조건에 맞는지 확인
func can_use_random_exit_rule(rule):
	if rule == null or typeof(rule) != TYPE_DICTIONARY:
		return false

	# required_flag는 모두 가지고 있어야 한다.
	for flag_id in get_random_exit_rule_flags(rule, "required_flag"):
		if not has_flag(flag_id):
			return false

	# required_flag_missing은 모두 없어야 한다.
	for flag_id in get_random_exit_rule_flags(rule, "required_flag_missing"):
		if has_flag(flag_id):
			return false

	return true
# 낮은 확률의 특수 목적지 처리
# random_overrides는 위에서부터 순서대로 검사한다.
# 먼저 성공한 규칙 하나만 적용된다.
func get_random_exit_override_target(exit_data):
	if not exit_data.has("random_overrides"):
		return ""

	var random_overrides = exit_data["random_overrides"]

	if typeof(random_overrides) != TYPE_ARRAY:
		return ""

	for rule in random_overrides:
		if rule == null or typeof(rule) != TYPE_DICTIONARY:
			continue

		if not can_use_random_exit_rule(rule):
			continue

		var target_room = str(rule.get("target", "")).strip_edges()

		if target_room == "":
			continue

		if get_room_data_by_id(target_room, false).is_empty():
			push_warning("random_overrides 대상 방이 없음: " + target_room)
			continue

		# chance는 0~100 기준 퍼센트
		var chance = clamp(float(rule.get("chance", 0.0)), 0.0, 100.0)

		if randf() * 100.0 < chance:
			return target_room

	return ""
# 일반 랜덤 목적지 처리
# weight 비율에 따라 후보 중 하나를 선택한다.
func get_weighted_random_exit_target(exit_data):
	if not exit_data.has("random_targets"):
		return ""

	var random_targets = exit_data["random_targets"]

	if typeof(random_targets) != TYPE_ARRAY:
		return ""

	var valid_targets = []
	var total_weight = 0.0

	for rule in random_targets:
		if rule == null or typeof(rule) != TYPE_DICTIONARY:
			continue

		if not can_use_random_exit_rule(rule):
			continue

		var target_room = str(rule.get("target", "")).strip_edges()

		if target_room == "":
			continue

		if get_room_data_by_id(target_room, false).is_empty():
			push_warning("random_targets 대상 방이 없음: " + target_room)
			continue

		var weight = max(float(rule.get("weight", 0.0)), 0.0)

		if weight <= 0.0:
			continue

		valid_targets.append({
			"target": target_room,
			"weight": weight
		})

		total_weight += weight

	if valid_targets.is_empty() or total_weight <= 0.0:
		return ""

	var roll = randf() * total_weight
	var accumulated_weight = 0.0

	for target_data in valid_targets:
		accumulated_weight += float(target_data["weight"])

		if roll < accumulated_weight:
			return str(target_data["target"])

	# 소수점 오차 대비용
	return str(valid_targets[valid_targets.size() - 1]["target"])
# 출구의 실제 목적지 결정
# 우선순위:
# 1. random_overrides의 특수 확률 이동
# 2. random_targets의 가중치 랜덤 이동
# 3. 기존 target 기본 목적지
func get_exit_target_room(exit_data):
	var override_target = get_random_exit_override_target(exit_data)

	if override_target != "":
		return override_target

	var random_target = get_weighted_random_exit_target(exit_data)

	if random_target != "":
		return random_target

	return str(exit_data.get("target", "")).strip_edges()

# ============================================================
# 인벤토리 함수 모음
# ============================================================

# 인벤토리 드래그 종료 상태 정리 함수
func finish_inventory_drag_state():
	clear_weapon_click_state()
	is_dragging_item = false
	dragged_item = null
	dragged_item_button = null
	pressed_item = null
	pressed_item_button = null

	slot_highlight.visible = false

	# 기존에 선택한 아이템은 유지한다.
	# 성물/주물을 이동한 뒤에도 선택 중인 장착 무기의 설명을
	# 변경된 배치 기준으로 다시 표시하기 위해 필요하다.

	set_mouse_cursor(MOUSE_CURSOR_BASIC)
# 인벤토리 상호작용 함수
func _on_bag_button_pressed():
	# 스토리 이벤트 중이면 일반 조작 차단
	if is_story_playing:
		return
	
	if is_inventory_open:
		close_inventory()
	else:
		open_inventory()
# 인벤토리 열기 함수
func open_inventory():
	clear_weapon_click_state()
	if held_arrange_item != null:
		return
	if is_moving or is_interacting or is_dialogue_showing or is_choosing:
		return

	is_inventory_open = true
	inventory_ui.visible = true

	context_menu_item = null
	inventory_context_menu.visible = false

	selected_inventory_item = null

	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()
	update_inventory_portrait_ui()

	if bag_open_sound != null:
		bag_open_sound.play()

	set_interaction_buttons_disabled(true)
# 인벤토리 닫기 함수
func close_inventory():
	clear_weapon_click_state()
	if held_inventory_index >= 0:
		cancel_inventory_exchange()

	is_inventory_open = false
	inventory_ui.visible = false
	bag_open_sound.play()
	
	# 드래그 중이었다면 드래그 상태 초기화
	if is_dragging_item and dragged_item_button != null:
		dragged_item_button.position = dragged_item_original_position
		dragged_item_button.z_index = 0

	is_dragging_item = false
	dragged_item = null
	dragged_item_button = null
	pressed_item = null
	pressed_item_button = null
	slot_highlight.visible = false
	
	selected_inventory_item = null
	clear_selected_item_info()
	close_context_menu()

	# 인벤토리 닫으면 상호작용 버튼 다시 활성화
	set_interaction_buttons_disabled(false)
# 인벤토리 UI 아이템 표시 갱신 함수
func update_inventory_ui():

	# 이전 아이콘이 같은 프레임에 입력을 받지 않도록 먼저 숨긴다.
	for child in inventory_slots.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			child.hide()
		child.queue_free()

	# 연속 교환 중에는 임시 배치만 표시한다. 실제 능력치 계산은 기존 inventory를 사용한다.
	var display_items = inventory_exchange_items if held_inventory_index >= 0 else inventory
	for inventory_item in display_items:

		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		if not inventory_item.has("slot"):
			continue

		var image_path = get_item_image_path_from_inventory_item(inventory_item)

		if image_path == "":
			continue

		var item_size = get_inventory_item_grid_size(inventory_item)

		if item_size.x <= 0 or item_size.y <= 0:
			continue

		var start_slot = int(inventory_item.get("slot", -1))

		if start_slot < 0 or int(inventory_item.get("count", 1)) <= 0:
			continue

		var item_width = item_size.x
		var item_height = item_size.y

		var col = start_slot % inventory_cols
		var row = floori(start_slot / float(inventory_cols))

		var item_button = TextureButton.new()
		# 아이템 버튼이 Space 입력을 가져가지 않게 함
		item_button.focus_mode = Control.FOCUS_NONE
		item_button.texture_normal = load(image_path)
		item_button.ignore_texture_size = true
		item_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED

		# 아이템이 시작되는 슬롯 위치
		item_button.position = Vector2(
			col * (inventory_slot_size + inventory_slot_gap),
			row * (inventory_slot_size + inventory_slot_gap)
		)

		# 아이템 크기: width/height만큼 슬롯을 차지
		item_button.size = Vector2(
			(inventory_slot_size * item_width) + (inventory_slot_gap * (item_width - 1)),
			(inventory_slot_size * item_height) + (inventory_slot_gap * (item_height - 1))
		)
		
		# 현재 선택된 아이템이면 밝게 표시
		item_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
		item_button.z_index = 10
		
		if held_inventory_index >= 0:
			item_button.mouse_filter = Control.MOUSE_FILTER_IGNORE

		item_button.gui_input.connect(
			func(event):
				if held_inventory_index >= 0:
					return

				# 마우스 버튼 이벤트만 처리
				if event is InputEventMouseButton:
					# 기존 인벤토리 좌클릭 이벤트 처리
					if event.button_index == MOUSE_BUTTON_LEFT:
						if event.pressed:
							if inventory_context_menu.visible:
								close_context_menu()

							pressed_item = inventory_item
							pressed_item_button = item_button
							pressed_mouse_position = get_global_mouse_position()
							begin_weapon_click(inventory_item, "inventory", event.double_click)
						else:
							if is_dragging_item:
								stop_drag_item()
							elif is_same(pressed_item, inventory_item) and pressed_item_button == item_button:
								if not finish_weapon_click(inventory_item, "inventory"):
									item_sound.play()
								select_inventory_item(inventory_item)
							else:
								clear_weapon_click_state()

							pressed_item = null
							pressed_item_button = null
		)

		inventory_slots.add_child(item_button)
		add_item_count_label(item_button, inventory_item)

		if held_inventory_index < 0 and is_same(selected_inventory_item, inventory_item):
			create_inventory_selected_focus(start_slot, item_width, item_height)
# 인벤토리 가방에 넣지 못한 아이템을 임시 보관함에 추가하는 함수
func add_pending_loot(item_id, count = 1):
	if item_id == "":
		return

	if count <= 0:
		return

	for loot_item in pending_loot:
		if loot_item.get("id", "") == item_id:
			loot_item["count"] = int(loot_item.get("count", 1)) + count
			return

	pending_loot.append({
		"id": item_id,
		"count": count
	})
# 기존 인벤토리 선택 포커스 생성 함수
func create_inventory_selected_focus(start_slot, item_width, item_height):
	var col = start_slot % inventory_cols
	var row = floori(start_slot / float(inventory_cols))

	var focus_panel = Panel.new()
	focus_panel.position = Vector2(
		col * (inventory_slot_size + inventory_slot_gap),
		row * (inventory_slot_size + inventory_slot_gap)
	)

	focus_panel.size = Vector2(
		(inventory_slot_size * item_width) + (inventory_slot_gap * (item_width - 1)),
		(inventory_slot_size * item_height) + (inventory_slot_gap * (item_height - 1))
	)

	focus_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_panel.z_index = 20

	var style = StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.08)
	style.border_color = Color(1, 1, 1, 0.08)
	style.set_border_width_all(4)

	focus_panel.add_theme_stylebox_override("panel", style)

	inventory_slots.add_child(focus_panel)
# 기존 인벤토리 선택 아이템 지정 함수
func select_inventory_item(inventory_item):
	selected_inventory_item = inventory_item

	if inventory_item == null:
		clear_selected_item_info()
		update_inventory_ui()
		return

	show_selected_item_info(inventory_item)
	update_inventory_ui()
# 아이템이 차지하는 슬롯 목록 반환 함수
# 기존 인벤토리 코드 호환용 래퍼
func get_occupied_slots(inventory_item):
	return get_inventory_item_occupied_slots(inventory_item)
# 아이템 드래그 시작 함수
func start_drag_item(inventory_item, item_button):
	clear_weapon_click_state()
	is_dragging_item = true
	dragged_item = inventory_item
	dragged_item_button = item_button
	dragged_item_original_position = item_button.position
	
	item_button.z_index = 100
	item_sound.play()

	set_mouse_cursor(MOUSE_CURSOR_HOLD)
# 아이템 드래그 종료 함수
func stop_drag_item():
	if dragged_item == null or not is_instance_valid(dragged_item_button):
		finish_inventory_drag_state()
		update_inventory_ui()
		return

	var drop_item = dragged_item
	var target_slot = get_slot_from_mouse_position()
	var plan = get_inventory_drop_plan(drop_item, target_slot, inventory, true)
	var kind = plan.get("kind", "invalid")

	if kind == "displace":
		# 임시 목록에 첫 배치를 적용하고 밀려난 아이템을 계속 들고 있는다.
		if begin_inventory_exchange(drop_item, target_slot, int(plan["index"])):
			return
	elif kind == "merge":
		try_merge_inventory_stack_item(drop_item, int(inventory[int(plan["index"])]["slot"]))
	elif kind == "swap":
		if try_swap_inventory_items(drop_item, target_slot):
			item_sound.play()
	elif kind == "place":
		drop_item["slot"] = target_slot
		item_sound.play()

	# 실패한 배치도 실제 목록은 그대로이므로 UI를 재생성하면 원래 자리로 복귀한다.
	finish_inventory_drag_state()
	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()
# 같은 그리드 내 두 아이템의 교환 후 영역이 서로 겹치는지 확인한다.
func swap_destinations_overlap(source_slot, source_size, target_slot, target_size, cols):
	var source_slots = get_grid_slots_from_size(target_slot, source_size.x, source_size.y, cols)
	var target_slots = get_grid_slots_from_size(source_slot, target_size.x, target_size.y, cols)
	for slot in source_slots:
		if target_slots.has(slot):
			return true
	return false
# 일반 인벤토리 즉시 교환 가능 여부 (1x1 전용)
func can_swap_inventory_items(source_item, target_slot):
	# 기존 1x1 즉시 교환만 유지. 다중 슬롯은 별도 연속 교환으로 처리한다.
	return get_inventory_drop_plan(source_item, target_slot, inventory, true).get("kind", "") == "swap"
# 일반 인벤토리 아이템 교환 실행
func try_swap_inventory_items(source_item, target_slot):
	if not can_swap_inventory_items(source_item, target_slot):
		return false

	var target_index = find_inventory_item_index_at_slot(target_slot, source_item)
	var target_item = inventory[target_index]
	var source_slot = int(source_item.get("slot", -1))
	var target_item_slot = int(target_item.get("slot", -1))

	# 양쪽 검증이 성공한 뒤에만 위치를 변경한다.
	source_item["slot"] = target_item_slot
	target_item["slot"] = source_slot
	return true
# 실제 배치 영역 전체를 검사한다. 마우스가 가리키는 칸은 좌측 상단 기준이다.
# 일반 드래그와 연속 교환의 하이라이트/실행에서 같은 판정 결과를 사용한다.
func get_inventory_drop_plan(source_item, target_slot, item_list, allow_immediate_swap = false):
	var invalid = {"kind": "invalid"}
	var item_size = get_inventory_item_grid_size(source_item)
	if item_size.x <= 0 or item_size.y <= 0:
		return invalid
	if target_slot < 0 or target_slot >= inventory_cols * inventory_rows:
		return invalid
	if target_slot % inventory_cols + item_size.x > inventory_cols:
		return invalid
	if floori(target_slot / float(inventory_cols)) + item_size.y > inventory_rows:
		return invalid

	var target_slots = get_grid_slots_from_size(target_slot, item_size.x, item_size.y, inventory_cols)
	var collision_index = -1
	for i in range(item_list.size()):
		var other = item_list[i]
		if typeof(other) != TYPE_DICTIONARY or is_same(other, source_item):
			continue
		if int(other.get("slot", -1)) < 0 or int(other.get("count", 1)) <= 0:
			continue
		var occupied_slots = get_inventory_item_occupied_slots(other)
		for slot in target_slots:
			if occupied_slots.has(slot):
				# 두 개 이상의 아이템에 걸치면 교환 불가.
				if collision_index != -1:
					return invalid
				collision_index = i
				break

	if collision_index == -1:
		return {"kind": "place"}

	var target_item = item_list[collision_index]
	var target_size = get_inventory_item_grid_size(target_item)
	var item_data = get_item_data_by_id(source_item.get("id", ""))
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)
	if (source_item.get("id", "") == target_item.get("id", "")
		and bool(item_data.get("stackable", false)) and max_stack > 1
		and int(target_item.get("count", 1)) < max_stack
		and int(source_item.get("count", 1)) > 0):
		return {"kind": "merge", "index": collision_index}

	if allow_immediate_swap and item_size == Vector2i.ONE and target_size == Vector2i.ONE:
		# 기존 소형 아이템 즉시 교환. 일반 드래그의 원래 슬롯은 아직 존재한다.
		var source_slot = int(source_item.get("slot", -1))
		if can_place_item_at_except(source_slot, 1, 1, source_item, target_item):
			return {"kind": "swap", "index": collision_index}
		return invalid

	return {"kind": "displace", "index": collision_index}
# 일반 가방 연속 교환 시작: 원본 Dictionary 참조는 그대로 보존한다.
func begin_inventory_exchange(source_item, target_slot, target_index):
	if held_inventory_index >= 0 or target_index < 0 or target_index >= inventory.size():
		return false
	var source_index = -1
	for i in range(inventory.size()):
		if is_same(inventory[i], source_item):
			source_index = i
			break
	if source_index == -1 or source_index == target_index:
		return false

	inventory_exchange_refs = inventory.duplicate()
	inventory_exchange_original = inventory.duplicate(true)
	inventory_exchange_items = inventory.duplicate(true)
	inventory_exchange_items[source_index]["slot"] = target_slot
	inventory_exchange_items[target_index]["slot"] = -1
	held_inventory_index = target_index
	close_context_menu()
	finish_inventory_drag_state()
	update_inventory_ui()
	rebuild_held_inventory_icon()
	item_sound.play()
	update_slot_highlight()
	return true
# 임시 배치 도중 외부에서 실제 가방을 변경했다면 덮어쓰지 않는다.
func inventory_exchange_source_is_unchanged():
	if inventory.size() != inventory_exchange_refs.size():
		return false
	for i in range(inventory.size()):
		if not is_same(inventory[i], inventory_exchange_refs[i]) or inventory[i] != inventory_exchange_original[i]:
			return false
	return true
# 들고 있는 아이콘은 inventory_slots 밖에 둔다. UI 재생성 시 제거되지 않도록 한다.
func rebuild_held_inventory_icon():
	clear_held_inventory_icon()
	if held_inventory_index < 0:
		return
	var held_item = inventory_exchange_items[held_inventory_index]
	var item_size = get_inventory_item_grid_size(held_item)
	var icon = TextureButton.new()
	icon.name = "HeldInventoryIcon"
	icon.focus_mode = Control.FOCUS_NONE
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.ignore_texture_size = true
	icon.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var image_path = get_item_image_path_from_inventory_item(held_item)
	if image_path != "":
		icon.texture_normal = load(image_path)
	icon.size = Vector2(
		inventory_slot_size * item_size.x + inventory_slot_gap * (item_size.x - 1),
		inventory_slot_size * item_size.y + inventory_slot_gap * (item_size.y - 1)
	)
	icon.z_index = 110
	inventory_ui.add_child(icon)
	add_item_count_label(icon, held_item)
	held_inventory_icon = icon
	update_held_inventory_icon_position()
	set_mouse_cursor(MOUSE_CURSOR_HOLD)
func clear_held_inventory_icon():
	if is_instance_valid(held_inventory_icon):
		held_inventory_icon.hide()
		held_inventory_icon.queue_free()
	held_inventory_icon = null
func update_held_inventory_icon_position():
	if is_instance_valid(held_inventory_icon):
		held_inventory_icon.global_position = get_global_mouse_position() - Vector2.ONE * inventory_slot_size / 2.0
# GUI보다 먼저 좌클릭을 소비한다. 처음 교환을 만든 드롭은 이미 GUI에서 끝난 상태다.
func handle_held_inventory_input(event):
	get_viewport().set_input_as_handled()
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or event.pressed:
		return
	if (not is_inventory_open or not inventory_ui.is_visible_in_tree()
		or is_inventory_arrange_open or is_game_paused or battle_scene != null
		or is_story_playing or bag_upgrade_fade != null):
		cancel_inventory_exchange()
		return
	# 가방 버튼을 눌러 닫을 때에는 진행 중인 교환을 취소한다.
	if bag_button.is_visible_in_tree() and Rect2(Vector2.ZERO, bag_button.size).has_point(bag_button.get_local_mouse_position()):
		close_inventory()
		return
	place_held_inventory_item(get_slot_from_mouse_position())
# 밀려난 아이템을 빈 공간/다른 아이템 위에 배치한다.
func place_held_inventory_item(target_slot):
	if held_inventory_index < 0:
		return
	if not inventory_exchange_source_is_unchanged():
		cancel_inventory_exchange()
		return
	var held_item = inventory_exchange_items[held_inventory_index]
	var plan = get_inventory_drop_plan(held_item, target_slot, inventory_exchange_items)
	var kind = plan.get("kind", "invalid")
	if kind == "invalid":
		# 잘못된 위치에서는 들고 있는 상태를 유지한다.
		return

	if kind == "place":
		held_item["slot"] = target_slot
		commit_inventory_exchange()
		return
	elif kind == "merge":
		var target_item = inventory_exchange_items[int(plan["index"])]
		var item_data = get_item_data_by_id(held_item.get("id", ""))
		var max_stack = max(int(item_data.get("max_stack", 1)), 1)
		var move_count = min(int(held_item.get("count", 1)), max_stack - int(target_item.get("count", 1)))
		target_item["count"] = int(target_item.get("count", 1)) + move_count
		held_item["count"] = int(held_item.get("count", 1)) - move_count
		if int(held_item["count"]) <= 0:
			commit_inventory_exchange()
			return
	elif kind == "displace":
		var target_index = int(plan["index"])
		held_item["slot"] = target_slot
		inventory_exchange_items[target_index]["slot"] = -1
		held_inventory_index = target_index
	else:
		return

	update_inventory_ui()
	rebuild_held_inventory_icon()
	item_sound.play()
	update_slot_highlight()
# 마지막 아이템까지 내려놓은 뒤에만 실제 가방에 반영한다.
func commit_inventory_exchange():
	if held_inventory_index < 0:
		return
	if not inventory_exchange_source_is_unchanged():
		cancel_inventory_exchange()
		return
	# 정리 화면과 동일하게 최종 수량 보존도 검사한다.
	if inventory_exchange_items.size() != inventory_exchange_original.size():
		cancel_inventory_exchange()
		return
	var before_counts = {}
	var after_counts = {}
	for i in range(inventory_exchange_items.size()):
		var original = inventory_exchange_original[i]
		var preview = inventory_exchange_items[i]
		if typeof(original) != TYPE_DICTIONARY or typeof(preview) != TYPE_DICTIONARY:
			cancel_inventory_exchange()
			return
		var item_id = str(original.get("id", ""))
		var count = int(preview.get("count", 1))
		if str(preview.get("id", "")) != item_id or count < 0:
			cancel_inventory_exchange()
			return
		before_counts[item_id] = int(before_counts.get(item_id, 0)) + int(original.get("count", 1))
		after_counts[item_id] = int(after_counts.get(item_id, 0)) + count
	if before_counts != after_counts:
		push_warning("일반 가방 연속 교환 취소: 아이템 수량 검증 실패")
		cancel_inventory_exchange()
		return
	# 모든 생존 아이템이 정상 배치되었는지 최종 검사한다.
	var occupied = []
	for preview in inventory_exchange_items:
		if typeof(preview) != TYPE_DICTIONARY:
			cancel_inventory_exchange()
			return
		if int(preview.get("count", 1)) <= 0:
			continue
		var item_size = get_inventory_item_grid_size(preview)
		var slot = int(preview.get("slot", -1))
		if (slot < 0 or item_size.x <= 0 or item_size.y <= 0
			or slot % inventory_cols + item_size.x > inventory_cols
			or floori(slot / float(inventory_cols)) + item_size.y > inventory_rows):
			cancel_inventory_exchange()
			return
		for cell in get_grid_slots_from_size(slot, item_size.x, item_size.y, inventory_cols):
			if occupied.has(cell):
				cancel_inventory_exchange()
				return
			occupied.append(cell)

	# Dictionary 자체를 교체하지 않아 장착 무기와 선택 아이템의 참조가 유지된다.
	for i in range(inventory_exchange_items.size() - 1, -1, -1):
		var preview = inventory_exchange_items[i]
		var original = inventory[i]
		if int(preview.get("count", 1)) <= 0:
			if is_same(equipped_weapon, original):
				equipped_weapon = null
			if is_same(selected_inventory_item, original):
				selected_inventory_item = null
			inventory.remove_at(i)
		else:
			original["slot"] = preview["slot"]
			if preview.has("count"):
				original["count"] = preview["count"]

	clear_inventory_exchange_state()
	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()
	item_sound.play()
# 취소 시 실제 가방은 처음부터 변경되지 않았으므로 별도의 복원/체력 계산이 필요 없다.
func cancel_inventory_exchange():
	if held_inventory_index < 0:
		return
	clear_inventory_exchange_state()
	update_inventory_ui()
func clear_inventory_exchange_state():
	held_inventory_index = -1
	inventory_exchange_items.clear()
	inventory_exchange_original.clear()
	inventory_exchange_refs.clear()
	clear_held_inventory_icon()
	finish_inventory_drag_state()
	close_context_menu()
# 기존 인벤토리에서 스택 합치기 가능 여부 확인 함수
func can_merge_inventory_stack_item(source_item, target_slot):
	if source_item == null:
		return false

	if typeof(source_item) != TYPE_DICTIONARY:
		return false

	if target_slot == -1:
		return false

	var source_id = source_item.get("id", "")

	if source_id == "":
		return false

	var item_data = get_item_data_by_id(source_id)

	if item_data.is_empty():
		return false

	if not item_data.get("stackable", false):
		return false

	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	if max_stack <= 1:
		return false

	var target_index = find_inventory_item_index_at_slot(target_slot, source_item)

	if target_index < 0:
		return false

	if target_index >= inventory.size():
		return false

	var target_item = inventory[target_index]

	if target_item == null:
		return false

	if typeof(target_item) != TYPE_DICTIONARY:
		return false

	if target_item.get("id", "") != source_id:
		return false

	var target_count = int(target_item.get("count", 1))

	if target_count >= max_stack:
		return false

	return true
# 기존 인벤토리 스택 합치기 실행 함수
func try_merge_inventory_stack_item(source_item, target_slot):
	if source_item == null:
		return false

	if typeof(source_item) != TYPE_DICTIONARY:
		return false

	if not can_merge_inventory_stack_item(source_item, target_slot):
		return false

	var source_id = source_item.get("id", "")

	if source_id == "":
		return false

	var item_data = get_item_data_by_id(source_id)

	if item_data.is_empty():
		return false

	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	var target_index = find_inventory_item_index_at_slot(target_slot, source_item)

	if target_index < 0:
		return false

	if target_index >= inventory.size():
		return false

	var target_item = inventory[target_index]

	if target_item == null:
		return false

	if typeof(target_item) != TYPE_DICTIONARY:
		return false

	if target_item.get("id", "") != source_id:
		return false

	var source_count = int(source_item.get("count", 1))
	var target_count = int(target_item.get("count", 1))

	var move_count = min(source_count, max_stack - target_count)

	if move_count <= 0:
		return false

	# count 수정은 inventory index 기준으로 처리
	inventory[target_index]["count"] = target_count + move_count
	source_count -= move_count

	if source_count <= 0:
		inventory.erase(source_item)
	else:
		source_item["count"] = source_count

	# erase 이후에는 target_index를 다시 쓰지 않고, 미리 저장한 target_item을 사용
	selected_inventory_item = target_item
	show_selected_item_info(selected_inventory_item)

	if item_sound != null:
		item_sound.play()

	return true
# 특정 슬롯을 차지하고 있는 인벤토리 아이템 index 찾기 함수
func find_inventory_item_index_at_slot(slot, ignored_item = null):
	if slot < 0:
		return -1

	for i in range(inventory.size()):
		var item = inventory[i]

		if is_same(item, ignored_item):
			continue

		if item == null:
			continue

		if typeof(item) != TYPE_DICTIONARY:
			continue

		if not item.has("slot"):
			continue

		var occupied_slots = get_occupied_slots(item)

		if occupied_slots.has(slot):
			return i

	return -1
# 인벤토리 우클릭 메뉴 버튼 연결 함수
func connect_inventory_context_menu_buttons():
	if not use_button.pressed.is_connected(_on_use_button_pressed):
		use_button.pressed.connect(_on_use_button_pressed)

	if not equip_button.pressed.is_connected(_on_equip_button_pressed):
		equip_button.pressed.connect(_on_equip_button_pressed)

	if not drop_button.pressed.is_connected(_on_drop_button_pressed):
		drop_button.pressed.connect(_on_drop_button_pressed)

	# 기존 RotateButton을 회전 대신 원격 수납에 사용한다.
	rotate_button.text = "수납"
	if not rotate_button.pressed.is_connected(_on_rotate_button_pressed):
		rotate_button.pressed.connect(_on_rotate_button_pressed)
# 장착 무기 효과 텍스트를 ScrollContainer 안에 넣는 함수
func setup_equipped_weapon_text_scroll():
	if equipped_weapon_text == null:
		return

	if equipped_weapon_text_scroll != null:
		return

	var parent_node = equipped_weapon_text.get_parent()

	if parent_node == null:
		return

	var old_position = equipped_weapon_text.position
	var old_size = equipped_weapon_text.size
	var old_index = equipped_weapon_text.get_index()

	equipped_weapon_text_scroll = ScrollContainer.new()
	equipped_weapon_text_scroll.name = "EquippedWeaponTextScroll"
	equipped_weapon_text_scroll.position = old_position
	equipped_weapon_text_scroll.size = old_size
	equipped_weapon_text_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	# 스크롤바 안보이게 처리
	equipped_weapon_text_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	equipped_weapon_text_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER

	parent_node.remove_child(equipped_weapon_text)
	parent_node.add_child(equipped_weapon_text_scroll)
	parent_node.move_child(equipped_weapon_text_scroll, old_index)

	equipped_weapon_text.position = Vector2.ZERO
	equipped_weapon_text.size = Vector2(old_size.x - 24, old_size.y)
	equipped_weapon_text.custom_minimum_size = Vector2(old_size.x - 24, 0)
	equipped_weapon_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	equipped_weapon_text.clip_text = false
	equipped_weapon_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	equipped_weapon_text.add_theme_constant_override("line_separation", 8)

	equipped_weapon_text_scroll.add_child(equipped_weapon_text)
# 선택 아이템 설명 텍스트를 ScrollContainer 안에 넣는 공통 함수
func setup_text_node_scroll(text_node, scroll_name):
	if text_node == null:
		return null

	var parent_node = text_node.get_parent()

	if parent_node == null:
		return null

	if parent_node is ScrollContainer:
		return parent_node

	var old_position = text_node.position
	var old_size = text_node.size
	var old_index = text_node.get_index()

	var scroll = ScrollContainer.new()
	scroll.name = scroll_name
	scroll.position = old_position
	scroll.size = old_size
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	# 스크롤바 안보이게 처리 인벤토리 설명
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER

	parent_node.remove_child(text_node)
	parent_node.add_child(scroll)
	parent_node.move_child(scroll, old_index)

	text_node.position = Vector2.ZERO
	text_node.size = Vector2(old_size.x - 24, old_size.y)
	text_node.custom_minimum_size = Vector2(old_size.x - 24, old_size.y)
	text_node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_node.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if text_node is Label:
		text_node.clip_text = false

	if text_node is RichTextLabel:
		text_node.bbcode_enabled = true
		text_node.fit_content = true
		text_node.scroll_active = false

	scroll.add_child(text_node)

	return scroll
# 인벤토리 / 인벤토리 정리 설명창 RichTextLabel 변환 + 스크롤 세팅 함수
func setup_selected_item_description_scrolls():
	selected_item_description = convert_label_to_rich_text_label(
		selected_item_description,
		"SelectedItemDescriptionRichText"
	)

	arrange_selected_item_text = convert_label_to_rich_text_label(
		arrange_selected_item_text,
		"ArrangeSelectedItemTextRichText"
	)

	selected_item_description_scroll = setup_text_node_scroll(
		selected_item_description,
		"SelectedItemDescriptionScroll"
	)

	arrange_selected_item_text_scroll = setup_text_node_scroll(
		arrange_selected_item_text,
		"ArrangeSelectedItemTextScroll"
	)
# BBCode 충돌 방지용 텍스트 이스케이프
func escape_rich_text(value):
	var text = str(value)
	text = text.replace("[", "[lb]")
	text = text.replace("]", "[rb]")
	return text
# 텍스트 색상 적용 함수
func make_colored_text(text, color):
	return "[color=" + color + "]" + str(text) + "[/color]"
# 기존 Label을 RichTextLabel로 교체하는 함수
func convert_label_to_rich_text_label(text_node, rich_name):
	if text_node == null:
		return null

	if text_node is RichTextLabel:
		text_node.bbcode_enabled = true
		text_node.fit_content = true
		text_node.scroll_active = false
		text_node.add_theme_constant_override("line_separation", 8)
		return text_node

	var parent_node = text_node.get_parent()

	if parent_node == null:
		return text_node

	var old_position = text_node.position
	var old_size = text_node.size
	var old_index = text_node.get_index()
	var old_visible = text_node.visible
	var old_text = text_node.text
	var old_z_index = text_node.z_index
	var old_modulate = text_node.modulate

	var rich = RichTextLabel.new()
	rich.name = rich_name
	rich.position = old_position
	rich.size = old_size
	rich.custom_minimum_size = old_size
	rich.visible = old_visible
	rich.z_index = old_z_index
	rich.modulate = old_modulate
	
	var font = load("res://fonts/x12y12pxMaruMinyaHangul.ttf")
	rich.add_theme_color_override("font_color",Color("#d8d0c8"))
	rich.add_theme_font_override("normal_font", font)
	rich.add_theme_font_size_override("normal_font_size", 25)
	rich.add_theme_constant_override("line_separation", 8)

	rich.bbcode_enabled = true
	rich.fit_content = true
	rich.scroll_active = false
	rich.selection_enabled = false
	rich.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rich.mouse_filter = Control.MOUSE_FILTER_IGNORE

	parent_node.remove_child(text_node)
	parent_node.add_child(rich)
	parent_node.move_child(rich, old_index)

	rich.text = old_text

	return rich
# 변화가 있으면 상승/하락 색상으로 표시하는 함수
func make_changed_value_text(base_value, effective_value, suffix = "", digit_count = 0, higher_is_better = true):
	var base_float = float(base_value)
	var effective_float = float(effective_value)

	var value_text = ""

	if digit_count <= 0:
		value_text = str(int(round(effective_float)))
	else:
		value_text = format_stat_float(effective_float, digit_count)

	value_text += suffix

	if is_equal_approx(base_float, effective_float):
		return value_text

	var is_increased = effective_float > base_float
	var is_good_change = is_increased == higher_is_better

	if is_good_change:
		return make_colored_text(value_text, STAT_GOOD_COLOR)

	return make_colored_text(value_text, STAT_BAD_COLOR)
# 패링 범위 등급 텍스트
# 실제 패링 판정 높이인 parry_hitbox.height 기준으로 표시
func make_parry_hitbox_height_grade_text(parry_height):
	var value = float(parry_height)

	if value <= 1.5:
		return make_colored_text(
			"낮음",
			STAT_BAD_COLOR
		)

	if value >= 4.0:
		return make_colored_text(
			"넓음",
			STAT_GOOD_COLOR
		)

	return "보통"
# 스윙 속도 등급 텍스트
func make_attack_swing_speed_grade_text(attack_swing_speed):
	var value = float(attack_swing_speed)

	if value <= 2.0:
		return make_colored_text("느림", STAT_BAD_COLOR)

	if value >= 4.0:
		return make_colored_text("빠름", STAT_GOOD_COLOR)

	return "보통"
# 방어 이동 속도 등급 텍스트
func make_defense_move_speed_grade_text(defense_move_speed):
	var value = float(defense_move_speed)

	if value <= 400.0:
		return make_colored_text("느림", STAT_BAD_COLOR)

	if value >= 500.0:
		return make_colored_text("빠름", STAT_GOOD_COLOR)

	return "보통"
# 선택한 무기에 관통 효과 표시가 필요한지 확인하는 함수
func should_show_weapon_piercing_effect(_item_id, item_data, is_current_equipped_weapon, effective_stats):
	if bool(item_data.get("piercing", false)):
		return true

	if is_current_equipped_weapon:
		if bool(effective_stats.get("piercing", false)):
			return true

	return false

# ============================================================
# 인벤토리 정리 화면 - 왼쪽 목록 페이지 기능
# 창고 / 상점에서만 사용한다.
# 기존 전리품(loot)은 항상 0페이지로 유지된다.
# ============================================================

# 페이지 화살표 버튼 연결
func connect_arrange_left_page_buttons():
	arrange_left_page_prev_button.focus_mode = Control.FOCUS_NONE
	arrange_left_page_next_button.focus_mode = Control.FOCUS_NONE

	arrange_left_page_prev_button.pressed.connect(_on_arrange_left_page_prev_button_pressed)
	arrange_left_page_next_button.pressed.connect(_on_arrange_left_page_next_button_pressed)
# 창고 / 상점 페이지 키보드 입력 처리
# 방향키 좌우 또는 A/D로 페이지를 이동한다.
func handle_arrange_page_keyboard_input():
	if not is_inventory_arrange_open:
		return false

	# 전리품 정리 화면에서는 페이지 키를 사용하지 않는다.
	if (
		inventory_arrange_mode != ARRANGE_MODE_STORAGE
		and inventory_arrange_mode != ARRANGE_MODE_SHOP
	):
		return false

	# 아이템을 클릭하거나 드래그하는 도중에는 페이지를 바꾸지 않는다.
	if is_arrange_dragging_item or held_arrange_item != null:
		return false

	if arrange_pressed_item != null:
		return false

	# 왼쪽 방향키 또는 A
	if (
		Input.is_action_just_pressed("ui_left")
		or Input.is_action_just_pressed("move_left")
	):
		_on_arrange_left_page_prev_button_pressed()
		return true

	# 오른쪽 방향키 또는 D
	if (
		Input.is_action_just_pressed("ui_right")
		or Input.is_action_just_pressed("move_right")
	):
		_on_arrange_left_page_next_button_pressed()
		return true

	return false

# ============================================================
# 창고 / 상점 페이지 화살표 애니메이션
# ============================================================

# Inspector에서 배치한 페이지 버튼의 원래 위치를 기억한다.
func setup_arrange_page_arrow_animation():
	arrange_page_arrow_base_positions = {
		"prev": arrange_left_page_prev_button.position,
		"next": arrange_left_page_next_button.position
	}

	reset_arrange_page_arrow_positions()
# 페이지 버튼을 Inspector에서 설정한 원래 위치로 되돌린다.
func reset_arrange_page_arrow_positions():
	if arrange_page_arrow_base_positions.has("prev"):
		arrange_left_page_prev_button.position = (
			arrange_page_arrow_base_positions["prev"]
		)

	if arrange_page_arrow_base_positions.has("next"):
		arrange_left_page_next_button.position = (
			arrange_page_arrow_base_positions["next"]
		)
# 창고 / 상점 페이지 화살표를 탐색 화살표처럼 좌우로 움직인다.
func update_arrange_page_arrow_animation(delta):
	if not arrange_page_arrow_base_positions.has("prev"):
		return

	if not arrange_page_arrow_base_positions.has("next"):
		return

	# 창고 / 상점 UI가 닫혔거나, 페이지 버튼이 숨겨진 경우 원래 위치 복구
	if not is_inventory_arrange_open:
		reset_arrange_page_arrow_positions()
		return

	if inventory_arrange_mode == ARRANGE_MODE_LOOT:
		reset_arrange_page_arrow_positions()
		return

	if (
		not arrange_left_page_prev_button.visible
		and not arrange_left_page_next_button.visible
	):
		reset_arrange_page_arrow_positions()
		return

	arrange_page_arrow_time += delta

	# 탐색 화살표와 같은 속도 / 이동 거리
	var offset = sin(arrange_page_arrow_time * 2.0) * 6.0

	# 왼쪽 버튼은 좌우로 이동
	arrange_left_page_prev_button.position = (
		arrange_page_arrow_base_positions["prev"]
		+ Vector2(offset, 0)
	)

	# 오른쪽 버튼은 반대 방향으로 이동
	arrange_left_page_next_button.position = (
		arrange_page_arrow_base_positions["next"]
		- Vector2(offset, 0)
	)
# 이전 페이지 버튼 클릭
func _on_arrange_left_page_prev_button_pressed():
	if not is_inventory_arrange_open:
		return

	# 아이템을 들고 있는 도중 페이지 이동 방지
	if is_arrange_dragging_item or held_arrange_item != null:
		return

	if arrange_left_page <= 0:
		return

	arrange_left_page -= 1

	if item_sound != null:
		item_sound.play()

	# 페이지가 바뀌면 이전 페이지에서 선택했던 아이템 정보와
	# 흰색 포커스를 완전히 제거한다.
	selected_arrange_item = null
	selected_arrange_source = ""

	clear_arrange_selected_focus()
	clear_arrange_selected_item_info()
	update_inventory_arrange_ui()
# 다음 페이지 버튼 클릭
func _on_arrange_left_page_next_button_pressed():
	if not is_inventory_arrange_open:
		return

	# 아이템을 들고 있는 도중 페이지 이동 방지
	if is_arrange_dragging_item or held_arrange_item != null:
		return

	if arrange_left_page >= arrange_left_page_count - 1:
		return

	arrange_left_page += 1

	if item_sound != null:
		item_sound.play()

	# 페이지가 바뀌면 이전 페이지에서 선택했던 아이템 정보와
	# 흰색 포커스를 완전히 제거한다.
	selected_arrange_item = null
	selected_arrange_source = ""

	clear_arrange_selected_focus()
	clear_arrange_selected_item_info()
	update_inventory_arrange_ui()
# 아이템이 속한 왼쪽 목록 페이지 반환
# page가 없는 기존 전리품은 0페이지로 처리한다.
func get_arrange_item_page(item):
	if item == null:
		return 0

	if typeof(item) != TYPE_DICTIONARY:
		return 0

	return max(int(item.get("page", 0)), 0)
# 현재 왼쪽 목록에 존재하는 페이지 수 계산
func calculate_arrange_left_page_count():
	var max_page = 0

	for item in arrange_left_inventory:
		if item == null:
			continue

		if typeof(item) != TYPE_DICTIONARY:
			continue

		max_page = max(max_page, get_arrange_item_page(item))

	if inventory_arrange_mode == ARRANGE_MODE_STORAGE:
		if current_storage_max_pages > 0:
			# 이전 세이브의 초과 페이지는 물건을 회수할 수 있도록 유지한다.
			# 제한을 초과하는 새로운 빈 페이지는 생성하지 않는다.
			return max(current_storage_max_pages, max_page + 1)

		# 무제한 창고는 기존처럼 마지막 사용 페이지 다음에 빈 페이지를 제공한다.
		return max_page + 2

	# 전리품 / 상점은 실제 등록된 마지막 페이지만 사용
	return max_page + 1
# 제한을 초과한 기존 창고 페이지인지 확인 (회수 전용)
func is_arrange_storage_page_read_only():
	return (
		inventory_arrange_mode == ARRANGE_MODE_STORAGE
		and current_storage_max_pages > 0
		and arrange_left_page >= current_storage_max_pages
	)
# 현재 페이지가 유효한 범위를 벗어나지 않게 보정
func refresh_arrange_left_page_state():
	arrange_left_page_count = calculate_arrange_left_page_count()

	arrange_left_page = clamp(
		arrange_left_page,
		0,
		max(arrange_left_page_count - 1, 0)
	)
# 왼쪽 목록에서 현재 페이지의 아이템만 판정에 사용할지 확인
func should_filter_arrange_left_items_by_page():
	return (
		inventory_arrange_mode == ARRANGE_MODE_STORAGE
		or inventory_arrange_mode == ARRANGE_MODE_SHOP
	)
# 창고 / 상점에서만 페이지 화살표를 표시한다.
func update_arrange_left_page_controls():
	var can_change_page = (
		is_inventory_arrange_open
		and inventory_arrange_mode != "loot"
		and arrange_left_page_count > 1
	)

	arrange_left_page_prev_button.visible = can_change_page
	arrange_left_page_next_button.visible = can_change_page

	if not can_change_page:
		return

	arrange_left_page_prev_button.disabled = held_arrange_item != null or arrange_left_page <= 0
	arrange_left_page_next_button.disabled = held_arrange_item != null or arrange_left_page >= arrange_left_page_count - 1

# ============================================================
# 창고 기능
# ============================================================

# 현재 인벤토리 행 수에 맞는 정리 화면 배경 반환
func get_arrange_background_texture():
	var is_upgraded = inventory_rows == INVENTORY_UPGRADED_ROWS
	var target_texture: Texture2D = null

	match inventory_arrange_mode:
		ARRANGE_MODE_STORAGE:
			if is_upgraded:
				target_texture = storage_background_4x5
			else:
				target_texture = storage_background_4x4

		ARRANGE_MODE_SHOP:
			if is_upgraded:
				target_texture = shop_background_4x5
			else:
				target_texture = shop_background_4x4

		_:
			if is_upgraded:
				target_texture = ARRANGE_LOOT_BACKGROUND_4X5
			else:
				target_texture = ARRANGE_LOOT_BACKGROUND_4X4

	# 배경 리소스가 없는 경우 안전 처리
	if target_texture == null:
		if is_upgraded:
			target_texture = ARRANGE_LOOT_BACKGROUND_4X5
		else:
			target_texture = ARRANGE_LOOT_BACKGROUND_4X4

	return target_texture
# 현재 모드에 맞는 배경과 오른쪽 가방 크기 적용
func apply_arrange_mode_visuals():
	# 가방 업그레이드로 4x5가 된 경우에도 오른쪽 칸 수를 맞춘다.
	arrange_right_rows = inventory_rows

	var target_texture = get_arrange_background_texture()

	if target_texture != null:
		arrange_background.texture = target_texture
# 창고 열기
# storage_id가 같으면 같은 창고 내용을 계속 사용한다.
# 처음 열 때만 initial_items가 해당 창고의 초기 아이템이 된다.
# max_pages를 생략하면 기존처럼 무제한 창고로 사용한다.
func open_storage(storage_id, initial_items = [], max_pages = -1):
	var storage_key = str(storage_id).strip_edges()

	if storage_key == "":
		push_error("open_storage 호출 실패: storage_id가 비어있음")
		return

	if is_inventory_arrange_open:
		return

	# 처음 생성되는 창고만 초기 아이템을 넣는다.
	if not storage_inventories.has(storage_key):
		if typeof(initial_items) != TYPE_ARRAY:
			initial_items = []

		storage_inventories[storage_key] = []

		for initial_item in initial_items:
			if typeof(initial_item) != TYPE_DICTIONARY:
				continue

			var item_id = str(initial_item.get("id", ""))
			if item_id == "" or should_block_duplicate_item_gain(item_id):
				continue

			var stored_item = initial_item.duplicate(true)
			if not is_item_stackable_by_id(item_id) and stored_item.has("count"):
				stored_item["count"] = 1

			storage_inventories[storage_key].append(stored_item)

	# 혹시 저장 데이터가 깨졌거나 배열이 아닌 경우 안전하게 초기화
	if typeof(storage_inventories[storage_key]) != TYPE_ARRAY:
		storage_inventories[storage_key] = []

	current_storage_id = storage_key
	current_storage_max_pages = int(max_pages) if int(max_pages) > 0 else -1

	open_inventory_arrange(
		ARRANGE_MODE_STORAGE,
		storage_inventories[storage_key]
	)

# ============================================================
# 상점 기능
# ============================================================

# shop_id 기준 상점 데이터 반환
func get_shop_data_by_id(shop_id, show_error = true):
	var shop_key = str(shop_id).strip_edges()

	if shop_key == "":
		if show_error:
			push_error("상점 ID가 비어있음")
		return {}

	if not shops.has(shop_key):
		if show_error:
			push_error("존재하지 않는 상점: " + shop_key)
		return {}

	var shop_data = shops[shop_key]

	if typeof(shop_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("상점 데이터가 Dictionary가 아님: " + shop_key)
		return {}

	return shop_data
# 상점 상품의 flag 조건 목록 반환
func get_shop_product_flag_list(product, key_name):
	var result = []

	if product == null or typeof(product) != TYPE_DICTIONARY:
		return result

	if not product.has(key_name):
		return result

	var value = product[key_name]

	if typeof(value) == TYPE_STRING:
		var flag_id = str(value)

		if flag_id != "":
			result.append(flag_id)

	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value)

			if flag_id != "":
				result.append(flag_id)

	return result
# 상품이 현재 상점에 표시되어야 하는지 확인
func should_show_shop_product(product):
	if product == null or typeof(product) != TYPE_DICTIONARY:
		return false

	# required_flag가 있으면 모든 flag가 있어야 표시
	for flag_id in get_shop_product_flag_list(product, "required_flag"):
		if not has_flag(flag_id):
			return false

	# hide_if_flag가 있으면 해당 flag 보유 시 숨김
	for flag_id in get_shop_product_flag_list(product, "hide_if_flag"):
		if has_flag(flag_id):
			return false

	return true
# 가방 업그레이드 상태 적용
func apply_bag_upgrade_state():
	if has_flag(BAG_UPGRADE_FLAG):
		# 대용량 가방 적용
		inventory_rows = INVENTORY_UPGRADED_ROWS

		bag_button.texture_normal = BAG_BIG_BUTTON_TEXTURE
		inventory_background.texture = INVENTORY_BACKGROUND_4X5

	else:
		# 기본 가방 적용
		inventory_rows = INVENTORY_DEFAULT_ROWS

		bag_button.texture_normal = BAG_BUTTON_TEXTURE
		inventory_background.texture = INVENTORY_BACKGROUND_4X4

	# 정리 화면 오른쪽 가방 행 수 동기화
	arrange_right_rows = inventory_rows

	# 상점 / 창고 / 전리품 화면 배경 갱신
	apply_arrange_mode_visuals()

# 가방 구매 직전 화면을 즉시 암전시킨다.
func begin_bag_upgrade_fade():
	bag_upgrade_fade = ColorRect.new()
	bag_upgrade_fade.name = "BagUpgradeFade"
	bag_upgrade_fade.color = Color.BLACK
	bag_upgrade_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	bag_upgrade_fade.z_index = 4096

	add_child(bag_upgrade_fade)
	bag_upgrade_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# 배경 및 아이템 UI 갱신 후 화면을 서서히 밝힌다.
func end_bag_upgrade_fade():
	var tween = create_tween()
	tween.tween_interval(0.15)
	tween.tween_property(bag_upgrade_fade, "color:a", 0.0, 0.65)
	tween.finished.connect(func():
		bag_upgrade_fade.queue_free()
		bag_upgrade_fade = null
	)

# ============================================================
# 상점 재고 상태 / 상품 목록 처리
# ============================================================

# 저장된 상점별 재고 상태 가져오기
# 구조 예시:
# {
#     "debug_shop_01": {
#         "remaining_stocks": {
#             "tranquilizer_a": 2
#         }
#     }
# }
func get_shop_product_remaining_stock(shop_id, product_id, default_stock):
	var initial_stock = int(default_stock)

	# -1은 무제한 재고
	if initial_stock < 0:
		return -1

	var shop_key = str(shop_id).strip_edges()
	var product_key = str(product_id).strip_edges()

	if shop_key == "" or product_key == "":
		return max(initial_stock, 0)

	if not shop_states.has(shop_key):
		return max(initial_stock, 0)

	var shop_state = shop_states[shop_key]

	if typeof(shop_state) != TYPE_DICTIONARY:
		return max(initial_stock, 0)

	var remaining_stocks = shop_state.get("remaining_stocks", {})

	if typeof(remaining_stocks) != TYPE_DICTIONARY:
		return max(initial_stock, 0)

	# 아직 한 번도 구매하지 않은 상품이면 shops.json 기본 재고 사용
	if not remaining_stocks.has(product_key):
		return max(initial_stock, 0)

	return max(int(remaining_stocks[product_key]), 0)
# 유한 재고 상품의 남은 재고 저장
func set_shop_product_remaining_stock(shop_id, product_id, remaining_stock):
	var shop_key = str(shop_id).strip_edges()
	var product_key = str(product_id).strip_edges()

	if shop_key == "" or product_key == "":
		return

	if not shop_states.has(shop_key):
		shop_states[shop_key] = {}

	var shop_state = shop_states[shop_key]

	if typeof(shop_state) != TYPE_DICTIONARY:
		shop_state = {}

	var remaining_stocks = shop_state.get("remaining_stocks", {})

	if typeof(remaining_stocks) != TYPE_DICTIONARY:
		remaining_stocks = {}

	remaining_stocks[product_key] = max(int(remaining_stock), 0)

	shop_state["remaining_stocks"] = remaining_stocks
	shop_states[shop_key] = shop_state
# ============================================================
# 상점 구매용 인벤토리 처리
# ============================================================

# 특정 목록 안에 아이템 ID가 존재하는지 확인
func item_list_has_item_id(item_list, item_id):
	for inventory_item in item_list:
		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		if str(inventory_item.get("id", "")) == item_id:
			return true

	return false
# 특정 목록에서 아이템을 count만큼 제거
# 코인 차감 전용이므로 장착 해제 같은 처리는 하지 않는다.
func remove_item_count_from_item_list(item_list, item_id, count):
	var remaining_count = int(count)
	var removed_count = 0

	if item_id == "" or remaining_count <= 0:
		return 0

	for i in range(item_list.size() - 1, -1, -1):
		if remaining_count <= 0:
			break

		var inventory_item = item_list[i]

		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		if str(inventory_item.get("id", "")) != item_id:
			continue

		var current_count = int(inventory_item.get("count", 1))
		var remove_count = min(current_count, remaining_count)

		current_count -= remove_count
		remaining_count -= remove_count
		removed_count += remove_count

		if current_count <= 0:
			item_list.remove_at(i)
		else:
			inventory_item["count"] = current_count

	return removed_count
# 특정 아이템 목록에서 지정 위치에 아이템 배치 가능 여부
func can_place_item_in_item_list(item_list, start_slot, item_width, item_height):
	if start_slot < 0:
		return false

	var start_col = int(start_slot) % inventory_cols
	var start_row = floori(int(start_slot) / float(inventory_cols))

	if start_col + int(item_width) > inventory_cols:
		return false

	if start_row + int(item_height) > inventory_rows:
		return false

	var target_slots = get_grid_slots_from_size(
		start_slot,
		item_width,
		item_height,
		inventory_cols
	)

	for other_item in item_list:
		if other_item == null:
			continue

		if typeof(other_item) != TYPE_DICTIONARY:
			continue

		var occupied_slots = get_inventory_item_occupied_slots(other_item)

		for slot in target_slots:
			if occupied_slots.has(slot):
				return false

	return true
# 특정 목록에서 item_id가 들어갈 첫 빈 슬롯 찾기
func find_empty_slot_in_item_list(item_list, item_id):
	var item_size = get_item_grid_size_by_id(item_id)

	if item_size.x <= 0 or item_size.y <= 0:
		return -1

	var total_slots = inventory_cols * inventory_rows

	for slot in range(total_slots):
		if can_place_item_in_item_list(
			item_list,
			slot,
			item_size.x,
			item_size.y
		):
			return slot

	return -1
# 현재 목록에 item_id / count 전체를 넣을 수 있는지 검사
func can_add_item_to_item_list(item_list, item_id, count):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return false

	var add_count_total = int(count)

	if add_count_total <= 0:
		return false

	var is_stackable = bool(item_data.get("stackable", false))
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	# 중첩 불가 아이템은 중복 구매하지 않도록 제한
	if not is_stackable:
		if add_count_total != 1:
			return false

		if item_list_has_item_id(item_list, item_id):
			return false

		# 중첩 불가 아이템도 실제 배치 가능한 빈 슬롯이 필요하다.
		return find_empty_slot_in_item_list(item_list, item_id) != -1

	# 실제 목록에 영향을 주지 않도록 복사본에서 배치 가능 여부를 확인
	var test_items = item_list.duplicate(true)
	var remaining_count = add_count_total

	# 기존 스택부터 채우기
	for inventory_item in test_items:
		if remaining_count <= 0:
			break

		if str(inventory_item.get("id", "")) != item_id:
			continue

		var current_count = int(inventory_item.get("count", 1))

		if current_count >= max_stack:
			continue

		var add_count = min(remaining_count, max_stack - current_count)

		inventory_item["count"] = current_count + add_count
		remaining_count -= add_count

	# 남은 수량은 새 슬롯에 배치 가능한지 확인
	while remaining_count > 0:
		var empty_slot = find_empty_slot_in_item_list(test_items, item_id)

		if empty_slot == -1:
			return false

		var add_count = min(remaining_count, max_stack)

		test_items.append({
			"id": item_id,
			"count": add_count,
			"slot": empty_slot
		})

		remaining_count -= add_count

	return true
# 검사 완료 후 실제 목록에 아이템 추가
# 상점 구매에서는 pending_loot로 보내지 않고 반드시 전량 들어갈 때만 호출한다.
func add_item_to_item_list(item_list, item_id, count):
	if not can_add_item_to_item_list(item_list, item_id, count):
		return false

	var item_data = get_item_data_by_id(item_id)
	var is_stackable = bool(item_data.get("stackable", false))
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)
	var remaining_count = int(count)

	# 기존 스택부터 채움
	if is_stackable:
		for inventory_item in item_list:
			if remaining_count <= 0:
				break

			if str(inventory_item.get("id", "")) != item_id:
				continue

			var current_count = int(inventory_item.get("count", 1))

			if current_count >= max_stack:
				continue

			var add_count = min(remaining_count, max_stack - current_count)

			inventory_item["count"] = current_count + add_count
			remaining_count -= add_count

	# 남은 수량을 새 슬롯에 배치
	while remaining_count > 0:
		var empty_slot = find_empty_slot_in_item_list(item_list, item_id)

		if empty_slot == -1:
			return false

		var new_item = {
			"id": item_id,
			"slot": empty_slot
		}

		if is_stackable:
			var add_count = min(remaining_count, max_stack)
			new_item["count"] = add_count
			remaining_count -= add_count
		else:
			remaining_count -= 1

		item_list.append(new_item)

	return true
# 상점 중앙 설명창 위에 구매 실패 전용 안내 Label 생성
func setup_shop_purchase_message_label():
	if is_instance_valid(shop_purchase_message_label):
		return

	var label = Label.new()
	label.name = "ShopPurchaseMessageLabel"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("#ff7777"))
	# 변환된 기존 설명창의 실제 폰트와 크기를 그대로 사용한다.
	if arrange_selected_item_text is RichTextLabel:
		label.add_theme_font_override("font", arrange_selected_item_text.get_theme_font("normal_font"))
		label.add_theme_font_size_override("font_size", arrange_selected_item_text.get_theme_font_size("normal_font_size"))
	elif arrange_selected_item_text is Label:
		label.add_theme_font_override("font", arrange_selected_item_text.get_theme_font("font"))
		label.add_theme_font_size_override("font_size", arrange_selected_item_text.get_theme_font_size("font_size"))
	label.position = SHOP_PURCHASE_MESSAGE_POSITION
	label.size = SHOP_PURCHASE_MESSAGE_SIZE
	label.z_index = 21
	label.hide()
	inventory_arrange_ui.add_child(label)
	shop_purchase_message_label = label
# 상점 메시지 및 진행 중인 페이드 제거
func clear_shop_purchase_message():
	if shop_purchase_message_tween != null:
		if shop_purchase_message_tween.is_valid():
			shop_purchase_message_tween.kill()
		shop_purchase_message_tween = null

	if is_instance_valid(shop_purchase_message_label):
		shop_purchase_message_label.hide()
		shop_purchase_message_label.text = ""
		shop_purchase_message_label.modulate.a = 1.0
# 구매 실패 효과음과 별도 안내 메시지 표시 (상점 조작은 차단하지 않음)
func show_shop_purchase_fail(message):
	if not is_inventory_arrange_open or inventory_arrange_mode != ARRANGE_MODE_SHOP:
		return

	clear_shop_purchase_message()
	play_one_shot_sfx(SHOP_PURCHASE_FAIL_SOUND_PATH)

	if not is_instance_valid(shop_purchase_message_label):
		setup_shop_purchase_message_label()

	shop_purchase_message_label.text = str(message)
	shop_purchase_message_label.show()

	shop_purchase_message_tween = create_tween()
	shop_purchase_message_tween.tween_interval(SHOP_PURCHASE_MESSAGE_HOLD_TIME)
	shop_purchase_message_tween.tween_property(
		shop_purchase_message_label, "modulate:a", 0.0, SHOP_PURCHASE_MESSAGE_FADE_TIME
	)
	shop_purchase_message_tween.finished.connect(func():
		shop_purchase_message_tween = null
		clear_shop_purchase_message()
	)
# 상점 상품 구매 실행
func try_buy_shop_product(shop_item):
	if held_arrange_item != null:
		return

	if bag_upgrade_fade != null:
		return

	if inventory_arrange_mode != ARRANGE_MODE_SHOP:
		return

	if current_shop_id == "":
		return

	if shop_item == null or typeof(shop_item) != TYPE_DICTIONARY:
		return

	var item_id = str(shop_item.get("id", ""))
	var product_id = str(shop_item.get("shop_product_id", ""))
	var product_count = max(int(shop_item.get("count", 1)), 1)
	var price = max(int(shop_item.get("shop_price", 0)), 0)
	var stock = int(shop_item.get("shop_stock", -1))

	if item_id == "" or product_id == "":
		return

	# 재고 교체 직전에 만들어진 상품 버튼의 중복 입력 차단
	if current_shop_id == "shadow_shop" and not arrange_left_inventory.has(shop_item):
		return
	var is_bag_upgrade = item_id == BAG_UPGRADE_ITEM_ID

	# 이미 구매했거나 품절된 상품은 화면에서 사라지므로 안전 검사만 유지한다.
	if is_bag_upgrade and has_flag(BAG_UPGRADE_FLAG):
		return

	if stock == 0:
		return

	var shop_data = get_shop_data_by_id(current_shop_id, false)

	if shop_data.is_empty():
		return

	var currency_item_id = str(shop_data.get("currency_item", "unknown_coin"))
	var currency_name = get_item_name(currency_item_id)

	# 창고/임시 전리품까지 포함한 중복 획득 제한 (가방 업그레이드는 기존 전용 플래그 유지)
	if not is_bag_upgrade and should_block_duplicate_item_gain(item_id):
		show_shop_purchase_fail(
			get_item_name(item_id) + " 은(는) 더 이상 획득할 수 없습니다."
		)
		return

	# 코인 부족
	if get_inventory_item_count(currency_item_id) < price:
		show_shop_purchase_fail("늑대 피의 검우가 부족하다." if currency_item_id == SHADOW_CURRENCY else "충분한 금화를 가지고 있지 않다.")
		return

	# 코인을 먼저 차감한 상태를 가정해 가방 공간을 검사한다.
	# 마지막 코인을 사용하면서 빈칸이 생기는 경우도 정상 구매 가능하다.
	var test_inventory = inventory.duplicate(true)

	var test_removed_count = remove_item_count_from_item_list(
		test_inventory,
		currency_item_id,
		price
	)

	if test_removed_count != price:
		show_shop_purchase_fail("결제 처리에 실패했다.")
		return

	if not is_bag_upgrade and not can_add_item_to_item_list(test_inventory, item_id, product_count):
		var item_data = get_item_data_by_id(item_id)

		if not bool(item_data.get("stackable", false)) and has_item(item_id):
			show_shop_purchase_fail("이미 가지고 있는 아이템이다.")
		else:
			show_shop_purchase_fail("가방에 공간이 부족하다.")

		return

	# 실제 코인 차감
	var removed_count = remove_item_count_from_item_list(
		inventory,
		currency_item_id,
		price
	)

	if removed_count != price:
		show_shop_purchase_fail("결제 처리에 실패했다.")
		return

	# 실제 아이템 지급 또는 가방 업그레이드
	if is_bag_upgrade:
		begin_bag_upgrade_fade()
		set_flag(BAG_UPGRADE_FLAG)
		apply_bag_upgrade_state()

		print("대용량 가방으로 업그레이드 완료.")
	else:
		if not add_item_to_item_list(inventory, item_id, product_count):
			add_item_to_item_list(inventory, currency_item_id, removed_count)

			show_shop_purchase_fail("구매 처리에 실패했다.")
			return

	# 유한 재고만 1 감소
	if stock > 0:
		set_shop_product_remaining_stock(
			current_shop_id,
			product_id,
			stock - 1
		)

	# 구매 성공 효과음
	play_one_shot_sfx(SHOP_PURCHASE_SOUND_PATH)

	print(
		"상점 구매 성공: ",
		get_item_name(item_id),
		" / 가격 ",
		price,
		" ",
		currency_name
	)

	# 품절된 상품은 사라지고, 남은 상품은 최신 재고로 갱신한다.
	arrange_left_inventory = make_shop_display_items(current_shop_id)

	selected_arrange_item = null
	selected_arrange_source = ""

	clear_arrange_selected_focus()
	clear_arrange_selected_item_info()
	update_inventory_arrange_ui()

	# 아이템 구매로 성물/주물 효과가 바뀔 수 있으므로 상태 UI 갱신
	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()

	# 구매 및 UI 갱신이 모두 완료된 뒤 암전을 해제한다.
	if is_bag_upgrade:
		end_bag_upgrade_fade()
# shops.json 상품 목록을 정리 UI 왼쪽 표시용 목록으로 변환
func make_shop_display_items(shop_id):
	var shop_data = get_shop_data_by_id(shop_id, false)

	if shop_data.is_empty():
		return []

	var products = shop_data.get("products", [])

	if typeof(products) != TYPE_ARRAY:
		return []

	var display_items = []

	for product_index in range(products.size()):
		var product = products[product_index]

		if product == null or typeof(product) != TYPE_DICTIONARY:
			continue

		if not should_show_shop_product(product):
			continue

		var item_id = str(product.get("item", ""))

		if item_id == "":
			continue

		if get_item_data_by_id(item_id).is_empty():
			push_warning("상점 상품 아이템이 items.json에 없음: " + item_id)
			continue

		var product_id = str(product.get("product_id", ""))

		if product_id == "":
			product_id = item_id + "_" + str(product_index)

		var default_stock = int(product.get("stock", -1))
		var remaining_stock = get_shop_product_remaining_stock(
			shop_id,
			product_id,
			default_stock
		)

		if remaining_stock == 0 and product.has("sold_out_price"):
			product = product.duplicate()
			product["price"] = product["sold_out_price"]
			product_id += "_unlimited"
			remaining_stock = -1

		# 품절된 상품은 목록에서 제거한다.
		# slot 값은 그대로 유지되므로 다른 상품이 앞으로 당겨지지 않는다.
		if remaining_stock == 0:
			continue

		display_items.append({
			"id": item_id,
			"count": max(int(product.get("count", 1)), 1),
			"slot": max(int(product.get("slot", product_index)), 0),
			"page": max(int(product.get("page", 0)), 0),

			"shop_product_id": product_id,
			"shop_price": max(int(product.get("price", 0)), 0),
			"shop_stock": remaining_stock
		})

	return display_items
# 상점 열기
func open_shop(shop_id):
	var shop_key = str(shop_id).strip_edges()

	if shop_key == "":
		push_error("open_shop 호출 실패: shop_id가 비어있음")
		return

	if is_inventory_arrange_open:
		return

	var shop_data = get_shop_data_by_id(shop_key)

	if shop_data.is_empty():
		return

	current_shop_id = shop_key

	open_inventory_arrange(
		ARRANGE_MODE_SHOP,
		make_shop_display_items(shop_key)
	)
# 인벤토리 정리 화면 열기 함수
func open_inventory_arrange(mode, left_items):
	clear_weapon_click_state()
	if held_arrange_item != null:
		cancel_arrange_exchange()
	if held_inventory_index >= 0:
		cancel_inventory_exchange()
	close_arrange_remote_storage_menu()
	close_context_menu()
	is_inventory_arrange_open = true
	inventory_arrange_mode = mode
	arrange_discard_notice_label.offset_top = 992.0 if mode == ARRANGE_MODE_OFFERING else 1020.0

	# 창고 / 상점 / 전리품 모드에 맞는 배경 및 오른쪽 가방 행 수 적용
	apply_arrange_mode_visuals()

	arrange_left_inventory = left_items.duplicate(true)

	# 창고 / 상점은 열 때 항상 첫 페이지부터 시작한다.
	arrange_left_page = 0

	selected_arrange_item = null
	selected_arrange_source = ""
	clear_arrange_selected_focus()
	clear_arrange_selected_item_info()
	
	normalize_arrange_left_slots()
	
	# 왼쪽 아이템들의 page 값을 기준으로 페이지 수 계산
	arrange_left_page_count = calculate_arrange_left_page_count()

	# 기존 인벤토리 여는 효과음과 동일하게 사용
	if bag_open_sound != null:
		bag_open_sound.play()

	inventory_arrange_ui.visible = true
	clear_arrange_selected_item_info()
	
	update_inventory_arrange_ui()
	update_arrange_left_page_controls()

	print("인벤토리 정리 화면 열림 mode: ", inventory_arrange_mode)
	print("left items: ", arrange_left_inventory)
# 인벤토리 정리 화면 왼쪽 아이템 slot 보정 함수
func normalize_arrange_left_slots():
	var next_slot = 0

	for item in arrange_left_inventory:
		if item.has("slot"):
			continue

		item["slot"] = next_slot
		next_slot += 1
# 전리품 정리 화면 왼쪽에 버릴 수 없는 아이템이 남아 있는지 확인
func has_undiscardable_arrange_loot():
	if inventory_arrange_mode != ARRANGE_MODE_LOOT:
		return false

	for inventory_item in arrange_left_inventory:
		if not can_discard_item(inventory_item):
			return true

	return false
# 전리품 정리 안내 문구 갱신 함수
func offering_value(entry):
	var item_id = entry.get("id", "")
	var data = get_item_data_by_id(item_id)
	if item_id == "fist" or not can_discard_item(entry):
		return 0
	return int(OFFERING_VALUES.get(data.get("type", ""), 0)) * maxi(0, int(entry.get("count", 1)))

func offering_total(entries):
	var total = 0
	for entry in entries:
		var value = offering_value(entry)
		if value <= 0:
			return -1
		total += value
	return total

func set_shadow_affinity(value):
	shadow_affinity = clampi(int(value), 0, 100)
	for threshold in [50, 100]:
		var flag_id = "shadow_affinity_" + str(threshold)
		if shadow_affinity >= threshold:
			if not has_flag(flag_id):
				set_flag(flag_id)
		else:
			clear_flag(flag_id)

func settle_shadow_offering():
	var amount = offering_total(arrange_left_inventory)
	if amount < 0:
		arrange_discard_notice_label.text = "바칠 수 없는 물건을 회수하세요."
		return false
	# 기존 스택과 빈칸을 모두 확인한 뒤에만 지급한다.
	if amount > 0 and not add_item_to_item_list(inventory, SHADOW_CURRENCY, amount):
		arrange_discard_notice_label.text = "검우를 받을 가방 공간이 부족합니다."
		return false
	last_offering_amount = amount
	if amount > 0:
		set_shadow_affinity(shadow_affinity + amount)
	return true

func update_arrange_discard_notice():
	if held_arrange_item != null:
		arrange_discard_notice_label.visible = true
		arrange_discard_notice_label.text = "※ 아이템 배치 또는 ESC로 취소"
		return

	if inventory_arrange_mode == ARRANGE_MODE_OFFERING:
		arrange_discard_notice_label.visible = true
		arrange_discard_notice_label.text = "※ 왼쪽에 남은 아이템은 공물로 바쳐집니다.\n받을 검우  %d개" % offering_total(arrange_left_inventory)
		return
	if inventory_arrange_mode == ARRANGE_MODE_SHOP and current_shop_id == "shadow_shop":
		arrange_discard_notice_label.visible = true
		arrange_discard_notice_label.text = "보유한 늑대 피의 검우  %d개" % get_inventory_item_count(SHADOW_CURRENCY)
		return
	# 기존 세이브에서 용량을 초과한 창고 페이지는 회수만 가능하다.
	if is_arrange_storage_page_read_only():
		arrange_discard_notice_label.visible = true
		arrange_discard_notice_label.text = "※ 초과 페이지입니다. 물건을 꺼낼 수만 있습니다."
		return

	arrange_discard_notice_label.visible = inventory_arrange_mode == ARRANGE_MODE_LOOT

	if not arrange_discard_notice_label.visible:
		return

	if has_undiscardable_arrange_loot():
		if has_flag(REMOTE_STORAGE_UNLOCK_FLAG):
			arrange_discard_notice_label.text = "※ 중요 아이템은 가방에 넣거나 수납해야 합니다."
		else:
			arrange_discard_notice_label.text = "※ 중요 아이템은 가방에 넣어야 합니다."
	else:
		arrange_discard_notice_label.text = "※ 왼쪽에 남은 아이템은 버려집니다."
# 인벤토리 정리 화면 UI 갱신 함수
func update_inventory_arrange_ui():
	# 목록이 재생성되거나 페이지가 바뀌면 이전 수납 메뉴 참조를 폐기한다.
	close_arrange_remote_storage_menu()
	# 아이템 이동 후 페이지 수와 현재 페이지를 다시 계산
	if held_arrange_item == null:
		refresh_arrange_left_page_state()
	update_arrange_discard_notice()
	
	# 이전 아이콘이 같은 프레임에 입력을 받지 않도록 숨긴 뒤 제거한다.
	for container in [arrange_left_items, arrange_right_items]:
		for child in container.get_children():
			if child is Control:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
				child.hide()
			child.queue_free()

	var display_left = arrange_exchange_left_items if held_arrange_item != null else arrange_left_inventory
	var display_right = arrange_exchange_right_items if held_arrange_item != null else inventory
	for item in display_left:
		# 현재 선택된 왼쪽 페이지에 속한 아이템만 화면에 표시한다.
		# page 값이 없는 전리품은 0페이지로 처리된다.
		if get_arrange_item_page(item) != arrange_left_page:
			continue

		create_arrange_item_icon(
			item,
			arrange_left_items,
			arrange_left_grid_position,
			arrange_left_cols,
			"left"
		)

	for item in display_right:
		create_arrange_item_icon(
			item,
			arrange_right_items,
			arrange_right_grid_position,
			arrange_right_cols,
			"right"
		)

	update_arrange_selected_focus()
	update_arrange_left_page_controls()
# 인벤토리 정리 화면 아이템 아이콘 생성 함수
func create_arrange_item_icon(inventory_item, parent_node, grid_position, grid_cols, source):
	if inventory_item == null:
		return

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return

	if not inventory_item.has("slot"):
		return

	var item_size = get_inventory_item_grid_size(inventory_item)

	if item_size.x <= 0 or item_size.y <= 0:
		return

	var image_path = get_item_image_path_from_inventory_item(inventory_item)

	if image_path == "":
		return

	var slot = int(inventory_item["slot"])
	var item_width = item_size.x
	var item_height = item_size.y

	var col = slot % grid_cols
	var row = floori(slot / float(grid_cols))

	var icon = TextureButton.new()
	icon.focus_mode = Control.FOCUS_NONE

	if image_path != "":
		icon.texture_normal = load(image_path)

	icon.ignore_texture_size = true
	icon.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED

	var slot_step = arrange_slot_size + arrange_slot_gap

	icon.position = grid_position + Vector2(
		col * slot_step,
		row * slot_step
	)
	
	icon.size = Vector2(
		item_width * arrange_slot_size + (item_width - 1) * arrange_slot_gap,
		item_height * arrange_slot_size + (item_height - 1) * arrange_slot_gap
	)

	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE if held_arrange_item != null else Control.MOUSE_FILTER_STOP
	icon.z_index = 10

	icon.gui_input.connect(
		func(event):
			if held_arrange_item != null:
				return
			if event is InputEventMouseButton:
				if event.button_index == MOUSE_BUTTON_RIGHT:
					if event.pressed:
						open_arrange_remote_storage_menu(inventory_item, source)
					icon.accept_event()
					return

				if event.button_index == MOUSE_BUTTON_LEFT:
					if event.pressed:
						arrange_pressed_item = inventory_item
						arrange_pressed_button = icon
						arrange_pressed_source = source
						arrange_pressed_mouse_position = get_global_mouse_position()
						if source == "right":
							begin_weapon_click(inventory_item, "arrange_right", event.double_click)
						else:
							clear_weapon_click_state()
					else:
						if is_arrange_dragging_item:
							stop_arrange_drag_item()
						elif (is_same(arrange_pressed_item, inventory_item)
							and arrange_pressed_button == icon and arrange_pressed_source == source):
							if source == "right" and finish_weapon_click(inventory_item, "arrange_right"):
								select_arrange_item(inventory_item, source)
							else:
								# 상점 왼쪽 상품은 기존 두 번째 클릭 구매 유지.
								if (
									inventory_arrange_mode == ARRANGE_MODE_SHOP
									and source == "left"
									and is_same(selected_arrange_item, inventory_item)
									and selected_arrange_source == "left"
								):
									try_buy_shop_product(inventory_item)
								else:
									if item_sound != null:
										item_sound.play()

									select_arrange_item(inventory_item, source)
						else:
							clear_weapon_click_state()

						arrange_pressed_item = null
						arrange_pressed_button = null
						arrange_pressed_source = ""
			)

	parent_node.add_child(icon)

	add_item_count_label(icon, inventory_item)
# 정리 화면에서 아이템이 실제로 존재하는 위치를 참조 기준으로 검사한다.
# 좌우 목록에 내용이 같은 Dictionary가 있어도 서로 다른 아이템으로 처리한다.
func find_arrange_remote_storage_item_index(inventory_item, source):
	if typeof(inventory_item) != TYPE_DICTIONARY:
		return -1

	if source != "left" and source != "right":
		return -1

	var item_list = get_arrange_item_list(source)
	for i in range(item_list.size()):
		if is_same(item_list[i], inventory_item):
			if source == "left" and get_arrange_item_page(inventory_item) != arrange_left_page:
				return -1
			return i

	return -1
# 정리 화면에서 원격 수납 가능한 아이템인지 확인한다.
func can_remote_store_arrange_item(inventory_item, source):
	if held_arrange_item != null:
		return false

	if not is_inventory_arrange_open or not inventory_arrange_ui.is_visible_in_tree():
		return false

	if not has_flag(REMOTE_STORAGE_UNLOCK_FLAG):
		return false

	if is_game_paused or battle_scene != null or bag_upgrade_fade != null:
		return false

	if click_rect_debug_enabled or is_document_popup_open or is_input_prompt_open:
		return false

	if is_arrange_dragging_item or arrange_pressed_item != null:
		return false

	if inventory_arrange_mode not in [ARRANGE_MODE_LOOT, ARRANGE_MODE_STORAGE, ARRANGE_MODE_SHOP]:
		return false

	# 알버스 창고를 직접 이용 중이면 양쪽 모두 원격 수납 금지.
	if inventory_arrange_mode == ARRANGE_MODE_STORAGE and current_storage_id == REMOTE_STORAGE_ID:
		return false

	# 구매하지 않은 상품은 전송할 수 없다.
	if source == "left" and inventory_arrange_mode == ARRANGE_MODE_SHOP:
		return false

	if find_arrange_remote_storage_item_index(inventory_item, source) < 0:
		return false

	return not get_item_data_by_id(inventory_item.get("id", "")).is_empty()
# 정리 화면 전용 수납 버튼 생성 (최초 사용 시 한 번만 생성한다).
func setup_arrange_remote_storage_button():
	if is_instance_valid(arrange_remote_storage_button):
		return

	var button = Button.new()
	button.name = "ArrangeRemoteStorageButton"
	button.text = rotate_button.text
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.z_index = 100
	button.flat = rotate_button.flat
	button.alignment = rotate_button.alignment
	button.theme = rotate_button.theme
	button.theme_type_variation = rotate_button.theme_type_variation

	# 기존 RotateButton의 실제 적용 테마를 사용한다 (상속된 테마 포함).
	button.add_theme_font_override("font", rotate_button.get_theme_font("font"))
	button.add_theme_font_size_override("font_size", rotate_button.get_theme_font_size("font_size"))
	for color_name in ["font_color", "font_hover_color", "font_hover_pressed_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_outline_color"]:
		button.add_theme_color_override(color_name, rotate_button.get_theme_color(color_name))
	for constant_name in ["outline_size", "h_separation"]:
		button.add_theme_constant_override(constant_name, rotate_button.get_theme_constant(constant_name))
	for style_name in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, rotate_button.get_theme_stylebox(style_name))

	# VBoxContainer에서 적용되는 원래 메뉴 너비 및 버튼 최소 높이를 사용한다.
	var menu_texts = rotate_button.get_parent() as Control
	var minimum_size = rotate_button.get_combined_minimum_size()
	button.custom_minimum_size = Vector2(maxf(menu_texts.size.x, minimum_size.x), minimum_size.y)

	button.hide()
	inventory_arrange_ui.add_child(button)
	button.pressed.connect(_on_arrange_remote_storage_pressed)
	arrange_remote_storage_button = button
# 정리 화면 아이템 우클릭 메뉴 열기
func open_arrange_remote_storage_menu(inventory_item, source):
	close_arrange_remote_storage_menu()

	if not can_remote_store_arrange_item(inventory_item, source):
		return

	setup_arrange_remote_storage_button()
	arrange_remote_storage_item = inventory_item
	arrange_remote_storage_source = source

	# 실제 클릭한 목록을 사용한다. 좌우의 동일한 아이템을 혼동하지 않는다.
	selected_arrange_item = inventory_item
	selected_arrange_source = source
	show_arrange_selected_item_info(inventory_item)
	update_arrange_selected_focus()

	if item_sound != null:
		item_sound.play()

	var button = arrange_remote_storage_button
	button.move_to_front()
	button.show()
	button.reset_size()

	# 화면 가장자리에서도 메뉴 전체가 보이도록 위치를 보정한다.
	var bounds = arrange_background.get_global_rect()
	var mouse_pos = get_global_mouse_position()
	var menu_size = button.get_global_rect().size
	button.global_position = Vector2(
		clampf(mouse_pos.x, bounds.position.x, maxf(bounds.position.x, bounds.end.x - menu_size.x)),
		clampf(mouse_pos.y, bounds.position.y, maxf(bounds.position.y, bounds.end.y - menu_size.y))
	)
# 정리 화면 수납 메뉴 닫기
func close_arrange_remote_storage_menu():
	arrange_remote_storage_item = null
	arrange_remote_storage_source = ""
	if is_instance_valid(arrange_remote_storage_button):
		arrange_remote_storage_button.hide()
# 메뉴 밖 클릭 시 닫기 (좌클릭, 드래그, 페이지 조작은 기존 방식 유지)
func handle_arrange_remote_storage_menu_input(event):
	if not is_instance_valid(arrange_remote_storage_button):
		return

	if not arrange_remote_storage_button.is_visible_in_tree():
		return

	if not event is InputEventMouseButton or not event.pressed:
		return

	if event.button_index == MOUSE_BUTTON_RIGHT or (
		event.button_index == MOUSE_BUTTON_LEFT
		and not arrange_remote_storage_button.get_global_rect().has_point(get_global_mouse_position())
	):
		close_arrange_remote_storage_menu()
# 정리 화면 원격 수납 실행 (3단계의 전량 배치 함수 재사용)
func _on_arrange_remote_storage_pressed():
	var inventory_item = arrange_remote_storage_item
	var source = arrange_remote_storage_source
	close_arrange_remote_storage_menu()

	# 실행 직전에도 해금, 소유권, 페이지와 드래그 상태를 다시 확인한다.
	if not can_remote_store_arrange_item(inventory_item, source):
		return

	var source_index = find_arrange_remote_storage_item_index(inventory_item, source)
	if source_index < 0:
		return

	# 알버스 창고를 직접 열었을 때는 위 검사에서 차단된다.
	var stored_items = storage_inventories.get(REMOTE_STORAGE_ID, [])

	var new_storage_items = build_remote_storage_contents(stored_items, inventory_item)
	if new_storage_items == null:
		play_one_shot_sfx("res://sounds/fail.mp3")
		push_warning("정리 화면 원격 수납 실패: " + str(inventory_item.get("id", "")))
		return

	# 원본의 전량 배치가 검증된 뒤에만 원본을 제거한다. 중간에 await하지 않는다.
	if source == "right":
		# 일반 가방에서 사용하는 장착 해제 / 능력치 / 체력 갱신을 재사용한다.
		if not remove_item(inventory_item):
			return
	else:
		# 전리품 또는 다른 창고의 실제 원본만 제거한다.
		arrange_left_inventory.remove_at(source_index)

	storage_inventories[REMOTE_STORAGE_ID] = new_storage_items

	selected_arrange_item = null
	selected_arrange_source = ""
	clear_arrange_selected_item_info()
	clear_arrange_slot_highlights()
	update_inventory_arrange_ui()

	play_one_shot_sfx("res://sounds/crow.mp3")
	print("정리 화면 원격 수납: " + str(inventory_item.get("id", "")) + " x" + str(inventory_item.get("count", 1)))
# 인벤토리 정리 화면 아이템 드래그 시작 함수
func start_arrange_drag_item(inventory_item, item_button, source):
	if held_arrange_item != null:
		return

	# 상점 왼쪽은 상품 목록이므로 드래그 이동 금지
	if inventory_arrange_mode == ARRANGE_MODE_SHOP and source == "left":
		return
		
	clear_weapon_click_state()
	is_arrange_dragging_item = true

	arrange_dragged_item = inventory_item
	arrange_dragged_button = item_button
	arrange_dragged_source = source
	arrange_dragged_original_slot = int(inventory_item.get("slot", -1))
	arrange_dragged_original_global_position = item_button.global_position

	item_button.z_index = 100

	set_mouse_cursor(MOUSE_CURSOR_HOLD)
# 인벤토리 정리 화면 아이템 드래그 종료 함수
func stop_arrange_drag_item():
	if arrange_dragged_item == null or arrange_dragged_button == null:
		reset_arrange_drag_state()
		return

	var mouse_pos = get_global_mouse_position()
	var target_source = get_arrange_drop_target_source(mouse_pos)

	if target_source == "":
		cancel_arrange_drag_item()
		return

	var target_slot = get_arrange_slot_from_global_position(mouse_pos, target_source)

	if target_slot == -1:
		cancel_arrange_drag_item()
		return
		
	var plan = get_arrange_drop_plan(
		arrange_dragged_item, arrange_dragged_source, target_source, target_slot,
		get_arrange_item_list(target_source), true
	)
	var kind = plan.get("kind", "invalid")
	if kind == "displace":
		if begin_arrange_exchange(arrange_dragged_item, arrange_dragged_source, target_source, target_slot, int(plan["index"])):
			return
		cancel_arrange_drag_item()
		return
	if kind == "invalid":
		cancel_arrange_drag_item()
		return

	var swapped = kind == "swap" and try_swap_arrange_items(
		arrange_dragged_item,
		arrange_dragged_source,
		target_source,
		target_slot
	)

	if swapped:
		var swapped_item = arrange_dragged_item
		var swapped_target_source = target_source

		if item_sound != null:
			item_sound.play()

		reset_arrange_drag_state()
		clear_arrange_selected_focus()
		update_inventory_arrange_ui()
		update_equipped_weapon_ui()
		update_player_status_ui()

		select_arrange_item(swapped_item, swapped_target_source)

		clear_arrange_slot_highlights()
		return

	var merged = kind == "merge" and try_merge_arrange_stack_item(
		arrange_dragged_item,
		arrange_dragged_source,
		target_source,
		int(get_arrange_item_list(target_source)[int(plan.get("index", 0))].get("slot", target_slot))
	)

	if merged:
		var merged_source_item = arrange_dragged_item
		var merged_source = arrange_dragged_source
		
		if item_sound != null:
			item_sound.play()

		reset_arrange_drag_state()
		clear_arrange_selected_focus()
		update_inventory_arrange_ui()
		update_equipped_weapon_ui()
		update_player_status_ui()

		if merged_source_item != null and int(merged_source_item.get("count", 0)) > 0:
			select_arrange_item(merged_source_item, merged_source)
		else:
			selected_arrange_item = null
			selected_arrange_source = ""
			clear_arrange_selected_item_info()
			clear_arrange_selected_focus()

		clear_arrange_slot_highlights()
		return

	var moved = kind == "place" and move_arrange_item_to_grid(
		arrange_dragged_item,
		arrange_dragged_source,
		target_source,
		target_slot
	)

	if not moved:
		cancel_arrange_drag_item()
		return

	var moved_item = arrange_dragged_item
	var moved_target_source = target_source
	
	if item_sound != null:
		item_sound.play()

	reset_arrange_drag_state()
	clear_arrange_selected_focus()
	update_inventory_arrange_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()

	select_arrange_item(moved_item, moved_target_source)

	clear_arrange_slot_highlights()
# 정리 화면 배치 판정: 마우스가 가리키는 슬롯은 좌측 상단이다.
# 첫 드래그는 기존 스택 병합 / 1x1 즉시 교환을 유지한다.
func get_arrange_drop_plan(source_item, from_source, to_source, target_slot, target_list, allow_immediate_swap = false):
	var invalid = {"kind": "invalid"}
	if inventory_arrange_mode == ARRANGE_MODE_OFFERING and to_source == "left" and offering_value(source_item) <= 0:
		return invalid
	if to_source not in ["left", "right"]:
		return invalid
	if inventory_arrange_mode == ARRANGE_MODE_SHOP and (to_source == "left" or from_source == "left"):
		return invalid
	if to_source == "left" and is_arrange_storage_page_read_only():
		return invalid
	var cols = get_arrange_grid_cols(to_source)
	var rows = get_arrange_grid_rows(to_source)
	var item_size = get_inventory_item_grid_size(source_item)
	if item_size.x <= 0 or item_size.y <= 0 or cols <= 0 or rows <= 0:
		return invalid
	if target_slot < 0 or target_slot >= cols * rows:
		return invalid
	if target_slot % cols + item_size.x > cols or floori(target_slot / float(cols)) + item_size.y > rows:
		return invalid

	var target_slots = get_grid_slots_from_size(target_slot, item_size.x, item_size.y, cols)
	var collision_index = -1
	for i in range(target_list.size()):
		var other = target_list[i]
		if typeof(other) != TYPE_DICTIONARY or is_same(other, source_item):
			continue
		if int(other.get("slot", -1)) < 0 or int(other.get("count", 1)) <= 0:
			continue
		if to_source == "left" and get_arrange_item_page(other) != arrange_left_page:
			continue
		var occupied = get_arrange_occupied_slots(other, cols)
		for slot in target_slots:
			if occupied.has(slot):
				if collision_index != -1:
					return invalid
				collision_index = i
				break

	if collision_index == -1:
		return {"kind": "place"}
	var target_item = target_list[collision_index]
	if inventory_arrange_mode == ARRANGE_MODE_OFFERING and from_source == "left" and offering_value(target_item) <= 0:
		return invalid
	var target_size = get_inventory_item_grid_size(target_item)
	var item_data = get_item_data_by_id(source_item.get("id", ""))
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)
	if (source_item.get("id", "") == target_item.get("id", "")
		and bool(item_data.get("stackable", false)) and max_stack > 1
		and int(target_item.get("count", 1)) < max_stack
		and int(source_item.get("count", 1)) > 0):
		return {"kind": "merge", "index": collision_index}

	# 초과 페이지에서 가방으로 꺼내기는 허용하지만 기존대로 교환은 금지한다.
	if from_source == "left" and is_arrange_storage_page_read_only():
		return invalid
	if allow_immediate_swap and item_size == Vector2i.ONE and target_size == Vector2i.ONE:
		if can_swap_arrange_items(source_item, from_source, to_source, target_slot):
			return {"kind": "swap", "index": collision_index}
		return invalid
	return {"kind": "displace", "index": collision_index}

# 실제 목록 또는 임시 배치 목록을 UI/판정에서 공통으로 사용한다.
func get_arrange_exchange_display_list(source):
	if held_arrange_item != null:
		return arrange_exchange_left_items if source == "left" else arrange_exchange_right_items
	return get_arrange_item_list(source)

# 정리 화면/페이지/대상 창고가 바뀌면 진행 중인 임시 교환을 폐기한다.
func is_arrange_exchange_context_valid():
	return (is_inventory_arrange_open and inventory_arrange_ui.is_visible_in_tree()
		and not is_game_paused and battle_scene == null and bag_upgrade_fade == null
		and not is_story_playing and not is_dialogue_showing and not is_choosing
		and not is_document_popup_open and not is_input_prompt_open
		and inventory_arrange_mode == arrange_exchange_mode
		and current_storage_id == arrange_exchange_storage_id
		and current_shop_id == arrange_exchange_shop_id
		and current_storage_max_pages == arrange_exchange_max_pages
		and arrange_left_page == arrange_exchange_page)

# 원본과 복사본을 참조 기준으로 연결한다. 동일 ID/수량 아이템도 구분한다.
func make_arrange_exchange_preview(item_list, source):
	var result = []
	for item in item_list:
		var preview = item.duplicate(true)
		arrange_exchange_records.append({"ref": item, "original": item.duplicate(true), "preview": preview, "source": source})
		result.append(preview)
	return result

func arrange_exchange_source_is_unchanged():
	if not is_arrange_exchange_context_valid():
		return false
	if arrange_left_inventory.size() != arrange_exchange_left_refs.size() or inventory.size() != arrange_exchange_right_refs.size():
		return false
	for i in range(arrange_left_inventory.size()):
		if not is_same(arrange_left_inventory[i], arrange_exchange_left_refs[i]):
			return false
	for i in range(inventory.size()):
		if not is_same(inventory[i], arrange_exchange_right_refs[i]):
			return false
	for record in arrange_exchange_records:
		if record["ref"] != record["original"]:
			return false
	return true

func set_arrange_exchange_preview_position(item, source, slot):
	item["slot"] = slot
	if source == "left":
		item["page"] = arrange_exchange_page
	elif item.has("page"):
		item.erase("page")

# 첫 교체를 임시 좌우 목록에만 적용한다.
func begin_arrange_exchange(source_item, from_source, to_source, target_slot, target_index):
	if held_arrange_item != null:
		return false
	var source_index = find_arrange_remote_storage_item_index(source_item, from_source)
	if source_index < 0:
		return false
	var target_list = get_arrange_item_list(to_source)
	var plan = get_arrange_drop_plan(source_item, from_source, to_source, target_slot, target_list, true)
	if plan.get("kind", "") != "displace" or int(plan.get("index", -1)) != target_index:
		return false
	# 잘못된 데이터는 교환 시작 전에 거부한다.
	for item in arrange_left_inventory + inventory:
		if typeof(item) != TYPE_DICTIONARY:
			return false
	arrange_exchange_mode = inventory_arrange_mode
	arrange_exchange_storage_id = current_storage_id
	arrange_exchange_shop_id = current_shop_id
	arrange_exchange_page = arrange_left_page
	arrange_exchange_max_pages = current_storage_max_pages
	arrange_exchange_left_refs = arrange_left_inventory.duplicate()
	arrange_exchange_right_refs = inventory.duplicate()
	arrange_exchange_records.clear()
	arrange_exchange_left_items = make_arrange_exchange_preview(arrange_left_inventory, "left")
	arrange_exchange_right_items = make_arrange_exchange_preview(inventory, "right")
	var from_list = arrange_exchange_left_items if from_source == "left" else arrange_exchange_right_items
	var to_list = arrange_exchange_left_items if to_source == "left" else arrange_exchange_right_items
	var preview = from_list[source_index]
	held_arrange_item = to_list[target_index]
	# 같은 목록이면 먼저 큰 index를 제거해 index 변동을 방지한다.
	if from_source == to_source:
		from_list.remove_at(max(source_index, target_index))
		from_list.remove_at(min(source_index, target_index))
	else:
		from_list.remove_at(source_index)
		to_list.remove_at(target_index)
	set_arrange_exchange_preview_position(preview, to_source, target_slot)
	to_list.append(preview)
	held_arrange_item["slot"] = -1
	close_arrange_remote_storage_menu()
	reset_arrange_drag_state()
	selected_arrange_item = null
	selected_arrange_source = ""
	clear_arrange_selected_item_info()
	refresh_arrange_exchange_preview()
	return true

func refresh_arrange_exchange_preview():
	update_inventory_arrange_ui()
	rebuild_held_arrange_icon()
	update_arrange_drag_slot_highlight()
	if item_sound != null:
		item_sound.play()

# 독립 아이콘으로 관리해 좌우 목록 재생성 시 제거되지 않게 한다.
func rebuild_held_arrange_icon():
	clear_held_arrange_icon()
	if held_arrange_item == null:
		return
	var item_size = get_inventory_item_grid_size(held_arrange_item)
	var icon = TextureButton.new()
	icon.name = "HeldArrangeIcon"
	icon.focus_mode = Control.FOCUS_NONE
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.ignore_texture_size = true
	icon.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var image_path = get_item_image_path_from_inventory_item(held_arrange_item)
	if image_path != "":
		icon.texture_normal = load(image_path)
	icon.size = Vector2(
		arrange_slot_size * item_size.x + arrange_slot_gap * (item_size.x - 1),
		arrange_slot_size * item_size.y + arrange_slot_gap * (item_size.y - 1)
	)
	icon.z_index = 110
	inventory_arrange_ui.add_child(icon)
	add_item_count_label(icon, held_arrange_item)
	held_arrange_icon = icon
	update_held_arrange_icon_position()
	set_mouse_cursor(MOUSE_CURSOR_HOLD)

func clear_held_arrange_icon():
	if is_instance_valid(held_arrange_icon):
		held_arrange_icon.hide()
		held_arrange_icon.queue_free()
	held_arrange_icon = null

func update_held_arrange_icon_position():
	if is_instance_valid(held_arrange_icon):
		held_arrange_icon.global_position = get_global_mouse_position() - Vector2.ONE * arrange_slot_size / 2.0

# GUI보다 먼저 좌클릭을 소비한다. 페이지 변경/구매/원격 수납 입력은 막는다.
func handle_held_arrange_input(event):
	get_viewport().set_input_as_handled()
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or event.pressed:
		return
	if not arrange_exchange_source_is_unchanged():
		cancel_arrange_exchange()
		return
	var mouse_pos = get_global_mouse_position()
	var target_source = get_arrange_drop_target_source(mouse_pos)
	if target_source == "":
		return
	place_held_arrange_item(target_source, get_arrange_slot_from_global_position(mouse_pos, target_source))

# 연속 교환 중에는 1x1도 즉시 교환하지 않고 다음 아이템을 집는다.
func place_held_arrange_item(target_source, target_slot):
	if held_arrange_item == null:
		return
	if not arrange_exchange_source_is_unchanged():
		cancel_arrange_exchange()
		return
	var target_list = get_arrange_exchange_display_list(target_source)
	var plan = get_arrange_drop_plan(held_arrange_item, "", target_source, target_slot, target_list)
	var kind = plan.get("kind", "invalid")
	if kind == "place":
		set_arrange_exchange_preview_position(held_arrange_item, target_source, target_slot)
		target_list.append(held_arrange_item)
		commit_arrange_exchange()
		return
	elif kind == "merge":
		var target = target_list[int(plan["index"])]
		var item_data = get_item_data_by_id(held_arrange_item.get("id", ""))
		var max_stack = max(int(item_data.get("max_stack", 1)), 1)
		var move_count = min(int(held_arrange_item.get("count", 1)), max_stack - int(target.get("count", 1)))
		target["count"] = int(target.get("count", 1)) + move_count
		held_arrange_item["count"] = int(held_arrange_item.get("count", 1)) - move_count
		if int(held_arrange_item["count"]) <= 0:
			commit_arrange_exchange()
			return
	elif kind == "displace":
		var index = int(plan["index"])
		var displaced = target_list[index]
		set_arrange_exchange_preview_position(held_arrange_item, target_source, target_slot)
		target_list[index] = held_arrange_item
		held_arrange_item = displaced
		held_arrange_item["slot"] = -1
	else:
		return
	refresh_arrange_exchange_preview()

# 최종 검증: 모든 원본에 대응하는 임시 아이템이 정확히 한 곳에 있거나 병합 완료되었다.
# 다른 페이지/기존 전리품 초기 배치는 수정하지 않는다. 새 위치는 매 배치마다 검사한다.
func validate_arrange_exchange_contents():
	var before_counts = {}
	var after_counts = {}
	var all_preview = arrange_exchange_left_items + arrange_exchange_right_items
	for record in arrange_exchange_records:
		var original = record["original"]
		var preview = record["preview"]
		var id = str(original.get("id", ""))
		before_counts[id] = int(before_counts.get(id, 0)) + int(original.get("count", 1))
		var copies = 0
		for item in all_preview:
			if is_same(item, preview):
				copies += 1
		var count = int(preview.get("count", 1))
		if count < 0 or (count == 0 and copies != 0) or (count > 0 and copies != 1):
			return false
		if copies == 1:
			after_counts[id] = int(after_counts.get(id, 0)) + count
			var source = "right"
			for left_item in arrange_exchange_left_items:
				if is_same(left_item, preview):
					source = "left"
					break
			# 기존의 다른 창고 페이지 및 초기 전리품 배치 오류까지 강제로 고치지 않는다.
			# 가방 전체와 이번에 위치가 변경된 왼쪽 아이템만 최종 공간 검사.
			var position_changed = (source != record["source"]
				or preview.get("slot", -1) != original.get("slot", -1)
				or get_arrange_item_page(preview) != get_arrange_item_page(original))
			if source == "right" or position_changed:
				if source == "left" and get_arrange_item_page(preview) != arrange_exchange_page:
					return false
				var dest_list = arrange_exchange_left_items if source == "left" else arrange_exchange_right_items
				var plan = get_arrange_drop_plan(preview, "", source, int(preview.get("slot", -1)), dest_list)
				if plan.get("kind", "invalid") != "place":
					return false
	for item in all_preview:
		var found = false
		for record in arrange_exchange_records:
			if is_same(record["preview"], item):
				found = true
				break
		if not found:
			return false
	if before_counts != after_counts:
		return false
	if inventory_arrange_mode == ARRANGE_MODE_OFFERING and offering_total(arrange_exchange_left_items) < 0:
		return false
	# 상점 상품과 회수 전용 페이지는 연속 교환에서 수정하지 않는다.
	if inventory_arrange_mode == ARRANGE_MODE_SHOP or is_arrange_storage_page_read_only():
		if arrange_exchange_left_items != arrange_left_inventory:
			return false
	return true

# 임시 목록의 순서/위치를 원본 Dictionary 참조로 변환한다.
func get_arrange_exchange_original_list(previews):
	var result = []
	for preview in previews:
		for record in arrange_exchange_records:
			if is_same(preview, record["preview"]):
				result.append(record["ref"])
				break
	return result

func commit_arrange_exchange():
	if held_arrange_item == null:
		return
	if not arrange_exchange_source_is_unchanged() or not validate_arrange_exchange_contents():
		push_warning("정리 화면 연속 교환 취소: 원본 또는 최종 배치 검증 실패")
		cancel_arrange_exchange()
		return
	var new_left = get_arrange_exchange_original_list(arrange_exchange_left_items)
	var new_right = get_arrange_exchange_original_list(arrange_exchange_right_items)
	# 장착/선택 참조를 보존하며 슬롯, 페이지, 수량만 확정한다.
	for record in arrange_exchange_records:
		var original = record["ref"]
		var preview = record["preview"]
		if int(preview.get("count", 1)) <= 0:
			continue
		if preview.has("slot"):
			original["slot"] = preview["slot"]
		if preview.has("count"):
			original["count"] = preview["count"]
		if preview.has("page"):
			original["page"] = preview["page"]
		elif original.has("page"):
			original.erase("page")
	arrange_left_inventory.clear()
	arrange_left_inventory.append_array(new_left)
	inventory.clear()
	inventory.append_array(new_right)
	# 가방 밖으로 나간 장착 무기만 해제한다. 중간 교환 중에는 능력치 갱신 금지.
	var equipped_still_in_bag = false
	var selected_still_in_bag = false
	for item in inventory:
		if is_same(item, equipped_weapon):
			equipped_still_in_bag = true
		if is_same(item, selected_inventory_item):
			selected_still_in_bag = true
	if not equipped_still_in_bag:
		equipped_weapon = null
	if not selected_still_in_bag:
		selected_inventory_item = null
	clear_arrange_exchange_state()
	update_inventory_arrange_ui()
	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()
	if item_sound != null:
		item_sound.play()

func cancel_arrange_exchange():
	if held_arrange_item == null:
		return
	clear_arrange_exchange_state()
	if is_inventory_arrange_open:
		update_inventory_arrange_ui()

func clear_arrange_exchange_state():
	held_arrange_item = null
	arrange_exchange_left_items.clear()
	arrange_exchange_right_items.clear()
	arrange_exchange_records.clear()
	arrange_exchange_left_refs.clear()
	arrange_exchange_right_refs.clear()
	arrange_exchange_mode = ""
	arrange_exchange_storage_id = ""
	arrange_exchange_shop_id = ""
	arrange_exchange_page = -1
	arrange_exchange_max_pages = -1
	clear_held_arrange_icon()
	reset_arrange_drag_state()
	clear_arrange_slot_highlights()
	close_arrange_remote_storage_menu()

# 인벤토리 정리 화면 드롭 위치가 왼쪽/오른쪽 중 어디인지 반환
func get_arrange_drop_target_source(global_pos):
	var left_rect = Rect2(
		arrange_left_grid_position,
		get_arrange_grid_pixel_size(arrange_left_cols, arrange_left_rows)
	)

	var right_rect = Rect2(
		arrange_right_grid_position,
		get_arrange_grid_pixel_size(arrange_right_cols, arrange_right_rows)
	)

	var target_source = ""

	if left_rect.has_point(global_pos):
		target_source = "left"

	elif right_rect.has_point(global_pos):
		target_source = "right"

	# 상점에서는 가방 ↔ 상품 목록 이동 금지
	# 오른쪽 가방 내부 정리만 허용한다.
	if inventory_arrange_mode == ARRANGE_MODE_SHOP:
		if target_source == "left" or (held_arrange_item == null and arrange_dragged_source != "right"):
			return ""

	return target_source
# 인벤토리 정리 화면 사이즈 그리드 사이즈 함수
func get_arrange_grid_pixel_size(cols, rows):
	return Vector2(
		cols * arrange_slot_size + (cols - 1) * arrange_slot_gap,
		rows * arrange_slot_size + (rows - 1) * arrange_slot_gap
	)
# 인벤토리 정리 화면 전역 좌표를 슬롯 번호로 변환하는 함수
func get_arrange_slot_from_global_position(global_pos, source):
	var grid_position = arrange_left_grid_position
	var cols = arrange_left_cols
	var rows = arrange_left_rows

	if source == "right":
		grid_position = arrange_right_grid_position
		cols = arrange_right_cols
		rows = arrange_right_rows

	var local_pos = global_pos - grid_position
	var slot_step = arrange_slot_size + arrange_slot_gap

	var col = int(local_pos.x / slot_step)
	var row = int(local_pos.y / slot_step)

	if col < 0 or col >= cols:
		return -1

	if row < 0 or row >= rows:
		return -1

	# 슬롯 사이 gap 영역에 놓았으면 실패 처리
	var inside_x = fmod(local_pos.x, slot_step)
	var inside_y = fmod(local_pos.y, slot_step)

	if inside_x > arrange_slot_size:
		return -1

	if inside_y > arrange_slot_size:
		return -1

	return row * cols + col
# 인벤토리 정리 화면 아이템 이동 함수
func move_arrange_item_to_grid(item, from_source, to_source, target_slot):
	if item == null:
		return false

	if typeof(item) != TYPE_DICTIONARY:
		return false

	var item_size = get_inventory_item_grid_size(item)

	if item_size.x <= 0 or item_size.y <= 0:
		return false

	var item_width = item_size.x
	var item_height = item_size.y

	var target_list = get_arrange_item_list(to_source)
	var target_cols = get_arrange_grid_cols(to_source)
	var target_rows = get_arrange_grid_rows(to_source)

	if not can_place_item_at_arrange_grid(
		target_list,
		target_slot,
		item_width,
		item_height,
		target_cols,
		target_rows,
		item,
		to_source
	):
		return false

	# 오른쪽 가방에서 왼쪽 임시 영역으로 나가는 경우 장착 해제
	if from_source == "right" and to_source == "left":
		unequip_item_if_moved_out_from_inventory(item)

	remove_arrange_item_from_source(item, from_source)

	item["slot"] = target_slot

	if to_source == "left":
		# 현재 보고 있는 창고 페이지에 아이템을 넣는다.
		item["page"] = arrange_left_page
		arrange_left_inventory.append(item)
	else:
		# 플레이어 가방에는 창고 페이지 정보가 필요 없다.
		if item.has("page"):
			item.erase("page")

		inventory.append(item)

	if selected_arrange_item == item:
		selected_arrange_source = to_source
		
	return true
# 인벤토리 정리 화면 source에 맞는 아이템 목록 반환 함수
func get_arrange_item_list(source):
	if source == "left":
		return arrange_left_inventory

	return inventory
# 인벤토리 정리 화면 source에 맞는 열 개수 반환 함수
func get_arrange_grid_cols(source):
	if source == "left":
		return arrange_left_cols

	return arrange_right_cols
# 인벤토리 정리 화면 source에 맞는 행 개수 반환 함수
func get_arrange_grid_rows(source):
	if source == "left":
		return arrange_left_rows

	return arrange_right_rows
# 인벤토리 정리 화면 source에서 특정 아이템 제거 함수
func remove_arrange_item_from_source(item, source):
	var target_list = get_arrange_item_list(source)

	for i in range(target_list.size()):
		if is_same(target_list[i], item):
			target_list.remove_at(i)
			return
# 인벤토리 정리 화면 아이템이 차지하는 슬롯 목록 반환 함수
func get_arrange_occupied_slots(item, cols):
	if item == null:
		return []

	if typeof(item) != TYPE_DICTIONARY:
		return []

	if not item.has("slot"):
		return []

	var item_size = get_inventory_item_grid_size(item)

	if item_size.x <= 0 or item_size.y <= 0:
		return []

	var start_slot = int(item.get("slot", -1))

	return get_grid_slots_from_size(
		start_slot,
		item_size.x,
		item_size.y,
		cols
	)
# 인벤토리 정리 화면 특정 위치에 아이템 배치 가능 여부 확인
# source가 left인 창고 / 상점에서는 현재 페이지 아이템만 충돌 검사한다.
func can_place_item_at_arrange_grid(
	item_list,
	start_slot,
	item_width,
	item_height,
	cols,
	rows,
	ignore_item = null,
	source = "",
	second_ignored_item = null
):
	# 초과 페이지에 일반 이동으로 아이템을 넣지 못하도록 한다.
	if source == "left" and is_arrange_storage_page_read_only():
		return false

	if start_slot < 0:
		return false

	if cols <= 0:
		return false

	if rows <= 0:
		return false

	var start_col = int(start_slot) % int(cols)
	var start_row = floori(int(start_slot) / float(cols))

	# 오른쪽 또는 아래쪽으로 그리드 범위를 벗어나면 배치 불가
	if start_col + int(item_width) > int(cols):
		return false

	if start_row + int(item_height) > int(rows):
		return false

	var target_slots = get_grid_slots_from_size(
		start_slot,
		item_width,
		item_height,
		cols
	)

	for other_item in item_list:
		if is_same(other_item, ignore_item) or is_same(other_item, second_ignored_item):
			continue

		if other_item == null:
			continue

		if typeof(other_item) != TYPE_DICTIONARY:
			continue

		# 창고 / 상점 왼쪽은 현재 페이지 아이템끼리만 충돌 검사
		if source == "left" and should_filter_arrange_left_items_by_page():
			if get_arrange_item_page(other_item) != arrange_left_page:
				continue

		var occupied_slots = get_arrange_occupied_slots(other_item, cols)

		for slot in target_slots:
			if occupied_slots.has(slot):
				return false

	return true
# 인벤토리 정리 화면 드래그 취소 함수
func cancel_arrange_drag_item():
	if arrange_dragged_button != null:
		arrange_dragged_button.global_position = arrange_dragged_original_global_position
		arrange_dragged_button.z_index = 10

	reset_arrange_drag_state()
	clear_arrange_slot_highlights()
# 인벤토리 정리 화면 드래그 상태 초기화 함수
func reset_arrange_drag_state():
	clear_weapon_click_state()
	is_arrange_dragging_item = false
	arrange_dragged_item = null
	arrange_dragged_button = null
	arrange_dragged_source = ""
	arrange_dragged_original_slot = -1
	arrange_dragged_original_global_position = Vector2.ZERO

	arrange_pressed_item = null
	arrange_pressed_button = null
	arrange_pressed_source = ""

	set_mouse_cursor(MOUSE_CURSOR_BASIC)
# 인벤토리 정리 화면 닫기 함수 (추후에 창고 만들때 여기서 분리 처리!)
func close_inventory_arrange():
	clear_weapon_click_state()
	if held_arrange_item != null:
		cancel_arrange_exchange()
	close_arrange_remote_storage_menu()
	# 중요 아이템이 왼쪽에 남아 있으면 자동 폐기 및 종료를 막는다.
	# 창고 / 상점은 기존 종료 방식 그대로 유지한다.
	if has_undiscardable_arrange_loot():
		if is_arrange_dragging_item:
			cancel_arrange_drag_item()

		update_arrange_discard_notice()
		return

	selected_arrange_item = null
	selected_arrange_source = ""
	clear_arrange_selected_focus()
	clear_arrange_selected_item_info()

	if is_arrange_dragging_item:
		cancel_arrange_drag_item()
	else:
		reset_arrange_drag_state()
		
	if inventory_arrange_mode == ARRANGE_MODE_OFFERING and not settle_shadow_offering():
		return
	var closing_mode = inventory_arrange_mode
	var closing_storage_id = current_storage_id
	var discarded_items = []

	# 전리품만 왼쪽에 남은 아이템을 버린다.
	if closing_mode == ARRANGE_MODE_LOOT:
		discarded_items = arrange_left_inventory.duplicate(true)

	# 창고는 왼쪽 목록을 버리지 않고 storage_inventories에 저장한다.
	elif closing_mode == ARRANGE_MODE_STORAGE:
		if closing_storage_id != "":
			storage_inventories[closing_storage_id] = arrange_left_inventory.duplicate(true)
			print("창고 저장 완료: ", closing_storage_id)

	is_inventory_arrange_open = false
	inventory_arrange_mode = ""
	current_storage_id = ""
	current_storage_max_pages = -1
	current_shop_id = ""
	
	arrange_left_page = 0
	arrange_left_page_count = 1
	update_arrange_left_page_controls()

	# 추후에 창고 만들때 여기서 분리 처리!
	arrange_left_inventory.clear()

	inventory_arrange_ui.visible = false
	arrange_discard_notice_label.visible = false

	# 클리어 처리
	clear_selected_item_info()
	clear_arrange_selected_item_info()

	if bag_open_sound != null:
		bag_open_sound.play()

	set_interaction_buttons_disabled(false)

	var discard_messages = make_discarded_item_messages(discarded_items)

	for message in discard_messages:
		print(message)
	
	clear_arrange_slot_highlights()
	print("인벤토리 정리 화면 종료")
	
	# 정리 화면이 실제로 닫혔음을 대기 중인 함수들에게 알린다.
	inventory_arrange_closed.emit(closing_mode)
# 인벤토리 정리 화면 스택 아이템 병합 시도 함수
func try_merge_arrange_stack_item(source_item, from_source, to_source, target_slot):
	# 초과 페이지에는 스택 병합으로도 물건을 추가할 수 없다.
	if to_source == "left" and is_arrange_storage_page_read_only():
		return false

	if source_item == null:
		return false

	if typeof(source_item) != TYPE_DICTIONARY:
		return false

	if from_source == "":
		return false

	if to_source == "":
		return false

	if target_slot == -1:
		return false

	var source_item_id = source_item.get("id", "")

	if source_item_id == "":
		return false

	var item_data = get_item_data_by_id(source_item_id)

	if item_data.is_empty():
		return false

	if not item_data.get("stackable", false):
		return false

	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	if max_stack <= 1:
		return false

	var target_list = get_arrange_item_list(to_source)
	var target_index = get_arrange_item_index_at_slot(to_source, target_slot, source_item)

	# 타겟 슬롯에 아이템이 없으면 병합이 아니라 일반 이동 대상
	if target_index < 0:
		return false

	if target_index >= target_list.size():
		return false

	var target_item = target_list[target_index]

	if target_item == null:
		return false

	if typeof(target_item) != TYPE_DICTIONARY:
		return false

	# 자기 자신 위에 놓은 경우는 병합 아님
	if is_same(target_item, source_item):
		return false

	if target_item.get("id", "") != source_item_id:
		return false

	var source_count = int(source_item.get("count", 1))
	var target_count = int(target_item.get("count", 1))

	if source_count <= 0:
		return false

	if target_count >= max_stack:
		return false

	var space = max_stack - target_count
	var move_count = min(source_count, space)

	if move_count <= 0:
		return false

	# 여기부터 실제 병합
	target_list[target_index]["count"] = target_count + move_count
	source_item["count"] = source_count - move_count

	print("스택 병합: " + source_item_id + " +" + str(move_count))

	# 전부 병합됐으면 원래 아이템 제거
	if int(source_item["count"]) <= 0:
		if selected_arrange_item == source_item:
			selected_arrange_item = target_list[target_index]
			selected_arrange_source = to_source

		if from_source == "right" and to_source == "left":
			unequip_item_if_moved_out_from_inventory(source_item)

		remove_arrange_item_from_source(source_item, from_source)

	return true
# 정리 화면 스택 병합 가능 여부 확인 함수
func can_merge_arrange_stack_item(source_item, to_source, target_slot):
	# 초과 페이지에는 스택 병합으로도 물건을 추가할 수 없다.
	if to_source == "left" and is_arrange_storage_page_read_only():
		return false

	if source_item == null:
		return false

	if typeof(source_item) != TYPE_DICTIONARY:
		return false

	if to_source == "":
		return false

	if target_slot == -1:
		return false

	var source_item_id = source_item.get("id", "")

	if source_item_id == "":
		return false

	var item_data = get_item_data_by_id(source_item_id)

	if item_data.is_empty():
		return false

	if not item_data.get("stackable", false):
		return false

	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	if max_stack <= 1:
		return false

	var target_index = get_arrange_item_index_at_slot(to_source, target_slot, source_item)

	if target_index < 0:
		return false

	var target_list = get_arrange_item_list(to_source)

	if target_index >= target_list.size():
		return false

	var target_item = target_list[target_index]

	if target_item == null:
		return false

	if typeof(target_item) != TYPE_DICTIONARY:
		return false

	if is_same(target_item, source_item):
		return false

	if target_item.get("id", "") != source_item_id:
		return false

	var target_count = int(target_item.get("count", 1))

	return target_count < max_stack
# 인벤토리 정리 화면 특정 슬롯을 차지하는 아이템 index 반환
# 창고 / 상점의 왼쪽 목록은 현재 보고 있는 페이지 아이템만 검사한다.
func get_arrange_item_index_at_slot(source, slot, ignore_item = null):
	if slot < 0:
		return -1

	var item_list = get_arrange_item_list(source)
	var cols = get_arrange_grid_cols(source)

	for i in range(item_list.size()):
		var item = item_list[i]

		if is_same(item, ignore_item):
			continue

		if item == null:
			continue

		if typeof(item) != TYPE_DICTIONARY:
			continue

		# 왼쪽 창고 / 상점은 현재 페이지와 다른 아이템을 무시한다.
		if source == "left" and should_filter_arrange_left_items_by_page():
			if get_arrange_item_page(item) != arrange_left_page:
				continue

		if not item.has("slot"):
			continue

		var occupied_slots = get_arrange_occupied_slots(item, cols)

		if occupied_slots.has(slot):
			return i

	return -1
# 인벤토리 정리 화면 특정 슬롯을 차지하고 있는 아이템 반환 함수
# 선택 사항: 아이템 자체 반환 함수 추가
func get_arrange_item_at_slot(source, slot, ignore_item = null):
	var item_index = get_arrange_item_index_at_slot(source, slot, ignore_item)

	if item_index < 0:
		return null

	var item_list = get_arrange_item_list(source)

	if item_index >= item_list.size():
		return null

	return item_list[item_index]
# 정리 화면에서 아이템 교환 가능 여부 (크기 제한 없음)
func can_swap_arrange_items(source_item, from_source, to_source, target_slot):
	if typeof(source_item) != TYPE_DICTIONARY or target_slot < 0:
		return false
	if from_source not in ["left", "right"] or to_source not in ["left", "right"]:
		return false

	# 상점 상품 또는 기존 세이브의 초과 창고 페이지에는 교환으로도 넣을 수 없다.
	if inventory_arrange_mode == ARRANGE_MODE_SHOP and (from_source == "left" or to_source == "left"):
		return false
	if is_arrange_storage_page_read_only() and (from_source == "left" or to_source == "left"):
		return false

	if find_arrange_remote_storage_item_index(source_item, from_source) < 0:
		return false
	var target_list = get_arrange_item_list(to_source)
	var target_index = get_arrange_item_index_at_slot(to_source, target_slot, source_item)
	if target_index < 0 or target_index >= target_list.size():
		return false
	var target_item = target_list[target_index]
	if typeof(target_item) != TYPE_DICTIONARY or is_same(target_item, source_item):
		return false
	if can_merge_arrange_stack_item(source_item, to_source, target_slot):
		return false

	var source_size = get_inventory_item_grid_size(source_item)
	var target_size = get_inventory_item_grid_size(target_item)
	var source_slot = int(source_item.get("slot", -1))
	var target_item_slot = int(target_item.get("slot", -1))
	if source_size != Vector2i.ONE or target_size != Vector2i.ONE:
		return false

	var from_list = get_arrange_item_list(from_source)
	var from_cols = get_arrange_grid_cols(from_source)
	var to_cols = get_arrange_grid_cols(to_source)
	# 서로 다른 그리드의 행/열 수 및 왼쪽 현재 페이지를 각각 적용한다.
	if not can_place_item_at_arrange_grid(target_list, target_item_slot, source_size.x, source_size.y, to_cols, get_arrange_grid_rows(to_source), source_item, to_source, target_item):
		return false
	if not can_place_item_at_arrange_grid(from_list, source_slot, target_size.x, target_size.y, from_cols, get_arrange_grid_rows(from_source), source_item, from_source, target_item):
		return false

	if from_source == to_source and swap_destinations_overlap(source_slot, source_size, target_item_slot, target_size, from_cols):
		return false
	return true
# 정리 화면 아이템 교환 실행 함수
func try_swap_arrange_items(source_item, from_source, to_source, target_slot):
	if not can_swap_arrange_items(source_item, from_source, to_source, target_slot):
		return false

	var from_list = get_arrange_item_list(from_source)
	var to_list = get_arrange_item_list(to_source)
	var target_index = get_arrange_item_index_at_slot(to_source, target_slot, source_item)

	if target_index < 0:
		return false

	if target_index >= to_list.size():
		return false

	var target_item = to_list[target_index]

	if target_item == null:
		return false

	var source_slot = int(source_item.get("slot", -1))
	var target_item_slot = int(target_item.get("slot", -1))

	if source_slot < 0:
		return false

	if target_item_slot < 0:
		return false

	# 같은 영역 안에서 자리만 교환
	if from_source == to_source:
		source_item["slot"] = target_item_slot
		to_list[target_index]["slot"] = source_slot
		return true

	# 서로 다른 영역이면 실제 목록도 교환
	var source_index = find_arrange_remote_storage_item_index(source_item, from_source)
	if source_index < 0:
		return false

	from_list.remove_at(source_index)
	to_list.remove_at(target_index)

	source_item["slot"] = target_item_slot
	target_item["slot"] = source_slot

	# 왼쪽 창고에 들어오는 아이템은 현재 페이지를 기록한다.
	if to_source == "left":
		source_item["page"] = arrange_left_page
	elif source_item.has("page"):
		source_item.erase("page")

	if from_source == "left":
		target_item["page"] = arrange_left_page
	elif target_item.has("page"):
		target_item.erase("page")

	from_list.append(target_item)
	to_list.append(source_item)

	# 오른쪽 가방에서 왼쪽 임시 영역으로 나간 아이템은 장착 해제
	if from_source == "right" and to_source == "left":
		unequip_item_if_moved_out_from_inventory(source_item)

	if from_source == "left" and to_source == "right":
		unequip_item_if_moved_out_from_inventory(target_item)

	return true
# 인벤토리 정리 화면에서 버린 아이템 메시지 생성 함수
func make_discarded_item_messages(discarded_items):
	var messages = []

	for discarded_item in discarded_items:
		var item_id = discarded_item.get("id", "")

		if item_id == "":
			continue

		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty():
			continue

		var item_name = get_item_name(item_id)
		var count = int(discarded_item.get("count", 1))

		messages.append(item_name + " " + str(count) + "개를 버렸다.")

	return messages
# 인벤토리 정리 화면 선택 아이템 정보 표시
func show_arrange_selected_item_info(inventory_item):
	clear_shop_purchase_message()
	show_item_info_ui(
		inventory_item,
		arrange_selected_item_image,
		arrange_selected_item_text
	)

	# 상점 화면에서는 왼쪽 상품 / 오른쪽 가방 아이템 모두
	# 중앙 선택 이미지 영역을 사용하지 않는다.
	if inventory_arrange_mode == ARRANGE_MODE_SHOP:
		arrange_selected_item_image.texture = null
		arrange_selected_item_image.visible = false

	# 상점 왼쪽 상품이 아니면 기존 설명만 표시
	if inventory_arrange_mode != ARRANGE_MODE_SHOP:
		return

	if selected_arrange_source != "left":
		return

	if inventory_item == null or typeof(inventory_item) != TYPE_DICTIONARY:
		return

	var shop_data = get_shop_data_by_id(current_shop_id, false)

	if shop_data.is_empty():
		return

	var currency_item_id = str(shop_data.get("currency_item", "unknown_coin"))
	var currency_name = get_item_name(currency_item_id)

	var price = max(int(inventory_item.get("shop_price", 0)), 0)
	var stock = int(inventory_item.get("shop_stock", -1))

	var stock_text = "무제한"

	if stock >= 0:
		stock_text = str(stock) + "개"

	var shop_info_text = (
		"\n\n[color=#f2d06b]가격: "
		+ currency_name
		+ " "
		+ str(price)
		+ "개[/color]"
		+ "\n[color=#b8b8b8]재고: "
		+ stock_text
		+ "[/color]"
		+ "\n[color=#8ad4ff]같은 상품 한 번 더 클릭시 구매[/color]"
		)

	if arrange_selected_item_text is RichTextLabel:
		arrange_selected_item_text.append_text(shop_info_text)
	else:
		arrange_selected_item_text.text += (
			"\n\n가격: "
			+ currency_name
			+ " "
			+ str(price)
			+ "개"
			+ "\n[color=#b8b8b8]재고: "
			+ stock_text
			+ "[/color]"
			+ "\n[color=#8ad4ff]같은 상품 한 번 더 클릭시 구매[/color]"
			)
# 인벤토리 정리 화면 선택 아이템 정보 제거 함수
func clear_arrange_selected_item_info():
	clear_shop_purchase_message()
	clear_item_info_ui(
		arrange_selected_item_image,
		arrange_selected_item_text
	)
# 인벤토리 정리 화면 슬롯 하이라이트 제거 함수
func clear_arrange_slot_highlights():
	for child in arrange_slot_highlight_container.get_children():
		arrange_slot_highlight_container.remove_child(child)
		child.free()
# 인벤토리 정리 화면 슬롯 하이라이트 칸 생성 함수
func create_arrange_slot_highlight(slot_position, is_valid):
	var rect = ColorRect.new()

	# 너무 진해서 알파 값 줄임
	if is_valid:
		rect.color = Color(0, 1, 0, 0.025)
	else:
		rect.color = Color(1, 0, 0, 0.025)

	rect.position = slot_position
	rect.size = Vector2(arrange_slot_size, arrange_slot_size)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.z_index = 5

	arrange_slot_highlight_container.add_child(rect)
# 인벤토리 정리 화면 특정 슬롯의 화면 좌표 반환 함수
func get_arrange_slot_position(source, slot):
	var grid_position = arrange_left_grid_position
	var cols = arrange_left_cols

	if source == "right":
		grid_position = arrange_right_grid_position
		cols = arrange_right_cols

	var slot_step = arrange_slot_size + arrange_slot_gap
	var col = slot % cols
	var row = floori(slot / float(cols))

	return grid_position + Vector2(col * slot_step, row * slot_step)
# 인벤토리 정리 화면 드래그 예상 위치 하이라이트 갱신 함수
func update_arrange_drag_slot_highlight():
	clear_arrange_slot_highlights()

	var source_item = held_arrange_item if held_arrange_item != null else arrange_dragged_item
	if source_item == null or (held_arrange_item == null and not is_arrange_dragging_item):
		return

	var mouse_pos = get_global_mouse_position()
	var target_source = get_arrange_drop_target_source(mouse_pos)
	if target_source == "":
		return
	var target_slot = get_arrange_slot_from_global_position(mouse_pos, target_source)
	if target_slot < 0:
		return
	var item_size = get_inventory_item_grid_size(source_item)
	if item_size.x <= 0 or item_size.y <= 0:
		return

	arrange_slot_highlight_container.visible = true
	var target_list = get_arrange_exchange_display_list(target_source)
	var plan = get_arrange_drop_plan(source_item, arrange_dragged_source, target_source, target_slot, target_list, held_arrange_item == null)
	var is_valid = plan.get("kind", "invalid") != "invalid"
	var target_cols = get_arrange_grid_cols(target_source)
	var target_rows = get_arrange_grid_rows(target_source)
	var start_col = target_slot % target_cols
	var start_row = floori(target_slot / float(target_cols))
	for y in range(item_size.y):
		for x in range(item_size.x):
			var col = start_col + x
			var row = start_row + y
			if col >= target_cols or row >= target_rows:
				continue
			create_arrange_slot_highlight(get_arrange_slot_position(target_source, row * target_cols + col), is_valid)
# 인벤토리 정리 화면 선택 포커스 제거 함수
func clear_arrange_selected_focus():
	for child in arrange_selected_focus_container.get_children():
		arrange_selected_focus_container.remove_child(child)
		child.free()
# 인벤토리 정리 화면 선택 포커스 갱신 함수
func update_arrange_selected_focus():
	clear_arrange_selected_focus()
	arrange_selected_focus_container.visible = true

	if selected_arrange_item == null:
		return

	if typeof(selected_arrange_item) != TYPE_DICTIONARY:
		return

	if selected_arrange_source == "":
		return

	if not selected_arrange_item.has("slot"):
		return

	var item_size = get_inventory_item_grid_size(selected_arrange_item)

	if item_size.x <= 0 or item_size.y <= 0:
		return

	var item_width = item_size.x
	var item_height = item_size.y
	
	var slot = int(selected_arrange_item.get("slot", 0))

	var focus_panel = Panel.new()
	focus_panel.position = get_arrange_slot_position(selected_arrange_source, slot)
	focus_panel.size = Vector2(
		item_width * arrange_slot_size + (item_width - 1) * arrange_slot_gap,
		item_height * arrange_slot_size + (item_height - 1) * arrange_slot_gap
	)
	focus_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_panel.z_index = 20

	var style = StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.08)
	style.border_color = Color(1, 1, 1, 0.08)
	style.set_border_width_all(4)

	focus_panel.add_theme_stylebox_override("panel", style)

	arrange_selected_focus_container.add_child(focus_panel)
# 인벤토리 정리 화면 선택 아이템 지정 함수
func select_arrange_item(inventory_item, _source):
	if inventory_item == null:
		selected_arrange_item = null
		selected_arrange_source = ""
		clear_arrange_selected_item_info()
		clear_arrange_selected_focus()
		return

	var real_source = get_real_arrange_item_source(inventory_item)

	if real_source == "":
		selected_arrange_item = null
		selected_arrange_source = ""
		clear_arrange_selected_item_info()
		clear_arrange_selected_focus()
		return

	selected_arrange_item = inventory_item
	selected_arrange_source = real_source

	show_arrange_selected_item_info(inventory_item)
	update_arrange_selected_focus()
# 인벤토리 정리 화면에서 장착 중인 아이템이 가방 밖으로 나갈 때 장착 해제하는 함수
func unequip_item_if_moved_out_from_inventory(item):
	if item == null:
		return

	if is_same(equipped_weapon, item):
		equipped_weapon = null
		# 능력치/UI는 이동·병합·교환이 완료된 뒤 호출자가 갱신한다.
		# 중간 배치 상태로 체력이 먼저 감소하는 것을 방지한다.
		if is_same(selected_inventory_item, item):
			selected_inventory_item = null

		print("장착 중인 아이템이 가방 밖으로 이동되어 장착 해제됨")
# 인벤토리 정리 화면 아이템이 실제로 어느 쪽 목록에 있는지 찾는 함수
func get_real_arrange_item_source(item):
	if item == null:
		return ""

	for left_item in arrange_left_inventory:
		if is_same(left_item, item):
			return "left"

	for right_item in inventory:
		if is_same(right_item, item):
			return "right"

	return ""
# 인벤토리 초상화 출력 함수
func update_inventory_portrait_ui():
	if inventory_portrait == null:
		return

	var portrait_path = get_character_portrait_path("protagonist", "normal")

	if portrait_path == "":
		inventory_portrait.texture = null
		inventory_portrait.visible = false
		return

	inventory_portrait.texture = load(portrait_path)
	inventory_portrait.visible = true

# ============================================================
# 아이템 함수 모음
# ============================================================

# 아이템 보유 여부 확인 함수
func has_item(item_id):
	if item_id == "":
		return false

	for item in inventory:
		if item == null:
			continue

		if typeof(item) != TYPE_DICTIONARY:
			continue

		if item.get("id", "") == item_id:
			return true

	return false
# item_id 기준으로 스택 가능한 아이템인지 확인하는 함수
func is_item_stackable_by_id(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return false

	return bool(item_data.get("stackable", false))
# 아이템 중복 획득을 막아야 하는지 확인하는 함수
# 현재 규칙: 스택 불가능한 아이템은 중복 획득 불가
func should_block_duplicate_item_gain(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return true

	if is_item_stackable_by_id(item_id):
		return false

	if has_item(item_id):
		return true

	if item_list_has_item_id(pending_loot, item_id):
		return true

	# 모든 창고를 검사한다. 열린 창고는 저장본 대신 현재 화면의 목록을 사용한다.
	for storage_id in storage_inventories.keys():
		if is_inventory_arrange_open and inventory_arrange_mode == ARRANGE_MODE_STORAGE and storage_id == current_storage_id:
			continue

		var stored_items = storage_inventories[storage_id]
		if typeof(stored_items) == TYPE_ARRAY and item_list_has_item_id(stored_items, item_id):
			return true

	# 정리 화면의 왼쪽 목록도 검사하되 상점 진열 상품은 소유물이 아니다.
	if is_inventory_arrange_open and (inventory_arrange_mode == ARRANGE_MODE_STORAGE or inventory_arrange_mode == ARRANGE_MODE_LOOT):
		if item_list_has_item_id(arrange_left_inventory, item_id):
			return true

	return false
# 아이템 추가 함수
func add_item(item_id, count = 1, show_full_message = true):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		push_error("아이템 데이터가 없음: " + str(item_id))
		return false

	var is_stackable = item_data.get("stackable", false)
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)
	var remaining = int(count)
	var added_any = false

	if remaining <= 0:
		return false

	# 가방 공간 검사보다 중복 획득 제한을 먼저 적용한다.
	if should_block_duplicate_item_gain(item_id):
		return false

	# 스택 가능한 아이템은 기존 스택부터 먼저 채움
	if is_stackable:
		for inventory_item in inventory:
			if remaining <= 0:
				break

			if inventory_item.get("id", "") != item_id:
				continue

			var current_count = int(inventory_item.get("count", 1))

			if current_count >= max_stack:
				continue

			var add_count = min(remaining, max_stack - current_count)
			inventory_item["count"] = current_count + add_count
			remaining -= add_count
			added_any = true

	# 남은 수량은 새 슬롯에 배치
	while remaining > 0:
		var empty_slot = find_empty_slot(item_id)

		if empty_slot == -1:
			if show_full_message:
				await show_dialogue("가방에 공간이 없다.")
			return added_any

		var new_item = {
			"id": item_id,
			"slot": empty_slot
		}

		if is_stackable:
			var add_count = min(remaining, max_stack)
			new_item["count"] = add_count
			remaining -= add_count
		else:
			if should_block_duplicate_item_gain(item_id):
				return added_any

			remaining -= 1

		inventory.append(new_item)
		added_any = true

	print("아이템 획득: " + get_item_name(item_id))
	return added_any
# 아이템 추가 시 실제로 넣은 개수 계산 함수
func get_inventory_item_count(item_id):
	var total_count = 0

	for inventory_item in inventory:
		if inventory_item.get("id", "") != item_id:
			continue

		total_count += int(inventory_item.get("count", 1))

	return total_count
# 아이템 id 기준으로 첫 번째 아이템을 찾아 소모하는 함수 (문 열쇠처럼 id만 아는 경우)
func consume_item_by_id(item_id):
	for inventory_item in inventory:
		if inventory_item.get("id", "") == item_id:
			return consume_item_if_needed(inventory_item)

	return false
# item_id 기준으로 지정한 개수만큼 아이템을 강제로 제거하는 함수
# 금화, 재료, 제물처럼 여러 개를 비용으로 지불할 때 사용한다.
func remove_inventory_item_count_by_id(item_id, count):
	if item_id == "":
		return 0

	var remaining_count = int(count)

	if remaining_count <= 0:
		return 0

	var removed_count = 0

	# 뒤에서부터 지워야 inventory.remove_at() 해도 인덱스가 꼬이지 않는다.
	for i in range(inventory.size() - 1, -1, -1):
		if remaining_count <= 0:
			break

		var inventory_item = inventory[i]

		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		if str(inventory_item.get("id", "")) != item_id:
			continue

		var item_count = int(inventory_item.get("count", 1))
		var remove_count = min(item_count, remaining_count)

		item_count -= remove_count
		remaining_count -= remove_count
		removed_count += remove_count

		if item_count <= 0:
			# 장착 중인 아이템이 제거되면 장착 해제
			if equipped_weapon == inventory_item:
				equipped_weapon = null

			if selected_inventory_item == inventory_item:
				selected_inventory_item = null
				clear_selected_item_info()

			inventory.remove_at(i)
		else:
			inventory_item["count"] = item_count

	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()

	return removed_count
# 아이템 타입 한글 이름 반환 함수 (성물/주물 타입 반영 필요!)
func get_item_type_text(item_type_or_data):
	var item_type = ""
	var relic_type = ""

	if typeof(item_type_or_data) == TYPE_DICTIONARY:
		item_type = item_type_or_data.get("type", "")
		relic_type = item_type_or_data.get("relic_type", "")
	else:
		item_type = str(item_type_or_data)

	if item_type == "key":
		return "열쇠"
	elif item_type == "weapon":
		return "무기"
	elif item_type == "consumable":
		return "소모품"
	elif item_type == "coin":
		return "주화"
	elif item_type == "relic":
		if relic_type == "holy":
			return "성물"
		elif relic_type == "fetish":
			return "주물"
		else:
			return "유물"
	elif item_type == "holy":
		return "성물"
	elif item_type == "fetish":
		return "주물"
	elif item_type == "":
		return ""
	else:
		return "기타"
# item_id 기준으로 아이템 타입 한글 이름 반환 함수
func get_item_type_text_by_id(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return ""

	return get_item_type_text(item_data)
# inventory_item 기준으로 아이템 타입 한글 이름 반환 함수
func get_item_type_text_from_inventory_item(inventory_item):
	if inventory_item == null:
		return ""

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return ""

	var item_id = inventory_item.get("id", "")

	return get_item_type_text_by_id(item_id)
# 아이템 개수 라벨 생성 함수
func add_item_count_label(icon_node, inventory_item):
	var count = int(inventory_item.get("count", 1))

	if count <= 1:
		return

	var count_label = Label.new()
	var font = load("res://fonts/x12y12pxMaruMinyaHangul.ttf")
	count_label.add_theme_color_override("font_color",Color("#d8d0c8"))
	count_label.add_theme_font_override("font", font)
	count_label.text = str(count)
	count_label.size = Vector2(50, 32)
	count_label.position = Vector2(icon_node.size.x - 58, icon_node.size.y - 38)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_label.z_index = 50

	# 숫자만 너무 떠 보이면 나중에 LabelSettings로 외곽선 추가 가능
	icon_node.add_child(count_label)
# 아이템 설명 텍스트 생성 함수
func make_item_info_text(inventory_item):
	if inventory_item == null:
		return ""

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return ""

	var item_id = inventory_item.get("id", "")

	if item_id == "":
		return ""

	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return ""

	var item_name = get_item_name(item_id)
	var description = item_data.get("description", "")
	var item_type = item_data.get("type", "")
	var item_type_text = get_item_type_text_from_inventory_item(inventory_item)
	
	var count = int(inventory_item.get("count", 1))

	var text_lines = []

	text_lines.append(escape_rich_text(item_name))
	text_lines.append("")

	if count > 1:
		text_lines.append("보유 수량 : " + str(count))
		text_lines.append("")

	var is_weapon = item_type == "weapon"
	var is_current_equipped_weapon = false
	var effective_stats = {}

	if is_weapon:
		is_current_equipped_weapon = is_selected_item_current_equipped_weapon(
			inventory_item
		)

		var attack_min_base = int(item_data.get("attack_min", item_data.get("attack", 1)))
		var attack_max_base = int(item_data.get("attack_max", item_data.get("attack", attack_min_base)))

		if is_current_equipped_weapon:
			effective_stats = get_player_effective_stats()

			var attack_min = int(effective_stats.get("attack_min", attack_min_base))
			var attack_max = int(effective_stats.get("attack_max", attack_max_base))

			var attack_min_text = make_changed_value_text(
				attack_min_base,
				attack_min,
				"",
				0,
				true
			)

			var attack_max_text = make_changed_value_text(
				attack_max_base,
				attack_max,
				"",
				0,
				true
			)

			text_lines.append("공격력 : " + attack_min_text + " ~ " + attack_max_text)
		else:
			text_lines.append("공격력 : " + str(attack_min_base) + " ~ " + str(attack_max_base))

	if item_type_text != "":
		text_lines.append("종류 : " + escape_rich_text(item_type_text))

	if is_weapon:
		var critical_chance_base = float(item_data.get("critical_chance", 0.01))
		var critical_multiplier_base = float(item_data.get("critical_multiplier", 2.0))
		var parry_window_base = float(item_data.get("parry_window", 0.1))
		var attack_swing_speed_base = float(item_data.get("attack_swing_speed", 3.0))
		var defense_move_speed_base = float(item_data.get("defense_move_speed", 500.0))

		var critical_chance = critical_chance_base
		var critical_multiplier = critical_multiplier_base
		var parry_window = parry_window_base
		var attack_swing_speed = attack_swing_speed_base
		var defense_move_speed = defense_move_speed_base

		if is_current_equipped_weapon:
			critical_chance_base = float(effective_stats.get("critical_chance_base", critical_chance_base))
			critical_multiplier_base = float(effective_stats.get("critical_multiplier_base", critical_multiplier_base))
			parry_window_base = float(effective_stats.get("parry_window_base", parry_window_base))
			attack_swing_speed_base = float(effective_stats.get("attack_swing_speed_base", attack_swing_speed_base))
			defense_move_speed_base = float(effective_stats.get("defense_move_speed_base", defense_move_speed_base))

			critical_chance = float(effective_stats.get("critical_chance", critical_chance_base))
			critical_multiplier = float(effective_stats.get("critical_multiplier", critical_multiplier_base))
			parry_window = float(effective_stats.get("parry_window", parry_window_base))
			attack_swing_speed = float(effective_stats.get("attack_swing_speed", attack_swing_speed_base))
			defense_move_speed = float(effective_stats.get("defense_move_speed", defense_move_speed_base))

		var critical_chance_text = ""

		if is_current_equipped_weapon:
			critical_chance_text = make_changed_value_text(
				critical_chance_base * 100.0,
				critical_chance * 100.0,
				"%",
				0,
				true
			)
		else:
			critical_chance_text = str(int(round(critical_chance * 100.0))) + "%"

		var critical_multiplier_text = ""

		if is_current_equipped_weapon:
			critical_multiplier_text = make_changed_value_text(
				critical_multiplier_base,
				critical_multiplier,
				"x",
				2,
				true
			)
		else:
			critical_multiplier_text = format_stat_float(critical_multiplier, 2) + "x"

		# ------------------------------------------------------------
		# 실제 패링 판정 높이 계산
		# ------------------------------------------------------------

		# items.json에 설정된 실제 기본 패링 판정 높이
		var parry_hitbox_data = item_data.get(
			"parry_hitbox",
			{}
		)

		var parry_height_base = float(
			parry_hitbox_data.get(
				"height",
				3.0
			)
		)

		var parry_height = parry_height_base

		# 현재 장착 무기라면 주사위나 작은 액자의
		# parry_window 증가 배율을 실제 패링 높이에도 적용한다.
		if (
			is_current_equipped_weapon
			and parry_window_base > 0.0
		):
			var parry_multiplier = (
				parry_window
				/ parry_window_base
			)

			parry_height = (
				parry_height_base
				* parry_multiplier
			)

		text_lines.append("치명타 확률 : " + critical_chance_text)
		text_lines.append("치명타 배율 : " + critical_multiplier_text)
		text_lines.append(
			"패링 범위 : "
			+ make_parry_hitbox_height_grade_text(
				parry_height
			)
		)
		text_lines.append("스윙 속도 : " + make_attack_swing_speed_grade_text(attack_swing_speed))
		text_lines.append("방어 이동 속도 : " + make_defense_move_speed_grade_text(defense_move_speed))
		
	if is_weapon:
		if should_show_weapon_piercing_effect(
			item_id,
			item_data,
			is_current_equipped_weapon,
			effective_stats
		):
			text_lines.append(make_colored_text("관통 효과", STAT_GOOD_COLOR))
			

	if description != "":
		text_lines.append("")
		text_lines.append(escape_rich_text(description))

	return "\n".join(text_lines)
# 현재 선택한 인벤토리 아이템이 정확히 장착 중인 무기인지 확인하는 함수
func is_selected_item_current_equipped_weapon(inventory_item):
	if inventory_item == null:
		return false

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return false

	if equipped_weapon == null:
		return false

	if typeof(equipped_weapon) != TYPE_DICTIONARY:
		return false

	# 창고/전리품/상품과 가방의 슬롯 번호가 같아도 같은 장착 무기가 아니다.
	return is_same(inventory_item, get_equipped_weapon_inventory_item())
# 소수 표시 정리 함수
func format_stat_float(value, digit_count = 2):
	var format_text = "%." + str(digit_count) + "f"
	return format_text % float(value)
# 퍼센트 표시 함수
func format_stat_percent(value):
	return format_stat_float(float(value) * 100.0, 1) + "%"
# 기본값과 적용값 비교 텍스트 생성 함수
# higher_is_better가 false면 수치가 낮아지는 쪽을 좋은 변화로 표시
func make_stat_compare_line(label_text, base_value, effective_value, suffix = "", digit_count = 0, higher_is_better = true):
	var base_text = ""
	var effective_text = ""

	if digit_count <= 0:
		base_text = str(int(base_value))
		effective_text = str(int(effective_value))
	else:
		base_text = format_stat_float(base_value, digit_count)
		effective_text = format_stat_float(effective_value, digit_count)

	if suffix != "":
		base_text += suffix
		effective_text += suffix

	if str(base_text) == str(effective_text):
		return label_text + " : " + effective_text

	var is_increased = float(effective_value) > float(base_value)
	var is_good_change = is_increased == higher_is_better
	var color = STAT_GOOD_COLOR

	if not is_good_change:
		color = STAT_BAD_COLOR

	var change_text = ""

	if is_increased:
		change_text = effective_text + " 상승"
	else:
		change_text = effective_text + " 하락"

	return label_text + " : " + base_text + " → " + make_colored_text(change_text, color)
# 현재 장착 무기 기준 적용 능력치 설명 생성 함수
func make_current_weapon_effective_stat_text(inventory_item, item_data):
	if not is_selected_item_current_equipped_weapon(inventory_item):
		return []

	var effective_stats = get_player_effective_stats()
	var lines = []

	var attack_min_base = int(effective_stats.get("attack_min_base", item_data.get("attack_min", item_data.get("attack", 1))))
	var attack_max_base = int(effective_stats.get("attack_max_base", item_data.get("attack_max", item_data.get("attack", attack_min_base))))
	var attack_min = int(effective_stats.get("attack_min", attack_min_base))
	var attack_max = int(effective_stats.get("attack_max", attack_max_base))

	lines.append("")
	lines.append(make_colored_text("[현재 적용 능력치]", STAT_INFO_COLOR))
		
	if attack_min_base == attack_min and attack_max_base == attack_max:
		lines.append("공격력 : " + str(attack_min) + " ~ " + str(attack_max))
	else:
		var base_attack_text = str(attack_min_base) + " ~ " + str(attack_max_base)
		var effective_attack_text = str(attack_min) + " ~ " + str(attack_max)

		var attack_is_good = true

		if attack_min < attack_min_base or attack_max < attack_max_base:
			attack_is_good = false

		var attack_color = STAT_GOOD_COLOR

		if not attack_is_good:
			attack_color = STAT_BAD_COLOR

		lines.append("공격력 : " + base_attack_text + " → " + make_colored_text(effective_attack_text, attack_color))

	lines.append(
		make_stat_compare_line(
			"최대 체력",
			int(effective_stats.get("max_hp_base", player_max_hp)),
			int(effective_stats.get("max_hp", player_max_hp))
		)
	)

	var critical_chance_base = float(effective_stats.get("critical_chance_base", item_data.get("critical_chance", 0.01)))
	var critical_chance = float(effective_stats.get("critical_chance", critical_chance_base))

	if critical_chance_base == critical_chance:
		lines.append("치명타 확률 : " + format_stat_percent(critical_chance))
	else:
		var critical_color = STAT_GOOD_COLOR

		if critical_chance < critical_chance_base:
			critical_color = STAT_BAD_COLOR

		var critical_change_text = format_stat_percent(critical_chance)

		if critical_chance > critical_chance_base:
			critical_change_text += " 상승"
		else:
			critical_change_text += " 하락"

		lines.append(
			"치명타 확률 : " + format_stat_percent(critical_chance_base) + " → " + make_colored_text(critical_change_text, critical_color)
		)

	lines.append(
		make_stat_compare_line(
			"치명타 배율",
			float(effective_stats.get("critical_multiplier_base", item_data.get("critical_multiplier", 2.0))),
			float(effective_stats.get("critical_multiplier", item_data.get("critical_multiplier", 2.0))),
			"x",
			2
		)
	)

	lines.append(
		make_stat_compare_line(
			"패링 범위",
			float(effective_stats.get("parry_window_base", item_data.get("parry_window", 0.1))),
			float(effective_stats.get("parry_window", item_data.get("parry_window", 0.1))),
			"",
			3
		)
	)

	lines.append(
		make_stat_compare_line(
			"스윙 속도",
			float(effective_stats.get("attack_swing_speed_base", item_data.get("attack_swing_speed", 3.0))),
			float(effective_stats.get("attack_swing_speed", item_data.get("attack_swing_speed", 3.0))),
			"",
			2
		)
	)

	lines.append(
		make_stat_compare_line(
			"방어 이동 속도",
			float(effective_stats.get("defense_move_speed_base", item_data.get("defense_move_speed", 500.0))),
			float(effective_stats.get("defense_move_speed", item_data.get("defense_move_speed", 500.0))),
			"",
			0
		)
	)

	var base_piercing = bool(item_data.get("piercing", false))
	var effective_piercing = bool(effective_stats.get("piercing", base_piercing))

	if base_piercing == effective_piercing:
		if effective_piercing:
			lines.append("관통 : 있음")
		else:
			lines.append("관통 : 없음")
	else:
		if effective_piercing:
			lines.append("관통 : 없음 → " + make_colored_text("있음 상승", STAT_GOOD_COLOR))
		else:
			lines.append("관통 : 있음 → " + make_colored_text("없음 하락", STAT_BAD_COLOR))

	lines.append(
		make_stat_compare_line(
			"받는 피해 배율",
			1.0,
			float(effective_stats.get("damage_taken_multiplier", 1.0)),
			"x",
			2,
			false
		)
	)

	var turn_damage = int(effective_stats.get("turn_start_player_damage", 0))
	var turn_heal = int(effective_stats.get("turn_start_player_heal", 0))
	var enemy_damage = int(effective_stats.get("turn_start_enemy_damage", 0))

	if turn_damage > 0:
		lines.append("턴 시작 피해 : " + make_colored_text(str(turn_damage), STAT_BAD_COLOR))

	if turn_heal > 0:
		lines.append("턴 시작 회복 : " + make_colored_text(str(turn_heal), STAT_GOOD_COLOR))

	if enemy_damage > 0:
		lines.append("턴 시작 적 피해 : " + make_colored_text(str(enemy_damage), STAT_GOOD_COLOR))

	if bool(effective_stats.get("cannot_die", false)):
		lines.append("죽음 방지 : " + make_colored_text("활성화", STAT_GOOD_COLOR))

	return lines
# 아이템 정보 UI 표시 공통 함수
func show_item_info_ui(inventory_item, image_node, text_node):
	if inventory_item == null:
		clear_item_info_ui(image_node, text_node)
		return

	var info_text = make_item_info_text(inventory_item)
	var image_path = get_item_image_path_from_inventory_item(inventory_item)

	if info_text == "":
		clear_item_info_ui(image_node, text_node)
		return

	if image_node != null:
		if image_path != "":
			image_node.texture = load(image_path)
			image_node.visible = true
		else:
			image_node.texture = null
			image_node.visible = false

	if text_node != null:
		if text_node is RichTextLabel:
			text_node.clear()
			text_node.append_text(info_text)
		else:
			text_node.text = info_text

		text_node.visible = true

		if text_node == selected_item_description and selected_item_description_scroll != null:
			selected_item_description_scroll.scroll_vertical = 0

		if text_node == arrange_selected_item_text and arrange_selected_item_text_scroll != null:
			arrange_selected_item_text_scroll.scroll_vertical = 0
# 아이템 정보 UI 초기화 공통 함수
func clear_item_info_ui(image_node, text_node):
	if image_node != null:
		image_node.texture = null
		image_node.visible = false

	if text_node != null:
		if text_node is RichTextLabel:
			text_node.clear()
		else:
			text_node.text = ""

		text_node.visible = false

		if text_node == selected_item_description and selected_item_description_scroll != null:
			selected_item_description_scroll.scroll_vertical = 0

		if text_node == arrange_selected_item_text and arrange_selected_item_text_scroll != null:
			arrange_selected_item_text_scroll.scroll_vertical = 0
# 아이템을 가방에 넣고, 못 넣은 수량은 pending_loot에 저장하는 함수
func give_item_with_pending_loot(item_id, count = 1):
	var result = {
		"item": item_id,
		"requested": int(count),
		"added": 0,
		"remaining": 0,

		# 이미 소지한 비중첩 아이템이라 획득하지 못했는지 여부
		"duplicate_blocked": false
	}

	if item_id == "":
		return result

	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		push_error("아이템 데이터가 없음: " + str(item_id))
		return result

	var is_stackable = item_data.get("stackable", false)
	var requested_count = int(count)

	if requested_count <= 0:
		return result

	# 창고나 임시 전리품에 이미 있으면 가방/정리 화면 모두 지급하지 않는다.
	if should_block_duplicate_item_gain(item_id):
		result["duplicate_blocked"] = true
		return result

	# 비중첩 아이템은 한 번의 지급에서도 최대 한 개만 허용한다.
	var allowed_count = requested_count if is_stackable else 1
	var before_count = get_inventory_item_count(item_id)

	await add_item(item_id, allowed_count, false)

	var after_count = get_inventory_item_count(item_id)
	var added_count = max(after_count - before_count, 0)
	var remaining_count = allowed_count - added_count
	var duplicate_blocked = not is_stackable and requested_count > allowed_count

	if remaining_count > 0:
		add_pending_loot(item_id, remaining_count)

	result["added"] = added_count
	result["remaining"] = remaining_count
	result["duplicate_blocked"] = duplicate_blocked

	return result
# 여러 보상 아이템을 가방에 넣고, 못 넣은 수량은 pending_loot에 저장하는 함수
func give_items_with_pending_loot(rewards):
	var results = []

	for reward in rewards:
		var item_id = reward.get("item", "")
		var count = int(reward.get("count", 1))

		if item_id == "":
			continue

		var result = await give_item_with_pending_loot(item_id, count)
		results.append(result)

	return results
# pending_loot가 있으면 인벤토리 정리 화면을 열고,
# 플레이어가 정리 화면을 완전히 닫을 때까지 기다리는 함수
func open_inventory_arrange_if_pending_loot(mode = "loot"):
	if pending_loot.size() <= 0:
		return false

	var loot_to_arrange = pending_loot.duplicate(true)
	pending_loot.clear()

	# 정리 화면 표시
	open_inventory_arrange(mode, loot_to_arrange)

	# 중요:
	# open_inventory_arrange()는 UI만 열고 즉시 끝나므로
	# 실제 정리 화면이 닫힐 때까지 signal을 기다린다.
	await inventory_arrange_closed

	return true
# 아이템 이름 가져오기 함수
func get_item_name(item_id):
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return str(item_id)

	return item_data.get("name", str(item_id))
# 선택 아이템 정보 제거 함수
func clear_selected_item_info():
	show_equipped_weapon_info()
# 선택 아이템 정보 표시 함수
func show_selected_item_info(inventory_item):
	show_item_info_ui(
		inventory_item,
		selected_item_image,
		selected_item_description
	)

# 인벤토리 배치 변경 후 오른쪽 상세 설명을 현재 선택 상태에 맞게 다시 계산하는 함수
#
# 성물/주물의 위치가 바뀌면 장착 무기의 적용 능력치도 즉시 달라질 수 있다.
# 기존에는 EquippedWeaponText만 갱신되고, 이미 선택해 둔 무기 설명은
# 다시 클릭하기 전까지 이전 계산값이 남아 있었다.
func refresh_inventory_selected_item_info():
	if selected_inventory_item != null:
		if inventory.has(selected_inventory_item):
			show_selected_item_info(selected_inventory_item)
			return

		selected_inventory_item = null

	show_equipped_weapon_info()
# 아이템이 들어갈 수 있는 빈 슬롯 찾기 함수
func find_empty_slot(item_id):
	var item_size = get_item_grid_size_by_id(item_id)

	if item_size.x <= 0 or item_size.y <= 0:
		return -1

	var item_width = item_size.x
	var item_height = item_size.y
	var total_slots = inventory_cols * inventory_rows

	for slot in range(total_slots):
		if can_place_item_at(slot, item_width, item_height):
			return slot

	return -1
# 선택 아이템 특정 슬롯에 아이템을 놓을 수 있는지 확인하는 함수
func can_place_item_at(start_slot, item_width, item_height):
	return can_place_item_at_except(
		start_slot,
		item_width,
		item_height,
		null
	)
# 마우스 위치 기준 슬롯 번호 계산 함수
func get_slot_from_mouse_position():
	
	var local_mouse = inventory_slots.get_local_mouse_position()
	if local_mouse.x < 0 or local_mouse.y < 0:
		return -1

	var slot_x = int(local_mouse.x / (inventory_slot_size + inventory_slot_gap))
	var slot_y = int(local_mouse.y / (inventory_slot_size + inventory_slot_gap))

	# 가방 범위 밖이면 실패
	if slot_x < 0 or slot_x >= inventory_cols:
		return -1

	if slot_y < 0 or slot_y >= inventory_rows:
		return -1

	return slot_y * inventory_cols + slot_x	
# 특정 아이템을 제외하고 슬롯 배치 가능 여부 확인
# ignored_item이 null이면 모든 기존 아이템을 검사함
func can_place_item_at_except(start_slot, item_width, item_height, ignored_item = null, second_ignored_item = null):
	if start_slot < 0:
		return false

	var start_col = int(start_slot) % inventory_cols
	var start_row = floori(int(start_slot) / float(inventory_cols))

	# 오른쪽/아래로 가방 범위를 넘으면 배치 불가
	if start_col + int(item_width) > inventory_cols:
		return false

	if start_row + int(item_height) > inventory_rows:
		return false

	var target_slots = get_grid_slots_from_size(
		start_slot,
		item_width,
		item_height,
		inventory_cols
	)

	# 기존 아이템들과 겹치는지 확인
	for item in inventory:
		if is_same(item, ignored_item) or is_same(item, second_ignored_item):
			continue

		var occupied_slots = get_inventory_item_occupied_slots(item)

		for slot in target_slots:
			if occupied_slots.has(slot):
				return false

	return true
# 드래그 중 아이템을 놓을 위치 하이라이트 갱신 함수
func update_slot_highlight():
	var active_item = dragged_item
	var item_list = inventory
	var allow_immediate_swap = true
	if held_inventory_index >= 0:
		active_item = inventory_exchange_items[held_inventory_index]
		item_list = inventory_exchange_items
		allow_immediate_swap = false
	elif not is_dragging_item:
		slot_highlight.visible = false
		return

	var target_slot = get_slot_from_mouse_position()
	var item_size = get_inventory_item_grid_size(active_item)
	if target_slot == -1 or item_size.x <= 0 or item_size.y <= 0:
		slot_highlight.visible = false
		return

	var plan = get_inventory_drop_plan(active_item, target_slot, item_list, allow_immediate_swap)
	var col = target_slot % inventory_cols
	var row = floori(target_slot / float(inventory_cols))
	slot_highlight.position = inventory_slots.position + Vector2(
		col * (inventory_slot_size + inventory_slot_gap),
		row * (inventory_slot_size + inventory_slot_gap)
	)
	slot_highlight.size = Vector2(
		inventory_slot_size * item_size.x + inventory_slot_gap * (item_size.x - 1),
		inventory_slot_size * item_size.y + inventory_slot_gap * (item_size.y - 1)
	)
	if plan.get("kind", "invalid") != "invalid":
		slot_highlight.color = Color(0, 1, 0, 0.025)
	else:
		slot_highlight.color = Color(1, 0, 0, 0.025)
	slot_highlight.visible = true
# 인벤토리 우클릭 메뉴 열기 함수
func open_context_menu(inventory_item):
	if held_inventory_index >= 0:
		return

	close_context_menu()

	if inventory_item == null:
		return

	context_menu_item = inventory_item

	var item_id = inventory_item.get("id", "")
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return

	var item_type = item_data.get("type", "")

	# 기본적으로 전부 숨김
	use_button.visible = false
	equip_button.visible = false
	drop_button.visible = false
	rotate_button.visible = false

	# 이전에 선택한 아이템의 비활성화 상태가 남지 않도록 매번 갱신
	drop_button.disabled = not can_discard_item(inventory_item)

	# 타입별 메뉴 표시
	if item_type == "weapon":
		equip_button.visible = true
		drop_button.visible = true

		if equipped_weapon == inventory_item:
			equip_button.text = "해제"
		else:
			equip_button.text = "장착"

	elif item_type == "consumable":
		# 전투 전용 아이템은 탐색 화면에서 사용할 수 없다.
		use_button.visible = not bool(item_data.get("battle_only", false))
		drop_button.visible = true

	elif item_type == "key":
		drop_button.visible = true

	else:
		drop_button.visible = true

	# 아이템 타입과 버리기 가능 여부에 관계없이 해금 후 수납 가능
	rotate_button.visible = has_flag(REMOTE_STORAGE_UNLOCK_FLAG)
	rotate_button.disabled = false

	inventory_context_menu.visible = true
	inventory_context_menu.global_position = get_global_mouse_position()
	inventory_context_menu.z_index = 100
	inventory_context_menu.move_to_front()
# 인벤토리 우클릭 메뉴 닫기 함수
func close_context_menu():
	context_menu_item = null
	inventory_context_menu.visible = false	
# 아이템 제거 함수
func remove_item(inventory_item):
	if inventory_item == null:
		return false

	if inventory.has(inventory_item):

		# 장착 중인 아이템을 제거하려는 경우 먼저 장착 해제
		if equipped_weapon == inventory_item:
			equipped_weapon = null
			update_equipped_weapon_ui()

		inventory.erase(inventory_item)

		if selected_inventory_item == inventory_item:
			selected_inventory_item = null
			clear_selected_item_info()

		if context_menu_item == inventory_item:
			close_context_menu()

		update_inventory_ui()
		update_equipped_weapon_ui()
		update_player_status_ui()
		return true

	return false
# 아이템 사용 시 소모 처리 함수
func consume_item_if_needed(inventory_item):
	if inventory_item == null:
		return false

	if not inventory.has(inventory_item):
		return false

	var item_id = inventory_item.get("id", "")
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return false

	# consumed_on_use가 없거나 false면 소모 안 함
	if not item_data.get("consumed_on_use", false):
		return false

	# stackable 아이템이면 선택한 스택의 count만 1 감소
	if inventory_item.has("count"):
		inventory_item["count"] = int(inventory_item["count"]) - 1

		print("아이템 개수 감소: " + item_id + " x" + str(inventory_item["count"]))

		if int(inventory_item["count"]) <= 0:
			remove_item(inventory_item)

		return true

	# stackable이 아닌 아이템은 선택한 아이템 제거
	remove_item(inventory_item)
	print("아이템 소모: " + item_id)
	return true
# 아이템 버리기 버튼 함수
func _on_drop_button_pressed():
	if held_inventory_index >= 0:
		return
	# UI 비활성화와 별개로 실제 버리기 직전에도 확인한다.
	if not can_discard_item(context_menu_item):
		return

	item_sound.play()
	remove_item(context_menu_item)
# 원격 수납할 아이템 전량을 창고 복사본에 배치한다.
# 실패하면 null을 반환하며 원래 창고와 가방은 수정하지 않는다.
# 기존 창고의 페이지별 배치 판정 함수를 재사용한다.
func build_remote_storage_contents(storage_items, inventory_item):
	if typeof(storage_items) != TYPE_ARRAY:
		return null

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return null

	var item_id = str(inventory_item.get("id", ""))
	var item_data = get_item_data_by_id(item_id)
	var item_size = get_inventory_item_grid_size(inventory_item)
	var remaining = int(inventory_item.get("count", 1))

	if item_data.is_empty() or remaining <= 0:
		return null

	if item_size.x <= 0 or item_size.y <= 0:
		return null

	if item_size.x > arrange_left_cols or item_size.y > arrange_left_rows:
		return null

	var is_stackable = bool(item_data.get("stackable", false))
	var max_stack = max(int(item_data.get("max_stack", 1)), 1)

	if not is_stackable and remaining != 1:
		return null

	var result = storage_items.duplicate(true)

	# 기존 스택부터 채운다. 원본 창고가 아니라 복사본만 변경한다.
	if is_stackable:
		for stored_item in result:
			if remaining <= 0:
				break
			if typeof(stored_item) != TYPE_DICTIONARY:
				continue
			if str(stored_item.get("id", "")) != item_id:
				continue

			var stored_count = int(stored_item.get("count", 1))
			if stored_count <= 0 or stored_count >= max_stack:
				continue

			var move_count = min(remaining, max_stack - stored_count)
			stored_item["count"] = stored_count + move_count
			remaining -= move_count

	# 현재 화면의 페이지와 무관하게 창고 전체의 빈 공간을 찾는다.
	var items_by_page = {}
	for stored_item in result:
		if typeof(stored_item) != TYPE_DICTIONARY:
			continue
		var stored_page = get_arrange_item_page(stored_item)
		if not items_by_page.has(stored_page):
			items_by_page[stored_page] = []
		items_by_page[stored_page].append(stored_item)

	# 알버스 창고는 무제한이므로 필요한 경우 새 페이지를 사용한다.
	var page = 0
	while remaining > 0:
		if not items_by_page.has(page):
			items_by_page[page] = []

		var page_items = items_by_page[page]
		var placed = false
		for slot in range(arrange_left_cols * arrange_left_rows):
			# source를 생략: 이미 해당 페이지의 아이템만 전달했으므로
			# 현재 열려 있는 창고 페이지 제한이나 필터를 적용하지 않는다.
			if not can_place_item_at_arrange_grid(
				page_items, slot, item_size.x, item_size.y,
				arrange_left_cols, arrange_left_rows
			):
				continue

			var stored_item = inventory_item.duplicate(true)
			stored_item["slot"] = slot
			stored_item["page"] = page

			if is_stackable:
				var move_count = min(remaining, max_stack)
				stored_item["count"] = move_count
				remaining -= move_count
			else:
				remaining -= 1

			page_items.append(stored_item)
			result.append(stored_item)
			placed = true
			break

		if not placed:
			page += 1

	return result
# 일반 가방 우클릭 수납 버튼 함수 (기존 RotateButton 재사용)
func _on_rotate_button_pressed():
	if held_inventory_index >= 0:
		return
	if not has_flag(REMOTE_STORAGE_UNLOCK_FLAG):
		return

	# 정리 화면의 원격 수납은 전용 처리 함수에서 담당한다.
	if not is_inventory_open or is_inventory_arrange_open or is_game_paused:
		return

	if is_dragging_item or pressed_item != null:
		return

	var inventory_item = context_menu_item
	if inventory_item == null or not inventory.has(inventory_item):
		return

	var stored_items = storage_inventories.get(REMOTE_STORAGE_ID, [])
	var new_storage_items = build_remote_storage_contents(stored_items, inventory_item)

	if new_storage_items == null:
		play_one_shot_sfx("res://sounds/fail.mp3")
		push_warning("원격 수납 실패: " + str(inventory_item.get("id", "")))
		return

	# 두 작업 사이에는 await가 없다. 전량 배치 검증 후에만 이동한다.
	# remove_item은 장착 해제, 선택/메뉴 초기화, 체력과 능력치 UI 갱신을 수행한다.
	if not remove_item(inventory_item):
		return

	storage_inventories[REMOTE_STORAGE_ID] = new_storage_items
	play_one_shot_sfx("res://sounds/crow.mp3")
	print("원격 수납: " + str(inventory_item.get("id", "")) + " x" + str(inventory_item.get("count", 1)))
# 장착 더블클릭 상태 초기화 (드래그, 화면 전환, 다른 클릭 시 호출).
func clear_weapon_click_state():
	last_weapon_click_item = null
	last_weapon_click_source = ""
	weapon_double_click_pending = false

# 실제 가방에 들어 있는 장착 가능 무기인지 참조 기준으로 검사한다.
func can_equip_owned_weapon(inventory_item):
	if typeof(inventory_item) != TYPE_DICTIONARY:
		return false
	if int(inventory_item.get("count", 1)) <= 0:
		return false
	if get_item_data_by_id(inventory_item.get("id", "")).get("type", "") != "weapon":
		return false
	for item in inventory:
		if is_same(item, inventory_item):
			return true
	return false

# Godot의 double_click 판정은 press에서 읽고, 실제 장착은 release에서 실행한다.
# 아이콘이 재생성되어도 아이템 Dictionary 참조를 기준으로 첫 클릭을 확인한다.
func begin_weapon_click(inventory_item, source, is_double_click):
	var same_click = (is_double_click and last_weapon_click_source == source
		and is_same(last_weapon_click_item, inventory_item))
	clear_weapon_click_state()
	weapon_double_click_pending = same_click and can_equip_owned_weapon(inventory_item)

func finish_weapon_click(inventory_item, source):
	var should_equip = weapon_double_click_pending
	clear_weapon_click_state()
	if not can_equip_owned_weapon(inventory_item):
		return false
	if should_equip:
		return equip_item(inventory_item)
	last_weapon_click_item = inventory_item
	last_weapon_click_source = source
	return false

# 우클릭 장착과 더블클릭이 동일한 장착/해제 함수를 사용한다.
func equip_item(inventory_item):
	if held_inventory_index >= 0 or held_arrange_item != null:
		return false
	if is_dragging_item or is_arrange_dragging_item:
		return false
	if is_game_paused or battle_scene != null or is_story_playing or bag_upgrade_fade != null:
		return false
	if is_dialogue_showing or is_choosing or is_document_popup_open or is_input_prompt_open:
		return false
	if is_inventory_arrange_open:
		if not inventory_arrange_ui.is_visible_in_tree():
			return false
	elif not is_inventory_open or not inventory_ui.is_visible_in_tree():
		return false
	if not can_equip_owned_weapon(inventory_item):
		return false

	var item_id = inventory_item.get("id", "")
	if is_same(equipped_weapon, inventory_item):
		equipped_weapon = null
		print(get_item_name(item_id) + " 해제")
	else:
		equipped_weapon = inventory_item
		print(get_item_name(item_id) + " 장착")

	if equip_sound != null:
		equip_sound.play()
	update_equipped_weapon_ui()
	clamp_player_hp_to_current_max()
	update_player_status_ui()
	close_context_menu()
	return true
# 아이템 장착 버튼 함수
func _on_equip_button_pressed():
	clear_weapon_click_state()
	if not is_inventory_open or is_inventory_arrange_open:
		return
	equip_item(context_menu_item)
# 장착 무기 UI 갱신 함수
func update_equipped_weapon_ui():
	# 장착 무기 이름과 적용 효과 목록을 먼저 갱신한다.
	show_equipped_weapon_info()

	# 이미 선택한 아이템이 있다면 장착 무기 기본 설명으로
	# 덮어쓰지 않고 현재 선택 아이템 설명을 다시 표시한다.
	if selected_inventory_item == null:
		return

	if not inventory.has(selected_inventory_item):
		selected_inventory_item = null
		return

	show_selected_item_info(
		selected_inventory_item
	)
# 현재 장착 무기 정보 표시 함수
func show_equipped_weapon_info():
	var item_id = "fist"
	var info_inventory_item = null

	if equipped_weapon != null:
		item_id = str(
			equipped_weapon.get(
				"id",
				"fist"
			)
		)

		# 같은 ID의 무기가 여러 개 있을 수 있으므로
		# 실제 장착 중인 인벤토리 Dictionary를 가져온다.
		info_inventory_item = get_equipped_weapon_inventory_item()

		# 참조 복구에 실패했더라도 equipped_weapon 자체가
		# Dictionary라면 그 데이터를 예비로 사용한다.
		if (
			info_inventory_item == null
			and typeof(equipped_weapon) == TYPE_DICTIONARY
		):
			info_inventory_item = equipped_weapon

	else:
		# 맨주먹은 인벤토리 아이템이 아니므로 표시용 데이터를 만든다.
		info_inventory_item = {
			"id": "fist",
			"count": 1
		}

	if get_item_data_by_id(item_id).is_empty():
		selected_item_image.texture = null
		selected_item_image.visible = false

		if selected_item_description is RichTextLabel:
			selected_item_description.clear()
		else:
			selected_item_description.text = ""

		selected_item_description.visible = false
		equipped_weapon_text.text = "무기 없음"
		return

	var effective_stats = get_player_effective_stats()
	var applied_relic_names = effective_stats.get(
		"applied_relic_names",
		[]
	)

	equipped_weapon_text.text = get_item_name(item_id)

	if applied_relic_names.size() > 0:
		equipped_weapon_text.text += "\n\n적용 효과:"

		for relic_name in applied_relic_names:
			equipped_weapon_text.text += (
				"\n- "
				+ str(relic_name)
			)
	else:
		equipped_weapon_text.text += "\n\n적용 효과 없음"

	show_item_info_ui(
		info_inventory_item,
		selected_item_image,
		selected_item_description
	)

	if equipped_weapon_text_scroll != null:
		equipped_weapon_text_scroll.scroll_vertical = 0
# 아이템 사용 함수
func use_item(inventory_item):
	if inventory_item == null or not inventory.has(inventory_item) or rare_item_flash_active:
		return

	var item_id = inventory_item.get("id", "")
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty() or item_data.get("type", "") != "consumable":
		return

	# UI에서 숨겨도 직접 호출에 대비해 한 번 더 검사한다.
	if bool(item_data.get("battle_only", false)):
		return

	var permanent_gain = maxi(0, int(item_data.get("increase_max_hp", 0)))
	var full_heal = bool(item_data.get("heal_full", false))
	var rare_heal_feedback = item_data.get("use_feedback", "") == "heal"

	# 영약은 실제 소모된 뒤 기본 최대 HP를 증가시킨다.
	# 폐 모형 효과(소모품 수량)에 따른 최종 최대 HP도 소모 이후 다시 계산한다.
	if full_heal or permanent_gain > 0:
		if not consume_item_if_needed(inventory_item):
			return
		player_max_hp += permanent_gain
		if full_heal:
			player_hp = get_current_player_max_hp()
		else:
			player_hp += int(item_data.get("heal", 0))
	else:
		# 기존 일반 회복제 동작 유지
		if item_data.has("heal"):
			player_hp = mini(player_hp + int(item_data["heal"]), get_current_player_max_hp())
		consume_item_if_needed(inventory_item)

	if healing_sound != null:
		healing_sound.play()
	clamp_player_hp_to_current_max()
	update_inventory_ui()

	if selected_inventory_item != null and inventory.has(selected_inventory_item):
		show_selected_item_info(selected_inventory_item)
	else:
		clear_selected_item_info()
	update_player_status_ui()
	update_equipped_weapon_ui()
	close_context_menu()

	# 신규 회복 아이템은 기존 초록색 화면 플래시를 인벤토리 위에 재생한다.
	if rare_heal_feedback:
		rare_item_flash_active = true
		setup_story_color_overlay()
		var old_z = story_color_overlay.z_index
		story_color_overlay.z_index = 31
		await run_screen_flash("#66ff99", 0.22, 0.15, 0.08, 0.45, true)
		story_color_overlay.z_index = old_z
		rare_item_flash_active = false
# 아이템 사용 버튼 함수
func _on_use_button_pressed():
	if held_inventory_index >= 0 or context_menu_item == null:
		return

	await use_item(context_menu_item)

# ============================================================
# 저장 함수 모음
# ============================================================

# 저장할 게임 데이터 생성 함수
func get_save_data():
	var equipped_weapon_slot = -1

	if equipped_weapon != null:
		equipped_weapon_slot = int(equipped_weapon["slot"])

	return {
		"system": {
			"difficulty": current_difficulty,
			"is_hardcore": current_difficulty == GameSession.DIFFICULTY_HARDCORE
		},
		"statistics": {
			"play_time_seconds": total_play_time_seconds,
			"defeated_enemy_count": defeated_enemy_count
		},
		"room": {
			"current_room": current_room
		},
		"player": {
			"hp": player_hp,
			"max_hp": player_max_hp,
			"equipped_weapon_slot": equipped_weapon_slot
		},
		"inventory": inventory,
		"flags": flags,

		# 창고별 아이템 목록 저장
		"storage_inventories": storage_inventories,
		
		"shop_states": shop_states,
		"shadow_affinity": shadow_affinity
	}
# 저장 파일 경로 반환 함수
func get_save_path(slot_index):
	
	return "user://save_slot_" + str(slot_index) + ".json"
# 게임 저장 함수
func save_game(slot_index):
	if held_inventory_index >= 0 or held_arrange_item != null:
		return false
	var save_data = get_save_data()
	var json_text = JSON.stringify(save_data, "\t")
	var path = get_save_path(slot_index)

	var file = FileAccess.open(path, FileAccess.WRITE)

	if file == null:
		push_error("저장 파일 열기 실패: " + path)
		return false

	file.store_string(json_text)
	file.close()

	print("게임 저장 완료: " + path)
	return true
# 저장 포인트 실행 함수
func run_save_point():
	save_ui_open_sound.play()

	var choices = [
		{ "text": "예" },
		{ "text": "아니오" }
	]

	var selected_index = await show_choices(choices)

	if selected_index == 0:
		var success = save_game(1)

		if success:
			save_complete_sound.play()
			await show_dialogue("저장 완료.")
		else:
			await show_dialogue("저장에 실패했다.")
	else:
		save_ui_close_sound.play()	
# 게임 불러오기 함수
func load_game(slot_index):
	if held_arrange_item != null:
		cancel_arrange_exchange()
		return false
	var path = get_save_path(slot_index)

	if not FileAccess.file_exists(path):
		push_error("저장 파일이 없음: " + path)
		return false

	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("저장 파일 열기 실패: " + path)
		return false

	var json_text = file.get_as_text()
	file.close()

	var json = JSON.new()
	var error = json.parse(json_text)

	if error != OK:
		push_error("저장 파일 파싱 실패: " + json.get_error_message())
		return false

	var save_data = json.data
	if held_inventory_index >= 0:
		cancel_inventory_exchange()

	var system_data = save_data.get("system", {})
	var statistics_data = save_data.get("statistics", {})
	var room_data = save_data.get("room", {})
	var player_data = save_data.get("player", {})
	
	# 이전 버전 세이브 파일에는 statistics 데이터가 없을 수 있으므로
	# Dictionary가 아니면 빈 데이터로 안전하게 처리한다.
	if typeof(statistics_data) != TYPE_DICTIONARY:
		statistics_data = {}

	# 저장된 난이도가 있으면 복구한다.
	# 예전 세이브 파일처럼 system 데이터가 없으면 일반 난이도로 처리한다.
	current_difficulty = system_data.get("difficulty", GameSession.DIFFICULTY_NORMAL)
	GameSession.difficulty = current_difficulty

	# 저장된 게임 진행 통계를 복구한다.
	# 이전 세이브 파일에는 해당 데이터가 없으므로 기본값 0을 사용한다.
	total_play_time_seconds = float(
		statistics_data.get("play_time_seconds", 0.0)
	)

	defeated_enemy_count = int(
		statistics_data.get("defeated_enemy_count", 0)
	)

	print("불러온 플레이 시간(초): " + str(total_play_time_seconds))
	print("불러온 적 처치 수: " + str(defeated_enemy_count))

	current_room = room_data.get("current_room", "hallway_1")

	player_hp = player_data.get("hp", 100)
	player_max_hp = player_data.get("max_hp", 100)

	inventory = save_data.get("inventory", [])
	flags = save_data.get("flags", {})

	# 이전 버전 세이브 파일의 내부 중복 방지 플래그는 더 이상 사용하지 않는다.
	# 불러올 때 제거하면 다음 저장부터 해당 키가 자동으로 사라진다.
	if typeof(flags) != TYPE_DICTIONARY:
		flags = {}
	else:
		for flag_id in flags.keys():
			if str(flag_id).begins_with("room_enter_story_done_"):
				flags.erase(flag_id)

	set_shadow_affinity(save_data.get("shadow_affinity", 0))

	# 불러오기 시 현재 방의 임시 실행 기록도 초기화한다.
	room_enter_story_checked.clear()

	# 이전 세이브 파일에는 창고 데이터가 없을 수 있으므로
	# 없으면 빈 Dictionary로 안전하게 처리한다.
	storage_inventories = save_data.get("storage_inventories", {})

	if typeof(storage_inventories) != TYPE_DICTIONARY:
		storage_inventories = {}

	current_storage_id = ""
	current_storage_max_pages = -1
	
	# 상점 세이브 없는 경우 처리 과정
	shop_states = save_data.get("shop_states", {})

	if typeof(shop_states) != TYPE_DICTIONARY:
		shop_states = {}

	current_shop_id = ""

	# 저장된 가방 업그레이드 상태 복원
	apply_bag_upgrade_state()

	restore_equipped_weapon(player_data.get("equipped_weapon_slot", -1))

	update_room()
	update_inventory_ui()
	update_equipped_weapon_ui()
	update_player_status_ui()
	
	await effect(false, false, true, "")

	print("게임 불러오기 완료: " + path)
	return true	
# 저장된 장착 무기 복구 함수
func restore_equipped_weapon(saved_slot):
	equipped_weapon = null

	if saved_slot == -1:
		return

	for inventory_item in inventory:
		if inventory_item.has("slot") and int(inventory_item["slot"]) == int(saved_slot):
			equipped_weapon = inventory_item
			return
# JSON 이벤트에서 바로 저장하는 함수
func run_event_save_to_slot(event):
	var slot_index = int(event.get("slot", 1))

	var success_text = str(event.get("success_text", "저장 완료."))
	var fail_text = str(event.get("fail_text", "저장에 실패했다."))

	var success_sound_path = str(event.get("success_sound", ""))
	var fail_sound_path = str(event.get("fail_sound", ""))

	var sound_volume_db = float(event.get("sound_volume_db", 0.0))
	var wait_sound = bool(event.get("wait_sound", false))

	var success = save_game(slot_index)

	if success:
		if success_sound_path != "":
			await play_story_sound(
				success_sound_path,
				sound_volume_db,
				wait_sound
			)
		elif save_complete_sound != null:
			save_complete_sound.play()

		if success_text != "":
			await show_dialogue(success_text)

	else:
		if fail_sound_path != "":
			await play_story_sound(
				fail_sound_path,
				sound_volume_db,
				wait_sound
			)

		if fail_text != "":
			await show_dialogue(fail_text)

# ============================================================
# 랜덤 인카운터 함수 모음
# ============================================================

# 방 데이터에서 random_encounter 데이터 가져오기 함수
func get_random_encounter_data_from_room(room, show_error = false):
	if room.is_empty():
		return {}

	if not room.has("random_encounter"):
		return {}

	var random_encounter_data = room["random_encounter"]

	if typeof(random_encounter_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("random_encounter 데이터가 Dictionary가 아님: " + str(current_room))
		return {}

	return random_encounter_data
# 랜덤 인카운터 발생 확률 가져오기 함수
func get_random_encounter_chance(encounter_data):
	if encounter_data.is_empty():
		return 0.0

	var chance = float(encounter_data.get("chance", 0.0))
	if not has_item("white_mask"):
		return chance
	var grail = ""
	if current_room.begins_with("school_") or current_room.begins_with("classroom_"):
		grail = "02"
	elif current_room.begins_with("swimming_pool_"):
		grail = "03"
	elif current_room.begins_with("dark_forest_"):
		grail = "04"
	if grail != "" and has_flag("grail_filled_unknown_hall_" + grail + "_done"):
		return chance * 0.1
	return chance
# 랜덤 인카운터 적 테이블 ID 가져오기 함수
func get_random_encounter_enemy_table_id(encounter_data):
	if encounter_data.is_empty():
		return ""

	return str(encounter_data.get("enemy_table", encounter_data.get("table", "")))
# 랜덤 인카운터 이벤트 테이블 ID 가져오기 함수
func get_random_encounter_event_table_id(encounter_data, enemy_table_id):
	if encounter_data.is_empty():
		return ""

	return str(encounter_data.get("event_table", enemy_table_id))
# 랜덤 인카운터에서 실제 선택된 적과 확률 정보를 콘솔에 출력
func print_random_encounter_info(encounter_data, enemy_table_id, enemy_id):
	if not OS.is_debug_build():
		return

	if not DEBUG_PRINT_RANDOM_ENCOUNTER_INFO:
		return

	var enemy_data = get_enemy_data_by_id(enemy_id, false)
	var enemy_name = str(enemy_data.get("name", enemy_id))

	var encounter_table = get_encounter_table_by_id(enemy_table_id, false)
	var candidates = get_available_encounter_candidates(encounter_table)

	var total_weight = 0
	var selected_enemy_weight = 0

	for candidate in candidates:
		var weight = get_encounter_weight(candidate)
		var candidate_enemy_id = str(candidate.get("enemy", ""))

		total_weight += weight

		# 같은 적이 테이블에 여러 번 있어도 가중치를 합산한다.
		if candidate_enemy_id == enemy_id:
			selected_enemy_weight += weight

	var room_encounter_chance = get_random_encounter_chance(encounter_data)

	var enemy_table_chance = 0.0
	var final_chance = 0.0

	if total_weight > 0:
		enemy_table_chance = (
			float(selected_enemy_weight) / float(total_weight)
		) * 100.0

		final_chance = (
			room_encounter_chance * enemy_table_chance
		) / 100.0

	print("")
	print("========== 랜덤 인카운터 발생 ==========")
	print("현재 방: ", current_room)
	print("선택된 적: ", enemy_name, " (", enemy_id, ")")
	print("방 인카운터 발생 확률: %.2f%%" % room_encounter_chance)
	print(
		"적 테이블 내 확률: %.2f%% (%d / %d)"
		% [
			enemy_table_chance,
			selected_enemy_weight,
			total_weight
		]
	)
	print("이번 이동 기준 최종 조우 확률: %.2f%%" % final_chance)
	print("======================================")
# 현재 방 랜덤 인카운터 확인 함수
func check_random_encounter():
	var room = get_current_room_data(false)

	if room.is_empty():
		return false

	var encounter_data = get_random_encounter_data_from_room(room)

	if encounter_data.is_empty():
		return false

	var chance = get_random_encounter_chance(encounter_data)

	if chance <= 0.0:
		return false

	if randf() * 100.0 > chance:
		return false

	var enemy_table_id = get_random_encounter_enemy_table_id(encounter_data)

	if enemy_table_id == "":
		return false

	var event_table_id = get_random_encounter_event_table_id(
		encounter_data,
		enemy_table_id
	)

	var enemy_id = pick_random_encounter_enemy(enemy_table_id)

	if enemy_id == "":
		return false

	# 선택지가 나오기 전에 이미 어떤 적이 뽑혔는지 콘솔에 출력한다.
	# 도주를 선택해 전투에 들어가지 않아도 확인 가능하다.
	print_random_encounter_info(
		encounter_data,
		enemy_table_id,
		enemy_id
	)

	start_random_encounter_effect()

	var start_text = get_random_encounter_start_text(event_table_id)

	if start_text != "":
		await show_dialogue(start_text)

	var choices = make_random_encounter_choices(event_table_id)

	if choices.size() == 0:
		await stop_random_encounter_effect()
		start_battle(enemy_id)
		return true

	var selected_index = await show_choices(choices)

	if selected_index < 0 or selected_index >= choices.size():
		await stop_random_encounter_effect()
		start_battle(enemy_id)
		return true

	var selected_choice = choices[selected_index]

	var encounter_result = await run_random_encounter_choice(selected_choice, enemy_id)

	await stop_random_encounter_effect()

	if encounter_result.get("result", "battle") == "escape":
		# 도주 후 여유 시간 부여
		set_random_encounter_cooldown(
			RANDOM_ENCOUNTER_COOLDOWN_STEPS
		)
		return false

	start_battle(
		encounter_result.get("enemy_id", enemy_id),
		encounter_result.get("first_turn", "")
	)

	return true
# 인카운터 데이터가 기본적으로 유효한지 확인하는 함수
func is_valid_encounter_data(encounter):
	if encounter == null:
		return false

	if typeof(encounter) != TYPE_DICTIONARY:
		return false

	var enemy_id = encounter.get("enemy", "")

	if enemy_id == "":
		return false

	var enemy_data = get_enemy_data_by_id(enemy_id, false)

	if enemy_data.is_empty():
		return false

	return true
# 인카운터 조건용 flag 목록 가져오기
# 문자열 1개와 배열 둘 다 지원한다.
func get_encounter_condition_flags(encounter, key_name):
	var result = []

	if encounter == null:
		return result

	if typeof(encounter) != TYPE_DICTIONARY:
		return result

	if not encounter.has(key_name):
		return result

	var value = encounter[key_name]

	if typeof(value) == TYPE_STRING:
		var flag_id = str(value).strip_edges()

		if flag_id != "":
			result.append(flag_id)

	elif typeof(value) == TYPE_ARRAY:
		for flag_value in value:
			var flag_id = str(flag_value).strip_edges()

			if flag_id != "":
				result.append(flag_id)

	return result
# 인카운터 후보가 현재 플래그 조건에 맞는지 확인하는 함수
func can_use_encounter_candidate(encounter):
	if not is_valid_encounter_data(encounter):
		return false

	var enemy_id = str(encounter.get("enemy", ""))
	var enemy_data = get_enemy_data_by_id(enemy_id, false)

	if enemy_data.is_empty():
		return false

	# required_flag는 전부 가지고 있어야 한다.
	# 예:
	# "required_flag": "flag_a"
	# "required_flag": ["flag_a", "flag_b"]
	for flag_id in get_encounter_condition_flags(encounter, "required_flag"):
		if not has_flag(flag_id):
			return false

	# missing_flag는 전부 없어야 한다.
	# 예:
	# "missing_flag": "flag_a"
	# "missing_flag": ["flag_a", "flag_b"]
	for flag_id in get_encounter_condition_flags(encounter, "missing_flag"):
		if has_flag(flag_id):
			return false

	# 다른 시스템 이름과 맞추고 싶을 때를 위한 예비 지원
	# "required_flag_missing"도 missing_flag처럼 처리한다.
	for flag_id in get_encounter_condition_flags(encounter, "required_flag_missing"):
		if has_flag(flag_id):
			return false

	var skip_flag = str(enemy_data.get("skip_if_flag", ""))

	if skip_flag != "" and has_flag(skip_flag):
		return false

	return true
# 인카운터 테이블에서 현재 사용 가능한 후보 목록 생성 함수
func get_available_encounter_candidates(encounter_table):
	var candidates = []

	if typeof(encounter_table) != TYPE_ARRAY:
		return candidates

	for encounter in encounter_table:
		if can_use_encounter_candidate(encounter):
			candidates.append(encounter)

	return candidates
# 인카운터 후보의 가중치 가져오기 함수
func get_encounter_weight(encounter):
	if encounter == null:
		return 0

	if typeof(encounter) != TYPE_DICTIONARY:
		return 0

	var weight = int(encounter.get("weight", 1))

	if weight < 0:
		weight = 0

	return weight
# 후보 목록에서 weight 기준으로 인카운터 하나 선택하는 함수
func pick_weighted_encounter(candidates):
	if typeof(candidates) != TYPE_ARRAY:
		return {}

	if candidates.size() == 0:
		return {}

	var total_weight = 0

	for encounter in candidates:
		total_weight += get_encounter_weight(encounter)

	if total_weight <= 0:
		return {}

	var roll = randi_range(1, total_weight)
	var current_weight = 0

	for encounter in candidates:
		current_weight += get_encounter_weight(encounter)

		if roll <= current_weight:
			return encounter

	return {}
# 랜덤 인카운터 테이블에서 적 하나 선택하는 함수
func pick_random_encounter_enemy(table_id):
	var encounter_table = get_encounter_table_by_id(table_id)

	if encounter_table.is_empty():
		return ""

	var candidates = get_available_encounter_candidates(encounter_table)

	if candidates.size() == 0:
		return ""

	var selected_encounter = pick_weighted_encounter(candidates)

	if selected_encounter.is_empty():
		return ""

	return str(selected_encounter.get("enemy", ""))
# encounter event_table_id 기준으로 인카운터 이벤트 데이터 가져오기 함수
func get_encounter_event_data_by_id(event_table_id, show_error = true):
	if event_table_id == "":
		if show_error:
			push_error("인카운터 이벤트 테이블 ID가 비어있음")
		return {}

	if not encounter_events.has(event_table_id):
		if show_error:
			push_error("존재하지 않는 인카운터 이벤트 테이블: " + str(event_table_id))
		return {}

	var event_data = encounter_events[event_table_id]

	if typeof(event_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("인카운터 이벤트 데이터가 Dictionary가 아님: " + str(event_table_id))
		return {}

	return event_data
# 인카운터 발생 텍스트 가져오기 함수
func get_random_encounter_start_text(event_table_id):
	var event_data = get_encounter_event_data_by_id(event_table_id)

	if event_data.is_empty():
		return ""

	var start_texts = event_data.get("start_texts", [])

	if typeof(start_texts) != TYPE_ARRAY:
		return ""

	if start_texts.size() == 0:
		return ""

	return str(start_texts.pick_random())
# 인카운터 선택지 풀 가져오기 함수
func get_random_encounter_choice_pool(choice_pools, pool_id):
	if typeof(choice_pools) != TYPE_DICTIONARY:
		return []

	var pool = choice_pools.get(pool_id, [])

	if typeof(pool) != TYPE_ARRAY:
		return []

	return pool
# 인카운터 선택지 중복 확인용 키 생성 함수
func get_random_encounter_choice_unique_key(choice):
	if choice == null or typeof(choice) != TYPE_DICTIONARY:
		return ""

	return (
		str(choice.get("text", ""))
		+ "|"
		+ str(choice.get("result", "battle"))
		+ "|"
		+ str(choice.get("first_turn", ""))
	)
# 제외 목록을 적용해 선택지 풀에서 하나 뽑는 함수
func pick_random_encounter_choice_from_pool(pool, excluded_keys = []):
	var candidates = []

	if typeof(pool) != TYPE_ARRAY:
		return {}

	for choice in pool:
		if choice == null or typeof(choice) != TYPE_DICTIONARY:
			continue

		var choice_key = get_random_encounter_choice_unique_key(choice)

		if choice_key == "":
			continue

		if excluded_keys.has(choice_key):
			continue

		candidates.append(choice)

	if candidates.size() == 0:
		return {}

	return candidates.pick_random().duplicate(true)
# 도주가 나오지 않았을 때 사용할 추가 비도주 선택지 후보 생성
func make_random_encounter_non_escape_candidates(choice_pools, excluded_keys):
	var candidates = []

	# no_escape 풀은 선택 사항이다.
	# 없으면 player_first/enemy_first의 아직 뽑히지 않은 대사를 사용한다.
	for pool_id in ["no_escape", "player_first", "enemy_first"]:
		var pool = get_random_encounter_choice_pool(
			choice_pools,
			pool_id
		)

		for choice in pool:
			if choice == null or typeof(choice) != TYPE_DICTIONARY:
				continue

			var choice_key = get_random_encounter_choice_unique_key(choice)

			if choice_key == "" or excluded_keys.has(choice_key):
				continue

			candidates.append(choice)

	return candidates
# 인카운터 이벤트별 도주 선택지 등장 확률 가져오기
func get_random_encounter_escape_choice_chance(event_data):
	return clamp(
		float(event_data.get(
			"escape_choice_chance",
			RANDOM_ENCOUNTER_ESCAPE_CHOICE_CHANCE
		)),
		0.0,
		100.0
	)
# 인카운터 선택지 생성 함수
func make_random_encounter_choices(event_table_id):
	var result_choices = []
	var selected_keys = []
	var event_data = get_encounter_event_data_by_id(event_table_id)

	if event_data.is_empty():
		return result_choices

	var choice_pools = event_data.get("choice_pools", {})

	if typeof(choice_pools) != TYPE_DICTIONARY:
		return result_choices

	# 선공/후공 선택지는 항상 하나씩 먼저 확보한다.
	for pool_id in ["player_first", "enemy_first"]:
		var picked_choice = pick_random_encounter_choice_from_pool(
			get_random_encounter_choice_pool(choice_pools, pool_id),
			selected_keys
		)

		if picked_choice.is_empty():
			continue

		result_choices.append(picked_choice)
		selected_keys.append(
			get_random_encounter_choice_unique_key(picked_choice)
		)

	var third_choice = {}
	var escape_chance = get_random_encounter_escape_choice_chance(
		event_data
	)

	# 확률에 성공했을 때만 세 번째 칸에 도주 선택지를 넣는다.
	if randf() * 100.0 < escape_chance:
		third_choice = pick_random_encounter_choice_from_pool(
			get_random_encounter_choice_pool(choice_pools, "escape"),
			selected_keys
		)
	else:
		var non_escape_candidates = make_random_encounter_non_escape_candidates(
			choice_pools,
			selected_keys
		)

		if non_escape_candidates.size() > 0:
			third_choice = non_escape_candidates.pick_random().duplicate(true)

	# 비도주 대사가 부족한 오래된 데이터에서는 선택지 수가 2개로
	# 줄지 않도록 마지막 안전장치로 escape 풀을 사용한다.
	if third_choice.is_empty():
		third_choice = pick_random_encounter_choice_from_pool(
			get_random_encounter_choice_pool(choice_pools, "escape"),
			selected_keys
		)

	if not third_choice.is_empty():
		result_choices.append(third_choice)

	result_choices.shuffle()
	return result_choices
# 랜덤 인카운터 선택지 결과 텍스트 가져오기 함수
func get_random_encounter_choice_result_text(choice):
	if choice == null:
		return ""

	if typeof(choice) != TYPE_DICTIONARY:
		return ""

	return str(choice.get("result_text", ""))
# 랜덤 인카운터 선택지 결과 타입 가져오기 함수
func get_random_encounter_choice_result(choice):
	if choice == null:
		return "battle"

	if typeof(choice) != TYPE_DICTIONARY:
		return "battle"

	var result = str(choice.get("result", "battle"))

	if result == "":
		return "battle"

	return result
# 랜덤 인카운터 선택지 선공 정보 가져오기 함수
func get_random_encounter_choice_first_turn(choice):
	if choice == null:
		return ""

	if typeof(choice) != TYPE_DICTIONARY:
		return ""

	var first_turn = str(choice.get("first_turn", ""))

	if first_turn != "player" and first_turn != "enemy":
		return ""

	return first_turn
# 랜덤 인카운터 선택지 결과 Dictionary 생성 함수
func make_random_encounter_choice_result(choice, enemy_id):
	return {
		"result": get_random_encounter_choice_result(choice),
		"enemy_id": enemy_id,
		"first_turn": get_random_encounter_choice_first_turn(choice)
	}
# 인카운터 선택 결과 실행 함수
func run_random_encounter_choice(choice, enemy_id):
	var result_text = get_random_encounter_choice_result_text(choice)

	if result_text != "":
		await show_dialogue(result_text)

	return make_random_encounter_choice_result(choice, enemy_id)
# 랜덤 인카운터 오버레이 트윈 정리 함수
func kill_random_encounter_overlay_tween():
	if encounter_overlay_tween != null and encounter_overlay_tween.is_valid():
		encounter_overlay_tween.kill()

	encounter_overlay_tween = null
# 랜덤 인카운터 오버레이 초기화 함수
func reset_random_encounter_overlay():
	if encounter_danger_overlay == null:
		return

	encounter_danger_overlay.color = Color(1, 0, 0, 0)
	encounter_danger_overlay.visible = false
# 랜덤 인카운터 심장박동 사운드 시작 함수
func play_random_encounter_heartbeat():
	if encounter_heartbeat_sound == null:
		return

	encounter_heartbeat_sound.stop()
	encounter_heartbeat_sound.play()
# 랜덤 인카운터 심장박동 사운드 종료 함수
func stop_random_encounter_heartbeat():
	if encounter_heartbeat_sound == null:
		return

	encounter_heartbeat_sound.stop()
# 랜덤 인카운터 공통 연출 시작 함수
func start_random_encounter_effect():
	kill_random_encounter_overlay_tween()

	if encounter_danger_overlay != null:
		encounter_danger_overlay.visible = true
		encounter_danger_overlay.color = Color(1, 0, 0, 0)

		encounter_overlay_tween = create_tween()
		encounter_overlay_tween.tween_property(
			encounter_danger_overlay,
			"color:a",
			0.35,
			3.0
		)

	play_random_encounter_heartbeat()
# 랜덤 인카운터 공통 연출 종료 함수
func stop_random_encounter_effect():
	kill_random_encounter_overlay_tween()

	if encounter_danger_overlay != null:
		encounter_overlay_tween = create_tween()
		encounter_overlay_tween.tween_property(
			encounter_danger_overlay,
			"color:a",
			0.0,
			0.4
		)

		await encounter_overlay_tween.finished

		encounter_danger_overlay.color = Color(1, 0, 0, 0)
		encounter_danger_overlay.visible = false

	encounter_overlay_tween = null
	stop_random_encounter_heartbeat()
# 랜덤 인카운터 encounter table_id 기준으로 인카운터 테이블 가져오기 함수
func get_encounter_table_by_id(table_id, show_error = true):
	if table_id == "":
		if show_error:
			push_error("인카운터 테이블 ID가 비어있음")
		return []

	if not encounters.has(table_id):
		if show_error:
			push_error("존재하지 않는 인카운터 테이블: " + str(table_id))
		return []

	var encounter_table = encounters[table_id]

	if typeof(encounter_table) != TYPE_ARRAY:
		if show_error:
			push_error("인카운터 테이블 데이터가 Array가 아님: " + str(table_id))
		return []

	return encounter_table
