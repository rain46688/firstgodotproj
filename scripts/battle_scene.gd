extends Control

# 시그널 모음
signal battle_finished(result_data)

# 추후 용동가 애매하거나 사용하지 않는 변수 정리 필요

# onready 변수 모음
@onready var enemy_sprite = $EnemySprite
@onready var weapon_sprite = $WeaponSprite
@onready var battle_text = $CenterPanel/BattleText
@onready var player_hp_text = $LeftPanel/PlayerHpText
@onready var attack_button = $RightPanel/AttackButton
@onready var observe_button = $RightPanel/ObserveButton
@onready var item_button = $RightPanel/ItemButton
@onready var end_turn_button = $RightPanel/EndTurnButton
@onready var run_button = $RightPanel/RunButton
@onready var player_portrait = $LeftPanel/PlayerPortrait
@onready var slash_effect = $EffectContainer/SlashEffect
@onready var hit_effect = $EffectContainer/HitEffect
@onready var parry_effect = $EffectContainer/ParryEffect
@onready var attack_guide = $CenterPanel/AttackGuide
@onready var hitbox_debug_container = $HitboxDebugContainer
@onready var player_attack_hitbox_debug = $HitboxDebugContainer/PlayerAttackHitboxDebug
@onready var enemy_projectile_container = $EnemyProjectileContainer
@onready var defense_weapon_hitbox_debug = $HitboxDebugContainer/DefenseWeaponHitboxDebug
@onready var enemy_projectile_hitbox_debug = $HitboxDebugContainer/EnemyProjectileHitboxDebug
@onready var parry_hitbox_debug = $HitboxDebugContainer/ParryHitboxDebug
@onready var battle_bgm = $BattleBgm
@onready var parry_sound = $ParrySound
@onready var block_sound = $BlockSound
@onready var hit_normal_sound = $HitNormalSound
@onready var hit_red_sound = $HitRedSound
@onready var slash_sound = $SlashSound
@onready var impact_sound = $ImpactSound
@onready var impact_sound_02 = $ImpactSound_02
@onready var shot_sound = $ShotSound
@onready var click_sound = $ClickSound
@onready var healing_sound = $HealingSound
@onready var fade_rect = $FadeRect
@onready var enemy_background = $EnemyBackground
@onready var effect_container = $EffectContainer
@onready var background = $Background
@onready var black_background = $BlackBackground
@onready var enemy_encounter_sound = $EnemyEncounterSound
@onready var status_popup_panel = $StatusPopupPanel
@onready var status_popup_text = $StatusPopupPanel/StatusPopupText
@onready var result_sound = $ResultSound
@onready var player_hit_flash = $LeftPanel/PlayerHitFlash
@onready var status_effect_flash = $LeftPanel/StatusEffectFlash
@onready var status_effect_sound = $StatusEffectSound
@onready var center_panel = $CenterPanel
@onready var ui_warp_sound = $UiWarpSound
@onready var electric_sound = $ElectricSound

@onready var fire_sound = $FireSound
@onready var fire_sound_02 = $FireSound_02
@onready var explosion_sound = $Explosion_Sound
@onready var splat_sound = $Splat_Sound
@onready var laser_sound = $Laser_Sound
# 발사체 사운드 추가 후에는 반드시 발사체 사운드 재생 함수에 넣어줘야된다!

# 일반 변수 모음
var player_hp = 0
var player_max_hp = 0
# 전투 종료까지 유지되는 소모품 버프 (상태이상과는 완전히 별개)
var active_consumable_buffs = {}
var permanent_max_hp_gain = 0
var revival_notice_pending = false
var enemy_id = ""
var enemy_data = {}
var is_player_turn = true
var battle_ended = false
var enemy_hp = 0
var enemy_max_hp = 0
var items = {}
var equipped_weapon = null
var is_observing = false
var inventory = []
var duplicate_item_gain_checker: Callable = Callable()
var is_item_selecting = false
var battle_consumables = []
var item_index = 0
var waiting_enemy_attack = false

# 적 패턴 경고문이 표시된 뒤,
# 이전 Space 입력이 완전히 해제됐는지 확인한다.
var enemy_attack_confirm_ready = false

# 플레이어 행동 메뉴가 열린 직후,
# 조우 문구나 직전 결과를 넘긴 Space가 공격 확정으로 이어지지 않게 한다.
var player_action_confirm_ready = false

var current_enemy_pattern = {}
var slash_frames = []
var parry_frames = []
var hit_frames = []
var weapon_base_position = Vector2.ZERO
var weapon_move_time = 0.0
var weapon_swing_enabled = false
var is_attack_mode = false
var bonus_shot_ready = false
var weapon_angle_offset = 0.0
var active_attack_projectile = null
var active_attack_direction = Vector2.ZERO
var player_attack_hit = false
var last_hitbox_data = {}
var projectiles = {}
var current_projectile_data = {}
var is_defense_mode = false
var defense_area_rect = Rect2(350, 700, 1220, 360)
var parry_input_buffer_time = 0.0
var parry_count = 0

# 현재 화면에서 움직이고 있는 적 탄막 개수
# 병렬 패턴이 모든 탄막 처리를 끝냈는지 정확히 확인할 때 사용
var active_enemy_projectile_count = 0

var action_buttons = []
var action_button_base_texts = []
var action_button_index = 0
var pierce_basicd_hitbox_ids = []
var enemy_parts = {}
var enemy_part_sprites = {}
var enemy_part_hp = {}
var enemy_hp_label = null
var enemy_hp_label_position = Vector2(722, 607)
var enemy_hp_label_size = Vector2(520, 80)
var destroyed_parts = []
# 기존 destroyed_parts는 비활성/제거도 포함한다. 신규 조건은 실제 피해 파괴만 기록한다.
var damage_destroyed_parts = {}
var activated_enemy_parts = {}
# 실제 파괴 시 이벤트를 예약하고 현재 피해 묶음 종료 후 순서대로 처리한다.
var pending_enemy_part_destroy_events = []
# 파츠 파괴/시작 효과로 예약한 본체 패턴을 다음 적 행동에서 FIFO 처리한다.
var pending_forced_enemy_pattern_ids = []
var enemy_parts_destroy_event_use_counts = {}
var enemy_visual_base_position = Vector2.ZERO
var enemy_part_base_positions = {}
var enemy_shake_tween = null
var enemies = {}
var forced_enemy_pattern = {}
var default_battle_bgm_stream = null
var observe_targets = []
var observe_index = 0
var debug_hp_labels = []
var default_battle_bgm_volume_db = 0.0
var bgm_volume_tween = null
var battle_bgm_should_loop = true
var default_enemy_encounter_stream = null
var default_enemy_encounter_volume_db = 0.0
var player_status_effects = {}
var player_portrait_paths = {}

# 같은 상태 초상화를 탄막 피격마다 다시 할당하지 않기 위한 현재 키
var current_player_portrait_key = ""

var battle_result_messages = []
var battle_result_index = 0
var player_hit_flash_tween = null
var status_effect_flash_tween = null
var battle_item_scroll_start = 0
var player_effective_stats = {}
const BATTLE_ITEM_VISIBLE_COUNT = 4

# 게임오버 중복 실행 방지 변수
var game_over_started = false

# 입력 비동기 처리 중복 방지 변수
var is_processing_battle_input = false

# 디버그 모드
var debug_mode = false

# F7 적 본체 hitbox rect 제작 디버그
# rect 값은 화면 좌표가 아니라 hitbox_base_size 기준 원본 이미지 좌표로 출력된다.
var enemy_hitbox_rect_debug_enabled = false
var enemy_hitbox_rect_debug_dragging = false
var enemy_hitbox_rect_debug_start_pos = Vector2.ZERO
var enemy_hitbox_rect_debug_preview = null

# 적 탄막별 디버그 박스 목록
var enemy_projectile_debug_boxes = {}

# 적 턴 플레이어 피해 결과 누적 변수
var enemy_turn_total_damage = 0
var enemy_turn_applied_status_effects = []

# 방어 모드 좌우 워프 관련 변수
var last_left_press_time = -999.0
var last_right_press_time = -999.0
var side_warp_double_tap_time = 0.25
var side_warp_margin = 8.0
# false로 할시 양쪽 무기 워프 차단됨
var side_warp_enabled = true
# 추후 확장 양쪽 골라서 무기 워프 차단
# var side_warp_left_blocked = false
# var side_warp_right_blocked = false

# 첫 턴 결정 변수
var encounter_first_turn = ""

# 메인에서 넘겨받은 플래그
var flags = {}

# 기존 적 포지션 저장 변수
var enemy_sprite_default_size = Vector2.ZERO
var enemy_sprite_default_position = Vector2.ZERO

# 전투 난이도 조절 기능 변수
# easy, normal, hard, nightmare
var battle_difficulty = "normal"

# 패링 판정 처리 부분
# parry_input_buffer_time
# parry_height

# 플레이어 턴이 몇 번 시작됐는지 세는 변수
# 특정 적이 일정 턴 후 도망가는 기능에 사용
var player_turn_count = 0

# 전투 화면 마우스 자동 숨김
var mouse_idle_time = 0.0
var is_battle_mouse_hidden = false

# 마우스를 사용하지 않았을 때 숨기기까지의 시간
const BATTLE_MOUSE_HIDE_DELAY = 5.0

# 직전에 사용한 적 패턴 식별값
var last_enemy_pattern_key = ""

# 현재 페이즈에서 적이 실제 행동한 턴 수
# 첫 번째 적 행동은 1턴으로 계산한다.
var enemy_phase_turn_count = 0

# 페이즈 전환 전의 비동기 공격 흐름이 새 페이즈를 건드리지 않도록 구분한다.
var enemy_phase_revision = 0
var enemy_phase_changing = false

# 현재 페이즈의 패턴별 사용 횟수
var enemy_pattern_use_counts = {}

# 본체/파츠별 직접 공격 피해 반사 상태
var enemy_damage_reflect_states = {}
# 본체 전용. 같은 효과를 다시 받으면 배율과 종료 턴을 갱신한다.
var enemy_body_damage_multiplier = 1.0
var enemy_body_damage_until_turn = -1
var enemy_counter_damage_until_turn = -1

# 현재 플레이어 턴 종료 시 되돌려 줄 반사 피해
var pending_reflected_damage = 0
var pending_reflection_trigger_effect = {}

# 적 턴 라이프 드레인 결과 누적값
var enemy_turn_total_heal = 0
var enemy_turn_life_drain_sound_played = false

# 전투 중 사용하는 텍스처 캐시
#
# key   : 이미지 경로
# value : Texture2D
var battle_texture_cache = {}

# ------------------------------------------------------------
# 적 탄막 최적화 캐시
# ------------------------------------------------------------

# projectile_id별 계산 완료 런타임 데이터
#
# 같은 종류 탄막을 발사할 때마다
# speed / life_time / frame_time / frames를 다시 만들지 않는다.
var enemy_projectile_runtime_cache = {}

# 사용하지 않고 대기 중인 적 탄막 TextureRect
var enemy_projectile_pool = []

# 지금까지 만들어 놓은 적 탄막 노드 총 개수
var enemy_projectile_pool_total_count = 0

# 현재 전투에서 사용할 계산 완료 무기 데이터 캐시
var cached_current_weapon_data = {}
var cached_current_weapon_id = ""

var battle_popup_font = null

# ------------------------------------------------------------
# 방어 무기 히트박스 프레임 캐시
# ------------------------------------------------------------

var cached_weapon_defense_rect_frame = -1
var cached_weapon_defense_rect = Rect2()

var cached_parry_hit_rect_frame = -1
var cached_parry_hit_rect = Rect2()

# 상수 변수 모음

# 최소한 이 정도는 전투 시작 때 미리 만들어 둔다.
const ENEMY_PROJECTILE_POOL_MIN_SIZE = 24

# 해당 적의 가장 큰 병렬 패턴보다 여유 있게 추가
const ENEMY_PROJECTILE_POOL_EXTRA_SIZE = 8

# 실수로 지나치게 큰 패턴 때문에
# 전투 시작 시 수백 개가 생성되는 것을 방지
const ENEMY_PROJECTILE_POOL_MAX_PREWARM = 128


# ============================================================
# 게임 시작 관련 함수 모음
# ============================================================

# 전투 화면에서 마우스가 움직였을 때 호출
func reset_battle_mouse_idle():
	mouse_idle_time = 0.0

	if is_battle_mouse_hidden:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		is_battle_mouse_hidden = false
# 전투 화면에서 일정 시간 마우스를 움직이지 않으면 숨김
func update_battle_mouse_idle(delta):
	if is_battle_mouse_hidden:
		return

	mouse_idle_time += delta

	if mouse_idle_time < BATTLE_MOUSE_HIDE_DELAY:
		return

	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	is_battle_mouse_hidden = true
# 전투 종료 또는 전투 씬 제거 시 마우스 복구
func restore_battle_mouse():
	mouse_idle_time = 0.0

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	is_battle_mouse_hidden = false
# F7 적 본체 hitbox rect 제작 디버그 입력 처리 함수
func _input(event):
	# 마우스가 실제로 움직였다면 즉시 다시 표시
	if event is InputEventMouseMotion:
		if event.relative.length_squared() > 0.0:
			reset_battle_mouse_idle()

	handle_enemy_hitbox_rect_debug_input(event)
# F7 적 본체 hitbox rect 제작 디버그 입력 처리 함수
func handle_enemy_hitbox_rect_debug_input(event):
	if not OS.is_debug_build():
		return

	# Input Map의 debug_click_rect 등록 여부와 무관하게 F7 키를 직접 처리한다.
	if event is InputEventKey:
		if event.pressed and not event.echo and (
			event.keycode == KEY_F7
			or event.physical_keycode == KEY_F7
		):
			toggle_enemy_hitbox_rect_debug()
			get_viewport().set_input_as_handled()
			return

	if not enemy_hitbox_rect_debug_enabled:
		return

	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return

		if event.pressed:
			start_enemy_hitbox_rect_debug_drag(event.position)
			get_viewport().set_input_as_handled()
			return

		if enemy_hitbox_rect_debug_dragging:
			finish_enemy_hitbox_rect_debug_drag(event.position)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion and enemy_hitbox_rect_debug_dragging:
		update_enemy_hitbox_rect_debug_preview(event.position)
		get_viewport().set_input_as_handled()
# F7 적 본체 hitbox rect 제작 디버그 ON/OFF 함수
func toggle_enemy_hitbox_rect_debug():
	enemy_hitbox_rect_debug_enabled = not enemy_hitbox_rect_debug_enabled
	enemy_hitbox_rect_debug_dragging = false

	if enemy_hitbox_rect_debug_preview != null:
		enemy_hitbox_rect_debug_preview.queue_free()
		enemy_hitbox_rect_debug_preview = null

	if enemy_hitbox_rect_debug_enabled:
		var base_size = get_enemy_hitbox_base_size()
		print("적 hitbox rect 디버그 ON: 적 이미지 위에서 좌클릭 드래그하면 hitbox_base_size 기준 rect 값이 출력됩니다. (" + str(int(base_size.x)) + " x " + str(int(base_size.y)) + ")")
	else:
		print("적 hitbox rect 디버그 OFF")
# 드래그 시작 위치가 실제 적 이미지 위인지 확인하는 함수
func is_enemy_hitbox_rect_debug_mouse_on_enemy(viewport_mouse_position):
	if enemy_sprite == null:
		return false

	if enemy_sprite.size.x <= 0 or enemy_sprite.size.y <= 0:
		return false

	var inverse_transform = enemy_sprite.get_global_transform().affine_inverse()
	var enemy_local_mouse_position = inverse_transform * viewport_mouse_position
	var enemy_local_rect = Rect2(Vector2.ZERO, enemy_sprite.size)

	return enemy_local_rect.has_point(enemy_local_mouse_position)
# 화면 마우스 좌표를 hitbox_base_size 기준 원본 이미지 좌표로 변환하는 함수
func get_enemy_hitbox_rect_debug_base_mouse_position(viewport_mouse_position):
	var base_size = get_enemy_hitbox_base_size()
	var inverse_transform = enemy_sprite.get_global_transform().affine_inverse()
	var enemy_local_mouse_position = inverse_transform * viewport_mouse_position
	var display_width = max(enemy_sprite.size.x, 1.0)
	var display_height = max(enemy_sprite.size.y, 1.0)

	return Vector2(
		clamp(enemy_local_mouse_position.x / display_width * base_size.x, 0.0, base_size.x),
		clamp(enemy_local_mouse_position.y / display_height * base_size.y, 0.0, base_size.y)
	)
# 원본 이미지 기준 rect를 현재 전투 화면 표시 크기로 변환하는 함수
func get_enemy_hitbox_rect_debug_display_rect(base_rect):
	var hitbox_scale = get_enemy_hitbox_scale()

	return Rect2(
		base_rect.position.x * hitbox_scale.x,
		base_rect.position.y * hitbox_scale.y,
		base_rect.size.x * hitbox_scale.x,
		base_rect.size.y * hitbox_scale.y
	)
# F7 드래그 미리보기 노드 생성 함수
func ensure_enemy_hitbox_rect_debug_preview():
	if enemy_hitbox_rect_debug_preview != null and is_instance_valid(enemy_hitbox_rect_debug_preview):
		return

	enemy_hitbox_rect_debug_preview = ColorRect.new()
	enemy_hitbox_rect_debug_preview.name = "EnemyHitboxRectDebugPreview"
	enemy_hitbox_rect_debug_preview.color = Color(0.2, 1.0, 0.35, 0.28)
	enemy_hitbox_rect_debug_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# F3 히트박스 디버그 박스보다도 위에 보이도록 절대 z_index를 사용한다.
	enemy_hitbox_rect_debug_preview.z_as_relative = false
	enemy_hitbox_rect_debug_preview.z_index = 1000
	enemy_sprite.add_child(enemy_hitbox_rect_debug_preview)
# F7 드래그 시작 함수
func start_enemy_hitbox_rect_debug_drag(viewport_mouse_position):
	if not is_enemy_hitbox_rect_debug_mouse_on_enemy(viewport_mouse_position):
		print("적 이미지 내부에서 드래그를 시작해주세요.")
		return

	enemy_hitbox_rect_debug_dragging = true
	enemy_hitbox_rect_debug_start_pos = get_enemy_hitbox_rect_debug_base_mouse_position(viewport_mouse_position)
	ensure_enemy_hitbox_rect_debug_preview()

	enemy_hitbox_rect_debug_preview.position = get_enemy_hitbox_rect_debug_display_rect(
		Rect2(enemy_hitbox_rect_debug_start_pos, Vector2.ZERO)
	).position
	enemy_hitbox_rect_debug_preview.size = Vector2.ZERO
	enemy_hitbox_rect_debug_preview.visible = true
# F7 드래그 미리보기 갱신 함수
func update_enemy_hitbox_rect_debug_preview(viewport_mouse_position):
	if enemy_hitbox_rect_debug_preview == null:
		return

	var current_pos = get_enemy_hitbox_rect_debug_base_mouse_position(viewport_mouse_position)
	var base_rect = make_enemy_hitbox_rect_debug_positive_rect(
		enemy_hitbox_rect_debug_start_pos,
		current_pos
	)
	var display_rect = get_enemy_hitbox_rect_debug_display_rect(base_rect)

	enemy_hitbox_rect_debug_preview.position = display_rect.position
	enemy_hitbox_rect_debug_preview.size = display_rect.size
# F7 드래그 종료 및 JSON rect 출력 함수
func finish_enemy_hitbox_rect_debug_drag(viewport_mouse_position):
	enemy_hitbox_rect_debug_dragging = false

	var end_pos = get_enemy_hitbox_rect_debug_base_mouse_position(viewport_mouse_position)
	var base_rect = make_enemy_hitbox_rect_debug_positive_rect(
		enemy_hitbox_rect_debug_start_pos,
		end_pos
	)

	if base_rect.size.x < 1.0 or base_rect.size.y < 1.0:
		print("적 hitbox rect 생성 취소: 최소 1px 이상 드래그해주세요.")
		if enemy_hitbox_rect_debug_preview != null:
			enemy_hitbox_rect_debug_preview.visible = false
		return

	var x = int(round(base_rect.position.x))
	var y = int(round(base_rect.position.y))
	var w = int(round(base_rect.size.x))
	var h = int(round(base_rect.size.y))

	var display_rect = get_enemy_hitbox_rect_debug_display_rect(base_rect)
	if enemy_hitbox_rect_debug_preview != null:
		enemy_hitbox_rect_debug_preview.position = display_rect.position
		enemy_hitbox_rect_debug_preview.size = display_rect.size
		enemy_hitbox_rect_debug_preview.visible = true

	print("")
	print("적 hitbox 복사용 (hitbox_base_size 기준):")
	print("{")
	print("\t\"id\": \"new_hitbox_id\",")
	print("\t\"name\": \"새 부위\",")
	print("\t\"rect\": [")
	print("\t\t" + str(x) + ",")
	print("\t\t" + str(y) + ",")
	print("\t\t" + str(w) + ",")
	print("\t\t" + str(h))
	print("\t]")
	print("},")
# 시작점과 끝점으로 항상 양수 크기의 Rect2 생성 함수
func make_enemy_hitbox_rect_debug_positive_rect(start_pos, end_pos):
	return Rect2(
		min(start_pos.x, end_pos.x),
		min(start_pos.y, end_pos.y),
		abs(end_pos.x - start_pos.x),
		abs(end_pos.y - start_pos.y)
	)
# 디버그 토글 입력 처리 함수
func update_debug_toggle_input():
	if not OS.is_debug_build():
		return

	if Input.is_action_just_pressed("debug_toggle"):
		debug_mode = !debug_mode
		update_hitbox_debug()
# 방어 모드 입력 처리 함수
func update_defense_mode_input(delta):
	update_defense_weapon_movement(delta)
	check_defense_side_warp_input()
	
	# 이번 프레임에 방어 무기의 위치가 변경될 수 있으므로
	# 이전 Rect 캐시를 무효화한다.
	invalidate_defense_rect_frame_cache()

	# 기존 패링 입력 버퍼부터 감소시킨다.
	# Space를 누른 바로 그 프레임에 새 버퍼가 delta만큼
	# 즉시 깎이는 현상을 방지하기 위해 입력 판정보다 먼저 실행한다.
	if parry_input_buffer_time > 0.0:
		parry_input_buffer_time = max(
			parry_input_buffer_time - delta,
			0.0
		)

	# 이번 프레임에 새롭게 Space를 눌렀다면
	# 온전한 0.05초 버퍼를 새로 부여한다.
	if Input.is_action_just_pressed("ui_accept"):
		parry_input_buffer_time = 0.05
# 공격 모드 입력 처리 함수
func update_attack_mode_input(delta):
	var weapon_data = get_current_weapon_data()

	# ---------------------------------------------------------
	# 무기 좌우 스윙 처리
	# ---------------------------------------------------------
	if weapon_swing_enabled:
		weapon_move_time += delta

		var swing_speed = get_attack_swing_speed_with_status(
			weapon_data
		)

		var move_range = weapon_data.get(
			"attack_move_range",
			460
		)

		var offset_x = (
			sin(weapon_move_time * swing_speed)
			* move_range
		)

		weapon_sprite.position = (
			weapon_base_position
			+ Vector2(offset_x, 0)
		)

	# ---------------------------------------------------------
	# 무기 각도 변경 처리
	# ---------------------------------------------------------
	var angle_min = weapon_data.get(
		"attack_angle_min",
		-45
	)

	var angle_max = weapon_data.get(
		"attack_angle_max",
		45
	)

	var angle_step = weapon_data.get(
		"weapon_angle_step",
		5
	)

	var old_angle = weapon_angle_offset

	if (
		Input.is_action_just_pressed("move_left")
		or Input.is_action_just_pressed("ui_left")
	):
		weapon_angle_offset -= angle_step

	if (
		Input.is_action_just_pressed("move_right")
		or Input.is_action_just_pressed("ui_right")
	):
		weapon_angle_offset += angle_step

	# clamp는 한 번만 실행
	weapon_angle_offset = clamp(
		weapon_angle_offset,
		angle_min,
		angle_max
	)

	# ---------------------------------------------------------
	# 실제 각도가 바뀐 경우에만
	# 회전 Transform과 클릭 사운드를 갱신한다.
	#
	# 기존에는 각도를 변경하지 않아도 매 프레임
	# rotation_degrees에 같은 값을 다시 넣고 있었다.
	# ---------------------------------------------------------
	if weapon_angle_offset != old_angle:
		play_click_sound()

		var base_rotation = weapon_data.get(
			"attack_base_rotation",
			0
		)

		weapon_sprite.rotation_degrees = (
			base_rotation
			+ weapon_angle_offset
		)

	# ---------------------------------------------------------
	# 공격 실행
	# ---------------------------------------------------------
	if Input.is_action_just_pressed("ui_accept"):
		await execute_player_attack()
# 전투 입력 비동기 처리 시작 가능 여부 확인 함수
func can_start_battle_input_process():
	if is_processing_battle_input:
		return false

	return true
# 전투 입력 비동기 처리 잠금 함수
func lock_battle_input_process():
	is_processing_battle_input = true
# 전투 입력 비동기 처리 잠금 해제 함수
func unlock_battle_input_process():
	is_processing_battle_input = false
	update_action_button_focus()
# 우선 처리 입력 모드 갱신 함수
func update_priority_battle_input(delta):
	if is_observing:
		await update_observe_mode_input()
		return true

	if is_item_selecting:
		await update_battle_item_select_input()
		return true

	if waiting_enemy_attack:
		await update_enemy_attack_wait_input()
		return true

	if is_defense_mode:
		update_defense_mode_input(delta)
		return true

	if is_attack_mode:
		await update_attack_mode_input(delta)
		return true

	return false
# 일반 플레이어 턴 입력 처리 함수
func update_normal_player_turn_input():
	if can_player_choose_action():
		update_action_button_keyboard_input()
# 프레임 마다 실행 함수
func _process(delta):
	# 전투 화면에서 마우스 자동 숨김 시간 갱신
	update_battle_mouse_idle(delta)

	update_debug_toggle_input()

	var priority_input_handled = await update_priority_battle_input(delta)

	if priority_input_handled:
		return

	update_normal_player_turn_input()
# 전투 씬이 제거될 때 탐색 화면에서 마우스가 계속 숨겨지지 않도록 복구
func _exit_tree():
	restore_battle_mouse()
# 처음에 한번 실행 함수
func _ready():
	battle_popup_font = load(
		"res://fonts/x12y12pxMaruMinyaHangul.ttf"
	)
	restore_battle_mouse()
	attack_button.focus_mode = Control.FOCUS_NONE
	observe_button.focus_mode = Control.FOCUS_NONE
	item_button.focus_mode = Control.FOCUS_NONE
	end_turn_button.focus_mode = Control.FOCUS_NONE
	run_button.focus_mode = Control.FOCUS_NONE
	enemy_sprite_default_size = enemy_sprite.size
	enemy_sprite_default_position = enemy_sprite.position
	
	# bgm
	default_battle_bgm_stream = battle_bgm.stream
	default_battle_bgm_volume_db = battle_bgm.volume_db

	default_enemy_encounter_stream = enemy_encounter_sound.stream
	default_enemy_encounter_volume_db = enemy_encounter_sound.volume_db
	player_portrait.gui_input.connect(_on_player_portrait_gui_input)
	
	# visible 처리
	status_popup_panel.visible = false
	enemy_projectile_hitbox_debug.visible = false

	if not battle_bgm.finished.is_connected(_on_battle_bgm_finished):
		battle_bgm.finished.connect(_on_battle_bgm_finished)
		
	# 화면 레이어 z_index 정리
	background.z_index = 2
	black_background.z_index = 0
	enemy_background.z_index = 1
	
	$LeftPanel.z_index = 2
	$CenterPanel.z_index = 2
	$RightPanel.z_index = 2

	enemy_sprite.z_index = 10
	# 파츠는 20
	
	# 중앙 공격 가이드보다 무기가 위에 보이도록 분리
	attack_guide.z_index = 25
	weapon_sprite.z_index = 35
	weapon_sprite.z_as_relative = false

	enemy_projectile_container.z_index = 40
	effect_container.z_index = 50

	slash_effect.z_index = 40
	hit_effect.z_index = 50
	parry_effect.z_index = 50
	
	player_hit_flash.color = Color(1, 0, 0, 0)
	player_hit_flash.visible = true
	player_hit_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_hit_flash.z_index = 100
	
	status_effect_flash.color = Color(0, 0, 0, 0)
	status_effect_flash.visible = true
	status_effect_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_effect_flash.z_index = 101

	hitbox_debug_container.z_index = 900
	hitbox_debug_container.z_index = 999
	fade_rect.z_index = 4096
	
	hitbox_debug_container.visible = debug_mode
	player_attack_hitbox_debug.visible = false
	defense_weapon_hitbox_debug.visible = false
	enemy_projectile_hitbox_debug.visible = false
	parry_hitbox_debug.visible = false
	
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.visible = true

	# 무기 별로 기본 위치 포지션을 잡아줌
	weapon_sprite.pivot_offset = weapon_sprite.size / 2
	update_weapon_base_position()
	ensure_battle_item_input_actions()
	
	attack_button.pressed.connect(_on_attack_button_pressed)
	observe_button.pressed.connect(_on_observe_button_pressed)
	item_button.pressed.connect(_on_item_button_pressed)
	end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	run_button.pressed.connect(_on_run_button_pressed)
	
	parry_frames = make_effect_frames("res://imgs/effects/parry/parry_", 9)
	hit_frames = make_effect_frames("res://imgs/effects/hit/hit_", 5)
	
	action_buttons = [
		attack_button,
		observe_button,
		item_button,
		end_turn_button,
		run_button
	]

	action_button_base_texts = [
		attack_button.text,
		observe_button.text,
		item_button.text,
		end_turn_button.text,
		run_button.text
	]

	update_action_button_focus()
# 전투 시작 시 상태 변수 초기화 함수 - 전투 상태 초기화 함수
func reset_battle_runtime_state():
	active_consumable_buffs.clear()
	permanent_max_hp_gain = 0
	revival_notice_pending = false
	clear_current_weapon_data_cache()
	clear_enemy_projectile_runtime_cache()

	active_enemy_projectile_count = 0
	parry_input_buffer_time = 0.0
	
	battle_ended = false
	is_player_turn = false
	is_attack_mode = false
	is_defense_mode = false
	is_observing = false
	is_item_selecting = false
	waiting_enemy_attack = false
	enemy_attack_confirm_ready = false
	player_action_confirm_ready = false
	is_processing_battle_input = false
	game_over_started = false
	current_player_portrait_key = ""
	# 전투마다 플레이어 턴 카운트 초기화
	player_turn_count = 0
	enemy_phase_revision = 0
	enemy_phase_changing = false

	# 적 특수 패턴 런타임 상태 초기화
	reset_enemy_special_pattern_runtime_state()
# 전투 시작 시 플레이어 UI 초기화 함수
func setup_battle_player_ui():
	player_status_effects.clear()

	update_weapon_sprite_texture()
	weapon_sprite.visible = false

	update_player_hp_ui()
	update_player_portrait_by_status()
# 이미지 경로 기준으로 Texture 리소스 가져오기 함수
func load_texture_by_path(texture_path, error_context = ""):
	if texture_path == "":
		return null

	if not ResourceLoader.exists(texture_path):
		push_error("이미지 리소스가 없음: " + str(texture_path) + " / " + str(error_context))
		return null

	var texture = load(texture_path)

	if texture == null:
		push_error("이미지 로드 실패: " + str(texture_path) + " / " + str(error_context))
		return null

	return texture
# 전투 텍스처 캐시에서 이미지 가져오기 함수
#
# 같은 경로의 이미지는 처음 한 번만 load하고,
# 이후에는 Dictionary에 저장된 Texture2D를 재사용한다.
func get_cached_battle_texture(
	texture_path,
	error_context = ""
):
	var path_text = str(texture_path).strip_edges()

	if path_text == "":
		return null

	# 이미 로드한 이미지면 바로 반환
	if battle_texture_cache.has(path_text):
		return battle_texture_cache[path_text]

	if not ResourceLoader.exists(path_text):
		push_error(
			"전투 이미지 리소스가 없음: "
			+ path_text
			+ " / "
			+ str(error_context)
		)
		return null

	var texture = load(path_text)

	if texture == null:
		push_error(
			"전투 이미지 로드 실패: "
			+ path_text
			+ " / "
			+ str(error_context)
		)
		return null

	# 처음 로드한 이미지를 캐시에 보관
	battle_texture_cache[path_text] = texture

	return texture
# 지정한 프레임 경로 목록을 전투 텍스처 캐시에 미리 등록
func preload_battle_frame_paths(
	frame_paths,
	error_context = ""
):
	if typeof(frame_paths) != TYPE_ARRAY:
		return

	for frame_path in frame_paths:
		get_cached_battle_texture(
			frame_path,
			error_context
		)
# projectile 데이터 하나의 애니메이션 프레임 미리 로드
func preload_projectile_data_textures(
	projectile_id,
	projectile_data
):
	if projectile_data == null:
		return

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return

	var frame_paths = get_projectile_frames_from_data(
		projectile_data
	)

	preload_battle_frame_paths(
		frame_paths,
		"projectile preload / " + str(projectile_id)
	)
# 지정한 projectile_id들의 텍스처만 미리 로드
func preload_battle_projectile_textures(
	projectile_ids
):
	if typeof(projectile_ids) != TYPE_ARRAY:
		return

	for projectile_id in projectile_ids:
		var projectile_data = get_projectile_data_by_id(
			projectile_id,
			false
		)

		if projectile_data.is_empty():
			push_warning(
				"preload할 투사체 데이터 없음: "
				+ str(projectile_id)
			)
			continue

		preload_projectile_data_textures(
			projectile_id,
			projectile_data
		)
# 공통 전투 이펙트 텍스처 미리 로드
func preload_common_battle_effect_textures():
	# 피격 이펙트
	preload_battle_frame_paths(
		hit_frames,
		"hit effect preload"
	)

	# 패링 이펙트
	preload_battle_frame_paths(
		parry_frames,
		"parry effect preload"
	)
# 현재 장착 무기의 공격 투사체 미리 로드
func preload_current_player_attack_projectile_texture():
	var projectile_id = (
		get_current_attack_projectile_id()
	)

	var projectile_data = (
		get_projectile_data_by_id(
			projectile_id,
			false
		)
	)

	if projectile_data.is_empty():
		push_warning(
			"플레이어 공격 투사체 데이터 없음: "
			+ projectile_id
		)
		return

	preload_projectile_data_textures(
		projectile_id,
		projectile_data
	)
# 플레이어 상태 초상화 텍스처 미리 로드 함수
func preload_player_portrait_textures():
	for portrait_key in player_portrait_paths.keys():
		var portrait_path = str(player_portrait_paths[portrait_key])

		if portrait_path == "":
			continue

		get_cached_battle_texture(
			portrait_path,
			"player portrait preload / " + str(portrait_key)
		)
# 현재 적 이미지 경로 가져오기 함수
func get_current_enemy_image_path():
	if enemy_data.is_empty():
		return ""

	return str(enemy_data.get("image", ""))
# 현재 적 전투 배경 경로 가져오기 함수
func get_current_enemy_battle_background_path():
	if enemy_data.is_empty():
		return ""

	return str(enemy_data.get("battle_background", ""))
# 현재 적 전투 배경 투명도 가져오기 함수
func get_current_enemy_battle_background_alpha():
	if enemy_data.is_empty():
		return 0.3

	return float(enemy_data.get("battle_background_alpha", 0.3))
# 전투 시작 시 적 이미지/파츠 초기화 함수
func setup_battle_enemy_visual():
	enemy_sprite.modulate.a = 1.0

	var enemy_image_path = get_current_enemy_image_path()

	if enemy_image_path == "":
		enemy_sprite.texture = null
		push_error("적 이미지 경로가 비어있음: " + str(enemy_id))
		return

	var enemy_texture = load_texture_by_path(
		enemy_image_path,
		"enemy image / " + str(enemy_id)
	)

	if enemy_texture == null:
		enemy_sprite.texture = null
		return

	enemy_sprite.texture = enemy_texture
	apply_enemy_visual_settings()
	setup_enemy_parts()
# 전투 시작 시 적 배경 초기화 함수
func setup_battle_enemy_background():
	var background_path = get_current_enemy_battle_background_path()

	if background_path == "":
		enemy_background.texture = null
		enemy_background.visible = false
		return

	var background_texture = load_texture_by_path(
		background_path,
		"battle background / " + str(enemy_id)
	)

	if background_texture == null:
		enemy_background.texture = null
		enemy_background.visible = false
		return

	enemy_background.texture = background_texture
	enemy_background.visible = true

	var bg_alpha = get_current_enemy_battle_background_alpha()
	enemy_background.modulate = Color(1, 1, 1, bg_alpha)
# 전투 시작 시 적 UI와 디버그 표시 초기화 함수
func setup_battle_enemy_ui():
	update_enemy_hp_ui()
	update_hitbox_debug()
# 현재 적 이름 가져오기 함수
func get_current_enemy_name():
	if enemy_data.is_empty():
		return "무언가"

	return str(enemy_data.get("name", "무언가"))
# 현재 적 조우 텍스트 가져오기 함수
func get_current_enemy_encounter_text():
	if enemy_data.is_empty():
		return "무언가가 나타났다..."

	return str(enemy_data.get(
		"encounter_text",
		get_current_enemy_name() + "가 나타났다..."
	))
# 전투 시작 조우 텍스트 표시 함수
func show_battle_encounter_text():
	await show_current_enemy_encounter_text()
# 전투 시작 BGM / 조우 사운드 / 조우 텍스트 실행 함수
func play_battle_start_presentation():
	await update_battle_bgm()
	play_enemy_encounter_sound()

	await show_battle_encounter_text()
# 전투 첫 턴 시작 함수
func start_initial_battle_turn():
	if encounter_first_turn == "enemy":
		start_enemy_turn()
	else:
		start_player_turn()
# 전투 화면 설정 함수
func setup_battle(data):
	# 전투 씬의 BGM/SFX에도 현재 설정값 적용
	apply_battle_audio_settings()

	if not is_valid_battle_setup_data(data):
		push_error("전투 시작 데이터가 올바르지 않음")
		return
		
	# 전투 시작 시 상태 변수 초기화 함수
	reset_battle_runtime_state()

	# --------------------------------------------------------
	# 전투에서 참조할 전체 데이터
	# --------------------------------------------------------
	
	items = get_setup_dictionary(data, "items")
	projectiles = get_setup_dictionary(data, "projectiles")
	enemies = get_setup_dictionary(data, "enemies")
	
	# --------------------------------------------------------
	# 현재 적 데이터
	# --------------------------------------------------------

	# 현재 전투 적 데이터
	enemy_id = get_setup_string(data, "enemy_id", "")
	enemy_data = get_setup_enemy_data(data)

	if enemy_id == "":
		push_error("전투 enemy_id가 비어있음")
		return

	if enemy_data.is_empty():
		push_error("전투 enemy_data가 비어있음: " + str(enemy_id))
		return
	
	# --------------------------------------------------------
	# 이번 전투에서 실제 사용하는 적 탄막만 선별
	# --------------------------------------------------------

	var required_enemy_projectile_ids = (
		get_required_enemy_projectile_ids()
	)

	print(
		"적 탄막 preload 대상: "
		+ str(
			required_enemy_projectile_ids.size()
		)
		+ " / 전체 "
		+ str(projectiles.size())
	)

	# 실제 사용하는 적 탄막 Texture만 준비
	preload_battle_projectile_textures(
		required_enemy_projectile_ids
	)
	
	# hit / parry 등 공통 효과
	preload_common_battle_effect_textures()

	# 실제 사용하는 적 탄막의 런타임 데이터만 준비
	preload_enemy_projectile_runtime_data(
		required_enemy_projectile_ids
	)
	
	# 현재 적 패턴 기준으로 필요한
	# TextureRect 풀을 미리 만든다.
	prewarm_enemy_projectile_pool()
	
	# --------------------------------------------------------
	# 이하 기존 코드 계속
	# --------------------------------------------------------


	# main.gd에서 넘겨받은 현재 난이도
	battle_difficulty = get_setup_string(data, "battle_difficulty", GameSession.DIFFICULTY_NORMAL)

	# 난이도 배율이 적용된 적 체력 설정
	enemy_max_hp = get_adjusted_enemy_max_hp(enemy_data)
	enemy_hp = enemy_max_hp

	print("전투 난이도: " + str(battle_difficulty))
	print("적 체력 적용: " + str(enemy_hp) + " / " + str(enemy_max_hp))

	# 성물/주물 적용 능력치
	player_effective_stats = get_setup_dictionary(data, "player_effective_stats")

	clear_current_weapon_data_cache()

	# 플레이어 체력
	player_hp = get_setup_int(data, "player_hp", 100)
	player_max_hp = int(player_effective_stats.get(
		"max_hp",
		get_setup_int(data, "player_max_hp", 100)
	))

	if player_max_hp < 1:
		player_max_hp = 1

	if player_hp < 1:
		player_hp = 1

	if player_hp > player_max_hp:
		player_hp = player_max_hp

	# 인벤토리는 main.gd와 연결되어야 하므로 duplicate하지 않음
	inventory = get_setup_array(data, "inventory")
	duplicate_item_gain_checker = data.get("duplicate_item_gain_checker", Callable())
	equipped_weapon = get_setup_equipped_weapon(data)

	# 현재 장착 무기의 공격 투사체도
	# 첫 공격 때 끊기지 않도록 미리 준비한다.
	preload_current_player_attack_projectile_texture()

	# 메인에서 넘겨받은 플래그
	flags = get_setup_dictionary(data, "flags")
	encounter_first_turn = get_setup_string(data, "first_turn", "")

	# 플레이어 초상화
	player_portrait_paths = get_setup_dictionary(data, "player_portraits")

	if data.has("player_portrait"):
		player_portrait_paths["normal"] = data["player_portrait"]

	# 피격 순간에 초상화 리소스를 처음 불러오며 끊기지 않도록
	# 전투 시작 시 모든 상태 초상화를 미리 캐싱한다.
	preload_player_portrait_textures()

	# 플레이어 전투 초기 UI
	setup_battle_player_ui()
	
	# 적 이미지 초기화
	setup_battle_enemy_visual()
		
	# 전투 시작 시 적 배경 초기화
	setup_battle_enemy_background()
		
	# 적 UI/디버그 초기화
	setup_battle_enemy_ui()

	is_player_turn = false
	set_action_buttons_disabled(true)

	await play_battle_start_presentation()

	# 첫 턴 결정
	start_initial_battle_turn()

# ============================================================
# 헬퍼 함수 함수 모음
# ============================================================

# 전투 시작 데이터가 Dictionary인지 확인하는 함수
func is_valid_battle_setup_data(data):
	if data == null:
		return false

	if typeof(data) != TYPE_DICTIONARY:
		return false

	return true
# 전투 시작 데이터에서 Dictionary 값 가져오기 함수
func get_setup_dictionary(data, key):
	if not is_valid_battle_setup_data(data):
		return {}

	var value = data.get(key, {})

	if typeof(value) != TYPE_DICTIONARY:
		return {}

	return value
# 전투 시작 데이터에서 Array 값 가져오기 함수
func get_setup_array(data, key):
	if not is_valid_battle_setup_data(data):
		return []

	var value = data.get(key, [])

	if typeof(value) != TYPE_ARRAY:
		return []

	return value
# 전투 시작 데이터에서 String 값 가져오기 함수
func get_setup_string(data, key, default_value = ""):
	if not is_valid_battle_setup_data(data):
		return default_value

	return str(data.get(key, default_value))
# 전투 시작 데이터에서 int 값 가져오기 함수
func get_setup_int(data, key, default_value = 0):
	if not is_valid_battle_setup_data(data):
		return default_value

	return int(data.get(key, default_value))
# 전투 시작 데이터에서 장착 무기 데이터 가져오기 함수
func get_setup_equipped_weapon(data):
	if not is_valid_battle_setup_data(data):
		return null

	var value = data.get("equipped_weapon", null)

	if value == null:
		return null

	if typeof(value) == TYPE_DICTIONARY:
		return value

	if typeof(value) == TYPE_STRING:
		return value

	return null
# 전투 시작 데이터에서 적 데이터 가져오기 함수
func get_setup_enemy_data(data):
	if not is_valid_battle_setup_data(data):
		return {}

	var setup_enemy_data = data.get("enemy_data", {})

	if typeof(setup_enemy_data) == TYPE_DICTIONARY and not setup_enemy_data.is_empty():
		return setup_enemy_data

	var setup_enemy_id = get_setup_string(data, "enemy_id", "")

	if setup_enemy_id == "":
		return {}

	return get_enemy_data_by_id(setup_enemy_id, true)
# enemy_id 기준으로 전투 씬의 적 데이터 가져오기 함수
func get_enemy_data_by_id(target_enemy_id, show_error = false):
	if target_enemy_id == "":
		if show_error:
			push_error("적 ID가 비어있음")
		return {}

	if not enemies.has(target_enemy_id):
		if show_error:
			push_error("적 데이터가 없음: " + str(target_enemy_id))
		return {}

	var target_enemy_data = enemies[target_enemy_id]

	if typeof(target_enemy_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("적 데이터가 Dictionary가 아님: " + str(target_enemy_id))
		return {}

	return target_enemy_data
# enemy_id 기준으로 적 이름 가져오기 함수
func get_enemy_name_by_id(target_enemy_id):
	var target_enemy_data = get_enemy_data_by_id(target_enemy_id, false)

	if target_enemy_data.is_empty():
		return str(target_enemy_id)

	return str(target_enemy_data.get("name", target_enemy_id))
# 지정한 적 데이터에서 다음 페이즈 enemy_id 가져오기 함수
func get_next_phase_enemy_id_from_data(target_enemy_data):
	if target_enemy_data == null:
		return ""

	if typeof(target_enemy_data) != TYPE_DICTIONARY:
		return ""

	if target_enemy_data.is_empty():
		return ""

	# 현재 enemies.json에서 쓰는 기본 키
	if target_enemy_data.has("next_phase_enemy_id"):
		return str(
			target_enemy_data.get(
				"next_phase_enemy_id",
				""
			)
		)

	# 과거 데이터 호환
	if target_enemy_data.has("next_phase"):
		return str(
			target_enemy_data.get(
				"next_phase",
				""
			)
		)

	return ""
# 현재 적 데이터에서 다음 페이즈 enemy_id 가져오기 함수
func get_next_phase_enemy_id():
	return get_next_phase_enemy_id_from_data(
		enemy_data
	)
# projectile_id 기준으로 투사체 데이터 가져오기 함수
func get_projectile_data_by_id(projectile_id, show_error = false):
	if projectile_id == "":
		if show_error:
			push_error("투사체 ID가 비어있음")
		return {}

	if not projectiles.has(projectile_id):
		if show_error:
			push_error("투사체 데이터가 없음: " + str(projectile_id))
		return {}

	var projectile_data = projectiles[projectile_id]

	if typeof(projectile_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("투사체 데이터가 Dictionary가 아님: " + str(projectile_id))
		return {}

	return projectile_data
# projectile_info에서 투사체 ID 가져오기 함수
func get_projectile_id_from_info(projectile_info):
	if projectile_info == null:
		return "slash_basic"

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return "slash_basic"

	return str(projectile_info.get("projectile", "slash_basic"))
# 패턴 배열에서 사용되는 projectile_id를 수집하는 함수
func collect_projectile_ids_from_patterns(
	patterns,
	result
):
	if typeof(patterns) != TYPE_ARRAY:
		return

	for pattern in patterns:
		if typeof(pattern) != TYPE_DICTIONARY:
			continue

		var projectile_list = pattern.get(
			"projectiles",
			[]
		)

		if typeof(projectile_list) != TYPE_ARRAY:
			continue

		for projectile_info in projectile_list:
			if typeof(projectile_info) != TYPE_DICTIONARY:
				continue

			var projectile_id = (
				get_projectile_id_from_info(
					projectile_info
				)
			)

			if projectile_id == "":
				continue

			# Dictionary를 Set처럼 사용한다.
			result[projectile_id] = true
# 적 하나의 본체 + 파츠 패턴에서 사용하는 탄막 ID 수집
func collect_projectile_ids_from_enemy_data(
	target_enemy_data,
	result
):
	if target_enemy_data == null:
		return

	if typeof(target_enemy_data) != TYPE_DICTIONARY:
		return

	if target_enemy_data.is_empty():
		return

	# 본체 패턴
	collect_projectile_ids_from_patterns(
		target_enemy_data.get(
			"patterns",
			[]
		),
		result
	)

	# 파츠 패턴
	var parts = target_enemy_data.get(
		"parts",
		[]
	)

	if typeof(parts) != TYPE_ARRAY:
		return

	for part in parts:
		if typeof(part) != TYPE_DICTIONARY:
			continue

		collect_projectile_ids_from_patterns(
			part.get(
				"patterns",
				[]
			),
			result
		)
# 현재 전투에서 필요한 모든 적 탄막 ID 가져오기
#
# 현재 적뿐 아니라 next_phase_enemy_id로 연결된
# 다음 페이즈까지 전부 조사한다.
func get_required_enemy_projectile_ids():
	var projectile_id_set = {}
	var visited_enemy_ids = {}

	var target_enemy_id = enemy_id
	var target_enemy_data = enemy_data

	while (
		target_enemy_id != ""
		and not target_enemy_data.is_empty()
	):
		# 잘못된 데이터로 페이즈가 순환되는 상황 방지
		if visited_enemy_ids.has(
			target_enemy_id
		):
			push_warning(
				"적 페이즈 순환 참조 감지: "
				+ target_enemy_id
			)
			break

		visited_enemy_ids[
			target_enemy_id
		] = true

		# 현재 페이즈 탄막 수집
		collect_projectile_ids_from_enemy_data(
			target_enemy_data,
			projectile_id_set
		)

		# 다음 페이즈 확인
		var next_enemy_id = (
			get_next_phase_enemy_id_from_data(
				target_enemy_data
			)
		)

		if next_enemy_id == "":
			break

		var next_enemy_data = (
			get_enemy_data_by_id(
				next_enemy_id,
				false
			)
		)

		if next_enemy_data.is_empty():
			push_warning(
				"다음 페이즈 적 데이터 없음: "
				+ next_enemy_id
			)
			break

		target_enemy_id = next_enemy_id
		target_enemy_data = next_enemy_data

	return projectile_id_set.keys()
# projectile_id 기준으로 투사체 지속 시간 가져오기 함수
func get_projectile_life_time_by_id(projectile_id):
	var projectile_data = get_projectile_data_by_id(projectile_id, false)

	if projectile_data.is_empty():
		return 0.9

	return float(projectile_data.get("life_time", 0.9))
# item_id 기준으로 전투 씬의 아이템 데이터 가져오기 함수
func get_item_data_by_id(item_id, show_error = false):
	if item_id == "":
		if show_error:
			push_error("아이템 ID가 비어있음")
		return {}

	if not items.has(item_id):
		if show_error:
			push_error("아이템 데이터가 없음: " + str(item_id))
		return {}

	var item_data = items[item_id]

	if typeof(item_data) != TYPE_DICTIONARY:
		if show_error:
			push_error("아이템 데이터가 Dictionary가 아님: " + str(item_id))
		return {}

	return item_data
# item_id 기준으로 전투 씬의 아이템 이름 가져오기 함수
func get_item_name_by_id(item_id):
	var item_data = get_item_data_by_id(item_id, false)

	if item_data.is_empty():
		return str(item_id)

	return str(item_data.get("name", item_id))

# ============================================================
# 버튼 클릭 함수 모음
# ============================================================

# 공격 버튼 클릭 함수
func _on_attack_button_pressed():
	player_action_confirm_ready = false

	if not can_player_choose_action():
		return
	
	play_click_sound()
	bonus_shot_ready = player_effective_stats.get("applied_relic_ids", []).has("black_wolf_ring")
	start_attack_mode()
# 관찰 버튼 클릭 함수
func _on_observe_button_pressed():
	player_action_confirm_ready = false

	if not can_player_choose_action():
		return

	play_click_sound()
	start_observe_mode()
# 아이템 버튼 클릭 함수
func _on_item_button_pressed():
	player_action_confirm_ready = false

	if not can_player_choose_action():
		return

	play_click_sound()
	open_battle_item_list()
# 턴종료 버튼 클릭 함수
func _on_end_turn_button_pressed():
	player_action_confirm_ready = false

	if not can_player_choose_action():
		return

	play_click_sound()
	hide_player_action_menu()

	await show_battle_text_for_seconds("턴을 종료했다.", 0.7)

	await finish_player_turn_and_start_enemy_turn()
# 도망 버튼 클릭 함수
func _on_run_button_pressed():
	player_action_confirm_ready = false

	if not can_player_choose_action():
		return

	play_click_sound()
	hide_player_action_menu()

	if can_escape_from_current_enemy():
		await process_battle_escape_success()
	else:
		await process_battle_escape_failed()

# ============================================================
# 기타 함수 모음
# ============================================================

# 적 본체와 모든 파츠를 함께 숨기는 함수
func hide_enemy_visuals():
	# 적 본체 숨김
	if enemy_sprite != null and is_instance_valid(enemy_sprite):
		enemy_sprite.visible = false

	# 적 파츠들도 모두 숨김
	for part_id in enemy_part_sprites.keys():
		var part_sprite = enemy_part_sprites[part_id]

		if part_sprite != null and is_instance_valid(part_sprite):
			part_sprite.visible = false
# 도주 성공 처리 함수
func process_battle_escape_success():
	play_battle_result_sound()

	# 적 본체와 파츠를 모두 숨김
	hide_enemy_visuals()

	await show_battle_text_for_seconds("당신은 도망쳤다.", 4.0)

	finish_battle(make_battle_escape_result())
# 도주 실패 처리 함수
func process_battle_escape_failed():
	play_battle_result_sound()

	await show_battle_text_for_seconds("당신은 도망칠 수 없다...", 3.0)

	await finish_player_turn_and_start_enemy_turn()
# 도주 가능 여부 확인 함수
func can_escape_from_current_enemy():
	return bool(enemy_data.get("can_escape", true))
# 현재 적이 몇 번째 플레이어 턴 이후 도망가는지 가져오는 함수
# 0 이하이면 턴 제한 도망 없음
func get_enemy_escape_after_player_turns():
	if enemy_data.is_empty():
		return 0

	return int(enemy_data.get("escape_after_player_turns", 0))
# 현재 적에게 턴 제한 도망 설정이 있는지 확인하는 함수
func has_enemy_turn_limit_escape():
	return get_enemy_escape_after_player_turns() > 0
# 현재 적이 턴 제한 때문에 도망가야 하는지 확인하는 함수
func should_enemy_escape_by_turn_limit():
	if battle_ended:
		return false

	if not has_enemy_turn_limit_escape():
		return false

	var escape_after_turns = get_enemy_escape_after_player_turns()

	# 예:
	# escape_after_player_turns = 10
	# 1~10번째 플레이어 턴은 행동 가능
	# 11번째 플레이어 턴 시작 시 도망
	return player_turn_count > escape_after_turns
# 적 턴 제한 도망 텍스트 가져오기
func get_enemy_turn_limit_escape_text():
	if enemy_data.is_empty():
		return "적이 도망쳤다."

	return str(
		enemy_data.get(
			"escape_text",
			"적이 도망쳤다."
		)
	)
# 턴 제한으로 적이 도망가는 처리 함수
func process_enemy_escape_by_turn_limit():
	battle_ended = true

	hide_player_action_menu()
	set_action_buttons_disabled(true)
	reset_player_action_modes()
	reset_weapon_action_visual()

	play_battle_result_sound()

	# 적 본체와 파츠를 모두 숨김
	hide_enemy_visuals()

	var escape_text = get_enemy_turn_limit_escape_text()
	await show_battle_text_for_seconds(escape_text, 4.0)

	finish_battle(make_battle_escape_result())
# 플레이어 턴 시작 텍스트 표시 함수
func show_player_turn_start_text():
	set_battle_text(get_player_turn_start_text())
# 플레이어 행동 메뉴 표시 함수
func show_player_action_menu():
	show_player_turn_start_text()

	# 메뉴가 열린 시점에 누르고 있던 Space를 한 번 놓아야
	# 공격/관찰/아이템/턴 종료/도망 중 하나를 새로 확정할 수 있다.
	player_action_confirm_ready = false

	set_action_buttons_disabled(false)
	update_action_button_focus()
# 플레이어 행동 메뉴 숨김 함수
func hide_player_action_menu():
	player_action_confirm_ready = false
	set_action_buttons_disabled(true)
	update_action_button_focus()
# 전투 무기 액션 표시 초기화 함수
func reset_weapon_action_visual():
	weapon_swing_enabled = false
	weapon_sprite.visible = false
	weapon_sprite.rotation_degrees = 0
	attack_guide.visible = false
# 플레이어 액션 모드 초기화 함수
func reset_player_action_modes():
	is_attack_mode = false
	is_defense_mode = false
	is_observing = false
	is_item_selecting = false
# 플레이어 턴 상태 준비 함수
func prepare_player_turn_state():
	is_player_turn = true
	waiting_enemy_attack = false
	action_button_index = 0

	reset_player_action_modes()
	reset_weapon_action_visual()
# 적 공격 대기 시작 함수
func start_enemy_attack_wait():
	waiting_enemy_attack = true

	# 직전에 등장 대사, 턴 종료 등을 넘길 때 사용한 Space가
	# 패턴 경고문까지 바로 넘기지 않도록 잠근다.
	enemy_attack_confirm_ready = false
# 적 공격 대기 종료 함수
func end_enemy_attack_wait():
	waiting_enemy_attack = false
	enemy_attack_confirm_ready = false
# 적 공격 대기 후 공격 실행 함수
func confirm_enemy_attack_wait():
	if not can_start_battle_input_process():
		return

	lock_battle_input_process()

	end_enemy_attack_wait()
	await execute_enemy_attack()

	unlock_battle_input_process()
# 적 공격 대기 입력 처리 함수
func update_enemy_attack_wait_input():
	if not waiting_enemy_attack:
		return

	# 경고문이 표시되기 전에 사용한 Space 입력이
	# 완전히 해제될 때까지 확인 입력을 받지 않는다.
	if not enemy_attack_confirm_ready:
		if not Input.is_action_pressed("ui_accept"):
			enemy_attack_confirm_ready = true

		return

	# Space를 놓은 뒤 다시 눌러야 실제 공격이 시작된다.
	if Input.is_action_just_pressed("ui_accept"):
		await confirm_enemy_attack_wait()
# 적 턴 상태 준비 함수
func prepare_enemy_turn_state():
	is_player_turn = false

	reset_player_action_modes()
	reset_weapon_action_visual()
	start_enemy_attack_wait()
# 플레이어 턴 시작 함수
func start_player_turn():
	print("start_player_turn")

	# 플레이어가 행동할 수 있는 턴이 시작될 때마다 카운트
	player_turn_count += 1

	# 특정 적은 지정 턴을 넘기면 플레이어 행동 전에 도망간다.
	if should_enemy_escape_by_turn_limit():
		await process_enemy_escape_by_turn_limit()
		return

	prepare_player_turn_state()

	set_action_buttons_disabled(true)

	var can_continue = await apply_player_turn_start_relic_effects()

	if not can_continue:
		return

	show_player_action_menu()
# 현재 페이즈 적 행동 턴 수 증가 함수
func advance_enemy_phase_turn_count():
	enemy_phase_turn_count += 1
# 적 턴 시작 함수
func start_enemy_turn():
	print("start_enemy_turn")

	advance_enemy_phase_turn_count()
	prepare_enemy_turn_state()

	set_action_buttons_disabled(true)
	apply_normal_enemy_turn_pattern()
# 버튼 활성/비활성 함수
func set_action_buttons_disabled(disabled):
	attack_button.disabled = disabled
	observe_button.disabled = disabled
	item_button.disabled = disabled
	end_turn_button.disabled = disabled
	run_button.disabled = disabled
	update_action_button_focus()
# 전투 종료 기본 결과 데이터 생성 함수
func make_battle_finish_result(result_type):
	return {
		"result": result_type,
		"enemy_id": enemy_id,
		"player_hp": player_hp,
		"permanent_max_hp_gain": permanent_max_hp_gain,
		"inventory": inventory
	}
# 전투 승리 결과 데이터 생성 함수
func make_battle_win_result(rewards, reward_flags):
	var result_data = make_battle_finish_result("win")

	result_data["rewards"] = rewards
	result_data["reward_flags"] = reward_flags

	return result_data
# 전투 도주 결과 데이터 생성 함수
func make_battle_escape_result():
	return make_battle_finish_result("escaped")
# 전투 게임오버 결과 데이터 생성 함수
func make_battle_game_over_result():
	return make_battle_finish_result("game_over")
# 전투 종료 신호 전달 함수
func finish_battle(result_data):
	emit_signal("battle_finished", result_data)
# 적 처치 텍스트 생성 함수
func make_enemy_defeated_text():
	return enemy_data.get("name", "적") + " 을(를) 쓰러뜨렸다."
# 전투 승리 텍스트 표시 함수
func show_battle_win_text():
	# 전투 종료시 정상 상태로 돌아옴.
	player_portrait.texture = load(player_portrait_paths["normal"])
	set_battle_text_with_accept("전투에서 승리했다.")
	await wait_for_accept_input()
# 전투 결과 사운드 재생 함수
func play_battle_result_sound():
	if result_sound != null:
		result_sound.play()
# 전투 승리 상태 준비 함수
func prepare_battle_win_state():
	pending_forced_enemy_pattern_ids.clear()
	battle_ended = true
	hide_player_action_menu()
	set_action_buttons_disabled(true)
# 적 사망 페이드 연출 함수
func play_enemy_defeat_fade():
	set_battle_text(make_enemy_defeated_text())

	var tween = create_tween()
	tween.tween_property(enemy_sprite, "modulate:a", 0.0, 1.0)

	for part_id in enemy_part_sprites.keys():
		var part_sprite = enemy_part_sprites[part_id]

		if part_sprite != null and is_instance_valid(part_sprite):
			tween.parallel().tween_property(part_sprite, "modulate:a", 0.0, 1.0)

	await tween.finished
# 전투 승리 보상 데이터 생성 함수
func make_battle_win_reward_data():
	var rewards = []
	var reward_enemy_data = get_victory_reward_enemy_data()
	var reward_flags = calculate_enemy_defeat_flags(reward_enemy_data)
	var reward_messages = make_reward_messages(calculate_enemy_drops(reward_enemy_data), rewards)

	return {
		"rewards": rewards,
		"reward_flags": reward_flags,
		"reward_messages": reward_messages
	}
# 전투 보상 메시지 표시 함수
func show_battle_reward_messages(reward_messages):
	if reward_messages.size() <= 0:
		return

	await show_battle_result_messages(reward_messages)
# 전투 승리 종료 처리 함수
func finish_battle_with_win_result(rewards, reward_flags):
	finish_battle(
		make_battle_win_result(
			rewards,
			reward_flags
		)
	)
# 전투 게임오버 종료 처리 함수
func finish_battle_with_game_over_result():
	finish_battle(make_battle_game_over_result())
# 승리 함수
func win_battle():
	prepare_battle_win_state()

	await play_enemy_defeat_fade()
	clear_enemy_parts()

	var reward_data = make_battle_win_reward_data()
	var rewards = reward_data.get("rewards", [])
	var reward_flags = reward_data.get("reward_flags", [])
	var reward_messages = reward_data.get("reward_messages", [])

	await stop_battle_bgm(true, 0.8)

	play_battle_result_sound()

	await show_battle_win_text()
	await show_battle_reward_messages(reward_messages)

	finish_battle_with_win_result(rewards, reward_flags)
# 게임오버 텍스트 생성 함수
func make_game_over_text():
	return "YOU DIED"
# 게임오버 텍스트 표시 함수
func show_game_over_text():
	await show_battle_text_for_seconds(make_game_over_text(), 2.0)
# 게임오버 상태 준비 함수
func prepare_game_over_state():
	pending_forced_enemy_pattern_ids.clear()
	battle_ended = true
	is_player_turn = false
	waiting_enemy_attack = false

	reset_player_action_modes()
	reset_weapon_action_visual()
	set_action_buttons_disabled(true)
# 게임오버 시작 가능 여부 확인 함수
func can_start_game_over_flow():
	if game_over_started:
		return false

	if battle_ended:
		return false

	if player_hp > 0:
		return false

	return true
# 게임오버 플로우 시작 함수
func start_game_over_flow(delay = 0.0):
	if not can_start_game_over_flow():
		return

	game_over_started = true
	prepare_game_over_state()

	if delay > 0.0:
		await get_tree().create_timer(delay).timeout

	await game_over()
# 게임 오버 함수
func game_over():
	game_over_started = true
	prepare_game_over_state()

	# 이제 전투 씬 안에서 YOU DIED를 오래 보여주지 않고,
	# main.gd에 게임오버 결과를 넘긴 뒤 GameOverScene으로 이동한다.
	#
	# 짧은 딜레이는 피격 연출이 너무 즉시 끊기는 느낌을 줄이기 위한 용도.
	await get_tree().create_timer(0.4).timeout

	finish_battle_with_game_over_result()
# 전투 텍스트 표시 함수
func set_battle_text(text):
	# 여긴 set_battle_text() 함수로 처리하면 안됌 그러면 무하루프에 빠질수가있음!
	battle_text.text = str(text)
# 전투 텍스트 비우기 함수
func clear_battle_text():
	set_battle_text("")
# Space 입력 안내가 붙은 전투 텍스트 표시 함수
func set_battle_text_with_accept(text):
	set_battle_text(str(text) + "\n\n[Space]")
# 일정 시간 동안 전투 텍스트 표시 함수
func show_battle_text_for_seconds(text, seconds = 1.0):
	set_battle_text(text)

	if seconds > 0.0:
		await get_tree().create_timer(seconds).timeout
# Space 입력 대기 함수
func wait_for_accept_input():
	while true:
		await get_tree().process_frame

		if Input.is_action_just_pressed("ui_accept"):
			break
# 모든 이펙트 프레임 생성 함수
func make_effect_frames(base_path, count):
	var frames = []

	for i in range(1, count + 1):
		var number = str(i).pad_zeros(2)
		frames.append(base_path + number + ".png")

	return frames
# 관찰 모드 시작 함수
func start_observe_mode():
	hide_player_action_menu()

	is_observing = true
	observe_targets = make_observe_targets()
	observe_index = 0

	if observe_targets.size() == 0:
		set_battle_text_with_accept("관찰할 수 있는 대상이 없다.")
		return

	show_current_observe_target()
# 관찰 모드 종료 함수
func end_observe_mode():
	is_observing = false
	observe_targets.clear()
	observe_index = 0
# 관찰 모드 입력 처리 함수
func update_observe_mode_input():
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left"):
		move_observe_target(-1)

	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right"):
		move_observe_target(1)

	if Input.is_action_just_pressed("ui_accept"):
		end_observe_mode()
		await finish_player_turn_and_start_enemy_turn()
# 관찰 대상 리스트 생성 함수
func make_observe_targets():
	var targets = []

	targets.append({
		"target_type": "body",
		"id": "body",
		"name": enemy_data.get("name", "적")
	})

	for part_id in enemy_parts.keys():
		if destroyed_parts.has(part_id):
			continue

		var part = enemy_parts[part_id]

		targets.append({
			"target_type": "part",
			"id": part_id,
			"name": part.get("name", part_id)
		})

	return targets
# 관찰 대상 이동 함수
func move_observe_target(direction):
	if observe_targets.size() == 0:
		return

	observe_index += direction

	if observe_index < 0:
		observe_index = observe_targets.size() - 1

	if observe_index >= observe_targets.size():
		observe_index = 0

	play_click_sound()
	show_current_observe_target()
# 관찰 대상 타입 가져오기 함수
func get_observe_target_type(target):
	if target == null:
		return "body"

	if typeof(target) != TYPE_DICTIONARY:
		return "body"

	return str(target.get("target_type", "body"))
# 관찰 대상 ID 가져오기 함수
func get_observe_target_id(target):
	if target == null:
		return ""

	if typeof(target) != TYPE_DICTIONARY:
		return ""

	return str(target.get("id", ""))
# 관찰 대상 이름 가져오기 함수
func get_observe_target_name(target):
	if target == null:
		return "대상"

	if typeof(target) != TYPE_DICTIONARY:
		return "대상"

	return str(target.get("name", "대상"))
# 적 본체 관찰 텍스트 생성 함수
func make_body_observe_text(target_name):
	var text = ""

	text += "[ " + str(target_name) + " ]\n"
	text += str(enemy_data.get("observe_text", "특별한 점은 보이지 않는다.")) + "\n"

	var weakness_text = str(enemy_data.get("weakness_text", ""))

	if weakness_text != "":
		text += weakness_text + "\n"

	text += (
		"\n남은 체력 : "
		+ str(int(enemy_hp))
		+ " / "
		+ str(int(enemy_max_hp))
	)

	var reflect_text = get_enemy_reflect_observe_text(
		"body",
		""
	)

	if reflect_text != "":
		text += "\n" + reflect_text

	if player_turn_count <= enemy_body_damage_until_turn:
		text += "\n본체가 받는 피해 %.2f배 (이번 턴 포함 %d턴)" % [
			enemy_body_damage_multiplier, enemy_body_damage_until_turn - player_turn_count + 1
		]

	# 본체 관찰 화면에 개별 히트박스의 반사 상태도 표시한다.
	for hitbox in get_current_enemy_body_hitboxes():
		if not is_valid_body_hitbox_data(hitbox):
			continue

		var hitbox_id = str(hitbox.get("id", ""))
		if hitbox_id == "":
			continue

		var hitbox_reflect_text = get_enemy_reflect_observe_text("hitbox", hitbox_id)
		if hitbox_reflect_text != "":
			text += "\n" + str(hitbox.get("name", hitbox_id)) + " " + hitbox_reflect_text

	return text
# 적 파츠 관찰 텍스트 생성 함수
func make_part_observe_text(target_id, target_name):
	var part = get_enemy_part_data_by_id(target_id)

	if part.is_empty():
		return "[ " + str(target_name) + " ]\n확인할 수 없는 부위이다."

	var text = ""

	text += "[ " + str(target_name) + " ]\n"
	text += str(part.get("observe_text", "특별한 점은 보이지 않는다.")) + "\n"

	var weakness_text = str(part.get("weakness_text", ""))

	if weakness_text != "":
		text += weakness_text + "\n"

	var hp = int(enemy_part_hp.get(target_id, 0))
	var max_hp = get_enemy_part_max_hp_from_data(part)

	text += (
		"\n남은 체력 : "
		+ str(hp)
		+ " / "
		+ str(max_hp)
	)

	var reflect_text = get_enemy_reflect_observe_text(
		"part",
		target_id
	)

	if reflect_text != "":
		text += "\n" + reflect_text

	return text
# 관찰 조작 안내 텍스트 생성 함수
func make_observe_control_text():
	var text = ""

	if observe_targets.size() > 1:
		text += "\n\n[A/D] 관찰 대상 변경"

	text += "\n[Space] 관찰을 끝낸다."

	return text
# 현재 관찰 대상 텍스트 생성 함수
func make_current_observe_target_text():
	if observe_targets.size() == 0:
		return ""

	var target = observe_targets[observe_index]
	var target_type = get_observe_target_type(target)
	var target_id = get_observe_target_id(target)
	var target_name = get_observe_target_name(target)

	var text = ""

	if target_type == "part":
		text = make_part_observe_text(target_id, target_name)
	else:
		text = make_body_observe_text(target_name)

	text += make_observe_control_text()

	return text
# 관찰 하는 현재 대상 표시 함수
func show_current_observe_target():
	var text = make_current_observe_target_text()

	if text == "":
		return

	set_battle_text(text)
# 화면 암전 처리 함수
func fade_to_black(duration = 0.5):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, duration)
	await tween.finished
# 화면 암전 되돌리기 함수
func fade_from_black(duration = 0.5):
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, duration)
	await tween.finished
# 전투 아이템 선택 모드 시작 함수
func start_battle_item_select_mode():
	hide_player_action_menu()
	is_item_selecting = true
	update_battle_item_list()
# 전투 아이템 선택 모드 종료 함수
func end_battle_item_select_mode():
	is_item_selecting = false
# 전투 아이템 선택 취소 함수
func cancel_battle_item_select_mode():
	end_battle_item_select_mode()
	show_player_action_menu()
# 아이템 목록 열기 함수
func open_battle_item_list():
	battle_consumables.clear()
	item_index = 0
	battle_item_scroll_start = 0

	for inventory_item in inventory:
		if inventory_item == null:
			continue

		if typeof(inventory_item) != TYPE_DICTIONARY:
			continue

		var item_id = inventory_item.get("id", "")
		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty():
			continue

		if item_data.get("type", "") == "consumable":
			battle_consumables.append(inventory_item)

	if battle_consumables.size() == 0:
		set_action_buttons_disabled(true)
		if result_sound != null:
			result_sound.play()
			
		await show_battle_text_for_seconds("사용할 수 있는 아이템이 없다.", 3.0)

		show_player_action_menu()
		return

	start_battle_item_select_mode()
# 전투 아이템 목록 전체 텍스트 생성 함수
func make_battle_item_list_text():
	var text = "사용할 아이템을 선택하세요.\n\n"

	var start_index = get_battle_item_visible_start_index()
	var end_index = get_battle_item_visible_end_index()

	if start_index > 0:
		text += "  ↑\n"

	for i in range(start_index, end_index):
		var line_text = make_battle_item_line_text(battle_consumables[i], i)

		if line_text == "":
			continue

		text += line_text

	if end_index < battle_consumables.size():
		text += "  ↓\n"

	text += "\n[↑↓/WS] 선택 / [Space] 사용 / [ESC] 취소"

	return text
# 전투 아이템 목록 표시 시작 인덱스 가져오기 함수
func get_battle_item_visible_start_index():
	return battle_item_scroll_start
# 전투 아이템 목록 표시 끝 인덱스 가져오기 함수
func get_battle_item_visible_end_index():
	return min(
		battle_consumables.size(),
		battle_item_scroll_start + BATTLE_ITEM_VISIBLE_COUNT
	)
# 전투 아이템 목록 한 줄 텍스트 생성 함수
func make_battle_item_line_text(inventory_item, index):
	if inventory_item == null:
		return ""

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return ""

	var item_id = inventory_item.get("id", "")
	var item_data = get_item_data_by_id(item_id)

	if item_data.is_empty():
		return ""

	var item_name = get_item_name_by_id(item_id)
	var count_text = make_battle_item_count_text(inventory_item)

	if index == item_index:
		return "▶ " + item_name + count_text + "\n"

	return "  " + item_name + count_text + "\n"
# 전투 아이템 수량 텍스트 생성 함수
func make_battle_item_count_text(inventory_item):
	if inventory_item == null:
		return ""

	if typeof(inventory_item) != TYPE_DICTIONARY:
		return ""

	if inventory_item.has("count"):
		return " x" + str(int(inventory_item["count"]))

	return ""
# 아이템 목록 표시 함수
func update_battle_item_list():
	update_battle_item_scroll()
	set_battle_text(make_battle_item_list_text())
# 전투 아이템 사용 결과 표시 함수
func show_battle_item_used_text(item_id):
	await show_battle_text_for_seconds(
		make_battle_item_used_text(item_id),
		1.0
	)
# 전투 아이템 사용 결과 텍스트 생성 함수
func make_battle_item_used_text(item_id):
	var item_name = get_item_name_by_id(item_id)

	return item_name + " 을(를) 사용했다."
# 아이템 사용 함수
# 활성 버프는 중첩 사용하지 않는다. 축복받은 깃털은 발동 후 재사용 가능.
func is_consumable_buff_active(item_data):
	var buff_id = str(item_data.get("battle_buff", ""))
	return buff_id != "" and active_consumable_buffs.has(buff_id)
# 해당 전투의 시작 시점 성물/주물 능력치 스냅샷을 유지한다.
# 영약만 기본 최대 체력을 올리며, 최저 HP 보정과 심장 모형 조건을 재검사한다.
func apply_permanent_max_hp_consumable(amount):
	if amount <= 0:
		return
	permanent_max_hp_gain += amount
	var raw_max_hp = int(player_effective_stats.get("max_hp_unclamped", player_max_hp)) + amount
	player_effective_stats["max_hp_unclamped"] = raw_max_hp
	player_effective_stats["max_hp_base"] = int(player_effective_stats.get("max_hp_base", player_max_hp)) + amount
	player_max_hp = maxi(1, raw_max_hp)
	player_effective_stats["max_hp"] = player_max_hp
	player_effective_stats["cannot_die"] = (
		player_effective_stats.get("applied_relic_ids", []).has("heart_model_fetish")
		and raw_max_hp <= 30
	)
# 버프는 별도 사전에 저장하므로 진정제로 해제되지 않고 초상화도 변경하지 않는다.
func get_consumable_buff_value(buff_id, key, default_value):
	var buff_data = active_consumable_buffs.get(buff_id, {})
	return buff_data.get(key, default_value)
# 기존 전투 회복 사운드와 플래시 노드를 초록색으로 재활용
func play_consumable_heal_feedback():
	if status_effect_flash_tween != null and status_effect_flash_tween.is_valid():
		status_effect_flash_tween.kill()
	if status_effect_flash != null:
		status_effect_flash.color = Color(0.4, 1.0, 0.6, 0.45)
		status_effect_flash_tween = create_tween()
		status_effect_flash_tween.tween_property(status_effect_flash, "color:a", 0.0, 0.65)
	if healing_sound != null:
		healing_sound.play()
# 부활은 사망 판정/게임오버 시작 전에 동기적으로 적용한다.
# 실제 피격 피해량은 회복 전에 별도로 계산해야 라이프 드레인 등이 정상 동작한다.
func try_consumable_revival():
	if player_hp > 0 or not bool(get_consumable_buff_value("revival", "revive_full", false)):
		return false
	active_consumable_buffs.erase("revival")
	player_hp = player_max_hp
	revival_notice_pending = true
	play_consumable_heal_feedback()
	update_player_hp_ui()
	return true
# 대기형/즉시형 소모품 사용 (아이템 사용 자체는 기존과 같이 한 턴 소모)
func use_selected_battle_item():
	if battle_consumables.is_empty() or item_index < 0 or item_index >= battle_consumables.size():
		return
	if not can_start_battle_input_process() or not is_player_turn or not is_item_selecting:
		return

	var inventory_item = battle_consumables[item_index]
	if typeof(inventory_item) != TYPE_DICTIONARY or not inventory.has(inventory_item):
		return
	var item_id = inventory_item.get("id", "")
	var item_data = get_item_data_by_id(item_id)
	if item_data.is_empty():
		return

	lock_battle_input_process()
	end_battle_item_select_mode()
	# 중복 버프는 아이템이나 턴을 소모하지 않는다.
	if is_consumable_buff_active(item_data):
		is_player_turn = false
		await show_battle_text_for_seconds("이미 해당 아이템의 효과가 적용되어 있다.", 1.0)
		is_player_turn = true
		start_battle_item_select_mode()
		unlock_battle_input_process()
		return

	is_player_turn = false
	var buff_id = str(item_data.get("battle_buff", ""))
	if buff_id != "":
		active_consumable_buffs[buff_id] = item_data.duplicate(true)

	# 기존 소모품과 같은 방식으로 공유 인벤토리에서 한 개만 제거
	if inventory_item.has("count"):
		inventory_item["count"] -= 1
		if inventory_item["count"] <= 0:
			inventory.erase(inventory_item)
	else:
		inventory.erase(inventory_item)

	apply_permanent_max_hp_consumable(int(item_data.get("increase_max_hp", 0)))
	if bool(item_data.get("heal_full", false)):
		player_hp = player_max_hp
	elif item_data.has("heal"):
		player_hp = mini(player_hp + int(item_data["heal"]), player_max_hp)
	if bool(item_data.get("clear_all_status_effects", false)):
		clear_player_status_effects()
	elif item_data.has("clear_status_effects"):
		clear_selected_player_status_effects(item_data.get("clear_status_effects", []))

	# 회복/상태 변화의 효과음과 플래시만 재활용 (초상화 변경 없음)
	match str(item_data.get("use_feedback", "")):
		"heal":
			play_consumable_heal_feedback()
		"status":
			play_status_effect_flash()
		_:
			if healing_sound != null:
				healing_sound.play()

	update_player_hp_ui()
	await show_battle_item_used_text(item_id)
	# 모래시계 주물의 즉시 피해/파츠 파괴 처리 재사용
	var all_damage = maxi(0, int(item_data.get("enemy_all_damage", 0)))
	if all_damage > 0:
		var phase_revision = enemy_phase_revision
		apply_turn_start_enemy_damage_effect(all_damage)
		if not await finish_player_turn_special_effects():
			unlock_battle_input_process()
			return
		if not await process_pending_enemy_part_destroy_events():
			unlock_battle_input_process()
			return
		if battle_ended or game_over_started or phase_revision != enemy_phase_revision:
			unlock_battle_input_process()
			return
		if await check_enemy_defeated_after_turn_start_effect():
			unlock_battle_input_process()
			return
		start_enemy_turn()
	else:
		await finish_player_turn_and_start_enemy_turn()
	unlock_battle_input_process()
# 전투 드랍 아이템 계산 함수
func calculate_enemy_drops(reward_enemy_data):
	var rewards = []
	var drops = reward_enemy_data.get("drops", [])

	for drop in drops:
		var item_id = drop.get("item", "")

		if item_id == "":
			continue

		if get_item_data_by_id(item_id, true).is_empty():
			continue
		
		# 한번 획득 가능한 아이템 플래그 검사
		var once_flag = drop.get("once_flag", "")
		if once_flag != "" and flags.has(once_flag) and flags[once_flag] == true:
			continue
		
		var chance = float(drop.get("chance", 100))
		var relic_ids = player_effective_stats.get("applied_relic_ids", [])
		if relic_ids.has("black_claw_blessing") and items[item_id].get("type", "") in ["weapon", "relic"]:
			chance = minf(100.0, chance * 2.0)
		var roll = randf() * 100.0

		if roll > chance:
			continue

		var min_count = int(drop.get("min", 1))
		var max_count = int(drop.get("max", 1))
		if item_id == "unknown_coin" and relic_ids.has("golden_wing_blessing"):
			min_count *= 2
			max_count *= 2
		var count = randi_range(min_count, max_count)

		if count <= 0:
			continue

		var reward = {
			"item": item_id,
			"count": count
		}
		
		if once_flag != "":
			reward["once_flag"] = once_flag

		rewards.append(reward)

	return rewards
# 전투 보상 결과 메시지 생성 함수
func make_reward_messages(rewards, accepted_rewards):
	var messages = []
	var accepted_unique_ids = {}

	for reward in rewards:
		if reward == null:
			continue

		if typeof(reward) != TYPE_DICTIONARY:
			continue

		var item_id = reward.get("item", "")
		var count = int(reward.get("count", 1))
		var item_data = get_item_data_by_id(item_id)

		if item_data.is_empty() or count <= 0:
			continue

		var item_name = get_item_name_by_id(item_id)

		if not bool(item_data.get("stackable", false)):
			# main.gd의 공통 검사 함수를 그대로 사용한다.
			var already_owned = false
			if duplicate_item_gain_checker.is_valid():
				already_owned = bool(duplicate_item_gain_checker.call(item_id))
			else:
				# 전투 씬 단독 테스트용: 최소한 가방은 검사한다.
				for inventory_item in inventory:
					if typeof(inventory_item) == TYPE_DICTIONARY and inventory_item.get("id", "") == item_id:
						already_owned = true
						break

			if already_owned or accepted_unique_ids.has(item_id):
				messages.append(item_name + " 은(는) 더 이상 획득할 수 없습니다.")
				continue

			accepted_unique_ids[item_id] = true
			count = 1

		# 허용된 보상만 main.gd로 전달한다. once_flag 등 기존 데이터는 유지한다.
		var accepted_reward = reward.duplicate(true)
		accepted_reward["count"] = count
		accepted_rewards.append(accepted_reward)
		messages.append(item_name + " " + str(count) + "개를 획득하였습니다.")

	return messages
# 전투 결과 메시지 순차 표시 함수
func show_battle_result_messages(messages):
	for message in messages:
		if result_sound != null:
			result_sound.play()

		set_battle_text_with_accept(message)
		await wait_for_accept_input()
# 전투 아이템 선택용 키 입력 액션 생성 함수
func ensure_battle_item_input_actions():
	ensure_key_action("battle_item_up", KEY_W)
	ensure_key_action("battle_item_down", KEY_S)
# 키보드 액션이 없으면 코드에서 자동 생성하는 함수
func ensure_key_action(action_name, physical_keycode):
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey and event.physical_keycode == physical_keycode:
			return

	var key_event = InputEventKey.new()
	key_event.physical_keycode = physical_keycode
	InputMap.action_add_event(action_name, key_event)
# 전투 아이템 선택 모드 입력 처리 함수
func update_battle_item_select_input():
	if not can_start_battle_input_process():
		return
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("battle_item_down"):
		move_battle_item_selection(1)

	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("battle_item_up"):
		move_battle_item_selection(-1)

	if Input.is_action_just_pressed("ui_accept"):
		await use_selected_battle_item()
		return

	if Input.is_action_just_pressed("esc"):
		cancel_battle_item_select_mode()
# 전투 아이템 선택 이동 함수
func move_battle_item_selection(direction):
	if battle_consumables.size() == 0:
		return

	item_index += direction

	if item_index >= battle_consumables.size():
		item_index = 0

	if item_index < 0:
		item_index = battle_consumables.size() - 1

	update_battle_item_scroll()
	update_battle_item_list()
	play_click_sound()
# 전투 아이템 목록 스크롤 위치 갱신 함수
func update_battle_item_scroll():
	if item_index < battle_item_scroll_start:
		battle_item_scroll_start = item_index

	if item_index >= battle_item_scroll_start + BATTLE_ITEM_VISIBLE_COUNT:
		battle_item_scroll_start = item_index - BATTLE_ITEM_VISIBLE_COUNT + 1

	if battle_item_scroll_start < 0:
		battle_item_scroll_start = 0

# ============================================================
# 음원 함수 모음
# ============================================================

# 전투 BGM 갱신 함수
func update_battle_bgm():
	var bgm_path = enemy_data.get("battle_bgm", "")
	var next_stream = default_battle_bgm_stream

	if bgm_path != "":
		next_stream = load(bgm_path)

	var bgm_volume = enemy_data.get("battle_bgm_volume_db", default_battle_bgm_volume_db)
	var bgm_loop = enemy_data.get("battle_bgm_loop", true)
	var bgm_fade_in = enemy_data.get("battle_bgm_fade_in", true)
	var bgm_fade_time = enemy_data.get("battle_bgm_fade_time", 1.0)

	await play_battle_bgm(
		next_stream,
		bgm_volume,
		bgm_loop,
		bgm_fade_in,
		bgm_fade_time,
		false
	)
# 오디오 스트림 루프 설정 함수
func set_audio_stream_loop(stream, should_loop):
	if stream == null:
		return

	for property in stream.get_property_list():
		var property_name = property.get("name", "")

		if property_name == "loop":
			stream.set("loop", should_loop)
			return

		if property_name == "loop_mode":
			if should_loop:
				stream.set("loop_mode", AudioStreamWAV.LOOP_FORWARD)
			else:
				stream.set("loop_mode", AudioStreamWAV.LOOP_DISABLED)
			return
# BGM 종료시 루프 보정 함수
func _on_battle_bgm_finished():
	if battle_bgm_should_loop and not battle_ended:
		battle_bgm.play()
# 같은 오디오 스트림인지 확인 함수
func is_same_audio_stream(stream_a, stream_b):
	if stream_a == null or stream_b == null:
		return false

	if stream_a == stream_b:
		return true

	if stream_a.resource_path != "" and stream_b.resource_path != "":
		return stream_a.resource_path == stream_b.resource_path

	return false
# BGM 볼륨 페이드 함수
func fade_bgm_volume(target_volume_db, duration):
	if bgm_volume_tween != null and bgm_volume_tween.is_valid():
		bgm_volume_tween.kill()

	# target_volume_db는 전투 BGM의 기본 목표 볼륨이다.
	# 여기에 유저 BGM 설정값을 반영한 값을 실제 fade 목표로 사용한다.
	set_battle_bgm_base_volume(target_volume_db)

	var adjusted_target_volume_db = get_adjusted_bgm_volume_db(target_volume_db)

	bgm_volume_tween = create_tween()
	bgm_volume_tween.tween_property(
		battle_bgm,
		"volume_db",
		adjusted_target_volume_db,
		duration
	)
# BGM 정지 함수
func stop_battle_bgm(fade_out = true, fade_time = 0.8):
	battle_bgm_should_loop = false

	if bgm_volume_tween != null and bgm_volume_tween.is_valid():
		bgm_volume_tween.kill()

	if fade_out and battle_bgm.playing:
		var tween = create_tween()
		tween.tween_property(battle_bgm, "volume_db", -40.0, fade_time)
		await tween.finished

	battle_bgm.stop()

	# 정지 후 기본 전투 BGM 볼륨 상태로 되돌리되,
	# 유저 BGM 설정값은 반영해둔다.
	set_battle_bgm_base_volume(default_battle_bgm_volume_db)
	battle_bgm.volume_db = get_adjusted_bgm_volume_db(default_battle_bgm_volume_db)
# BGM 재생 함수
func play_battle_bgm(
	next_stream,
	target_volume_db = null,
	loop = true,
	fade_in = true,
	fade_time = 1.0,
	restart_if_same = false):
	if next_stream == null:
		return

	# target_volume_db는 전투 BGM의 "기본 볼륨"이다.
	# 실제 재생 볼륨은 GameSession의 BGM 설정값을 더해서 계산한다.
	if target_volume_db == null:
		target_volume_db = default_battle_bgm_volume_db

	target_volume_db = float(target_volume_db)

	set_audio_stream_loop(next_stream, loop)
	battle_bgm_should_loop = loop

	var same_stream = is_same_audio_stream(battle_bgm.stream, next_stream)

	# 같은 BGM이 이미 재생 중이면, 기본 목표 볼륨만 바꾸고
	# 유저 설정이 반영된 볼륨으로 fade한다.
	if same_stream and battle_bgm.playing and not restart_if_same:
		fade_bgm_volume(target_volume_db, 0.2)
		return

	if battle_bgm.playing and not same_stream:
		await stop_battle_bgm(true, min(fade_time, 0.5))

	battle_bgm_should_loop = loop
	battle_bgm.stream = next_stream

	# 이 BGM의 기본 볼륨을 저장한다.
	# 설정 슬라이더는 이 기본 볼륨에 추가로 적용된다.
	set_battle_bgm_base_volume(target_volume_db)

	if fade_in:
		# fade 시작점은 거의 무음으로 둔다.
		battle_bgm.volume_db = -40.0
	else:
		# fade가 없으면 바로 설정 반영된 볼륨으로 재생한다.
		battle_bgm.volume_db = get_adjusted_bgm_volume_db(target_volume_db)

	battle_bgm.play()

	if fade_in:
		# fade 목표값도 유저 설정 반영된 값으로 이동한다.
		fade_bgm_volume(target_volume_db, fade_time)
# 오디오 단발 효과음 재생 함수
func play_one_shot_sound(player, sound_path = "", fallback_stream = null, volume_db = null):
	if player == null:
		return

	var next_stream = fallback_stream

	if sound_path != "":
		next_stream = load(sound_path)

	if next_stream == null:
		return

	player.stop()
	player.stream = next_stream

	# volume_db가 들어오면 이 값을 효과음의 기본 볼륨으로 저장한다.
	# 실제 재생 볼륨은 SFX 설정값을 반영해서 적용한다.
	if volume_db != null:
		player.set_meta("base_volume_db", float(volume_db))
		player.volume_db = float(volume_db)

	# 유저 SFX 설정 적용
	apply_sfx_volume_to_player(player)

	player.play()
# 오디오 적 등장 효과음 재생 함수
func play_enemy_encounter_sound():
	var sound_path = enemy_data.get("encounter_sound", "")
	var volume_db = enemy_data.get("encounter_sound_volume_db", default_enemy_encounter_volume_db)

	play_one_shot_sound(
		enemy_encounter_sound,
		sound_path,
		default_enemy_encounter_stream,
		volume_db
	)
# 같은 효과음이 짧은 시간에 여러 번 나도 서로 끊기지 않게 재생하는 함수
func play_overlap_sound_from_player(source_player):
	if source_player == null:
		return

	if source_player.stream == null:
		return

	var sound = AudioStreamPlayer.new()
	sound.stream = source_player.stream
	sound.pitch_scale = source_player.pitch_scale
	sound.bus = source_player.bus

	# source_player.volume_db는 이미 SFX 설정이 적용된 값일 수 있다.
	# 그래서 그대로 복사한 뒤 apply_sfx_volume_to_player()를 또 호출하면
	# SFX 설정이 두 번 적용될 수 있다.
	var base_volume_db = source_player.volume_db

	if source_player.has_meta("base_volume_db"):
		base_volume_db = float(source_player.get_meta("base_volume_db"))

	sound.volume_db = base_volume_db
	sound.set_meta("base_volume_db", base_volume_db)

	# 임시 효과음에도 현재 SFX 설정 적용
	apply_sfx_volume_to_player(sound)

	add_child(sound)

	sound.finished.connect(Callable(sound, "queue_free"))
	sound.play()

# ============================================================
# 디버그 함수 모음
# ============================================================

# 히트박스 디버그 색상 반환
# 0배: 회색
# 1보다 작음: 노란색
# 1배: 기본색
# 1보다 큼: 빨간색
func get_hitbox_debug_color(hitbox, normal_color):
	var damage_multiplier = get_hitbox_damage_multiplier(hitbox)

	if damage_multiplier <= 0.0:
		return Color(0.45, 0.45, 0.45, 0.28)

	if damage_multiplier < 1.0:
		return Color(1.0, 0.75, 0.15, 0.18)

	if damage_multiplier > 1.0:
		return Color(1, 0, 0, 0.18)

	return normal_color
# 디버그 히트 박스 확인용 함수
func update_hitbox_debug():
	clear_enemy_projectile_debug_boxes()

	for child in hitbox_debug_container.get_children():
		if child == player_attack_hitbox_debug:
			continue
		if child == defense_weapon_hitbox_debug:
			continue
		if child == enemy_projectile_hitbox_debug:
			continue
		if child == parry_hitbox_debug:
			continue

		child.queue_free()

	if not debug_mode:
		hitbox_debug_container.visible = false
		player_attack_hitbox_debug.visible = false
		defense_weapon_hitbox_debug.visible = false
		enemy_projectile_hitbox_debug.visible = false
		parry_hitbox_debug.visible = false
		update_debug_hp_labels()
		return

	hitbox_debug_container.visible = true

	var body_hitboxes = get_current_enemy_body_hitboxes()
	var enemy_rect = enemy_sprite.get_global_rect()

	for hitbox in body_hitboxes:
		if not is_valid_body_hitbox_data(hitbox):
			continue

		var rect_data = get_hitbox_rect_data(hitbox)

		var box = ColorRect.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.color = get_hitbox_debug_color(hitbox, Color(1, 1, 1, 0.12))

		var hitbox_rect = make_scaled_hitbox_rect(enemy_rect, rect_data)
		box.position = hitbox_rect.position
		box.size = hitbox_rect.size

		hitbox_debug_container.add_child(box)
		
	update_part_hitbox_debug(get_enemy_hitbox_base_size(), enemy_rect)
	update_debug_hp_labels()
# 디버그 박스 갱신 함수
func update_defense_hitbox_debug(
	projectile,
	projectile_data
):
	if not debug_mode:
		return

	var weapon_rect = get_weapon_defense_hit_rect()
	var debug_container_global = hitbox_debug_container.get_global_rect().position
	var parry_rect = get_parry_hit_rect()

	defense_weapon_hitbox_debug.visible = true
	defense_weapon_hitbox_debug.position = weapon_rect.position - debug_container_global
	defense_weapon_hitbox_debug.size = weapon_rect.size

	parry_hitbox_debug.visible = true
	parry_hitbox_debug.position = parry_rect.position - debug_container_global
	parry_hitbox_debug.size = parry_rect.size

	# 기존 단일 적 탄막 디버그 노드는 사용하지 않음
	enemy_projectile_hitbox_debug.visible = false

	# 현재 탄막 전용 디버그 박스 갱신
	update_enemy_projectile_debug_box(projectile, projectile_data)
# 디버그 적 파츠 확인 함수
func update_part_hitbox_debug(_base_size, enemy_rect):
	# 변수 scale 경고 떠서 hitbox_scale로 수정
	var hitbox_scale = get_enemy_hitbox_scale()

	for part_id in enemy_parts.keys():
		if destroyed_parts.has(part_id):
			continue

		var hitbox = get_enemy_part_hitbox_by_part_id(part_id)

		if hitbox.is_empty():
			continue

		var rect_data = get_hitbox_rect_data(hitbox)

		if rect_data.size() < 4:
			continue

		var box = ColorRect.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.color = get_hitbox_debug_color(hitbox, Color(0.2, 0.7, 1, 0.18))

		box.position = Vector2(
			enemy_rect.position.x + rect_data[0] * hitbox_scale.x,
			enemy_rect.position.y + rect_data[1] * hitbox_scale.y
		)

		box.size = Vector2(
			rect_data[2] * hitbox_scale.x,
			rect_data[3] * hitbox_scale.y
		)

		hitbox_debug_container.add_child(box)
# 디버그 HP 라벨 제거 함수
func clear_debug_hp_labels():
	for label in debug_hp_labels:
		if label != null and is_instance_valid(label):
			label.queue_free()

	debug_hp_labels.clear()
# 디버그 HP 라벨 갱신 함수
func update_debug_hp_labels():
	clear_debug_hp_labels()

	if not debug_mode:
		return

	create_body_debug_hp_label()

	for part_id in enemy_parts.keys():
		if destroyed_parts.has(part_id):
			continue

		create_part_debug_hp_label(part_id)
# 디버그 파츠 HP 라벨 생성 함수
func create_part_debug_hp_label(part_id):
	var part = get_enemy_part_data_by_id(part_id)

	if part.is_empty():
		return

	var hitbox = get_enemy_part_hitbox_from_data(part)

	if hitbox.is_empty():
		return

	var rect_data = get_hitbox_rect_data(hitbox)

	if rect_data.size() < 4:
		return

	var enemy_rect = enemy_sprite.get_global_rect()
	# 변수 scale 경고 떠서 hitbox_scale로 수정
	var hitbox_scale = get_enemy_hitbox_scale()
	var debug_global = hitbox_debug_container.get_global_rect().position

	var part_name = get_enemy_part_name_from_data(part, part_id)
	var current_hp = int(enemy_part_hp.get(part_id, 0))
	var max_hp = get_enemy_part_max_hp_from_data(part)

	var label = Label.new()
	label.text = part_name + "\nHP " + str(current_hp) + " / " + str(max_hp)
	label.z_index = 1000
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.6, 0.85, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 5)

	label.position = Vector2(
		enemy_rect.position.x + (rect_data[0] + rect_data[2] / 2.0) * hitbox_scale.x - 100,
		enemy_rect.position.y + (rect_data[1] + rect_data[3]) * hitbox_scale.y + 10
	) - debug_global

	hitbox_debug_container.add_child(label)
	debug_hp_labels.append(label)
# 디버그 본체 HP 라벨 생성 함수
func create_body_debug_hp_label():
	var label = Label.new()
	label.text = "BODY HP " + str(int(enemy_hp)) + " / " + str(int(enemy_max_hp))
	label.z_index = 1000
	label.size = enemy_hp_label_size
	label.position = enemy_hp_label_position
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 5)

	add_child(label)
	debug_hp_labels.append(label)
# 적 탄막 디버그 박스 가져오기/생성 함수
func get_enemy_projectile_debug_box(projectile):
	if projectile == null:
		return null

	if not is_instance_valid(projectile):
		return null

	var projectile_key = projectile.get_instance_id()

	if enemy_projectile_debug_boxes.has(projectile_key):
		var existing_box = enemy_projectile_debug_boxes[projectile_key]

		if existing_box != null and is_instance_valid(existing_box):
			return existing_box

	var box = ColorRect.new()
	box.name = "EnemyProjectileHitboxDebug_" + str(projectile_key)
	box.color = Color(1, 1, 0, 0.32)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.z_index = 300

	hitbox_debug_container.add_child(box)
	enemy_projectile_debug_boxes[projectile_key] = box

	return box
# 적 탄막 디버그 박스 갱신 함수
func update_enemy_projectile_debug_box(projectile, projectile_data):
	if not debug_mode:
		return

	if projectile == null:
		return

	if not is_instance_valid(projectile):
		return

	var projectile_rect = get_projectile_hit_rect(projectile, projectile_data)
	var debug_container_global = hitbox_debug_container.get_global_rect().position
	var box = get_enemy_projectile_debug_box(projectile)

	if box == null:
		return

	box.visible = true
	box.position = projectile_rect.position - debug_container_global
	box.size = projectile_rect.size
# 특정 적 탄막 디버그 박스 제거 함수
func remove_enemy_projectile_debug_box(projectile):
	if projectile == null:
		return

	var projectile_key = projectile.get_instance_id()

	if not enemy_projectile_debug_boxes.has(projectile_key):
		return

	var box = enemy_projectile_debug_boxes[projectile_key]

	if box != null and is_instance_valid(box):
		box.queue_free()

	enemy_projectile_debug_boxes.erase(projectile_key)
# 모든 적 탄막 디버그 박스 제거 함수
func clear_enemy_projectile_debug_boxes():
	for key in enemy_projectile_debug_boxes.keys():
		var box = enemy_projectile_debug_boxes[key]

		if box != null and is_instance_valid(box):
			box.queue_free()

	enemy_projectile_debug_boxes.clear()

# ============================================================
# 적 관련 함수 모음
# ============================================================

# 적 HP ui 갱신 함수
func update_enemy_hp_ui():
	update_debug_hp_labels()
# 적 공격 실행 시작 준비 함수
func prepare_enemy_attack_execution():
	clear_battle_text()
	register_current_enemy_pattern_use()
# 적 공격 후 전투 흐름 중단 여부 확인 함수
func should_stop_after_enemy_attack():
	if game_over_started:
		return true

	if battle_ended:
		return true

	return false
# 적 공격 후 플레이어 사망 처리 함수
func check_player_death_after_enemy_attack():
	if player_hp > 0:
		return false

	await start_game_over_flow()
	return true
# 적 공격 후 플레이어 턴 복귀 대기 함수
func wait_before_returning_to_player_turn():
	await get_tree().create_timer(0.5).timeout
# 적 공격 후 플레이어 턴 복귀 함수
func return_to_player_turn_after_enemy_attack():
	await wait_before_returning_to_player_turn()

	if should_stop_after_enemy_attack():
		return

	start_player_turn()
# 적 공격 함수
func execute_enemy_attack():
	var phase_revision = enemy_phase_revision
	prepare_enemy_attack_execution()

	await apply_current_enemy_pattern_start_effects()

	# 시작 효과로 페이즈가 바뀌면 이전 패턴의 탄막을 발사하지 않는다.
	if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
		return

	await fire_enemy_projectiles()

	# 패링 반격으로 페이즈가 바뀌면 이전 적 턴에서 플레이어 턴을 시작하지 않는다.
	if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
		return

	if await check_player_death_after_enemy_attack():
		return

	await return_to_player_turn_after_enemy_attack()
# 적 체력 난이도 배율 반환 함수
func get_enemy_hp_multiplier_by_difficulty():
	if battle_difficulty == GameSession.DIFFICULTY_HARD:
		return 1.5
	elif battle_difficulty == GameSession.DIFFICULTY_NIGHTMARE:
		return 2.0
	elif battle_difficulty == GameSession.DIFFICULTY_HARDCORE:
		return 2.0

	return 1.0
# 난이도 배율이 적용된 적 최대 체력 반환 함수
func get_adjusted_enemy_max_hp(target_enemy_data):
	var base_max_hp = int(target_enemy_data.get("max_hp", 10))
	var hp_multiplier = get_enemy_hp_multiplier_by_difficulty()

	return max(1, int(round(base_max_hp * hp_multiplier)))
# 적 탄막 난이도 보정 함수
func get_adjusted_projectile_info(projectile_info):
	var adjusted = projectile_info.duplicate(true)
	var danger_type = str(adjusted.get("danger_type", "normal"))

	# 어려움:
	# 일반 탄막 중 일부를 빨간 탄막으로 변경한다.
	if battle_difficulty == GameSession.DIFFICULTY_HARD:
		if danger_type == "normal":
			if randf() < 0.35:
				adjusted["danger_type"] = "parry_only"

	# 악몽 / 하드코어:
	# 모든 탄막을 빨간 탄막으로 변경한다.
	elif battle_difficulty == GameSession.DIFFICULTY_NIGHTMARE:
		adjusted["danger_type"] = "parry_only"

	elif battle_difficulty == GameSession.DIFFICULTY_HARDCORE:
		adjusted["danger_type"] = "parry_only"

	# 일반 난이도:
	# 별도 변경 없음
	return adjusted
# 적 탄막 처리 결과 Dictionary 생성 함수
func make_enemy_projectile_result(result_type):
	return {
		"result_type": result_type
	}
# 적 탄막 처리 결과 타입 가져오기 함수
func get_enemy_projectile_result_type(result):
	if result == null:
		return "expired"

	if typeof(result) != TYPE_DICTIONARY:
		return "expired"

	return str(result.get("result_type", "expired"))
# 적 탄막 결과가 플레이어 피해로 이어지는지 확인하는 함수
func should_enemy_projectile_damage_player(result):
	var result_type = get_enemy_projectile_result_type(result)

	# 실제 플레이어 피해 판정선에 도달한 경우에만 피해
	return result_type == "hit_player"
# 적 탄막이 피해 판정선에 도달했는지 확인하는 함수
func has_enemy_projectile_reached_damage_line(projectile, projectile_data):
	var projectile_hit_rect = get_projectile_hit_rect(projectile, projectile_data)
	var damage_line_y = defense_area_rect.position.y + defense_area_rect.size.y - 20

	return projectile_hit_rect.position.y + projectile_hit_rect.size.y >= damage_line_y
# 이미 계산된 탄막 Rect 기준으로
# 플레이어 피해선에 도달했는지 확인하는 함수
func has_enemy_projectile_rect_reached_damage_line(projectile_hit_rect):
	var damage_line_y = (
		defense_area_rect.position.y
		+ defense_area_rect.size.y
		- 20
	)

	return (
		projectile_hit_rect.position.y
		+ projectile_hit_rect.size.y
		>= damage_line_y
	)
# 적 탄막 현재 프레임 적용 함수
func apply_enemy_projectile_frame(
	projectile,
	projectile_frames,
	frame_index,
	projectile_id
):
	if projectile == null:
		return

	if projectile_frames.size() <= 0:
		return

	var safe_index = frame_index

	if safe_index < 0:
		safe_index = 0

	if safe_index >= projectile_frames.size():
		safe_index %= projectile_frames.size()

	var frame_value = projectile_frames[safe_index]

	# 새 방식:
	# 런타임 캐시에 Texture2D가 직접 들어있다.
	if frame_value is Texture2D:
		projectile.texture = frame_value
		return

	# 혹시 다른 곳에서 기존 경로 배열을 넘겨도
	# 작동하도록 기존 방식도 호환시킨다.
	var frame_texture = get_cached_battle_texture(
		str(frame_value),
		"enemy projectile frame / "
		+ str(projectile_id)
	)

	if frame_texture != null:
		projectile.texture = frame_texture
# 적 탄막 노드 유효성 확인 함수
func is_valid_enemy_projectile_node(projectile):
	if projectile == null:
		return false

	if not is_instance_valid(projectile):
		return false

	return true
# 적 탄막 이동 루프 중단 여부 확인 함수
func should_stop_enemy_projectile_motion(projectile):
	if should_stop_enemy_projectile_flow():
		return true

	if not is_valid_enemy_projectile_node(projectile):
		return true

	return false
# 적 탄막의 이전 위치와 현재 위치를 모두 포함하는 이동 판정 Rect 생성
#
# 순간적인 프레임 저하로 탄막이 한 프레임에 많이 이동하더라도
# 이전 위치와 현재 위치 사이를 통과한 것으로 판정할 수 있게 한다.
func make_enemy_projectile_swept_rect(previous_rect, current_rect):
	var left = min(
		previous_rect.position.x,
		current_rect.position.x
	)

	var top = min(
		previous_rect.position.y,
		current_rect.position.y
	)

	var right = max(
		previous_rect.position.x + previous_rect.size.x,
		current_rect.position.x + current_rect.size.x
	)

	var bottom = max(
		previous_rect.position.y + previous_rect.size.y,
		current_rect.position.y + current_rect.size.y
	)

	return Rect2(
		Vector2(left, top),
		Vector2(
			right - left,
			bottom - top
		)
	)
# 적 탄막 실제 경과 시간만큼 이동 함수
func move_enemy_projectile_one_frame(
	projectile,
	direction,
	projectile_speed,
	delta
):
	projectile.position += (
		direction
		* projectile_speed
		* delta
	)
# 적 탄막 패링 결과 확인 함수
func get_enemy_projectile_parry_result(
	projectile,
	projectile_data,
	collision_rect
):
	if parry_input_buffer_time <= 0.0:
		return {}

	if not check_parry_hit_rect(collision_rect):
		return {}

	parry_count += 1
	projectile.visible = false

	if parry_sound != null:
		parry_sound.play()

	spawn_parry_effect(
		get_parry_effect_position_for_projectile(
			projectile,
			projectile_data
		)
	)

	return make_enemy_projectile_result("parried")
# 적 탄막 방어 결과 확인 함수
func get_enemy_projectile_block_result(
	_projectile,
	_projectile_data,
	danger_type,
	collision_rect
):
	if danger_type == "parry_only":
		return {}

	if not check_defense_hit_rect(collision_rect):
		return {}

	if block_sound != null:
		block_sound.play()

	return make_enemy_projectile_result("blocked")
# 적 탄막 플레이어 피격 결과 확인 함수
# 이미 계산된 탄막 Rect로 플레이어 피격 확인
func get_enemy_projectile_player_hit_result(projectile_rect):
	if not has_enemy_projectile_rect_reached_damage_line(
		projectile_rect
	):
		return {}

	return make_enemy_projectile_result("hit_player")
# 적 탄막 충돌 결과 확인 함수
func get_enemy_projectile_collision_result(
	projectile,
	projectile_data,
	danger_type,
	previous_projectile_rect = Rect2()
):
	var current_projectile_rect = get_projectile_hit_rect(
		projectile,
		projectile_data
	)

	var collision_rect = current_projectile_rect

	# 이전 위치가 전달됐다면 이전 위치 -> 현재 위치까지
	# 탄막이 이동한 전체 영역을 판정에 사용한다.
	if (
		previous_projectile_rect.size.x > 0.0
		and previous_projectile_rect.size.y > 0.0
	):
		collision_rect = make_enemy_projectile_swept_rect(
			previous_projectile_rect,
			current_projectile_rect
		)

	var parry_result = get_enemy_projectile_parry_result(
		projectile,
		projectile_data,
		collision_rect
	)

	if not parry_result.is_empty():
		return parry_result

	var block_result = get_enemy_projectile_block_result(
		projectile,
		projectile_data,
		danger_type,
		collision_rect
	)

	if not block_result.is_empty():
		return block_result

	# 플레이어 피해 판정은 현재 위치를 사용한다.
	# 탄막은 아래쪽으로만 진행하므로 피해선을 넘어가면
	# 기존 함수에서 정상적으로 감지된다.
	var hit_result = get_enemy_projectile_player_hit_result(
		current_projectile_rect
	)

	if not hit_result.is_empty():
		return hit_result

	return {}
# 적 탄막 프레임 인덱스 갱신 함수
func get_next_enemy_projectile_frame_index(frame_index, projectile_frames):
	frame_index += 1

	if projectile_frames.size() > 0 and frame_index >= projectile_frames.size():
		frame_index = 0

	return frame_index
# 적 탄막 이동과 충돌 판정 실행 함수
func run_enemy_projectile_motion(
	projectile,
	projectile_data,
	projectile_id,
	danger_type,
	projectile_speed,
	projectile_life_time,
	projectile_frame_time,
	projectile_frames,
	initial_elapsed_time = 0.0
):
	var direction = Vector2.DOWN

	var elapsed_time = 0.0
	var animation_elapsed_time = 0.0
	var frame_index = 0

	# ---------------------------------------------------------
	# 병렬 발사 스케줄이 프레임 지연으로 늦게 실행됐다면
	# 늦어진 시간만큼 탄막을 먼저 이동시킨다.
	#
	# 예:
	# 원래 0.10초에 발사될 탄막이
	# 실제로는 0.125초에 생성됐다면
	# 0.025초만큼 진행된 위치에서 시작한다.
	# ---------------------------------------------------------
	var catch_up_time = clamp(
		float(initial_elapsed_time),
		0.0,
		projectile_life_time
	)

	apply_enemy_projectile_frame(
		projectile,
		projectile_frames,
		frame_index,
		projectile_id
	)

	if catch_up_time > 0.0:
		var previous_projectile_rect = get_projectile_hit_rect(
			projectile,
			projectile_data
		)

		move_enemy_projectile_one_frame(
			projectile,
			direction,
			projectile_speed,
			catch_up_time
		)

		elapsed_time += catch_up_time
		animation_elapsed_time += catch_up_time

		# 늦어진 시간만큼 애니메이션 프레임도 맞춘다.
		if (
			projectile_frame_time > 0.0
			and projectile_frames.size() > 0
		):
			var skipped_frames = int(
				floor(
					animation_elapsed_time
					/ projectile_frame_time
				)
			)

			if skipped_frames > 0:
				frame_index = (
					frame_index
					+ skipped_frames
				) % projectile_frames.size()

				animation_elapsed_time -= (
					skipped_frames
					* projectile_frame_time
				)

		apply_enemy_projectile_frame(
			projectile,
			projectile_frames,
			frame_index,
			projectile_id
		)

		update_defense_hitbox_debug(
			projectile,
			projectile_data
		)

		var catch_up_collision_result = (
			get_enemy_projectile_collision_result(
				projectile,
				projectile_data,
				danger_type,
				previous_projectile_rect
			)
		)

		if not catch_up_collision_result.is_empty():
			return catch_up_collision_result

	# ---------------------------------------------------------
	# 실제 탄막 이동 루프
	#
	# 기존:
	#   이동
	#   create_timer(frame_time)
	#   이동
	#
	# 변경:
	#   매 process frame마다 실제 delta만큼 이동
	#
	# frame_time은 이제 이동 간격이 아니라
	# 탄막 이미지 애니메이션 속도로만 사용한다.
	# ---------------------------------------------------------
	while elapsed_time < projectile_life_time:
		if should_stop_enemy_projectile_motion(projectile):
			return make_enemy_projectile_result("expired")

		var tree = get_tree()

		if tree == null:
			return make_enemy_projectile_result("expired")

		await tree.process_frame

		if should_stop_enemy_projectile_motion(projectile):
			return make_enemy_projectile_result("expired")

		# 실제 이번 렌더 프레임 경과 시간
		var move_delta = get_process_delta_time()

		if move_delta <= 0.0:
			continue

		# life_time을 넘어가는 마지막 프레임은 필요한 만큼만 이동
		move_delta = min(
			move_delta,
			projectile_life_time - elapsed_time
		)

		var previous_projectile_rect = get_projectile_hit_rect(
			projectile,
			projectile_data
		)

		move_enemy_projectile_one_frame(
			projectile,
			direction,
			projectile_speed,
			move_delta
		)

		elapsed_time += move_delta
		animation_elapsed_time += move_delta

		# -----------------------------------------------------
		# 이동은 매 프레임 실행하지만
		# 이미지 애니메이션은 기존 JSON frame_time을 유지한다.
		# -----------------------------------------------------
		if (
			projectile_frame_time > 0.0
			and projectile_frames.size() > 0
		):
			var advance_frame_count = int(
				floor(
					animation_elapsed_time
					/ projectile_frame_time
				)
			)

			if advance_frame_count > 0:
				frame_index = (
					frame_index
					+ advance_frame_count
				) % projectile_frames.size()

				animation_elapsed_time -= (
					advance_frame_count
					* projectile_frame_time
				)

				apply_enemy_projectile_frame(
					projectile,
					projectile_frames,
					frame_index,
					projectile_id
				)

		update_defense_hitbox_debug(
			projectile,
			projectile_data
		)

		var collision_result = (
			get_enemy_projectile_collision_result(
				projectile,
				projectile_data,
				danger_type,
				previous_projectile_rect
			)
		)

		if not collision_result.is_empty():
			return collision_result

	return make_enemy_projectile_result("expired")
# 적 탄막 노드 정리 함수
func clear_enemy_projectile_node(projectile):
	remove_enemy_projectile_debug_box(projectile)

	if projectile == null:
		return

	if not is_instance_valid(projectile):
		return

	# 삭제하지 않고 다음 탄막에서 재사용
	release_enemy_projectile_node(projectile)
# 적 탄막 정보 유효성 확인 함수
func is_valid_enemy_projectile_info(projectile_info):
	if projectile_info == null:
		return false

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return false

	return true
# 적 탄막 정보 안전 보정 함수
func get_safe_adjusted_enemy_projectile_info(projectile_info):
	if not is_valid_enemy_projectile_info(projectile_info):
		return {}

	return get_adjusted_projectile_info(projectile_info)
# 적 탄막 런타임 캐시 초기화 함수
func clear_enemy_projectile_runtime_cache():
	enemy_projectile_runtime_cache.clear()
# 적 탄막 실행 데이터 생성 및 캐시 함수
#
# 같은 projectile_id는 전투 중 항상 같은 런타임 데이터를 사용한다.
#
# 특히 frames는 이미지 경로 문자열 배열이 아니라
# 실제 Texture2D 배열로 미리 만들어 둔다.
func make_enemy_projectile_runtime_data(
	projectile_id,
	projectile_data
):
	var cache_key = str(projectile_id)

	# 이미 계산된 탄막이라면 그대로 재사용
	if enemy_projectile_runtime_cache.has(cache_key):
		return enemy_projectile_runtime_cache[cache_key]

	var frame_paths = get_projectile_frames_from_data(
		projectile_data
	)

	var frame_textures = []

	for frame_path in frame_paths:
		var texture = get_cached_battle_texture(
			frame_path,
			"enemy projectile runtime cache / "
			+ cache_key
		)

		if texture != null:
			frame_textures.append(texture)

	var runtime_data = {
		"speed": get_enemy_projectile_speed(
			projectile_data
		),

		"life_time": get_enemy_projectile_life_time(
			projectile_data
		),

		"frame_time": get_enemy_projectile_frame_time(
			projectile_data
		),

		# 이제 이미지 경로가 아니라 Texture2D 배열
		"frames": frame_textures
	}

	enemy_projectile_runtime_cache[cache_key] = runtime_data

	return runtime_data
# 이번 전투에서 실제 사용하는 적 탄막만
# 런타임 데이터를 미리 생성
func preload_enemy_projectile_runtime_data(
	projectile_ids
):
	enemy_projectile_runtime_cache.clear()

	if typeof(projectile_ids) != TYPE_ARRAY:
		return

	for projectile_id in projectile_ids:
		var projectile_data = (
			get_projectile_data_by_id(
				projectile_id,
				false
			)
		)

		if projectile_data.is_empty():
			continue

		make_enemy_projectile_runtime_data(
			projectile_id,
			projectile_data
		)
# 적 탄막 노드 전투 화면 추가 함수
func add_enemy_projectile_node(projectile):
	if projectile == null:
		return

	if not is_instance_valid(projectile):
		return

	# 풀에서 가져온 탄막은 이미 container의 자식이다.
	if projectile.get_parent() == null:
		enemy_projectile_container.add_child(
			projectile
		)

	projectile.visible = true
# 패턴 하나의 최대 동시 탄막 개수 계산
func get_enemy_pattern_simultaneous_projectile_count(
	pattern
):
	if pattern == null:
		return 0

	if typeof(pattern) != TYPE_DICTIONARY:
		return 0

	var projectile_list = pattern.get(
		"projectiles",
		[]
	)

	if typeof(projectile_list) != TYPE_ARRAY:
		return 0

	if projectile_list.size() <= 0:
		return 0

	var fire_mode = str(
		pattern.get(
			"fire_mode",
			"sequential"
		)
	)

	# sequential은 동시에 존재하는 탄막이
	# 기본적으로 하나이므로 1개면 충분
	if fire_mode != "parallel":
		return 1

	# parallel은 안전하게 전체 개수 기준
	return projectile_list.size()
# 현재 적에게 필요한 탄막 풀 크기 계산
func get_enemy_projectile_pool_prewarm_count():
	var largest_count = 0

	# 본체 패턴
	var body_patterns = enemy_data.get(
		"patterns",
		[]
	)

	if typeof(body_patterns) == TYPE_ARRAY:
		for pattern in body_patterns:
			largest_count = max(
				largest_count,
				get_enemy_pattern_simultaneous_projectile_count(
					pattern
				)
			)

	# 파츠별 패턴
	for part in get_current_enemy_parts_data():
		if typeof(part) != TYPE_DICTIONARY:
			continue

		var part_patterns = part.get(
			"patterns",
			[]
		)

		if typeof(part_patterns) != TYPE_ARRAY:
			continue

		for pattern in part_patterns:
			largest_count = max(
				largest_count,
				get_enemy_pattern_simultaneous_projectile_count(
					pattern
				)
			)

	var target_count = max(
		ENEMY_PROJECTILE_POOL_MIN_SIZE,
		largest_count
		+ ENEMY_PROJECTILE_POOL_EXTRA_SIZE
	)

	return min(
		target_count,
		ENEMY_PROJECTILE_POOL_MAX_PREWARM
	)
# 적 탄막 사운드 재생 함수
func play_enemy_projectile_sound(projectile_data):
	if projectile_data == null:
		return

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return

	var sound_id = projectile_data.get("sound", "")
	play_projectile_sound(sound_id)
# 적 탄막 이동 결과 실행 함수
func run_enemy_projectile_and_get_result(
	projectile,
	projectile_data,
	projectile_id,
	danger_type,
	runtime_data,
	initial_elapsed_time = 0.0
):
	var projectile_speed = float(runtime_data.get("speed", 1200.0))
	var projectile_life_time = float(runtime_data.get("life_time", 0.9))

	# 탄막의 현재 히트박스와 방어선 사이의 거리 계산
	if projectile_speed > 0.0:
		var hit_rect = get_projectile_hit_rect(
			projectile,
			projectile_data
		)

		var hit_bottom_y = (
			hit_rect.position.y
			+ hit_rect.size.y
		)

		var damage_line_y = (
			defense_area_rect.position.y
			+ defense_area_rect.size.y
			- 20.0
		)

		var remaining_distance = max(
			0.0,
			damage_line_y - hit_bottom_y
		)

		# 방어선까지 도달하는 데 필요한 시간
		var required_life_time = (
			remaining_distance / projectile_speed
		)

		# 원래 수명보다 필요한 시간이 길면 자동 연장
		# 0.1초는 안전 여유 시간
		projectile_life_time = max(
			projectile_life_time,
			required_life_time + 0.1
		)

	return await run_enemy_projectile_motion(
		projectile,
		projectile_data,
		projectile_id,
		danger_type,
		projectile_speed,
		projectile_life_time,
		float(runtime_data.get("frame_time", 0.04)),
		runtime_data.get("frames", []),
		initial_elapsed_time
	)
# 적 탄막 결과 후처리 함수
func apply_enemy_projectile_result_to_player(
	projectile_result,
	projectile_info,
	projectile_data,
	danger_type
):
	if should_enemy_projectile_damage_player(projectile_result):
		apply_projectile_hit_to_player(projectile_info, projectile_data, danger_type)
# 전투 시작 시 적 탄막 풀 미리 생성
func prewarm_enemy_projectile_pool():
	var target_count = (
		get_enemy_projectile_pool_prewarm_count()
	)

	while (
		enemy_projectile_pool_total_count
		< target_count
	):
		var projectile = (
			create_enemy_projectile_pool_node()
		)

		enemy_projectile_pool.append(
			projectile
		)

	print(
		"적 탄막 풀 준비: "
		+ str(enemy_projectile_pool_total_count)
		+ "개"
	)
# 적의 탄막 발사 함수
func fire_enemy_projectile(
	projectile_info,
	initial_elapsed_time = 0.0
):
	if should_stop_enemy_projectile_flow():
		return

	projectile_info = get_safe_adjusted_enemy_projectile_info(projectile_info)

	if projectile_info.is_empty():
		return

	var projectile_id = get_projectile_id_from_info(projectile_info)
	var projectile_data = get_projectile_data_by_id(projectile_id, true)

	if projectile_data.is_empty():
		return

	var danger_type = get_enemy_projectile_danger_type(projectile_info)
	var runtime_data = make_enemy_projectile_runtime_data(
		projectile_id,
		projectile_data
	)

	var projectile = create_enemy_projectile_node(
		projectile_info,
		projectile_data,
		danger_type
	)

	add_enemy_projectile_node(projectile)
	active_enemy_projectile_count += 1
	play_enemy_projectile_sound(projectile_data)

	var projectile_result = await run_enemy_projectile_and_get_result(
		projectile,
		projectile_data,
		projectile_id,
		danger_type,
		runtime_data,
		initial_elapsed_time
	)

	clear_enemy_projectile_node(projectile)
	
	active_enemy_projectile_count = max(
		active_enemy_projectile_count - 1,
		0
	)

	if should_stop_enemy_projectile_flow():
		return

	apply_enemy_projectile_result_to_player(
		projectile_result,
		projectile_info,
		projectile_data,
		danger_type
	)
# 적 탄막 크기 가져오기 함수
func get_enemy_projectile_size(projectile_data):
	if projectile_data == null:
		return Vector2(200, 200)

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return Vector2(200, 200)

	var size_data = projectile_data.get("size", [200, 200])

	if typeof(size_data) != TYPE_ARRAY:
		return Vector2(200, 200)

	if size_data.size() < 2:
		return Vector2(200, 200)

	return Vector2(size_data[0], size_data[1])
# 적 탄막 속도 가져오기 함수
func get_enemy_projectile_speed(projectile_data):
	if projectile_data == null:
		return 1200.0

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return 1200.0

	return float(projectile_data.get("speed", 1200.0))
# 적 탄막 지속 시간 가져오기 함수p
func get_enemy_projectile_life_time(projectile_data):
	if projectile_data == null:
		return 0.9

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return 0.9

	var life_time = float(projectile_data.get("life_time", 0.9))

	if life_time <= 0.0:
		return 0.9

	return life_time
# 적 탄막 프레임 시간 가져오기 함수
func get_enemy_projectile_frame_time(projectile_data):
	if projectile_data == null:
		return 0.04

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return 0.04

	var frame_time = float(projectile_data.get("frame_time", 0.04))

	if frame_time <= 0.0:
		return 0.04

	return frame_time
# 적 탄막 시작 위치 가져오기 함수
func get_enemy_projectile_start_position(projectile_info):
	if projectile_info == null:
		return Vector2(900, 120)

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return Vector2(900, 120)

	var start_pos = projectile_info.get("start", [900, 120])

	if typeof(start_pos) != TYPE_ARRAY:
		return Vector2(900, 120)

	if start_pos.size() < 2:
		return Vector2(900, 120)

	return Vector2(start_pos[0], start_pos[1])
# 적 탄막 회전값 가져오기 함수
func get_enemy_projectile_rotation(projectile_info):
	if projectile_info == null:
		return 180.0

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return 180.0

	return float(projectile_info.get("rotation", 180.0))
# 적 탄막 위험 타입 가져오기 함수
func get_enemy_projectile_danger_type(projectile_info):
	if projectile_info == null:
		return "normal"

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return "normal"

	var danger_type = str(projectile_info.get("danger_type", "normal"))

	if danger_type == "":
		return "normal"

	return danger_type
# 적 탄막 위험 타입에 따른 색상 적용 함수
func apply_enemy_projectile_danger_visual(projectile, danger_type):
	if projectile == null:
		return

	if danger_type == "parry_only":
		projectile.modulate = Color(1, 0.15, 0.15, 1)
	else:
		projectile.modulate = Color(1, 1, 1, 1)
# 적 탄막 풀 전용 기본 TextureRect 생성 함수
#
# 여기서 만들어진 노드는 처음부터
# EnemyProjectileContainer 아래에 붙여 놓는다.
#
# 따라서 실제 전투 중 탄막 발사 순간에는
# TextureRect.new()와 add_child()가 필요하지 않다.
func create_enemy_projectile_pool_node():
	var projectile = TextureRect.new()

	projectile.z_index = 0
	projectile.ignore_texture_size = true
	projectile.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)
	projectile.mouse_filter = Control.MOUSE_FILTER_IGNORE

	projectile.visible = false
	projectile.texture = null

	enemy_projectile_container.add_child(projectile)

	projectile.set_meta(
		"in_enemy_projectile_pool",
		true
	)

	enemy_projectile_pool_total_count += 1

	return projectile
# 풀에서 사용할 적 탄막 노드 가져오기 함수
func acquire_enemy_projectile_node():
	var projectile = null

	# 대기 중인 탄막이 있다면 재사용
	if enemy_projectile_pool.size() > 0:
		projectile = enemy_projectile_pool.pop_back()

	# 예상보다 더 많은 탄막이 동시에 필요한 경우
	# 그때만 새로 생성한다.
	else:
		projectile = create_enemy_projectile_pool_node()

	if projectile == null:
		return null

	projectile.set_meta(
		"in_enemy_projectile_pool",
		false
	)

	projectile.visible = true

	return projectile
# 사용이 끝난 적 탄막을 풀에 반환
func release_enemy_projectile_node(projectile):
	if projectile == null:
		return

	if not is_instance_valid(projectile):
		return

	# 같은 노드를 두 번 반환하는 것 방지
	if bool(
		projectile.get_meta(
			"in_enemy_projectile_pool",
			false
		)
	):
		return

	# 다음 사용 전에 이전 탄막 상태 제거
	projectile.visible = false
	projectile.texture = null

	projectile.position = Vector2.ZERO
	projectile.rotation = 0.0
	projectile.scale = Vector2.ONE
	projectile.modulate = Color.WHITE

	projectile.set_meta(
		"in_enemy_projectile_pool",
		true
	)

	enemy_projectile_pool.append(projectile)
# 적 탄막 TextureRect 가져오기 및 설정 함수
func create_enemy_projectile_node(
	projectile_info,
	projectile_data,
	danger_type
):
	# 새로 생성하지 않고 풀에서 가져온다.
	var projectile = acquire_enemy_projectile_node()

	if projectile == null:
		return null

	var projectile_size = get_enemy_projectile_size(
		projectile_data
	)

	projectile.z_index = 0

	projectile.size = projectile_size
	projectile.pivot_offset = (
		projectile_size / 2.0
	)

	# JSON에 설정된 탄막 시작 위치
	var spawn_position = get_enemy_projectile_start_position(
		projectile_info
	)

	# 탄막 크기와 관계없이 화면 맨 위에서 등장하도록 보정
	if bool(projectile_info.get("spawn_from_top", true)):
		var scene_top_y = get_global_rect().position.y
		var container_top_y = enemy_projectile_container.get_global_rect().position.y

		spawn_position.y = (
			scene_top_y
			- container_top_y
			- projectile_size.y
		)

	# 보정된 탄막 위치 적용
	projectile.position = spawn_position

	projectile.rotation_degrees = (
		get_enemy_projectile_rotation(
			projectile_info
		)
	)

	projectile.scale = Vector2.ONE

	projectile.ignore_texture_size = true
	projectile.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)

	projectile.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	projectile.texture = null
	projectile.visible = true

	apply_enemy_projectile_danger_visual(
		projectile,
		danger_type
	)

	return projectile
# 현재 적 패턴 투사체 목록 가져오기 함수
func get_current_enemy_pattern_projectiles():
	if current_enemy_pattern == null:
		return []

	if typeof(current_enemy_pattern) != TYPE_DICTIONARY:
		return []

	var projectile_list = current_enemy_pattern.get("projectiles", [])

	if typeof(projectile_list) != TYPE_ARRAY:
		return []

	return projectile_list
# 현재 적 패턴 발사 방식 가져오기 함수
func get_current_enemy_pattern_fire_mode():
	if current_enemy_pattern == null:
		return "sequential"

	if typeof(current_enemy_pattern) != TYPE_DICTIONARY:
		return "sequential"

	var fire_mode = str(current_enemy_pattern.get("fire_mode", "sequential"))

	if fire_mode == "":
		return "sequential"

	return fire_mode
# 현재 적 패턴 탄막 존재 여부 확인 함수
func has_current_enemy_pattern_projectiles():
	return get_current_enemy_pattern_projectiles().size() > 0
# 적 턴 탄막 결과 누적값 초기화 함수
func reset_enemy_projectile_turn_results():
	parry_count = 0
	enemy_turn_total_damage = 0
	enemy_turn_total_heal = 0
	enemy_turn_life_drain_sound_played = false
	enemy_turn_applied_status_effects.clear()
# 적 탄막 방어 모드 시작 함수
func start_enemy_projectile_defense_phase():
	start_defense_mode()
	await get_tree().create_timer(0.5).timeout
# 적 탄막 방어 모드 종료 함수
func end_enemy_projectile_defense_phase():
	end_defense_mode()
# 적 탄막 방어 디버그 표시 정리 함수
func clear_enemy_projectile_defense_debug():
	defense_weapon_hitbox_debug.visible = false
	enemy_projectile_hitbox_debug.visible = false
	parry_hitbox_debug.visible = false
	clear_enemy_projectile_debug_boxes()
# 적 탄막 흐름 중단 여부 확인 함수
func should_stop_enemy_projectile_flow():
	if battle_ended:
		return true

	if game_over_started:
		return true

	return false
# 적 탄막 발사 딜레이 가져오기 함수
func get_enemy_projectile_delay(projectile_info):
	if projectile_info == null:
		return 0.0

	if typeof(projectile_info) != TYPE_DICTIONARY:
		return 0.0

	var delay = float(projectile_info.get("delay", 0.0))

	if delay < 0.0:
		delay = 0.0

	return delay
# 적 탄막 발사 딜레이 대기 함수
func wait_enemy_projectile_delay(projectile_info):
	var delay = get_enemy_projectile_delay(projectile_info)

	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
# 적 탄막 sequential 발사 함수
func fire_enemy_projectiles_sequential(projectile_list):
	for projectile_info in projectile_list:
		if should_stop_enemy_projectile_flow():
			return false

		await wait_enemy_projectile_delay(projectile_info)

		if should_stop_enemy_projectile_flow():
			return false

		await fire_enemy_projectile(projectile_info)

		if should_stop_enemy_projectile_flow():
			return false

	return true
# 패링 반격 발생 여부 확인 함수
func has_parry_counter_result():
	return parry_count > 0
# 패링 반격 총 데미지 계산 함수
func calculate_total_parry_counter_damage():
	var counter_damage = 0

	for i in range(parry_count):
		counter_damage += get_parry_counter_damage_once()

	return counter_damage
# 패링 반격 후 적 처치 확인 함수
func check_enemy_defeated_after_parry_counter():
	if not is_enemy_body_defeated():
		return false

	await handle_enemy_defeated()
	return true
# 적 턴 패링 반격 처리 함수
func process_enemy_turn_parry_counter():
	if not has_parry_counter_result():
		return true

	var counter_damage = calculate_total_parry_counter_damage()

	apply_parry_counter_damage(counter_damage)

	await get_tree().create_timer(1.0).timeout

	if not await process_pending_enemy_part_destroy_events():
		return false

	if await check_enemy_defeated_after_parry_counter():
		return false

	return true
# 적의 탄막 패턴 발사 함수
func fire_enemy_projectiles():
	var projectile_list = get_current_enemy_pattern_projectiles()
	var fire_mode = get_current_enemy_pattern_fire_mode()

	reset_enemy_projectile_turn_results()

	if not has_current_enemy_pattern_projectiles():
		await get_tree().create_timer(0.7).timeout
		return

	await start_enemy_projectile_defense_phase()

	var projectile_flow_completed = true

	if fire_mode == "parallel":
		await fire_enemy_projectiles_parallel(projectile_list)
		projectile_flow_completed = not should_stop_enemy_projectile_flow()
	else:
		projectile_flow_completed = await fire_enemy_projectiles_sequential(projectile_list)

	if not projectile_flow_completed:
		clear_enemy_projectile_defense_debug()
		return

	end_enemy_projectile_defense_phase()

	await show_enemy_turn_player_damage_result()

	clear_enemy_projectile_defense_debug()

	var can_continue_after_parry_counter = await process_enemy_turn_parry_counter()

	if not can_continue_after_parry_counter:
		return
# 적 병렬 탄막 1개의 예상 종료 시간 가져오기 함수
func get_enemy_parallel_projectile_wait_time(projectile_info):
	var delay = get_enemy_projectile_delay(projectile_info)
	var projectile_id = get_projectile_id_from_info(projectile_info)
	var life_time = get_projectile_life_time_by_id(projectile_id)

	return delay + life_time + 0.2
# 적 병렬 탄막 전체 예상 대기 시간 가져오기 함수
func get_enemy_parallel_projectiles_max_wait_time(projectile_list):
	var max_wait_time = 0.0

	for projectile_info in projectile_list:
		max_wait_time = max(
			max_wait_time,
			get_enemy_parallel_projectile_wait_time(projectile_info)
		)

	return max_wait_time
# 적 병렬 탄막 task 시작 함수
func start_enemy_projectile_parallel_tasks(projectile_list):
	for projectile_info in projectile_list:
		if should_stop_enemy_projectile_flow():
			return

		fire_enemy_projectile_parallel_task(projectile_info)
# 적 병렬 탄막 전체 종료 예상 시간 대기 함수
func wait_enemy_projectiles_parallel(projectile_list):
	var max_wait_time = get_enemy_parallel_projectiles_max_wait_time(projectile_list)

	if max_wait_time <= 0.0:
		return

	await get_tree().create_timer(max_wait_time).timeout
# 적의 패턴에 동시 탄막 추가 함수
func fire_enemy_projectiles_parallel(projectile_list):
	if projectile_list == null:
		return

	if projectile_list.size() <= 0:
		return

	# 각 탄막이 이미 발사됐는지 기록
	var projectile_launched = []

	projectile_launched.resize(
		projectile_list.size()
	)

	projectile_launched.fill(false)

	var launched_count = 0

	# 모든 탄막의 delay 기준이 되는 공통 시작 시각
	var pattern_start_time = (
		float(Time.get_ticks_usec())
		/ 1000000.0
	)

	while launched_count < projectile_list.size():
		if should_stop_enemy_projectile_flow():
			return

		var current_time = (
			float(Time.get_ticks_usec())
			/ 1000000.0
		)

		var pattern_elapsed_time = max(
			current_time - pattern_start_time,
			0.0
		)

		for i in range(projectile_list.size()):
			if projectile_launched[i]:
				continue

			var projectile_info = projectile_list[i]
			var projectile_delay = get_enemy_projectile_delay(
				projectile_info
			)

			if pattern_elapsed_time < projectile_delay:
				continue

			projectile_launched[i] = true
			launched_count += 1

			# -------------------------------------------------
			# 예:
			#
			# 원래 발사:
			# 0.10초
			#
			# 실제 현재:
			# 0.125초
			#
			# → 0.025초 늦게 실행됐으므로
			#   탄막을 0.025초 진행된 위치에서 생성한다.
			# -------------------------------------------------
			var late_time = max(
				pattern_elapsed_time - projectile_delay,
				0.0
			)

			fire_enemy_projectile_parallel_task(
				projectile_info,
				late_time
			)

		if launched_count < projectile_list.size():
			var tree = get_tree()

			if tree == null:
				return

			await tree.process_frame

	# 모든 탄막이 실제로 화면에서 사라질 때까지 기다린다.
	#
	# 기존처럼 life_time + 0.2를 계산해서 대충 기다리지 않고
	# 실제 실행 중인 탄막 개수를 확인한다.
	while active_enemy_projectile_count > 0:
		if should_stop_enemy_projectile_flow():
			return

		var tree = get_tree()

		if tree == null:
			return

		await tree.process_frame
# 적 동시 탄막 추가 함수
func fire_enemy_projectile_parallel_task(
	projectile_info,
	initial_elapsed_time = 0.0
):
	if should_stop_enemy_projectile_flow():
		return

	await fire_enemy_projectile(
		projectile_info,
		initial_elapsed_time
	)
# 현재 적 본체 패턴 목록 가져오기 함수
func get_current_enemy_body_patterns():
	if enemy_data.is_empty():
		return []

	var patterns = enemy_data.get("patterns", [])

	if typeof(patterns) != TYPE_ARRAY:
		return []

	return patterns
# 살아있는 적 파츠 ID 목록 가져오기 함수
func get_active_enemy_part_ids():
	var active_part_ids = []

	for part_id in enemy_parts.keys():
		if destroyed_parts.has(part_id):
			continue

		active_part_ids.append(part_id)

	return active_part_ids
# 적 파츠 패턴 목록 가져오기 함수
func get_enemy_part_patterns_by_id(part_id):
	var part = get_enemy_part_data_by_id(part_id)

	if part.is_empty():
		return []

	var patterns = part.get("patterns", [])

	if typeof(patterns) != TYPE_ARRAY:
		return []

	return patterns
# 적 패턴 턴 조건 만족 여부 확인 함수
func is_enemy_pattern_turn_condition_met(pattern):
	var condition = pattern.get("turn_condition", {})

	if typeof(condition) != TYPE_DICTIONARY or condition.is_empty():
		return true

	var mode = str(condition.get("mode", "exact"))

	if mode == "exact":
		var target_turn = int(condition.get("turn", 0))
		return target_turn > 0 and enemy_phase_turn_count == target_turn

	if mode == "interval":
		var every = int(condition.get("every", 0))

		if every <= 0:
			return false

		var start_turn = int(condition.get("start_turn", every))

		if start_turn <= 0:
			start_turn = every

		if enemy_phase_turn_count < start_turn:
			return false

		return (enemy_phase_turn_count - start_turn) % every == 0

	return false
# 적 대상 현재/최대 HP 데이터 생성 함수
func make_enemy_target_hp_data(target_type, target_id = ""):
	if target_type == "body":
		return {
			"current_hp": enemy_hp,
			"max_hp": enemy_max_hp
		}

	if target_type == "part":
		if target_id == "":
			return {}

		if not enemy_part_hp.has(target_id):
			return {}

		var part = get_enemy_part_data_by_id(target_id)

		if part.is_empty():
			return {}

		return {
			"current_hp": int(enemy_part_hp[target_id]),
			"max_hp": get_enemy_part_max_hp_from_data(part)
		}

	return {}
# 패턴/효과의 owner 기준 실제 대상 타입과 ID 계산 함수
func resolve_enemy_target_data(target, owner_type, owner_id, part_id = ""):
	var target_type = str(target)
	var target_id = str(part_id)

	if target_type == "owner":
		target_type = str(owner_type)
		target_id = str(owner_id)
	elif target_type == "body":
		target_id = ""
	elif target_type == "part":
		target_id = str(part_id)
	else:
		return {}

	if target_type == "part" and target_id == "":
		return {}

	return {
		"target_type": target_type,
		"target_id": target_id
	}
# 피해 반사 전용 대상 해석 함수 (기존 회복/HP 조건 대상은 변경하지 않는다.)
func resolve_enemy_reflect_target_data(effect, owner_type, owner_id):
	if str(effect.get("target", "owner")) == "hitbox":
		var hitbox_id = str(effect.get("hitbox_id", ""))
		if hitbox_id == "":
			return {}

		# get_body_hitbox_by_id()는 ID 불일치 시 다른 히트박스를 반환하므로
		# 반사 대상은 반드시 정확한 ID로 검사한다.
		for hitbox in get_current_enemy_body_hitboxes():
			if not is_valid_body_hitbox_data(hitbox):
				continue
			if str(hitbox.get("id", "")) == hitbox_id:
				return {"target_type": "hitbox", "target_id": hitbox_id}

		return {}

	return resolve_enemy_target_data(
		effect.get("target", "owner"),
		owner_type,
		owner_id,
		effect.get("part_id", "")
	)
# 적 패턴 HP 조건 만족 여부 확인 함수
func is_enemy_pattern_hp_condition_met(pattern):
	var condition = pattern.get("hp_condition", {})

	if typeof(condition) != TYPE_DICTIONARY or condition.is_empty():
		return true

	var target_data = resolve_enemy_target_data(
		condition.get("target", "owner"),
		pattern.get("owner_type", "body"),
		pattern.get("owner_id", ""),
		condition.get("part_id", "")
	)

	if target_data.is_empty():
		return false

	var hp_data = make_enemy_target_hp_data(
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)

	if hp_data.is_empty():
		return false

	var max_hp = float(hp_data.get("max_hp", 0))

	if max_hp <= 0.0:
		return false

	var hp_percent = float(hp_data.get("current_hp", 0)) / max_hp * 100.0

	if condition.has("lte_percent"):
		if hp_percent > float(condition.get("lte_percent", 100.0)):
			return false

	return true
# 실제 피해로 파괴되었고 아직 재생되지 않은 파츠인지 확인
func is_enemy_part_damage_destroyed(part_id):
	return (
		enemy_parts.has(part_id)
		and damage_destroyed_parts.has(part_id)
		and destroyed_parts.has(part_id)
		and is_enemy_part_defeated(part_id)
	)
# 현재 페이즈에서 한 번이라도 활성화된 파츠 전부가 실제로 파괴되었는지 확인
func are_all_activated_enemy_parts_destroyed():
	if activated_enemy_parts.is_empty():
		return false

	for part_id in activated_enemy_parts.keys():
		if not is_enemy_part_damage_destroyed(part_id):
			return false

	return true
# 패턴 파츠 조건 검사 (여러 키는 AND, destroyed_any 내부만 OR)
func is_enemy_pattern_parts_condition_met(pattern):
	if not pattern.has("parts_condition"):
		return true

	var condition = pattern.get("parts_condition", {})
	if typeof(condition) != TYPE_DICTIONARY:
		return false

	for key in condition.keys():
		if key == "all_destroyed":
			if typeof(condition[key]) != TYPE_BOOL:
				return false
			if are_all_activated_enemy_parts_destroyed() != condition[key]:
				return false
			continue

		if key not in ["destroyed", "destroyed_any", "alive"]:
			return false

		var part_ids = condition[key]
		if typeof(part_ids) != TYPE_ARRAY or part_ids.is_empty():
			return false

		var any_destroyed = false
		for raw_id in part_ids:
			if typeof(raw_id) != TYPE_STRING or not enemy_parts.has(raw_id):
				return false

			var part_id = str(raw_id)
			if key == "alive":
				if not is_enemy_effect_target_active({"target_type": "part", "target_id": part_id}):
					return false
			elif key == "destroyed":
				if not is_enemy_part_damage_destroyed(part_id):
					return false
			elif is_enemy_part_damage_destroyed(part_id):
				any_destroyed = true

		if key == "destroyed_any" and not any_destroyed:
			return false

	return true
# 적 패턴 사용 횟수 가져오기 함수
func get_enemy_pattern_use_count(pattern):
	var pattern_key = get_enemy_pattern_key(pattern)

	if pattern_key == "":
		return 0

	return int(enemy_pattern_use_counts.get(pattern_key, 0))
# 적 패턴 사용 횟수 제한 만족 여부 확인 함수
func is_enemy_pattern_use_limit_met(pattern):
	var max_uses = int(pattern.get("max_uses", 0))

	if max_uses <= 0:
		return true

	return get_enemy_pattern_use_count(pattern) < max_uses
# 적 효과 대상이 현재 살아있는지 확인하는 함수
func is_enemy_effect_target_active(target_data):
	if target_data.is_empty():
		return false

	var target_type = str(target_data.get("target_type", ""))
	var target_id = str(target_data.get("target_id", ""))

	if target_type == "body" or target_type == "hitbox":
		# 히트박스는 독립 HP 없이 본체 HP를 공유한다.
		return enemy_hp > 0

	if target_type == "part":
		return (
			enemy_part_hp.has(target_id)
			and not destroyed_parts.has(target_id)
			and int(enemy_part_hp[target_id]) > 0
		)

	return false
# 적 회복 효과 대상이 실제로 회복 가능한지 확인하는 함수
func can_heal_enemy_effect_target(effect, pattern):
	if effect.has("amount") and int(effect.get("amount", 0)) <= 0:
		return false

	if not effect.has("amount") and float(effect.get("hp_percent", 0.0)) <= 0.0:
		return false

	var target_data = resolve_enemy_target_data(
		effect.get("target", "owner"),
		pattern.get("owner_type", "body"),
		pattern.get("owner_id", ""),
		effect.get("part_id", "")
	)

	if not is_enemy_effect_target_active(target_data):
		return false

	var hp_data = make_enemy_target_hp_data(
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)

	if hp_data.is_empty():
		return false

	return int(hp_data.get("current_hp", 0)) < int(hp_data.get("max_hp", 0))
# 패턴 시작 효과의 현재 사용 가능 여부 확인 함수
func is_enemy_pattern_start_effect_available(effect, pattern):
	if effect == null or typeof(effect) != TYPE_DICTIONARY:
		return true

	var effect_type = str(effect.get("type", ""))

	if effect_type == "change_phase":
		return can_change_enemy_phase_by_pattern()

	if effect_type == "self_damage":
		return can_apply_enemy_self_damage_effect(effect, pattern)

	if effect_type == "damage_player":
		return player_hp > 0 and get_enemy_direct_player_damage_amount(effect) > 0

	if effect_type == "force_pattern":
		return can_queue_enemy_forced_pattern(effect)

	if effect_type == "revive_part":
		var revive_part_id = str(effect.get("part_id", ""))
		return enemy_parts.has(revive_part_id) and destroyed_parts.has(revive_part_id)

	if effect_type == "remove_part":
		var remove_part_id = str(effect.get("part_id", ""))
		return (
			enemy_parts.has(remove_part_id)
			and enemy_part_hp.has(remove_part_id)
			and not destroyed_parts.has(remove_part_id)
			and int(enemy_part_hp[remove_part_id]) > 0
		)

	if effect_type == "heal":
		return can_heal_enemy_effect_target(effect, pattern)

	if effect_type == "reflect_damage":
		var reflect_target = resolve_enemy_reflect_target_data(
			effect,
			pattern.get("owner_type", "body"),
			pattern.get("owner_id", "")
		)
		return is_enemy_effect_target_active(reflect_target)

	return true
# 적 패턴 시작 효과 전체가 현재 사용 가능한지 확인하는 함수
func are_enemy_pattern_start_effects_available(pattern):
	var effects = pattern.get("start_effects", [])

	if typeof(effects) != TYPE_ARRAY:
		return true

	# 이 패턴에서 앞서 재생될 예정인 부위 목록
	var revived_part_ids = []

	for effect in effects:
		if typeof(effect) == TYPE_DICTIONARY:
			var effect_type = str(effect.get("type", ""))

			# 앞선 revive_part로 활성화될 부위도 자체 피해 대상으로 사용할 수 있다.
			if effect_type == "self_damage":
				if not can_apply_enemy_self_damage_effect(effect, pattern, revived_part_ids):
					return false
				continue

			# 앞선 revive_part로 활성화될 부위라면
			# reflect_damage 사용을 허용
			if effect_type == "reflect_damage":
				var target_data = resolve_enemy_reflect_target_data(
					effect,
					pattern.get("owner_type", "body"),
					pattern.get("owner_id", "")
				)

				var target_type = str(target_data.get("target_type", ""))
				var target_id = str(target_data.get("target_id", ""))

				if target_type == "part" and revived_part_ids.has(target_id):
					continue

		# 기존 효과 사용 가능 여부 검사
		if not is_enemy_pattern_start_effect_available(effect, pattern):
			return false

		# 사용 가능한 재생 효과를 순서대로 기록
		if typeof(effect) == TYPE_DICTIONARY:
			if str(effect.get("type", "")) == "revive_part":
				revived_part_ids.append(
					str(effect.get("part_id", ""))
				)

	return true
# 적 패턴이 현재 후보에 들어갈 수 있는지 확인하는 함수
func can_use_enemy_pattern(pattern):
	if not is_enemy_pattern_turn_condition_met(pattern):
		return false

	if not is_enemy_pattern_hp_condition_met(pattern):
		return false

	if not is_enemy_pattern_parts_condition_met(pattern):
		return false

	if not is_enemy_pattern_use_limit_met(pattern):
		return false

	if not are_enemy_pattern_start_effects_available(pattern):
		return false

	return true
# 적 패턴 후보 데이터 생성 함수
func make_enemy_pattern_candidate(pattern, owner_type, owner_id):
	if pattern == null:
		return {}

	if typeof(pattern) != TYPE_DICTIONARY:
		return {}

	if int(pattern.get("weight", 100)) <= 0:
		return {}

	var copied_pattern = pattern.duplicate(true)
	copied_pattern["owner_type"] = owner_type
	copied_pattern["owner_id"] = owner_id

	if not can_use_enemy_pattern(copied_pattern):
		return {}

	return copied_pattern
# 적 본체 패턴 후보 추가 함수
func add_body_pattern_candidates(candidates):
	add_pattern_candidates(
		candidates,
		get_current_enemy_body_patterns(),
		"body",
		""
	)
# 적 파츠 패턴 후보 추가 함수
func add_part_pattern_candidates(candidates):
	for part_id in get_active_enemy_part_ids():
		add_pattern_candidates(
			candidates,
			get_enemy_part_patterns_by_id(part_id),
			"part",
			part_id
		)
# 적 전체 패턴 후보 목록 생성 함수
func make_enemy_pattern_candidates():
	var candidates = []

	add_body_pattern_candidates(candidates)
	add_part_pattern_candidates(candidates)

	return candidates
# 패턴을 고유하게 구분하기 위한 키 생성
func get_enemy_pattern_key(pattern):
	if pattern == null:
		return ""

	if typeof(pattern) != TYPE_DICTIONARY:
		return ""

	return (
		str(enemy_id)
		+ ":"
		+ str(pattern.get("owner_type", "body"))
		+ ":"
		+ str(pattern.get("owner_id", ""))
		+ ":"
		+ str(pattern.get("id", ""))
	)
# 적 패턴 우선순위 가져오기 함수
func get_enemy_pattern_priority(pattern):
	if pattern == null or typeof(pattern) != TYPE_DICTIONARY:
		return 0

	return int(pattern.get("priority", 0))
# 가장 높은 우선순위의 적 패턴 후보만 남기는 함수
func filter_enemy_patterns_by_highest_priority(patterns):
	if patterns.size() <= 1:
		return patterns

	var highest_priority = get_enemy_pattern_priority(patterns[0])

	for pattern in patterns:
		highest_priority = max(highest_priority, get_enemy_pattern_priority(pattern))

	var filtered = []

	for pattern in patterns:
		if get_enemy_pattern_priority(pattern) == highest_priority:
			filtered.append(pattern)

	return filtered
# 적 패턴 선택 함수
# 후보가 2개 이상이면 직전에 사용한 패턴을 한 번 제외한다.
func choose_enemy_pattern():
	var candidates = make_enemy_pattern_candidates()

	if candidates.size() == 0:
		return {}

	# 조건을 만족한 후보 중 가장 높은 priority 그룹만 추첨한다.
	candidates = filter_enemy_patterns_by_highest_priority(candidates)

	var filtered_candidates = []

	# 후보가 하나뿐이라면 반복할 수밖에 없으므로 그대로 사용한다.
	if candidates.size() > 1 and last_enemy_pattern_key != "":
		for pattern in candidates:
			if get_enemy_pattern_key(pattern) == last_enemy_pattern_key:
				continue

			filtered_candidates.append(pattern)

	# 제외 결과가 비어 있으면 원래 후보 사용
	if filtered_candidates.is_empty():
		filtered_candidates = candidates

	var selected_pattern = pick_weighted_pattern(filtered_candidates)

	if not selected_pattern.is_empty():
		last_enemy_pattern_key = get_enemy_pattern_key(
			selected_pattern
		)

	return selected_pattern
# 적 패턴 리스트 취합 함수
func add_pattern_candidates(candidates, patterns, owner_type, owner_id):
	if typeof(patterns) != TYPE_ARRAY:
		return

	for pattern in patterns:
		var candidate = make_enemy_pattern_candidate(
			pattern,
			owner_type,
			owner_id
		)

		if candidate.is_empty():
			continue

		candidates.append(candidate)
# 적 패턴 가중치 가져오기 함수
func get_enemy_pattern_weight(pattern):
	if pattern == null:
		return 0

	if typeof(pattern) != TYPE_DICTIONARY:
		return 0

	var weight = int(pattern.get("weight", 100))

	if weight < 0:
		weight = 0

	return weight
# 적 패턴 전체 가중치 계산 함수
func get_total_enemy_pattern_weight(patterns):
	var total_weight = 0

	for pattern in patterns:
		total_weight += get_enemy_pattern_weight(pattern)

	return total_weight
# 적 패턴 기본 랜덤 선택 함수
func pick_random_enemy_pattern(patterns):
	if patterns.size() == 0:
		return {}

	return patterns.pick_random()
# 적 패턴 가중치 롤 값 생성 함수
func roll_enemy_pattern_weight(total_weight):
	if total_weight <= 0:
		return 0

	return randi_range(1, total_weight)
# 적 패턴 가중치 롤 결과 선택 함수
func pick_enemy_pattern_by_weight_roll(patterns, roll):
	var current = 0

	for pattern in patterns:
		current += get_enemy_pattern_weight(pattern)

		if roll <= current:
			return pattern

	return {}
# 적 패턴 가중치 기반 랜덤 선택 함수
func pick_weighted_pattern(patterns):
	if patterns.size() == 0:
		return {}

	var total_weight = get_total_enemy_pattern_weight(patterns)

	if total_weight <= 0:
		return pick_random_enemy_pattern(patterns)

	var roll = roll_enemy_pattern_weight(total_weight)
	var selected_pattern = pick_enemy_pattern_by_weight_roll(patterns, roll)

	if selected_pattern.is_empty():
		return patterns[0]

	return selected_pattern
# 적 피격시 흔들림 함수
func play_enemy_hit_shake():
	if enemy_shake_tween != null and enemy_shake_tween.is_valid():
		enemy_shake_tween.kill()

	set_enemy_visual_offset(Vector2.ZERO)

	enemy_shake_tween = create_tween()
	enemy_shake_tween.tween_method(set_enemy_visual_offset, Vector2.ZERO, Vector2(18, 0), 0.04)
	enemy_shake_tween.tween_method(set_enemy_visual_offset, Vector2(18, 0), Vector2(-18, 0), 0.04)
	enemy_shake_tween.tween_method(set_enemy_visual_offset, Vector2(-18, 0), Vector2(10, 0), 0.04)
	enemy_shake_tween.tween_method(set_enemy_visual_offset, Vector2(10, 0), Vector2.ZERO, 0.04)

	await enemy_shake_tween.finished
	set_enemy_visual_offset(Vector2.ZERO)
	update_hitbox_debug()
# 적 본체 및 파츠 위치 동기화 함수
func set_enemy_visual_offset(offset):
	enemy_sprite.position = enemy_visual_base_position + offset

	for part_id in enemy_part_sprites.keys():
		if not enemy_part_base_positions.has(part_id):
			continue

		var part_sprite = enemy_part_sprites[part_id]

		if part_sprite != null and is_instance_valid(part_sprite):
			part_sprite.position = enemy_part_base_positions[part_id] + offset
# 적 숫자 팝업 공통 함수
func show_enemy_value_popup(value, hitbox, popup_type = "damage", is_weak = false):
	if hitbox == null or typeof(hitbox) != TYPE_DICTIONARY or hitbox.is_empty():
		return

	var label = Label.new()
	if battle_popup_font != null:
		label.add_theme_font_override(
			"font",
			battle_popup_font
		)

	if popup_type == "heal":
		label.text = str(int(value))
	elif is_weak:
		label.text = "WEAK!\n" + str(int(value))
	else:
		label.text = str(int(value))

	label.z_index = 60
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(260, 120)
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 8)

	if popup_type == "heal":
		label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3, 1))
	elif is_weak:
		label.add_theme_color_override("font_color", Color(1, 0.1, 0.1, 1))
	else:
		label.add_theme_color_override("font_color", Color(1, 1, 1, 1))

	var hit_position = get_hitbox_center_position_for_battle_scene(hitbox)

	if popup_type == "heal":
		hit_position += Vector2(randf_range(-18.0, 18.0), randf_range(-8.0, 8.0))

	label.position = hit_position - Vector2(130, 60)
	add_child(label)

	var tween = create_tween()
	tween.tween_property(label, "position", label.position + Vector2(0, -90), 1.0)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.0)

	await tween.finished

	if label != null and is_instance_valid(label):
		label.queue_free()
# 적 피격시 데미지 팝업 함수
func show_damage_popup(damage, is_weak):
	show_enemy_value_popup(damage, last_hitbox_data, "damage", is_weak)
# 적 회복 팝업 대상 hitbox 가져오기 함수
func get_enemy_target_popup_hitbox(target_type, target_id = ""):
	if target_type == "part":
		return get_part_hitbox_by_id(target_id)

	return get_body_hitbox_by_id("")
# 적 회복 팝업 함수
func show_enemy_heal_popup(heal_amount, target_type, target_id = ""):
	if heal_amount <= 0:
		return

	var hitbox = get_enemy_target_popup_hitbox(target_type, target_id)

	if hitbox.is_empty():
		return

	show_enemy_value_popup(heal_amount, hitbox, "heal", false)
# 적 hitbox 기준 팝업 위치 함수
func get_hitbox_center_position_for_battle_scene(hitbox):
	var base_size = enemy_data.get("hitbox_base_size", [667, 1000])
	var enemy_rect = enemy_sprite.get_global_rect()

	var scale_x = enemy_rect.size.x / float(base_size[0])
	var scale_y = enemy_rect.size.y / float(base_size[1])

	var rect_data = hitbox.get("rect", [0, 0, 100, 100])

	var center_global = Vector2(
		enemy_rect.position.x + (rect_data[0] + rect_data[2] / 2.0) * scale_x,
		enemy_rect.position.y + (rect_data[1] + rect_data[3] / 2.0) * scale_y
	)

	var battle_scene_global = get_global_rect().position

	return center_global - battle_scene_global
# 적 피격 데미지 팝업 전용 위치 함수
func get_last_hitbox_center_position_for_battle_scene():
	return get_hitbox_center_position_for_battle_scene(last_hitbox_data)
# 마지막 공격 히트박스 기준 hit 이펙트 위치 함수
func get_last_hitbox_center_position():
	return get_hitbox_center_position_for_hit_effect(
		last_hitbox_data
	)
# 지정한 적 히트박스 기준으로 hit 이펙트 위치 계산 함수
func get_hitbox_center_position_for_hit_effect(hitbox):
	if hitbox == null:
		return Vector2.ZERO

	if typeof(hitbox) != TYPE_DICTIONARY:
		return Vector2.ZERO

	if hitbox.is_empty():
		return Vector2.ZERO

	var base_size = enemy_data.get(
		"hitbox_base_size",
		[667, 1000]
	)

	var enemy_rect = enemy_sprite.get_global_rect()

	var scale_x = (
		enemy_rect.size.x
		/ float(base_size[0])
	)

	var scale_y = (
		enemy_rect.size.y
		/ float(base_size[1])
	)

	var rect_data = hitbox.get(
		"rect",
		[0, 0, 100, 100]
	)

	if typeof(rect_data) != TYPE_ARRAY:
		return Vector2.ZERO

	if rect_data.size() < 4:
		return Vector2.ZERO

	var center_global = Vector2(
		enemy_rect.position.x
		+ (
			float(rect_data[0])
			+ float(rect_data[2]) / 2.0
		) * scale_x,

		enemy_rect.position.y
		+ (
			float(rect_data[1])
			+ float(rect_data[3]) / 2.0
		) * scale_y
	)

	var effect_parent_global = (
		hit_effect
			.get_parent()
			.get_global_rect()
			.position
	)

	return (
		center_global
		- effect_parent_global
		- hit_effect.size / 2.0
	)
# 적 패링 반격 데미지 피격 연출 함수
func set_top_hitbox_as_last_hitbox():
	var hitboxes = get_current_enemy_body_hitboxes()

	if hitboxes.size() == 0:
		return

	var top_hitbox = {}

	for hitbox in hitboxes:
		if not is_valid_body_hitbox_data(hitbox):
			continue

		var rect_data = get_hitbox_rect_data(hitbox)

		if top_hitbox.is_empty():
			top_hitbox = hitbox
			continue

		var top_rect_data = get_hitbox_rect_data(top_hitbox)

		if top_rect_data.size() < 4:
			top_hitbox = hitbox
			continue

		if rect_data[1] < top_rect_data[1]:
			top_hitbox = hitbox

	if top_hitbox.is_empty():
		return

	last_hitbox_data = make_body_hitbox_copy(top_hitbox)
# 적 탄막 피격 범위 가져오는 함수
func get_projectile_hit_rect(projectile, projectile_data):
	var hitbox_data = projectile_data.get("hitbox", {})
	var offset_data = hitbox_data.get("offset", [0, 0])
	var size_data = hitbox_data.get("size", [projectile.size.x, projectile.size.y])

	var offset = Vector2(offset_data[0], offset_data[1])
	var hitbox_size = Vector2(size_data[0], size_data[1])

	var rot = int(round(projectile.rotation_degrees)) % 360
	if rot < 0:
		rot += 360

	# 180도 회전 탄막은 이미지 안의 hitbox 위치도 반전
	if rot == 180:
		offset = Vector2(
			projectile.size.x - offset.x - hitbox_size.x,
			projectile.size.y - offset.y - hitbox_size.y
		)

	var parent_global = projectile.get_parent().get_global_rect().position

	return Rect2(
		parent_global + projectile.position + offset,
		hitbox_size
	)
# 적 본체 히트박스 찾는 함수
func get_body_hitbox_by_id(hitbox_id):
	var hitboxes = get_current_enemy_body_hitboxes()

	for hitbox in hitboxes:
		if not is_valid_body_hitbox_data(hitbox):
			continue

		if str(hitbox.get("id", "")) == str(hitbox_id):
			return make_body_hitbox_copy(hitbox)

	for hitbox in hitboxes:
		if is_valid_body_hitbox_data(hitbox):
			return make_body_hitbox_copy(hitbox)

	return {}
# 적 파츠 히트박스 찾는 함수
func get_part_hitbox_by_id(part_id):
	var hitbox = get_enemy_part_hitbox_by_part_id(part_id)

	if hitbox.is_empty():
		return {}

	var copied_hitbox = hitbox.duplicate(true)
	copied_hitbox["target_type"] = "part"
	copied_hitbox["part_id"] = part_id

	return copied_hitbox
# 적 크기 세팅 함수
func apply_enemy_visual_settings():
	enemy_sprite.size = enemy_sprite_default_size
	enemy_sprite.position = enemy_sprite_default_position

	if enemy_data.has("enemy_size"):
		var size_data = enemy_data["enemy_size"]
		enemy_sprite.size = Vector2(size_data[0], size_data[1])

	if enemy_data.has("enemy_position"):
		var pos_data = enemy_data["enemy_position"]
		enemy_sprite.position = Vector2(pos_data[0], pos_data[1])
	
	enemy_visual_base_position = enemy_sprite.position
# 현재 적의 parts 배열 가져오기 함수
func get_current_enemy_parts_data():
	if enemy_data.is_empty():
		return []

	var parts = enemy_data.get("parts", [])

	if typeof(parts) != TYPE_ARRAY:
		return []

	return parts
# 적 파츠 데이터가 유효한지 확인하는 함수
func is_valid_enemy_part_data(part):
	if part == null:
		return false

	if typeof(part) != TYPE_DICTIONARY:
		return false

	if str(part.get("id", "")) == "":
		return false

	return true
# 적 파츠 ID 가져오기 함수
func get_enemy_part_id_from_data(part):
	if not is_valid_enemy_part_data(part):
		return ""

	return str(part.get("id", ""))
# 적 파츠 이름 가져오기 함수
func get_enemy_part_name_from_data(part, fallback_name = "부위"):
	if part == null:
		return fallback_name

	if typeof(part) != TYPE_DICTIONARY:
		return fallback_name

	return str(part.get("name", fallback_name))
# 적 파츠 최대 체력 가져오기 함수
func get_enemy_part_max_hp_from_data(part):
	if part == null:
		return 1

	if typeof(part) != TYPE_DICTIONARY:
		return 1

	var max_hp = int(part.get("max_hp", 1))

	if max_hp < 1:
		max_hp = 1

	return max_hp
# 적 파츠 이미지 경로 가져오기 함수
func get_enemy_part_image_path_from_data(part):
	if part == null:
		return ""

	if typeof(part) != TYPE_DICTIONARY:
		return ""

	return str(part.get("image", ""))
# 적 파츠 위치 데이터 가져오기 함수
func get_enemy_part_position_data(part):
	if part == null:
		return [0, 0]

	if typeof(part) != TYPE_DICTIONARY:
		return [0, 0]

	var position_data = part.get("position", [0, 0])

	if typeof(position_data) != TYPE_ARRAY:
		return [0, 0]

	if position_data.size() < 2:
		return [0, 0]

	return position_data
# 적 파츠 크기 데이터 가져오기 함수
func get_enemy_part_size_data(part):
	if part == null:
		return []

	if typeof(part) != TYPE_DICTIONARY:
		return []

	var size_data = part.get("size", [])

	if typeof(size_data) != TYPE_ARRAY:
		return []

	if size_data.size() < 2:
		return []

	return size_data
# 적 파츠 z_index 가져오기 함수
func get_enemy_part_z_index_from_data(part):
	if part == null:
		return 20

	if typeof(part) != TYPE_DICTIONARY:
		return 20

	return int(part.get("z_index", 20))
# 적 히트박스 기준 크기 가져오기 함수
func get_enemy_hitbox_base_size():
	var base_size = enemy_data.get(
		"hitbox_base_size",
		[enemy_sprite.size.x, enemy_sprite.size.y]
	)

	if typeof(base_size) != TYPE_ARRAY:
		return Vector2(enemy_sprite.size.x, enemy_sprite.size.y)

	if base_size.size() < 2:
		return Vector2(enemy_sprite.size.x, enemy_sprite.size.y)

	var base_width = float(base_size[0])
	var base_height = float(base_size[1])

	if base_width <= 0:
		base_width = enemy_sprite.size.x

	if base_height <= 0:
		base_height = enemy_sprite.size.y

	if base_width <= 0:
		base_width = 1

	if base_height <= 0:
		base_height = 1

	return Vector2(base_width, base_height)
# 현재 적 이미지 크기 대비 히트박스 스케일 가져오기 함수
func get_enemy_hitbox_scale():
	var base_size = get_enemy_hitbox_base_size()

	return Vector2(
		enemy_sprite.size.x / base_size.x,
		enemy_sprite.size.y / base_size.y
	)
# part_id 기준으로 적 파츠 데이터 가져오기 함수
func get_enemy_part_data_by_id(part_id):
	if part_id == "":
		return {}

	if not enemy_parts.has(part_id):
		return {}

	var part = enemy_parts[part_id]

	if typeof(part) != TYPE_DICTIONARY:
		return {}

	return part
# 파츠 데이터에서 hitbox Dictionary 가져오기 함수
func get_enemy_part_hitbox_from_data(part):
	if part == null:
		return {}

	if typeof(part) != TYPE_DICTIONARY:
		return {}

	var hitbox = part.get("hitbox", {})

	if typeof(hitbox) != TYPE_DICTIONARY:
		return {}

	return hitbox
# part_id 기준으로 적 파츠 hitbox Dictionary 가져오기 함수
func get_enemy_part_hitbox_by_part_id(part_id):
	var part = get_enemy_part_data_by_id(part_id)

	if part.is_empty():
		return {}

	return get_enemy_part_hitbox_from_data(part)
# hitbox 데이터에서 rect 배열 가져오기 함수
func get_hitbox_rect_data(hitbox):
	if hitbox == null:
		return []

	if typeof(hitbox) != TYPE_DICTIONARY:
		return []

	var rect_data = hitbox.get("rect", [])

	if typeof(rect_data) != TYPE_ARRAY:
		return []

	if rect_data.size() < 4:
		return []

	return rect_data
# 현재 적 본체 hitboxes 배열 가져오기 함수
func get_current_enemy_body_hitboxes():
	if enemy_data.is_empty():
		return []

	var hitboxes = enemy_data.get("hitboxes", [])

	if typeof(hitboxes) != TYPE_ARRAY:
		return []

	return hitboxes
# 본체 hitbox 데이터가 유효한지 확인하는 함수
func is_valid_body_hitbox_data(hitbox):
	if hitbox == null:
		return false

	if typeof(hitbox) != TYPE_DICTIONARY:
		return false

	var rect_data = get_hitbox_rect_data(hitbox)

	if rect_data.size() < 4:
		return false

	return true
# 본체 hitbox 복사본 생성 함수
func make_body_hitbox_copy(hitbox):
	if not is_valid_body_hitbox_data(hitbox):
		return {}

	var copied_hitbox = hitbox.duplicate(true)
	copied_hitbox["target_type"] = "body"

	return copied_hitbox
# hitbox rect를 실제 전역 Rect2로 변환하는 함수
func make_scaled_hitbox_rect(enemy_rect, rect_data):
	var hitbox_scale = get_enemy_hitbox_scale()

	return Rect2(
		enemy_rect.position.x + rect_data[0] * hitbox_scale.x,
		enemy_rect.position.y + rect_data[1] * hitbox_scale.y,
		rect_data[2] * hitbox_scale.x,
		rect_data[3] * hitbox_scale.y
	)
# 적 파츠 생성 함수
func setup_enemy_parts():
	clear_enemy_parts()

	enemy_parts.clear()
	enemy_part_hp.clear()
	destroyed_parts.clear()
	damage_destroyed_parts.clear()
	activated_enemy_parts.clear()
	pending_enemy_part_destroy_events.clear()
	enemy_parts_destroy_event_use_counts.clear()
	enemy_part_base_positions.clear()

	var parts = get_current_enemy_parts_data()

	for part in parts:
		if not is_valid_enemy_part_data(part):
			continue

		var part_id = get_enemy_part_id_from_data(part)

		enemy_parts[part_id] = part
		enemy_part_hp[part_id] = get_enemy_part_max_hp_from_data(part)

		# 처음부터 활성화할 부위인지 확인
		# 옵션이 없으면 기존처럼 활성화
		var initially_active = bool(part.get("initially_active", true))

		# 초기 비활성 부위는 파괴 상태로 등록
		# 이후 revive_part 효과를 통해 활성화할 수 있다.
		if not initially_active:
			enemy_part_hp[part_id] = 0
			destroyed_parts.append(part_id)
		else:
			activated_enemy_parts[part_id] = true

		var part_image_path = get_enemy_part_image_path_from_data(part)
		var part_texture = load_texture_by_path(
			part_image_path,
			"enemy part image / " + str(enemy_id) + " / " + str(part_id)
		)

		if part_texture == null:
			continue

		var part_sprite = TextureRect.new()
		part_sprite.name = "EnemyPart_" + part_id
		part_sprite.texture = part_texture
		part_sprite.modulate.a = 1.0
		part_sprite.visible = initially_active
		
		part_sprite.ignore_texture_size = true
		part_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		part_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var base_size = enemy_data.get("hitbox_base_size", [enemy_sprite.size.x, enemy_sprite.size.y])
		var base_width = float(base_size[0])
		var base_height = float(base_size[1])

		var scale_x = enemy_sprite.size.x / base_width
		var scale_y = enemy_sprite.size.y / base_height

		var size_data = get_enemy_part_size_data(part)

		if size_data.size() >= 2:
			part_sprite.size = Vector2(
				size_data[0] * scale_x,
				size_data[1] * scale_y
			)
		else:
			part_sprite.size = enemy_sprite.size

		var position_data = get_enemy_part_position_data(part)

		part_sprite.position = enemy_sprite.position + Vector2(
			position_data[0] * scale_x,
			position_data[1] * scale_y
		)
		
		enemy_part_base_positions[part_id] = part_sprite.position
		part_sprite.z_index = get_enemy_part_z_index_from_data(part)

		enemy_sprite.get_parent().add_child(part_sprite)
		enemy_part_sprites[part_id] = part_sprite
# 적 파츠 제거 함수
func clear_enemy_parts():
	for part_id in enemy_part_sprites.keys():
		var sprite = enemy_part_sprites[part_id]

		if sprite != null and is_instance_valid(sprite):
			sprite.queue_free()

	enemy_part_sprites.clear()
# 적 파츠 피격 함수
func apply_player_attack_part_hit(hitbox):
	last_hitbox_data = hitbox

	var part_id = hitbox.get("part_id", "")

	if part_id == "":
		return

	if destroyed_parts.has(part_id):
		return

	var hitbox_name = hitbox.get("name", "부위")
	var damage_result = make_player_attack_damage_result(hitbox)
	var damage = get_player_attack_result_damage(damage_result)
	var is_weak = is_player_attack_result_weak(damage_result)
	var is_critical = is_player_attack_result_critical(damage_result)
	var is_no_damage = is_player_attack_result_no_damage(damage_result)

	play_player_attack_hit_sound(is_weak, is_critical, is_no_damage)
	var actual_damage = apply_player_attack_damage_to_part(part_id, damage)
	record_pending_reflected_damage("part", part_id, actual_damage)

	play_player_attack_hit_feedback(
		damage,
		(is_weak or is_critical) and not is_no_damage
	)

	print(part_id, " HP: ", enemy_part_hp[part_id])

	process_part_destroy_after_player_attack(
		part_id,
		hitbox_name,
		damage,
		is_critical,
		is_no_damage
	)
# 적 피격 연출 비동기 시작 함수
func start_enemy_hit_feedback():
	var hit_position = get_last_hitbox_center_position()
	spawn_hit_effect(hit_position)
	play_enemy_hit_shake()
# 지정한 적 히트박스 위치에 hit 이펙트 생성 함수
func spawn_hit_effect_for_hitbox(hitbox):
	if hitbox == null:
		return

	if typeof(hitbox) != TYPE_DICTIONARY:
		return

	if hitbox.is_empty():
		return

	# 이미 파괴된 파츠에는 이펙트를 만들지 않는다.
	if str(hitbox.get("target_type", "body")) == "part":
		var part_id = str(
			hitbox.get(
				"part_id",
				""
			)
		)

		if part_id == "":
			return

		if destroyed_parts.has(part_id):
			return

	var effect_position = (
		get_hitbox_center_position_for_hit_effect(
			hitbox
		)
	)

	spawn_hit_effect(effect_position)
# 적 타격 이펙트 노드 생성 함수
func spawn_hit_effect(effect_position):
	var effect = TextureRect.new()
	effect.size = hit_effect.size
	effect.position = effect_position
	effect.z_index = hit_effect.z_index
	effect.ignore_texture_size = true
	effect.stretch_mode = hit_effect.stretch_mode
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.visible = true

	hit_effect.get_parent().add_child(effect)

	play_spawned_hit_effect(effect)
# 적 생성된 타격 이펙트 프레임 재생 함수
func play_spawned_hit_effect(effect):
	for path in hit_frames:
		# 전투 씬이나 이펙트가 제거됐다면 즉시 종료
		if not is_inside_tree():
			return

		if effect == null or not is_instance_valid(effect):
			return

		if not effect.is_inside_tree():
			return

		effect.texture = get_cached_battle_texture(
			path,
			"hit effect"
		)

		var tree = get_tree()

		if tree == null:
			return

		await tree.create_timer(0.05).timeout

	if effect != null and is_instance_valid(effect):
		effect.queue_free()
# 적 파츠 파괴 함수
func destroy_enemy_part(part_id, custom_text = "", destroyed_by_damage = true):
	if destroyed_parts.has(part_id):
		return

	if enemy_part_hp.has(part_id):
		enemy_part_hp[part_id] = 0

	destroyed_parts.append(part_id)
	if destroyed_by_damage and enemy_parts.has(part_id):
		damage_destroyed_parts[part_id] = true
		queue_enemy_part_destroy_event(part_id)
	else:
		damage_destroyed_parts.erase(part_id)
	enemy_damage_reflect_states.erase(get_enemy_reflect_target_key("part", part_id))

	if enemy_part_sprites.has(part_id):
		var sprite = enemy_part_sprites[part_id]

		if sprite != null and is_instance_valid(sprite):
			sprite.visible = false

	if custom_text != "":
		set_battle_text(custom_text)
	else:
		set_battle_text(get_enemy_part_destroy_text(part_id))

	update_hitbox_debug()
	update_debug_hp_labels()
# 파츠 파괴 이벤트 배열 조회 (기존 적에게 설정이 없으면 아무것도 예약하지 않는다.)
func get_enemy_parts_destroyed_events():
	var events = enemy_data.get("on_parts_destroyed_effects", [])
	if typeof(events) != TYPE_ARRAY:
		return []
	return events
# 실제 파괴된 파츠 기록. 비활성/버프 만료는 이 함수에 도달하지 않는다.
func queue_enemy_part_destroy_event(part_id):
	var part = get_enemy_part_data_by_id(part_id)
	var effects = part.get("on_destroy_effects", [])
	var has_part_effects = typeof(effects) == TYPE_ARRAY and not effects.is_empty()
	if has_part_effects or not get_enemy_parts_destroyed_events().is_empty():
		pending_enemy_part_destroy_events.append(part_id)
# 파츠 파괴 효과 배열 실행. owner는 파괴된 파츠 또는 본체로 명시한다.
func apply_enemy_part_destroy_event_effects(effects, owner_type, owner_id):
	if typeof(effects) != TYPE_ARRAY:
		return
	var phase_revision = enemy_phase_revision
	var owner_context = {"owner_type": owner_type, "owner_id": owner_id}
	for effect in effects:
		if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
			return
		if is_enemy_body_defeated() or player_hp <= 0:
			return
		if typeof(effect) != TYPE_DICTIONARY:
			continue
		var effect_type = str(effect.get("type", ""))
		if effect_type == "self_damage":
			# 재귀적인 큐 처리와 중복 사망 판정을 막는다. 바깥 피해 흐름에서 처리한다.
			await apply_enemy_self_damage_effect(effect, owner_context, false)
		elif effect_type in ["change_phase", "damage_player", "force_pattern", "damage_taken_multiplier"]:
			await apply_enemy_pattern_start_effect(effect)
		else:
			push_warning("지원하지 않는 파츠 파괴 효과: " + effect_type)
# 현재 조건을 만족하는 본체 단위 파괴 이벤트의 인덱스 조회
func find_next_enemy_parts_destroyed_event(events, fired_this_batch):
	for event_index in range(events.size()):
		if fired_this_batch.has(event_index):
			continue
		var event_data = events[event_index]
		if typeof(event_data) != TYPE_DICTIONARY:
			continue
		var condition = event_data.get("parts_condition", {})
		var effects = event_data.get("effects", [])
		if typeof(condition) != TYPE_DICTIONARY or condition.is_empty():
			continue
		if typeof(effects) != TYPE_ARRAY or effects.is_empty():
			continue
		var max_uses = int(event_data.get("max_uses", 1))
		var used = int(enemy_parts_destroy_event_use_counts.get(event_index, 0))
		if max_uses > 0 and used >= max_uses:
			continue
		if is_enemy_pattern_parts_condition_met(event_data):
			return event_index
	return -1
# 현재 피해 묶음이 끝난 안전한 지점에서 파괴 이벤트를 처리한다.
# false: 페이즈 전환/전투 종료로 호출자의 이전 턴을 중단해야 한다.
# true: 정상 진행 또는 본체 사망 (호출자가 기존 사망 판정을 수행한다).
func process_pending_enemy_part_destroy_events():
	if pending_enemy_part_destroy_events.is_empty():
		return true
	var phase_revision = enemy_phase_revision
	var fired_this_batch = {}
	var events = get_enemy_parts_destroyed_events()

	while true:
		if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
			return false
		if is_enemy_body_defeated() or player_hp <= 0:
			pending_enemy_part_destroy_events.clear()
			return true

		# 개별 파츠 효과를 파괴 순서대로 처리한다. 연쇄 파괴도 같은 큐에 추가된다.
		if not pending_enemy_part_destroy_events.is_empty():
			var part_id = pending_enemy_part_destroy_events.pop_front()
			var part = get_enemy_part_data_by_id(part_id)
			await apply_enemy_part_destroy_event_effects(part.get("on_destroy_effects", []), "part", part_id)
			continue

		# 개별 효과가 모두 끝난 시점의 파츠 상태로 본체 단위 조건을 검사한다.
		var event_index = find_next_enemy_parts_destroyed_event(events, fired_this_batch)
		if event_index < 0:
			return true
		fired_this_batch[event_index] = true
		enemy_parts_destroy_event_use_counts[event_index] = int(
			enemy_parts_destroy_event_use_counts.get(event_index, 0)
		) + 1
		await apply_enemy_part_destroy_event_effects(events[event_index].get("effects", []), "body", "")

	return true
# 페이즈 전환 방식 (옵션 미작성 시 기존 HP 0 전환 유지)
func get_enemy_phase_transition_mode():
	var mode = str(enemy_data.get("phase_transition_mode", "on_death"))
	if mode == "conditional":
		return "conditional"
	return "on_death"
# 적 패턴으로 살아 있는 상태에서 전환할 수 있는지 검사
func can_change_enemy_phase_by_pattern():
	if battle_ended or game_over_started or enemy_phase_changing:
		return false
	if player_hp <= 0 or is_enemy_body_defeated():
		return false
	if get_enemy_phase_transition_mode() != "conditional":
		return false
	var next_enemy_id = get_next_phase_enemy_id()
	if next_enemy_id == "" or next_enemy_id == enemy_id:
		return false
	return not get_enemy_data_by_id(next_enemy_id).is_empty()
# 적 체력 0 이하 처리 함수
func handle_enemy_defeated():
	if battle_ended or game_over_started or enemy_phase_changing:
		return

	# 조건부 전환 적은 본체 HP가 0이면 다음 페이즈를 건너뛰고 승리한다.
	if get_enemy_phase_transition_mode() == "on_death" and has_next_enemy_phase():
		var phase_changed = await change_enemy_phase()

		if phase_changed:
			return

	await win_battle()
# 페이즈 전환 텍스트 생성 함수
func get_phase_transition_text():
	return str(enemy_data.get(
		"phase_transition_text",
		"어둠속에서 무언가가 다시 나타나기 시작한다..."
	))
# 페이즈 전환 텍스트 표시 함수
func show_phase_transition_text():
	set_battle_text_with_accept(get_phase_transition_text())
	await wait_for_accept_input()
# 현재 적 등장 텍스트 표시 함수
func show_current_enemy_encounter_text():
	set_battle_text_with_accept(get_current_enemy_encounter_text())
	await wait_for_accept_input()
# 새 페이즈의 시작 HP 계산 함수
func calculate_next_phase_start_hp(hp_mode, previous_hp, previous_max_hp, next_max_hp):
	# 사망 후 전환은 체력 유지 옵션에 관계없이 기존처럼 최대 체력으로 시작한다.
	if previous_hp <= 0:
		return next_max_hp
	if hp_mode == "keep_current":
		return clampi(int(previous_hp), 1, int(next_max_hp))
	if hp_mode == "keep_ratio" and previous_max_hp > 0:
		var hp_ratio = float(previous_hp) / float(previous_max_hp)
		return clampi(int(round(hp_ratio * next_max_hp)), 1, int(next_max_hp))
	return next_max_hp
# 적 페이즈 전환 함수
func change_enemy_phase():
	if battle_ended or game_over_started or enemy_phase_changing:
		return false

	var next_enemy_id = get_next_phase_enemy_id()

	if next_enemy_id == "":
		return false

	var next_enemy_data = get_enemy_data_by_id(next_enemy_id, true)

	if next_enemy_data.is_empty():
		return false

	# 이전 페이즈의 체력 및 옵션을 데이터 교체 전에 보관한다.
	var previous_hp = enemy_hp
	var previous_max_hp = enemy_max_hp
	var hp_mode = str(enemy_data.get("phase_transition_hp_mode", "full"))

	enemy_phase_changing = true
	enemy_phase_revision += 1
	is_player_turn = false
	end_enemy_attack_wait()
	reset_player_action_modes()
	reset_weapon_action_visual()
	set_action_buttons_disabled(true)

	# 1. 페이즈1 쪽 전환 텍스트 표시
	await show_phase_transition_text()

	# 2. 암전
	await fade_to_black(2)

	# 3. 페이즈1 파츠 제거
	clear_enemy_parts()

	# 4. 페이즈2 적 데이터로 교체
	enemy_id = next_enemy_id
	enemy_data = next_enemy_data

	# 새 페이즈에서는 턴 조건/사용 횟수/반사 상태를 새로 계산한다.
	clear_current_enemy_pattern()
	reset_enemy_special_pattern_runtime_state()

	# 페이즈2 적 체력에도 현재 난이도 배율을 적용한다.
	enemy_max_hp = get_adjusted_enemy_max_hp(enemy_data)
	enemy_hp = calculate_next_phase_start_hp(
		hp_mode, previous_hp, previous_max_hp, enemy_max_hp
	)

	# 5. 페이즈2 BGM 갱신
	await update_battle_bgm()

	# 6. 페이즈2 이미지/파츠/히트박스 갱신
	setup_battle_enemy_visual()
	setup_battle_enemy_background()
	setup_battle_enemy_ui()

	# 7. 밝아짐
	await fade_from_black(0.6)

	# 8. 페이즈2 등장 효과음
	play_enemy_encounter_sound()

	# 9. 페이즈2 encounter_text 표시 후 Space 대기
	await show_current_enemy_encounter_text()

	# 10. Space를 누른 뒤에야 페이즈2 확정 패턴 경고문 표시
	enemy_phase_changing = false
	await start_enemy_turn_with_forced_pattern()
	
	return true
# 적 패턴 경고 텍스트 생성 함수
func get_enemy_pattern_warning_text(pattern):
	if pattern == null:
		return get_current_enemy_name() + " 이(가) 공격하려고 한다..."

	if typeof(pattern) != TYPE_DICTIONARY:
		return get_current_enemy_name() + " 이(가) 공격하려고 한다..."

	return str(pattern.get(
		"warning_text",
		get_current_enemy_name() + " 이(가) 공격하려고 한다..."
	))
# 적 패턴 데이터 유효성 확인 함수
func is_valid_enemy_pattern_data(pattern):
	if pattern == null:
		return false

	if typeof(pattern) != TYPE_DICTIONARY:
		return false

	return true
# 현재 적 패턴 초기화 함수
func clear_current_enemy_pattern():
	current_enemy_pattern = {}
# 현재 적 패턴 설정 함수
func set_current_enemy_pattern(pattern):
	if not is_valid_enemy_pattern_data(pattern):
		clear_current_enemy_pattern()
		return

	current_enemy_pattern = pattern.duplicate(true)
# 현재 적 패턴 존재 여부 확인 함수
func has_current_enemy_pattern():
	if current_enemy_pattern == null:
		return false

	if typeof(current_enemy_pattern) != TYPE_DICTIONARY:
		return false

	return not current_enemy_pattern.is_empty()
# 현재 적 패턴 경고 텍스트 표시 함수
func show_current_enemy_pattern_warning_text():
	show_enemy_pattern_warning_text(current_enemy_pattern)
# 일반 적 턴 패턴 적용 함수
func apply_normal_enemy_turn_pattern():
	var pattern = pop_next_forced_enemy_pattern()
	if pattern.is_empty():
		pattern = choose_enemy_pattern()
	else:
		last_enemy_pattern_key = get_enemy_pattern_key(pattern)

	set_current_enemy_pattern(pattern)
	show_current_enemy_pattern_warning_text()
# 적 패턴 경고 텍스트 표시 함수
func show_enemy_pattern_warning_text(pattern):
	set_battle_text_with_accept(get_enemy_pattern_warning_text(pattern))
	play_enemy_pattern_effect_sound(pattern)
# 페이즈 시작 강제 패턴 ID 가져오기 함수
func get_phase_start_pattern_id():
	if enemy_data.is_empty():
		return ""

	return str(enemy_data.get("phase_start_pattern_id", ""))
# 페이즈 시작 강제 패턴 존재 여부 확인 함수
func has_phase_start_pattern():
	return get_phase_start_pattern_id() != ""
# 적 패턴 ID 일치 여부 확인 함수
func is_enemy_pattern_id_match(pattern, pattern_id):
	if pattern == null:
		return false

	if typeof(pattern) != TYPE_DICTIONARY:
		return false

	return str(pattern.get("id", "")) == str(pattern_id)
# 적 페이즈 전환 확정 패턴 사용 함수
func start_enemy_turn_with_forced_pattern():
	if not has_phase_start_pattern():
		start_enemy_turn()
		return

	var pattern = get_phase_start_pattern_data()

	if pattern.is_empty():
		start_enemy_turn()
		return

	prepare_phase_start_forced_enemy_turn()
	apply_phase_start_forced_pattern(pattern)
# 페이즈 시작 강제 패턴 데이터 가져오기 함수
func get_phase_start_pattern_data():
	var pattern_id = get_phase_start_pattern_id()

	if pattern_id == "":
		return {}

	return get_enemy_pattern_by_id(pattern_id)
# 페이즈 시작 강제 패턴 소유자 정보 적용 함수
func apply_phase_start_pattern_owner_data(pattern):
	if pattern.is_empty():
		return {}

	var copied_pattern = pattern.duplicate(true)
	copied_pattern["owner_type"] = "body"
	copied_pattern["owner_id"] = ""

	return copied_pattern
# 페이즈 시작 강제 패턴 적 턴 상태 준비 함수
func prepare_phase_start_forced_enemy_turn():
	advance_enemy_phase_turn_count()
	is_player_turn = false
	start_enemy_attack_wait()
	set_action_buttons_disabled(true)
# 페이즈 시작 강제 패턴 적용 함수
func apply_phase_start_forced_pattern(pattern):
	var forced_pattern = apply_phase_start_pattern_owner_data(pattern)

	set_current_enemy_pattern(forced_pattern)
	show_current_enemy_pattern_warning_text()
# 적 페이즈 전환 확정 패턴 탐색 함수
func get_enemy_pattern_by_id(pattern_id):
	if pattern_id == "":
		return {}

	for pattern in get_current_enemy_body_patterns():
		if is_enemy_pattern_id_match(pattern, pattern_id):
			return pattern.duplicate(true)

	return {}
# 강제 패턴 예약 가능 여부 (본체 패턴만 참조, 일반 weight/조건과 독립)
func can_queue_enemy_forced_pattern(effect):
	if should_stop_after_enemy_attack() or enemy_phase_changing or enemy_hp <= 0 or player_hp <= 0:
		return false
	var pattern_id = str(effect.get("pattern_id", ""))
	var pattern = get_enemy_pattern_by_id(pattern_id)
	if pattern.is_empty():
		return false
	pattern = apply_phase_start_pattern_owner_data(pattern)
	return is_enemy_pattern_use_limit_met(pattern)
# 강제 패턴은 현재 행동에서 재귀 호출하지 않고 다음 적 턴에 예약한다.
func queue_enemy_forced_pattern(effect):
	if not can_queue_enemy_forced_pattern(effect):
		return false
	pending_forced_enemy_pattern_ids.append(str(effect.get("pattern_id", "")))
	return true
# FIFO로 적 턴당 한 개 사용. 현재 실행할 수 없는 예약은 버리고 다음 후보를 확인한다.
func pop_next_forced_enemy_pattern():
	while not pending_forced_enemy_pattern_ids.is_empty():
		var pattern_id = pending_forced_enemy_pattern_ids.pop_front()
		var pattern = get_enemy_pattern_by_id(pattern_id)
		if pattern.is_empty():
			continue
		pattern = apply_phase_start_pattern_owner_data(pattern)
		# 강제 패턴은 weight, priority, turn/hp/parts 조건을 건너뛴다.
		# 단, 사용 제한과 시작 효과의 실제 사용 가능 여부는 유지한다.
		if not is_enemy_pattern_use_limit_met(pattern):
			continue
		if not are_enemy_pattern_start_effects_available(pattern):
			continue
		return pattern
	return {}
# 승리 보상과 플래그를 가져올 적 데이터 (기본값은 현재 페이즈)
func get_victory_reward_enemy_data():
	var reward_enemy_id = str(enemy_data.get("victory_reward_enemy_id", ""))
	if reward_enemy_id == "":
		return enemy_data

	var reward_enemy_data = get_enemy_data_by_id(reward_enemy_id)
	if reward_enemy_data.is_empty():
		push_warning("승리 보상 적 ID가 올바르지 않음: " + reward_enemy_id)
		return enemy_data

	return reward_enemy_data
# 적 처치 플래그 계산 함수
func calculate_enemy_defeat_flags(reward_enemy_data):
	var result_flags = []

	for flag_id in reward_enemy_data.get("defeat_flags", []):
		if flag_id == "":
			continue

		result_flags.append(flag_id)

	return result_flags
# 적 본체 HP 보정 함수
func clamp_enemy_body_hp():
	if enemy_hp < 0:
		enemy_hp = 0

	if enemy_hp > enemy_max_hp:
		enemy_hp = enemy_max_hp
# 적 파츠 HP 보정 함수
func clamp_enemy_part_hp(part_id):
	if not enemy_part_hp.has(part_id):
		return

	var part = get_enemy_part_data_by_id(part_id)
	var part_max_hp = get_enemy_part_max_hp_from_data(part)

	enemy_part_hp[part_id] = clamp(
		int(enemy_part_hp[part_id]),
		0,
		part_max_hp
	)
# 적 특수 패턴 런타임 상태 초기화 함수
func reset_enemy_special_pattern_runtime_state():
	pending_forced_enemy_pattern_ids.clear()
	enemy_phase_turn_count = 0
	enemy_pattern_use_counts.clear()
	enemy_damage_reflect_states.clear()
	enemy_body_damage_multiplier = 1.0
	enemy_body_damage_until_turn = -1
	enemy_counter_damage_until_turn = -1
	pending_reflected_damage = 0
	pending_reflection_trigger_effect.clear()
	enemy_turn_total_heal = 0
	enemy_turn_life_drain_sound_played = false
	last_enemy_pattern_key = ""
# 현재 패턴 사용 횟수 기록 함수
func register_current_enemy_pattern_use():
	if not has_current_enemy_pattern():
		return

	var pattern_key = get_enemy_pattern_key(current_enemy_pattern)

	if pattern_key == "":
		return

	enemy_pattern_use_counts[pattern_key] = int(
		enemy_pattern_use_counts.get(pattern_key, 0)
	) + 1
# 현재 패턴 시작 효과 배열 가져오기 함수
func get_current_enemy_pattern_start_effects():
	if not has_current_enemy_pattern():
		return []

	var effects = current_enemy_pattern.get("start_effects", [])

	if typeof(effects) != TYPE_ARRAY:
		return []

	return effects
# 현재 패턴 플레이어 적중 효과 배열 가져오기 함수
func get_current_enemy_pattern_player_hit_effects():
	if not has_current_enemy_pattern():
		return []

	var effects = current_enemy_pattern.get("on_player_hit_effects", [])

	if typeof(effects) != TYPE_ARRAY:
		return []

	return effects
# 적 패턴 효과음 재생 함수
func play_enemy_pattern_effect_sound(effect, use_trigger_sound = false):
	if effect == null or typeof(effect) != TYPE_DICTIONARY:
		return null

	var path_key = "trigger_sound" if use_trigger_sound else "sound"
	var volume_key = "trigger_sound_volume_db" if use_trigger_sound else "sound_volume_db"
	var sound_path = str(effect.get(path_key, ""))

	if sound_path == "":
		return null

	if not ResourceLoader.exists(sound_path):
		push_warning("적 패턴 효과음 리소스가 없음: " + sound_path)
		return null

	var stream = load(sound_path)

	if stream == null:
		push_warning("적 패턴 효과음 로드 실패: " + sound_path)
		return null

	var sound = AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = float(effect.get(volume_key, effect.get("sound_volume_db", 0.0)))
	sound.set_meta("base_volume_db", sound.volume_db)
	apply_sfx_volume_to_player(sound)
	add_child(sound)
	sound.finished.connect(Callable(sound, "queue_free"))
	sound.play()

	return sound
# 적 패턴 효과음 대기 옵션 처리 함수
func wait_enemy_pattern_effect_sound_if_needed(effect, sound):
	if sound == null or not is_instance_valid(sound):
		return

	if not bool(effect.get("sound_wait", false)):
		return

	await sound.finished
# 적 패턴 효과 텍스트 표시 함수
func show_enemy_pattern_effect_text(effect, fallback_text = ""):
	var effect_text = str(effect.get("text", fallback_text))

	if effect_text == "":
		return

	await show_battle_text_for_seconds(
		effect_text,
		float(effect.get("text_duration", 0.9))
	)
# 적 파츠 재생 함수
func revive_enemy_part(part_id, effect):
	if not enemy_parts.has(part_id):
		return false

	if not destroyed_parts.has(part_id):
		return false

	var part = get_enemy_part_data_by_id(part_id)
	var part_max_hp = get_enemy_part_max_hp_from_data(part)
	var revive_hp = int(effect.get("hp", 0))

	if revive_hp <= 0:
		var hp_percent = float(effect.get("hp_percent", 100.0))
		revive_hp = int(round(float(part_max_hp) * hp_percent / 100.0))

	revive_hp = clamp(revive_hp, 1, part_max_hp)
	enemy_part_hp[part_id] = revive_hp
	destroyed_parts.erase(part_id)
	damage_destroyed_parts.erase(part_id)
	activated_enemy_parts[part_id] = true

	if enemy_part_sprites.has(part_id):
		var sprite = enemy_part_sprites[part_id]

		if sprite != null and is_instance_valid(sprite):
			sprite.visible = true
			sprite.modulate.a = 0.0

			var duration = max(0.0, float(effect.get("effect_duration", 0.6)))

			if duration > 0.0:
				var tween = create_tween()
				tween.tween_property(sprite, "modulate:a", 1.0, duration)
				await tween.finished
			else:
				sprite.modulate.a = 1.0

	update_hitbox_debug()
	update_debug_hp_labels()
	return true
# 적 파츠 제거 패턴 연출 함수
func remove_enemy_part_by_pattern(part_id, effect):
	if not enemy_part_hp.has(part_id):
		return false

	if destroyed_parts.has(part_id):
		return false

	if enemy_part_sprites.has(part_id):
		var sprite = enemy_part_sprites[part_id]

		if sprite != null and is_instance_valid(sprite):
			var duration = max(0.0, float(effect.get("effect_duration", 0.45)))

			if duration > 0.0:
				var tween = create_tween()
				tween.tween_property(sprite, "modulate:a", 0.0, duration)
				await tween.finished

	destroy_enemy_part(part_id, str(effect.get("text", "")), false)

	var text_duration = max(0.0, float(effect.get("text_duration", 0.9)))

	if text_duration > 0.0:
		await get_tree().create_timer(text_duration).timeout

	return true
# 적 본체 회복 함수
func heal_enemy_body(amount):
	if amount <= 0 or enemy_hp <= 0:
		return 0

	var before_hp = enemy_hp
	enemy_hp += amount
	clamp_enemy_body_hp()
	update_enemy_hp_ui()

	return max(0, enemy_hp - before_hp)
# 적 파츠 회복 함수
func heal_enemy_part(part_id, amount):
	if amount <= 0:
		return 0

	if not enemy_part_hp.has(part_id) or destroyed_parts.has(part_id):
		return 0

	var before_hp = int(enemy_part_hp[part_id])
	enemy_part_hp[part_id] = before_hp + amount
	clamp_enemy_part_hp(part_id)
	update_debug_hp_labels()

	return max(0, int(enemy_part_hp[part_id]) - before_hp)
# 적 회복 효과의 요청 회복량 계산 함수
func get_enemy_heal_effect_amount(effect, target_data):
	var hp_data = make_enemy_target_hp_data(
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)

	if hp_data.is_empty():
		return 0

	if effect.has("amount"):
		return max(0, int(effect.get("amount", 0)))

	var hp_percent = float(effect.get("hp_percent", 0.0))

	if hp_percent <= 0.0:
		return 0

	return max(0, int(round(float(hp_data.get("max_hp", 0)) * hp_percent / 100.0)))
# 적 대상 회복 적용 함수
func heal_enemy_target(target_data, amount):
	var target_type = str(target_data.get("target_type", ""))
	var target_id = str(target_data.get("target_id", ""))

	if target_type == "body":
		return heal_enemy_body(amount)

	if target_type == "part":
		return heal_enemy_part(target_id, amount)

	return 0
# 적 회복 효과 적용 함수
func apply_enemy_heal_effect(effect):
	var target_data = resolve_enemy_target_data(
		effect.get("target", "owner"),
		current_enemy_pattern.get("owner_type", "body"),
		current_enemy_pattern.get("owner_id", ""),
		effect.get("part_id", "")
	)

	if not is_enemy_effect_target_active(target_data):
		return 0

	var heal_amount = get_enemy_heal_effect_amount(effect, target_data)
	var actual_heal = heal_enemy_target(target_data, heal_amount)

	if actual_heal > 0:
		show_enemy_heal_popup(
			actual_heal,
			target_data.get("target_type", ""),
			target_data.get("target_id", "")
		)

	return actual_heal
# 적 반사 대상 키 생성 함수
func get_enemy_reflect_target_key(target_type, target_id = ""):
	if target_type == "part":
		return "part:" + str(target_id)

	if target_type == "hitbox":
		return "hitbox:" + str(target_id)

	return "body"
# 관찰 대상의 피해 반사 상태 문구 생성 함수
func get_enemy_reflect_observe_text(
	target_type,
	target_id = ""
):
	var target_key = get_enemy_reflect_target_key(
		target_type,
		target_id
	)

	if not enemy_damage_reflect_states.has(target_key):
		return ""

	var state = enemy_damage_reflect_states[target_key]

	if typeof(state) != TYPE_DICTIONARY:
		return ""

	var current_remaining_turns = max(
		int(state.get("remaining_turns", 0)),
		0
	)

	if current_remaining_turns <= 0:
		return ""

	# 관찰은 행동을 소모한다.
	# 관찰 종료 후 decrease_enemy_reflect_turns()가 실행되므로,
	# 플레이어가 다음 턴부터 실제로 상대해야 하는 남은 턴을 표시한다.
	var attackable_remaining_turns = max(
		current_remaining_turns - 1,
		0
	)

	if attackable_remaining_turns <= 0:
		return "피해 반사 : 활성화 (이번 턴 종료 후 해제)"

	return (
		"피해 반사 : 활성화" + " (" + str(attackable_remaining_turns) + " 턴 종료 후 해제)"
	)
# 적 피해 반사 상태 등록 함수
func apply_enemy_reflect_effect(effect):
	var target_data = resolve_enemy_reflect_target_data(
		effect,
		current_enemy_pattern.get("owner_type", "body"),
		current_enemy_pattern.get("owner_id", "")
	)

	if not is_enemy_effect_target_active(target_data):
		return false

	var turns = max(1, int(effect.get("turns", 1)))
	var state = effect.duplicate(true)
	state["remaining_turns"] = turns
	state["damage_ratio"] = max(0.0, float(effect.get("damage_ratio", 1.0)))
	state["target_type"] = target_data.get("target_type", "")
	state["target_id"] = target_data.get("target_id", "")

	var target_key = get_enemy_reflect_target_key(
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)
	enemy_damage_reflect_states[target_key] = state
	return true
# 자체 피해 대상 목록 생성 (복수 대상은 각자의 최대 HP 기준으로 계산)
func get_enemy_self_damage_targets(effect, pattern):
	var targets = []
	var target = str(effect.get("target", "owner"))

	if target == "all" or target == "all_parts":
		if target == "all":
			targets.append({"target_type": "body", "target_id": ""})
		for part_id in enemy_parts.keys():
			targets.append({"target_type": "part", "target_id": part_id})
	else:
		var target_data = resolve_enemy_target_data(
			target,
			pattern.get("owner_type", "body"),
			pattern.get("owner_id", ""),
			effect.get("part_id", "")
		)
		if not target_data.is_empty():
			targets.append(target_data)

	return targets
# 자체 피해량 계산 (amount 우선, 난이도 적용된 실제 최대 HP 사용)
func get_enemy_self_damage_amount(effect, target_data):
	var hp_data = make_enemy_target_hp_data(
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)
	if hp_data.is_empty():
		return 0

	var max_hp = int(hp_data.get("max_hp", 0))
	if effect.has("amount"):
		var amount = effect["amount"]
		if typeof(amount) != TYPE_INT and typeof(amount) != TYPE_FLOAT:
			return 0
		return int(clampf(float(amount), 0.0, float(max_hp)))

	var hp_percent = effect.get("hp_percent", 0.0)
	if typeof(hp_percent) != TYPE_INT and typeof(hp_percent) != TYPE_FLOAT:
		return 0
	return int(round(float(max_hp) * clampf(float(hp_percent), 0.0, 100.0) / 100.0))
# 패턴 후보에서 실제 피해 가능한 대상이 있는지 검사
func can_apply_enemy_self_damage_effect(effect, pattern, revived_part_ids = []):
	if is_enemy_body_defeated():
		return false

	for target_data in get_enemy_self_damage_targets(effect, pattern):
		var will_revive = (
			target_data.get("target_type", "") == "part"
			and revived_part_ids.has(target_data.get("target_id", ""))
		)
		if not is_enemy_effect_target_active(target_data) and not will_revive:
			continue
		if get_enemy_self_damage_amount(effect, target_data) > 0:
			return true

	return false
# 본체 또는 파츠에 자체 피해 적용 (공격 배율/치명타/반사 없이 HP만 감소)
func apply_enemy_self_damage_to_target(effect, target_data):
	if not is_enemy_effect_target_active(target_data):
		return 0

	var amount = get_enemy_self_damage_amount(effect, target_data)
	if amount <= 0:
		return 0

	var target_type = str(target_data.get("target_type", ""))
	var target_id = str(target_data.get("target_id", ""))
	var actual_damage = 0
	var hitbox = get_enemy_target_popup_hitbox(target_type, target_id)

	if target_type == "body":
		var before_hp = enemy_hp
		enemy_hp -= amount
		clamp_enemy_body_hp()
		actual_damage = int(before_hp - enemy_hp)
	elif target_type == "part":
		var before_hp = int(enemy_part_hp[target_id])
		enemy_part_hp[target_id] = before_hp - amount
		clamp_enemy_part_hp(target_id)
		actual_damage = before_hp - int(enemy_part_hp[target_id])

	if actual_damage <= 0:
		return 0

	# 파츠가 숨겨지기 전에 팝업/피격 이펙트를 요청한다.
	if not hitbox.is_empty():
		if bool(effect.get("show_damage_popup", true)):
			show_enemy_value_popup(actual_damage, hitbox, "damage", false)
		if bool(effect.get("hit_effect", true)):
			spawn_hit_effect_for_hitbox(hitbox)

	if target_type == "part" and is_enemy_part_defeated(target_id):
		destroy_enemy_part(target_id)

	return actual_damage
# 자체 피해 패턴 효과 전체 처리 (복수 피해를 모두 반영한 뒤 사망 판정)
func apply_enemy_self_damage_effect(effect, owner_context = null, process_destroy_events = true):
	if should_stop_after_enemy_attack() or is_enemy_body_defeated():
		return

	if owner_context == null:
		owner_context = current_enemy_pattern
	var damaged = false
	for target_data in get_enemy_self_damage_targets(effect, owner_context):
		if apply_enemy_self_damage_to_target(effect, target_data) > 0:
			damaged = true

	if not damaged:
		return

	update_enemy_hp_ui()
	var sound = play_enemy_pattern_effect_sound(effect)
	if bool(effect.get("shake", true)):
		await play_enemy_hit_shake()

	# 짧은 효과음은 흔들림 연출 중 이미 종료되었을 수 있다.
	if is_instance_valid(sound) and sound.playing:
		await wait_enemy_pattern_effect_sound_if_needed(effect, sound)
	await show_enemy_pattern_effect_text(effect)

	# 파츠 이벤트 내부의 자체 피해는 바깥 큐가 연쇄 파괴/사망을 처리한다.
	if not process_destroy_events:
		return
	if not await process_pending_enemy_part_destroy_events():
		return

	# 다음 시작 효과(회복/전환 포함)나 기존 탄막보다 본체 사망을 우선한다.
	if is_enemy_body_defeated() and not should_stop_after_enemy_attack():
		await get_tree().create_timer(0.5).timeout
		await handle_enemy_defeated()
# 직접 피해량 계산. amount 우선, hp_percent는 플레이어의 현재 최대 HP 기준.
func get_enemy_direct_player_damage_amount(effect):
	if effect.has("amount"):
		var amount = effect["amount"]
		if typeof(amount) != TYPE_INT and typeof(amount) != TYPE_FLOAT:
			return 0
		return maxi(0, int(amount))
	var hp_percent = effect.get("hp_percent", 0.0)
	if typeof(hp_percent) != TYPE_INT and typeof(hp_percent) != TYPE_FLOAT:
		return 0
	return maxi(0, int(round(float(player_max_hp) * clampf(float(hp_percent), 0.0, 100.0) / 100.0)))
# 직접 피해는 탄막 적중/패링/라이프 드레인 없이 기존 적 피해 보정 및 생존 효과만 적용.
func apply_enemy_direct_player_damage_effect(effect):
	if should_stop_after_enemy_attack() or enemy_phase_changing or enemy_hp <= 0 or player_hp <= 0:
		return
	var amount = get_enemy_direct_player_damage_amount(effect)
	if amount <= 0:
		return
	var damage = maxi(0, get_player_received_damage(amount))
	var actual_damage = apply_enemy_damage_to_player_hp(damage)
	update_player_hp_ui()

	var sound = play_enemy_pattern_effect_sound(effect)
	if actual_damage > 0:
		if bool(effect.get("hit_flash", true)):
			play_player_hit_flash()
		# 별도 효과음이 지정되면 기본 피격음과 중복 재생하지 않는다.
		if sound == null and bool(effect.get("hit_sound", true)):
			play_overlap_sound_from_player(hit_normal_sound)
	await wait_enemy_pattern_effect_sound_if_needed(effect, sound)

	var fallback_text = str(actual_damage) + " 의 피해를 입었다."
	if actual_damage <= 0:
		fallback_text = "피해를 견뎌냈다."
	var text_effect = effect.duplicate(true)
	if text_effect.has("text"):
		text_effect["text"] = str(text_effect["text"]).replace("{damage}", str(actual_damage))
	await show_enemy_pattern_effect_text(text_effect, fallback_text)
	await show_pending_consumable_revival_notice()

	# 치명 피해가 발생하면 다음 효과/탄막/턴 진행을 중단한다.
	if player_hp <= 0:
		await start_game_over_flow()
# 강제 패턴 예약과 예약 시점의 선택적 연출
func apply_enemy_force_pattern_effect(effect):
	if not queue_enemy_forced_pattern(effect):
		return
	var sound = play_enemy_pattern_effect_sound(effect)
	await wait_enemy_pattern_effect_sound_if_needed(effect, sound)
	await show_enemy_pattern_effect_text(effect)
# 본체가 받는 일반 공격과 패링 반격 피해 변경 (고정 피해 제외)
func apply_enemy_body_damage_multiplier(effect):
	if str(effect.get("target", "body")) != "body":
		return false
	var turns = int(effect.get("turns", 0))
	var multiplier = float(effect.get("multiplier", -1.0))
	if turns < 1 or multiplier < 0.0 or not is_finite(multiplier):
		return false
	# 모래시계로 턴 시작에 파괴되면 이번 행동부터, 공격 종료나 패링이면 다음 행동부터 센다.
	enemy_body_damage_until_turn = player_turn_count + turns - (1 if is_player_turn else 0)
	# 직접 공격 직후 파괴해도 다음 두 번의 적 행동까지만 반격 피해를 보정한다.
	enemy_counter_damage_until_turn = enemy_phase_turn_count + turns
	enemy_body_damage_multiplier = multiplier
	return true

func get_enemy_body_damage_multiplier():
	if player_turn_count > enemy_body_damage_until_turn:
		return 1.0
	return enemy_body_damage_multiplier

func apply_enemy_pattern_start_effect(effect):
	if effect == null or typeof(effect) != TYPE_DICTIONARY:
		return

	var effect_type = str(effect.get("type", ""))

	if effect_type == "self_damage":
		await apply_enemy_self_damage_effect(effect)
		return

	if effect_type == "damage_player":
		await apply_enemy_direct_player_damage_effect(effect)
		return

	if effect_type == "force_pattern":
		await apply_enemy_force_pattern_effect(effect)
		return

	# 조건부 전환은 별도 처리하고, 성공하면 이전 패턴의 나머지 효과도 중단한다.
	if effect_type == "change_phase":
		if not can_change_enemy_phase_by_pattern():
			return
		var phase_sound = play_enemy_pattern_effect_sound(effect)
		await wait_enemy_pattern_effect_sound_if_needed(effect, phase_sound)
		await show_enemy_pattern_effect_text(effect)
		if can_change_enemy_phase_by_pattern():
			await change_enemy_phase()
		return

	var sound = play_enemy_pattern_effect_sound(effect)
	var effect_applied = false

	if effect_type == "revive_part":
		effect_applied = await revive_enemy_part(str(effect.get("part_id", "")), effect)
	elif effect_type == "remove_part":
		effect_applied = await remove_enemy_part_by_pattern(str(effect.get("part_id", "")), effect)
	elif effect_type == "heal":
		effect_applied = apply_enemy_heal_effect(effect) > 0
	elif effect_type == "reflect_damage":
		effect_applied = apply_enemy_reflect_effect(effect)
	elif effect_type == "damage_taken_multiplier":
		effect_applied = apply_enemy_body_damage_multiplier(effect)

	await wait_enemy_pattern_effect_sound_if_needed(effect, sound)

	if effect_applied and effect_type != "remove_part":
		var fallback_text = ""

		if effect_type == "revive_part":
			var part = get_enemy_part_data_by_id(str(effect.get("part_id", "")))
			fallback_text = get_enemy_part_name_from_data(part) + "이(가) 다시 자라났다."
		elif effect_type == "heal":
			fallback_text = "적의 상처가 회복되었다."
		elif effect_type == "reflect_damage":
			fallback_text = "적이 받은 피해를 되돌리는 상태가 되었다."

		await show_enemy_pattern_effect_text(effect, fallback_text)
	elif not effect_applied and sound != null and is_instance_valid(sound):
		sound.stop()
		sound.queue_free()
# 현재 적 패턴 시작 효과 전체 적용 함수
func apply_current_enemy_pattern_start_effects():
	var phase_revision = enemy_phase_revision
	for effect in get_current_enemy_pattern_start_effects():
		if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
			return

		await apply_enemy_pattern_start_effect(effect)

		if should_stop_after_enemy_attack() or phase_revision != enemy_phase_revision:
			return
# 라이프 드레인 적중 효과 1개 적용 함수
func apply_enemy_life_drain_effect(effect, actual_player_damage):
	if actual_player_damage <= 0:
		return

	var target_data = resolve_enemy_target_data(
		effect.get("target", "owner"),
		current_enemy_pattern.get("owner_type", "body"),
		current_enemy_pattern.get("owner_id", ""),
		effect.get("part_id", "")
	)

	if not is_enemy_effect_target_active(target_data):
		return

	var damage_ratio = max(0.0, float(effect.get("damage_ratio", 1.0)))
	var requested_heal = int(round(float(actual_player_damage) * damage_ratio))
	var actual_heal = heal_enemy_target(target_data, requested_heal)

	if actual_heal <= 0:
		return

	enemy_turn_total_heal += actual_heal
	show_enemy_heal_popup(
		actual_heal,
		target_data.get("target_type", ""),
		target_data.get("target_id", "")
	)

	if not enemy_turn_life_drain_sound_played:
		play_enemy_pattern_effect_sound(effect)
		enemy_turn_life_drain_sound_played = true
# 현재 패턴의 플레이어 적중 효과 적용 함수
func apply_current_enemy_pattern_player_hit_effects(actual_player_damage):
	if actual_player_damage <= 0:
		return

	for effect in get_current_enemy_pattern_player_hit_effects():
		if effect == null or typeof(effect) != TYPE_DICTIONARY:
			continue

		if str(effect.get("type", "")) == "life_drain":
			apply_enemy_life_drain_effect(effect, actual_player_damage)
# 직접 공격 피해 반사 예약 함수
func record_pending_reflected_damage(target_type, target_id, damage, hitbox_id = ""):
	if damage <= 0:
		return

	var target_key = get_enemy_reflect_target_key(target_type, target_id)

	# 본체의 개별 히트박스 반사가 있다면 우선 적용하고 중복 반사는 하지 않는다.
	# 개별 반사가 없으면 기존 본체 전체 반사를 그대로 적용한다.
	if target_type == "body" and str(hitbox_id) != "":
		var hitbox_key = get_enemy_reflect_target_key("hitbox", hitbox_id)
		if enemy_damage_reflect_states.has(hitbox_key):
			target_key = hitbox_key

	if not enemy_damage_reflect_states.has(target_key):
		return

	var state = enemy_damage_reflect_states[target_key]
	var ratio = max(0.0, float(state.get("damage_ratio", 1.0)))
	var reflected_damage = int(round(float(damage) * ratio))

	if reflected_damage <= 0:
		return
		
	# 반사 데미지 너무 낮아서 수정
	pending_reflected_damage += (reflected_damage * 5)

	var saved_trigger_sound = str(
		pending_reflection_trigger_effect.get("trigger_sound", "")
	)
	var state_trigger_sound = str(state.get("trigger_sound", ""))

	if pending_reflection_trigger_effect.is_empty() or (
		saved_trigger_sound == "" and state_trigger_sound != ""
	):
		pending_reflection_trigger_effect = state.duplicate(true)
# 플레이어에게 반사 피해 적용 함수
func apply_reflected_damage_to_player(damage):
	if damage <= 0:
		return 0

	var before_hp = player_hp
	player_hp -= damage

	# 반사 피해에는 심장 모형의 cannot_die를 적용하지 않는다.
	# 직접 공격을 선택한 대가로 받은 반사 피해는 0 HP까지 내려갈 수 있다.
	clamp_battle_player_hp()
	var actual_damage = max(0, before_hp - player_hp)
	try_consumable_revival()

	play_player_hit_flash()
	play_overlap_sound_from_player(hit_normal_sound)
	update_player_hp_ui()

	return actual_damage
# 플레이어 턴 종료 시 예약된 반사 피해 처리 함수
func apply_pending_reflected_damage():
	var reflected_damage = pending_reflected_damage
	var trigger_effect = pending_reflection_trigger_effect.duplicate(true)

	pending_reflected_damage = 0
	pending_reflection_trigger_effect.clear()

	if reflected_damage <= 0:
		return true

	play_enemy_pattern_effect_sound(trigger_effect, true)
	var actual_damage = apply_reflected_damage_to_player(reflected_damage)

	if actual_damage > 0:
		await show_battle_text_for_seconds(
			"반사된 피해로 " + str(actual_damage) + " 의 피해를 입었다.",
			0.9
		)
	else:
		await show_battle_text_for_seconds("반사된 피해를 견뎌냈다.", 0.9)

	await show_pending_consumable_revival_notice()
	if player_hp <= 0:
		await start_game_over_flow()
		return false

	return true
# 플레이어 턴 종료 시 반사 상태 지속 턴 감소 함수
func decrease_enemy_reflect_turns():
	var expired_keys = []

	for target_key in enemy_damage_reflect_states.keys():
		var state = enemy_damage_reflect_states[target_key]
		state["remaining_turns"] = int(state.get("remaining_turns", 1)) - 1
		enemy_damage_reflect_states[target_key] = state

		if int(state.get("remaining_turns", 0)) <= 0:
			expired_keys.append(target_key)

	for target_key in expired_keys:
		if not enemy_damage_reflect_states.has(target_key):
			continue

		var state = enemy_damage_reflect_states[target_key]
		enemy_damage_reflect_states.erase(target_key)

		# 버프 종료 시 부위 제거 옵션이 없다면 기존대로 처리
		if not bool(state.get("remove_part_on_expire", false)):
			continue

		if str(state.get("target_type", "")) != "part":
			continue

		var part_id = str(state.get("target_id", ""))

		if part_id == "":
			continue

		if not enemy_part_hp.has(part_id):
			continue

		if destroyed_parts.has(part_id):
			continue

		# 버프 종료 연출 설정
		var expire_effect = {
			"effect_duration": float(state.get("expire_effect_duration", 0.8)),
			"text": str(state.get("expire_text", "")),
			"text_duration": float(state.get("expire_text_duration", 1.2)),
			"sound": str(state.get("expire_sound", "")),
			"sound_volume_db": float(state.get("expire_sound_volume_db", 0.0))
		}

		# 버프 종료 사운드 실행
		play_enemy_pattern_effect_sound(expire_effect)

		# 기존 부위 제거 함수로 페이드아웃과 텍스트 출력
		# 연출이 완료될 때까지 다음 패턴 진행 대기
		var removed = await remove_enemy_part_by_pattern(part_id, expire_effect)
		var pattern_id = str(state.get("expire_pattern_id", ""))
		if removed and pattern_id != "":
			queue_enemy_forced_pattern({"pattern_id": pattern_id})
# 플레이어 턴 종료 특수 효과 전체 처리 함수
func finish_player_turn_special_effects():
	# 반사 처리 대기 중 플레이어가 다른 행동을 고르지 못하게 턴을 먼저 닫는다.
	is_player_turn = false

	var can_continue = await apply_pending_reflected_damage()

	if not can_continue:
		return false

	# 반사 버프 종료 연출이 완료될 때까지 대기
	await decrease_enemy_reflect_turns()

	return true
# 플레이어 턴 종료 후 적 턴 시작 공통 함수
func finish_player_turn_and_start_enemy_turn():
	if not await finish_player_turn_special_effects():
		return

	start_enemy_turn()
# 적 본체 처치 여부 확인 함수
func is_enemy_body_defeated():
	return enemy_hp <= 0
# 적 파츠 처치 여부 확인 함수
func is_enemy_part_defeated(part_id):
	if not enemy_part_hp.has(part_id):
		return false

	return enemy_part_hp[part_id] <= 0
# 다음 페이즈 존재 여부 확인 함수
func has_next_enemy_phase():
	return get_next_phase_enemy_id() != ""

# ============================================================
# 플레이어 관련 함수 모음
# ============================================================

# 플레이어 현재 체력 갱신 함수
func update_player_hp_ui():
	player_hp_text.text = str(int(player_hp)) + " / " + str(int(player_max_hp))
# 플레이어 무기 데미지 계산 함수
func get_player_attack_damage():
	var weapon_data = get_current_weapon_data()

	var min_damage = int(weapon_data.get("attack_min", weapon_data.get("attack", 1)))
	var max_damage = int(weapon_data.get("attack_max", weapon_data.get("attack", min_damage)))

	if min_damage < 1:
		min_damage = 1

	if max_damage < 1:
		max_damage = 1

	if min_damage > max_damage:
		max_damage = min_damage

	var bonus = int(get_consumable_buff_value("attack", "attack_bonus", 0))
	return randi_range(min_damage + bonus, max_damage + bonus)
# 플레이어 공격 치명타 판정 함수
func is_player_attack_critical():
	var weapon_data = get_current_weapon_data()
	var critical_chance = weapon_data.get("critical_chance", 0.0)

	return randf() < critical_chance
# 플레이어 공격 치명타 배율 함수
func get_critical_multiplier():
	var weapon_data = get_current_weapon_data()

	return weapon_data.get("critical_multiplier", 2.0)
# 방어 무기 / 패링 Rect 프레임 캐시 초기화
func invalidate_defense_rect_frame_cache():
	cached_weapon_defense_rect_frame = -1
	cached_parry_hit_rect_frame = -1
# 플레이어 방어 무기 판정 함수
# 플레이어 방어 무기 히트박스 가져오기
#
# 같은 process frame 안에서는 무기 위치가 동일하므로
# 탄막마다 다시 계산하지 않고 캐시를 재사용한다.
func get_weapon_defense_hit_rect():
	var current_frame = Engine.get_process_frames()

	if cached_weapon_defense_rect_frame == current_frame:
		return cached_weapon_defense_rect

	var weapon_rect = weapon_sprite.get_global_rect()
	var weapon_data = get_current_weapon_data()

	var hitbox_data = weapon_data.get(
		"defense_hitbox",
		{}
	)

	var offset_data = hitbox_data.get(
		"offset",
		[0, 0]
	)

	var size_data = hitbox_data.get(
		"size",
		[
			weapon_sprite.size.x,
			weapon_sprite.size.y
		]
	)

	var offset = Vector2(
		offset_data[0],
		offset_data[1]
	)

	var hitbox_size = Vector2(
		size_data[0],
		size_data[1]
	)

	cached_weapon_defense_rect = Rect2(
		weapon_rect.position + offset,
		hitbox_size
	)

	cached_weapon_defense_rect_frame = current_frame

	return cached_weapon_defense_rect
# 플레이어 방어 무기 패링 범위 확인 함수
func get_parry_hit_rect():
	var current_frame = Engine.get_process_frames()

	if cached_parry_hit_rect_frame == current_frame:
		return cached_parry_hit_rect

	var weapon_rect = get_weapon_defense_hit_rect()
	var weapon_data = get_current_weapon_data()

	var parry_window = float(
		weapon_data.get("parry_window", 0.1)
	)

	var parry_height = weapon_rect.size.y * parry_window
	parry_height = max(parry_height, 3.0)

	var parry_hitbox_data = weapon_data.get(
		"parry_hitbox",
		{}
	)

	var parry_width = float(
		parry_hitbox_data.get(
			"width",
			weapon_rect.size.x
		)
	)

	if parry_hitbox_data.has("height"):
		var base_parry_height = float(
			parry_hitbox_data.get(
				"height",
				parry_height
			)
		)

		# parry_hitbox.height를 직접 쓰더라도 주사위/작은 액자처럼
		# parry_window를 배율로 바꾸는 성물 효과가 사라지지 않게 한다.
		var base_weapon_data = get_item_data_by_id(
			get_current_weapon_id(),
			false
		)
		var base_parry_window = float(
			base_weapon_data.get(
				"parry_window",
				parry_window
			)
		)
		var parry_window_multiplier = 1.0

		if base_parry_window > 0.0:
			parry_window_multiplier = (
				parry_window / base_parry_window
			)

		parry_height = max(
			base_parry_height * parry_window_multiplier,
			1.0
		)

	var center_x = (
		weapon_rect.position.x
		+ weapon_rect.size.x / 2.0
	)

	var center_y = (
		weapon_rect.position.y
		+ weapon_rect.size.y / 2.0
	)

	cached_parry_hit_rect = Rect2(
		Vector2(
			center_x - parry_width / 2.0,
			center_y - parry_height / 2.0
		),
		Vector2(
			parry_width,
			parry_height
		)
	)

	cached_parry_hit_rect_frame = current_frame

	return cached_parry_hit_rect
# 플레이어 탄막 위치 기준 패링 이펙트 위치 함수
func get_parry_effect_position_for_projectile(projectile, projectile_data):
	var projectile_rect = get_projectile_hit_rect(projectile, projectile_data)
	var parry_rect = get_parry_hit_rect()

	var overlap_left = max(projectile_rect.position.x, parry_rect.position.x)
	var overlap_right = min(
		projectile_rect.position.x + projectile_rect.size.x,
		parry_rect.position.x + parry_rect.size.x
	)

	var overlap_top = max(projectile_rect.position.y, parry_rect.position.y)
	var overlap_bottom = min(
		projectile_rect.position.y + projectile_rect.size.y,
		parry_rect.position.y + parry_rect.size.y
	)

	var effect_global_position = Vector2(
		(overlap_left + overlap_right) / 2.0,
		(overlap_top + overlap_bottom) / 2.0
	)

	var weapon_data = get_current_weapon_data()
	var extra_offset_data = weapon_data.get("parry_effect_extra_offset", [0, 0])
	var extra_offset = Vector2(extra_offset_data[0], extra_offset_data[1])

	var effect_parent_global = parry_effect.get_parent().get_global_rect().position

	return effect_global_position + extra_offset - effect_parent_global - parry_effect.size / 2
# 탄막 Rect 기준 방어 판정 함수
func check_defense_hit_rect(projectile_rect):
	var weapon_rect = get_weapon_defense_hit_rect()

	var projectile_bottom = (
		projectile_rect.position.y
		+ projectile_rect.size.y
	)

	var projectile_top = projectile_rect.position.y

	# defense_hitbox의 방어선이 패링선의 30px 아래에 존재
	var weapon_block_line_y = (
		weapon_rect.position.y
		+ weapon_rect.size.y / 2.0
		+ 30.0
	)

	var projectile_left = projectile_rect.position.x
	var projectile_right = (
		projectile_rect.position.x
		+ projectile_rect.size.x
	)

	var weapon_left = weapon_rect.position.x
	var weapon_right = (
		weapon_rect.position.x
		+ weapon_rect.size.x
	)

	var x_overlaps = (
		projectile_right >= weapon_left
		and projectile_left <= weapon_right
	)

	var crosses_block_line = (
		projectile_bottom >= weapon_block_line_y
		and projectile_top <= weapon_block_line_y
	)

	return x_overlaps and crosses_block_line
# 플레이어 방어 무기 탄막 충돌 함수
func check_defense_hit(projectile, projectile_data):
	var projectile_rect = get_projectile_hit_rect(
		projectile,
		projectile_data
	)

	return check_defense_hit_rect(projectile_rect)
# 탄막 Rect 기준 패링 판정 함수
func check_parry_hit_rect(projectile_rect):
	var parry_rect = get_parry_hit_rect()

	return projectile_rect.intersects(parry_rect)
# 플레이어 방어 무기 패링 판정 함수
func check_parry_hit(projectile, projectile_data):
	var projectile_rect = get_projectile_hit_rect(
		projectile,
		projectile_data
	)

	return check_parry_hit_rect(projectile_rect)
# 플레이어 공격 패링 반격 데미지 함수
func get_parry_counter_damage_once():
	var damage = get_player_attack_damage()

	if is_player_attack_critical():
		damage *= get_critical_multiplier()

	# 패링 반격은 100% 약점 처리
	damage *= 2

	return int(damage)
# 플레이어 패링 반격 적용 함수
func apply_parry_counter_damage(counter_damage):
	var owner_type = current_enemy_pattern.get("owner_type", "body")
	var owner_id = current_enemy_pattern.get("owner_id", "")

	if owner_type == "part" and owner_id != "":
		apply_parry_counter_to_part(owner_id, counter_damage)
	else:
		apply_parry_counter_to_body(counter_damage)
# 플레이어 본체 패링 반격 함수
func apply_parry_counter_to_body(counter_damage):
	if enemy_phase_turn_count <= enemy_counter_damage_until_turn:
		counter_damage = int(counter_damage * enemy_body_damage_multiplier)
	enemy_hp -= counter_damage
	clamp_enemy_body_hp()
	update_enemy_hp_ui()

	var counter_hitbox_id = current_enemy_pattern.get("counter_hitbox_id", "head")
	last_hitbox_data = get_body_hitbox_by_id(counter_hitbox_id)

	if last_hitbox_data.is_empty():
		set_top_hitbox_as_last_hitbox()

	hit_red_sound.play()
	show_damage_popup(counter_damage, true)
	start_enemy_hit_feedback()

	set_battle_text(make_parry_counter_body_text(counter_damage))
# 플레이어 파츠 패링 반격 함수
func apply_parry_counter_to_part(part_id, counter_damage):
	if destroyed_parts.has(part_id):
		apply_parry_counter_to_body(counter_damage)
		return

	if not enemy_part_hp.has(part_id):
		apply_parry_counter_to_body(counter_damage)
		return

	enemy_part_hp[part_id] -= counter_damage
	clamp_enemy_part_hp(part_id)
	update_debug_hp_labels()

	last_hitbox_data = get_part_hitbox_by_id(part_id)

	hit_red_sound.play()
	show_damage_popup(counter_damage, true)
	start_enemy_hit_feedback()

	var part_name = get_enemy_part_name_by_id(part_id)

	set_battle_text(
		make_parry_counter_part_text(
			part_name,
			counter_damage
		)
	)

	if is_enemy_part_defeated(part_id):
		destroy_enemy_part(part_id)
# 플레이어 패링 이펙트 노드 생성 함수
func spawn_parry_effect(effect_position):
	var effect = TextureRect.new()
	effect.size = parry_effect.size
	effect.position = effect_position
	effect.z_index = parry_effect.z_index
	effect.ignore_texture_size = true
	effect.stretch_mode = parry_effect.stretch_mode
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.visible = true

	parry_effect.get_parent().add_child(effect)

	play_spawned_parry_effect(effect)
# 생성된 패링 이펙트 프레임 재생 함수
func play_spawned_parry_effect(effect):
	for path in parry_frames:
		# 전투 씬이나 이펙트가 제거됐다면 즉시 종료
		if not is_inside_tree():
			return

		if effect == null or not is_instance_valid(effect):
			return

		if not effect.is_inside_tree():
			return

		effect.texture = get_cached_battle_texture(
			path,
			"parry effect"
		)

		# get_tree()를 바로 연속 호출하지 않고 안전하게 저장
		var tree = get_tree()

		if tree == null:
			return

		await tree.create_timer(0.04).timeout

	if effect != null and is_instance_valid(effect):
		effect.queue_free()
# 플레이어 이펙트 재생 함수
func play_effect_frames(
	effect_node,
	frame_paths,
	frame_time = 0.05
):
	effect_node.visible = true

	for path in frame_paths:
		effect_node.texture = get_cached_battle_texture(
			path,
			"battle effect"
		)

		await get_tree().create_timer(frame_time).timeout

	effect_node.visible = false
	effect_node.texture = null
# 플레이어 현재 무기 ID 가져오기 함수
func get_current_weapon_id():
	if equipped_weapon == null:
		return "fist"

	if typeof(equipped_weapon) == TYPE_DICTIONARY:
		var weapon_id = str(equipped_weapon.get("id", "fist"))

		if weapon_id == "":
			return "fist"

		return weapon_id

	if typeof(equipped_weapon) == TYPE_STRING:
		var weapon_id = str(equipped_weapon)

		if weapon_id == "":
			return "fist"

		return weapon_id

	return "fist"
# 플레이어 현재 무기 데이터 가져오기
#
# 매 호출마다 duplicate하지 않고, 현재 무기 기준으로
# 한 번 계산한 결과를 전투 동안 재사용한다.
func get_current_weapon_data():
	var weapon_id = get_current_weapon_id()

	if (
		cached_current_weapon_id == weapon_id
		and not cached_current_weapon_data.is_empty()
	):
		return cached_current_weapon_data

	var base_weapon_data = get_item_data_by_id(
		weapon_id,
		false
	)

	if base_weapon_data.is_empty() and weapon_id != "fist":
		weapon_id = "fist"
		base_weapon_data = get_item_data_by_id(
			"fist",
			false
		)

	if base_weapon_data.is_empty():
		clear_current_weapon_data_cache()
		return {}

	var weapon_data = base_weapon_data.duplicate(true)

	if player_effective_stats.size() > 0:
		weapon_data["attack_min"] = int(
			player_effective_stats.get(
				"attack_min",
				weapon_data.get(
					"attack_min",
					weapon_data.get("attack", 1)
				)
			)
		)

		weapon_data["attack_max"] = int(
			player_effective_stats.get(
				"attack_max",
				weapon_data.get(
					"attack_max",
					weapon_data.get(
						"attack",
						weapon_data["attack_min"]
					)
				)
			)
		)

		weapon_data["critical_chance"] = float(
			player_effective_stats.get(
				"critical_chance",
				weapon_data.get(
					"critical_chance",
					0.01
				)
			)
		)

		weapon_data["critical_multiplier"] = float(
			player_effective_stats.get(
				"critical_multiplier",
				weapon_data.get(
					"critical_multiplier",
					2.0
				)
			)
		)

		weapon_data["parry_window"] = float(
			player_effective_stats.get(
				"parry_window",
				weapon_data.get(
					"parry_window",
					0.1
				)
			)
		)

		weapon_data["attack_swing_speed"] = float(
			player_effective_stats.get(
				"attack_swing_speed",
				weapon_data.get(
					"attack_swing_speed",
					3.0
				)
			)
		)

		weapon_data["defense_move_speed"] = float(
			player_effective_stats.get(
				"defense_move_speed",
				weapon_data.get(
					"defense_move_speed",
					500.0
				)
			)
		)

		weapon_data["piercing"] = bool(
			player_effective_stats.get(
				"piercing",
				weapon_data.get(
					"piercing",
					false
				)
			)
		)

	cached_current_weapon_id = weapon_id
	cached_current_weapon_data = weapon_data

	return cached_current_weapon_data
# 플레이어 현재 공격 투사체 ID 가져오기 함수
func get_current_attack_projectile_id():
	var weapon_data = get_current_weapon_data()

	if weapon_data.is_empty():
		return "slash_basic"

	var projectile_id = str(weapon_data.get("attack_projectile", "slash_basic"))

	if projectile_id == "":
		return "slash_basic"

	return projectile_id
# 플레이어 무기 현재 탄환 데이터 함수
func get_current_projectile_data():
	var projectile_id = get_current_attack_projectile_id()

	return get_projectile_data_by_id(projectile_id, false)
# 플레이어 무기 현재 ui에 추가하는 함수
func update_weapon_sprite_texture():
	var weapon_data = get_current_weapon_data()

	if weapon_data.has("image"):
		weapon_sprite.texture = load(weapon_data["image"])
	else:
		weapon_sprite.texture = null
# 플레이어 무기별 size 적용 함수
func apply_weapon_visual_settings():
	var weapon_data = get_current_weapon_data()

	if weapon_data.has("battle_sprite_size"):
		var size_data = weapon_data["battle_sprite_size"]
		weapon_sprite.size = Vector2(size_data[0], size_data[1])

	weapon_sprite.pivot_offset = weapon_sprite.size / 2
# 플레이어 무기별 기본 위치값 추가 함수
func update_weapon_base_position():
	var guide_center_global = attack_guide.get_global_rect().get_center()
	var weapon_parent_global_pos = weapon_sprite.get_parent().get_global_rect().position

	weapon_base_position = guide_center_global - weapon_parent_global_pos - weapon_sprite.pivot_offset
	weapon_sprite.position = weapon_base_position
# 공격 모드 상태 준비 함수
func prepare_attack_mode_state():
	is_attack_mode = true
	weapon_swing_enabled = true
	weapon_move_time = 0.0
	weapon_angle_offset = 0.0
# 공격 모드 무기 비주얼 준비 함수
func setup_attack_mode_weapon_visual():
	update_weapon_sprite_texture()
	apply_weapon_visual_settings()
	update_weapon_base_position()

	var weapon_data = get_current_weapon_data()

	weapon_sprite.rotation_degrees = weapon_data.get("attack_base_rotation", 0)
	weapon_sprite.position = weapon_base_position
	weapon_sprite.visible = true
	attack_guide.visible = true
# 공격 모드 UI 시작 처리 함수
func start_attack_mode_ui():
	hide_player_action_menu()
	clear_battle_text()
# 공격 모드 종료 함수
func end_attack_mode():
	is_attack_mode = false
	reset_weapon_action_visual()
# 플레이어 공격 모드 시작 함수
func start_attack_mode():
	start_attack_mode_ui()
	prepare_attack_mode_state()
	setup_attack_mode_weapon_visual()
# 방어 모드 상태 준비 함수
func prepare_defense_mode_state():
	is_defense_mode = true
# 방어 모드 무기 비주얼 준비 함수
func setup_defense_mode_weapon_visual():
	var weapon_data = get_current_weapon_data()

	update_weapon_sprite_texture()
	apply_weapon_visual_settings()

	weapon_sprite.rotation_degrees = weapon_data.get("defense_base_rotation", 0)
	weapon_sprite.visible = true

	# 무기 표시/크기/회전 설정 끝난 뒤에 호출
	move_defense_weapon_to_area_center()
# 방어 모드 무기 비주얼 종료 함수
func clear_defense_mode_weapon_visual():
	weapon_sprite.visible = false
	weapon_sprite.rotation_degrees = 0
# 플레이어 방어 모드 시작 함수
func start_defense_mode():
	setup_defense_mode_weapon_visual()
	prepare_defense_mode_state()
# 방어 무기 히트박스를 방어 영역 중앙으로 이동시키는 함수
func move_defense_weapon_to_area_center():
	var area = get_defense_area_global_rect()
	var hit_rect = get_weapon_defense_hit_rect()

	var correction = area.get_center() - hit_rect.get_center()
	weapon_sprite.global_position += correction

	var weapon_data = get_current_weapon_data()
	var offset_data = weapon_data.get("defense_start_offset", [0, 0])
	var defense_start_offset = Vector2(offset_data[0], offset_data[1])

	weapon_sprite.global_position += defense_start_offset

	clamp_defense_weapon_to_area()
# 플레이어 방어 모드 종료 함수
func end_defense_mode():
	is_defense_mode = false
	clear_defense_mode_weapon_visual()
# 방어 무기 이동 함수
func update_defense_weapon_movement(delta):
	var move_vector = Vector2.ZERO

	if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"):
		move_vector.x -= 1

	if Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right"):
		move_vector.x += 1

	if Input.is_action_pressed("move_forward") or Input.is_action_pressed("ui_up"):
		move_vector.y -= 1

	if Input.is_action_pressed("move_back") or Input.is_action_pressed("ui_down"):
		move_vector.y += 1

	if move_vector != Vector2.ZERO:
		move_vector = move_vector.normalized()

	var weapon_data = get_current_weapon_data()
	var move_speed = get_defense_move_speed_with_status(weapon_data)

	weapon_sprite.global_position += move_vector * move_speed * delta

	clamp_defense_weapon_to_area()
# 치명타 접두 텍스트 생성 함수
func make_critical_prefix_text(is_critical):
	if is_critical:
		return "치명타!\n"

	return ""
# 플레이어 본체 공격 결과 텍스트 생성 함수
func make_player_attack_body_hit_text(hitbox_name, damage, is_weak, is_critical, is_no_damage = false):
	var text = ""

	# 노데미지 부위는 치명타 문구를 띄우지 않는다.
	if not is_no_damage:
		text += make_critical_prefix_text(is_critical)

	if is_no_damage:
		text += str(hitbox_name) + " 에 맞았지만 피해가 들어가지 않았다.\n"
	elif is_weak:
		text += str(hitbox_name) + " 약점을 공격했다!\n"
	else:
		text += str(hitbox_name) + " 에 맞았다.\n"

	text += str(int(damage)) + " 의 피해를 주었다."

	return text
# 플레이어 파츠 공격 결과 텍스트 생성 함수
func make_player_attack_part_hit_text(hitbox_name, damage, is_critical, is_no_damage = false):
	var text = ""

	if not is_no_damage:
		text += make_critical_prefix_text(is_critical)

	if is_no_damage:
		text += str(hitbox_name) + "에 맞았지만 피해가 들어가지 않았다.\n"
	else:
		text += str(hitbox_name) + "에 맞았다.\n"

	text += str(int(damage)) + " 의 피해를 주었다."

	return text
# 플레이어 공격 빗나감 텍스트 생성 함수
func make_player_attack_miss_text():
	return "공격이 빗나갔다."
# part_id 기준 파츠 이름 가져오기 함수
func get_enemy_part_name_by_id(part_id):
	var part = get_enemy_part_data_by_id(part_id)

	if part.is_empty():
		return "부위"

	return get_enemy_part_name_from_data(part, "부위")
# part_id 기준 파츠 파괴 텍스트 가져오기 함수
func get_enemy_part_destroy_text(part_id):
	var part = get_enemy_part_data_by_id(part_id)

	if part.is_empty():
		return "부위가 파괴되었다."

	return str(part.get("destroy_text", "부위가 파괴되었다."))
# 본체 패링 반격 텍스트 생성 함수
func make_parry_counter_body_text(counter_damage):
	return "패링 반격!\n" + str(int(counter_damage)) + " 의 피해를 주었다."
# 파츠 패링 반격 텍스트 생성 함수
func make_parry_counter_part_text(part_name, counter_damage):
	return "패링 반격!\n" + str(part_name) + "에 " + str(int(counter_damage)) + " 의 피해를 주었다."
# 히트박스별 플레이어 공격 데미지 배율 가져오기
# 이제 weak는 사용하지 않고 damage_multiplier만 사용한다.
#
# damage_multiplier가 없으면 기본 1.0으로 처리한다.
# 즉, enemies.json에서 실수로 빠져도 일반 부위로 작동한다.
func get_hitbox_damage_multiplier(hitbox):
	if hitbox == null:
		return 1.0

	if typeof(hitbox) != TYPE_DICTIONARY:
		return 1.0

	return max(float(hitbox.get("damage_multiplier", 1.0)), 0.0)
# 히트박스가 약점 판정인지 확인
# damage_multiplier가 1.0보다 클 때만 약점 취급한다.
func is_hitbox_weak_hit(hitbox):
	return get_hitbox_damage_multiplier(hitbox) > 1.0
# 히트박스가 노데미지 부위인지 확인
func is_hitbox_no_damage(hitbox):
	return get_hitbox_damage_multiplier(hitbox) <= 0.0
# 플레이어 공격 데미지 결과 데이터 생성 함수
func make_player_attack_damage_result(hitbox):
	var base_damage = get_player_attack_damage()
	var damage_multiplier = get_hitbox_damage_multiplier(hitbox)
	var is_weak = is_hitbox_weak_hit(hitbox)
	var is_critical = is_player_attack_critical()
	var is_no_damage = is_hitbox_no_damage(hitbox)
	var final_damage = float(base_damage)

	# 노데미지 부위는 치명타가 떠도 무조건 0 데미지
	if is_no_damage:
		final_damage = 0.0
	else:
		if is_critical:
			final_damage *= get_critical_multiplier()

		final_damage *= damage_multiplier
		if str(hitbox.get("part_id", "")) == "":
			final_damage *= get_enemy_body_damage_multiplier()
		if final_damage > 0.0 and hitbox.has("min_damage"):
			final_damage = max(final_damage, float(hitbox["min_damage"]))
		if final_damage == 0.0:
			is_no_damage = true

	return {
		"damage": int(final_damage),
		"is_weak": is_weak,
		"is_critical": is_critical,
		"is_no_damage": is_no_damage,
		"damage_multiplier": damage_multiplier
	}
# 플레이어 공격 결과 데미지 가져오기 함수
func get_player_attack_result_damage(damage_result):
	return int(damage_result.get("damage", 0))
# 플레이어 공격 결과 약점 여부 가져오기 함수
func is_player_attack_result_weak(damage_result):
	return bool(damage_result.get("is_weak", false))
# 플레이어 공격 결과 치명타 여부 가져오기 함수
func is_player_attack_result_critical(damage_result):
	return bool(damage_result.get("is_critical", false))
# 플레이어 공격 결과가 노데미지 부위인지 확인
func is_player_attack_result_no_damage(damage_result):
	return bool(damage_result.get("is_no_damage", false))
# 플레이어 공격 히트 사운드 재생 함수
func play_player_attack_hit_sound(is_weak, is_critical, is_no_damage = false):
	# 완전 방어 부위는 치명타/약점 여부와 상관없이 block_sound 우선
	if is_no_damage:
		if block_sound != null:
			block_sound.play()
		return

	if is_weak or is_critical:
		if hit_red_sound != null:
			hit_red_sound.play()
	else:
		if hit_normal_sound != null:
			hit_normal_sound.play()
# 적 본체에 플레이어 공격 피해 적용 함수
func apply_player_attack_damage_to_body(damage):
	var before_hp = enemy_hp
	enemy_hp -= damage
	clamp_enemy_body_hp()
	update_enemy_hp_ui()

	return max(0, before_hp - enemy_hp)
# 적 파츠에 플레이어 공격 피해 적용 함수
func apply_player_attack_damage_to_part(part_id, damage):
	if not enemy_part_hp.has(part_id):
		return 0

	var before_hp = int(enemy_part_hp[part_id])
	enemy_part_hp[part_id] -= damage
	clamp_enemy_part_hp(part_id)
	update_debug_hp_labels()

	return max(0, before_hp - int(enemy_part_hp[part_id]))
# 플레이어 공격 피격 연출 실행 함수
func play_player_attack_hit_feedback(damage, is_special_hit):
	hit_effect.position = get_last_hitbox_center_position()
	show_damage_popup(damage, is_special_hit)

	start_enemy_hit_feedback()
# 플레이어 본체 공격 결과 텍스트 표시 함수
func show_player_attack_body_hit_text(hitbox_name, damage, is_weak, is_critical, is_no_damage = false):
	set_battle_text(
		make_player_attack_body_hit_text(
			hitbox_name,
			damage,
			is_weak,
			is_critical,
			is_no_damage
		)
	)
# 플레이어 파츠 공격 결과 텍스트 표시 함수
func show_player_attack_part_hit_text(hitbox_name, damage, is_critical, is_no_damage = false):
	set_battle_text(
		make_player_attack_part_hit_text(
			hitbox_name,
			damage,
			is_critical,
			is_no_damage
		)
	)
# 플레이어 공격 후 파츠 파괴 여부 처리 함수
func process_part_destroy_after_player_attack(part_id, hitbox_name, damage, is_critical, is_no_damage = false):
	if not enemy_part_hp.has(part_id):
		return

	if is_enemy_part_defeated(part_id):
		destroy_enemy_part(part_id)
		return

	show_player_attack_part_hit_text(
		hitbox_name,
		damage,
		is_critical,
		is_no_damage
	)
# 플레이어 공격 적용 함수
func apply_player_attack_hit(hitbox):
	if hitbox.get("target_type", "body") == "part":
		apply_player_attack_part_hit(hitbox)
		return

	last_hitbox_data = hitbox

	var hitbox_name = last_hitbox_data.get("name", "부위")
	var damage_result = make_player_attack_damage_result(last_hitbox_data)
	var damage = get_player_attack_result_damage(damage_result)
	var is_weak = is_player_attack_result_weak(damage_result)
	var is_critical = is_player_attack_result_critical(damage_result)
	var is_no_damage = is_player_attack_result_no_damage(damage_result)

	play_player_attack_hit_sound(is_weak, is_critical, is_no_damage)
	var actual_damage = apply_player_attack_damage_to_body(damage)
	record_pending_reflected_damage("body", "", actual_damage, str(hitbox.get("id", "")))

	play_player_attack_hit_feedback(
		damage,
		(is_weak or is_critical) and not is_no_damage
	)

	show_player_attack_body_hit_text(
		hitbox_name,
		damage,
		is_weak,
		is_critical,
		is_no_damage
	)
# 플레이어 공격 빗나감 결과 처리 함수
func process_player_attack_miss_result():
	if player_attack_hit:
		return

	set_battle_text(make_player_attack_miss_text())
# 플레이어 공격 후 결과 대기 함수s
func wait_after_player_attack_result():
	await get_tree().create_timer(1.0).timeout
# 플레이어 공격 후 적 처치 확인 함수
func check_enemy_defeated_after_player_attack():
	if not is_enemy_body_defeated():
		return false

	await handle_enemy_defeated()
	return true
# 플레이어 공격 후 적 턴 시작 함수
func start_enemy_turn_after_player_attack():
	start_enemy_turn()
# 플레이어 공격 종료 처리 함수
func finish_player_attack_flow():
	process_player_attack_miss_result()

	await wait_after_player_attack_result()

	# 첫 발의 반사와 부위 파괴는 즉시 처리하되, 반사 턴은 마지막 발에서만 차감한다.
	if bonus_shot_ready and not is_enemy_body_defeated():
		bonus_shot_ready = false
		is_player_turn = false
		if not await apply_pending_reflected_damage():
			return
		if not await process_pending_enemy_part_destroy_events():
			return
		if battle_ended or player_hp <= 0 or await check_enemy_defeated_after_player_attack():
			return
		is_player_turn = true
		start_attack_mode()
		set_battle_text("검은 늑대의 반지 · 한 번 더 공격할 수 있다.")
		return
	bonus_shot_ready = false
	# 결정타로 적/파츠가 파괴되어도 이미 예약된 반사 피해는 먼저 적용한다.
	if not await finish_player_turn_special_effects():
		return

	# 관통 공격 및 예약된 반사 피해까지 모두 처리한 뒤 파괴 이벤트 실행
	if not await process_pending_enemy_part_destroy_events():
		return

	if await check_enemy_defeated_after_player_attack():
		return

	start_enemy_turn_after_player_attack()
# 플레이어 공격 입력 잠금 해제 함수
func finish_player_attack_input_process():
	unlock_battle_input_process()

	if battle_ended:
		set_action_buttons_disabled(true)
# 플레이어 공격 충돌 상태 초기화 함수
func reset_player_attack_collision_state():
	player_attack_hit = false
	pierce_basicd_hitbox_ids.clear()
	player_attack_hitbox_debug.visible = false
# 플레이어 공격 투사체 상태 초기화 함수
func reset_player_attack_projectile_state():
	active_attack_projectile = null
	active_attack_direction = Vector2.ZERO
	current_projectile_data = {}
# 플레이어 공격 시작 상태 초기화 함수
func reset_player_attack_start_state():
	reset_player_attack_collision_state()
	reset_player_attack_projectile_state()
# 플레이어 공격 종료 상태 정리 함수
func reset_player_attack_end_state():
	player_attack_hitbox_debug.visible = false
	active_attack_projectile = null
	active_attack_direction = Vector2.ZERO
# 플레이어 공격 실행 함수
func execute_player_attack():
	if not is_attack_mode:
		return

	if not can_start_battle_input_process():
		return

	lock_battle_input_process()

	end_attack_mode()

	reset_player_attack_start_state()

	await fire_player_attack_projectile()
	await finish_player_attack_flow()

	finish_player_attack_input_process()
# 발사체 사운드 재생 함수
func play_projectile_sound(sound_id):
	if sound_id == "":
		return

	if sound_id == "slash":
		if slash_sound != null:
			slash_sound.stop()
			slash_sound.play()

	elif sound_id == "impact":
		if impact_sound != null:
			impact_sound.stop()
			impact_sound.play()

	elif sound_id == "shot":
		if shot_sound != null:
			shot_sound.stop()
			shot_sound.play()
			
	elif sound_id == "electric":
		if electric_sound != null:
			electric_sound.stop()
			electric_sound.play()
			
	elif sound_id == "impact_02":
		if impact_sound_02 != null:
			impact_sound_02.stop()
			impact_sound_02.play()
			
	elif sound_id == "fire":
		if fire_sound != null:
			fire_sound.stop()
			fire_sound.play()
			
	elif sound_id == "fire_02":
		if fire_sound_02 != null:
			fire_sound_02.stop()
			fire_sound_02.play()
			
	elif sound_id == "laser":
		if laser_sound != null:
			laser_sound.stop()
			laser_sound.play()
			
	elif sound_id == "splat":
		if splat_sound != null:
			splat_sound.stop()
			splat_sound.play()
			
	elif sound_id == "explosion":
		if explosion_sound != null:
			explosion_sound.stop()
			explosion_sound.play()
# 현재 플레이어 공격 투사체 크기 가져오기 함수
func get_current_attack_projectile_size():
	var projectile_size = current_projectile_data.get("size", [200, 200])

	if typeof(projectile_size) != TYPE_ARRAY:
		return Vector2(200, 200)

	if projectile_size.size() < 2:
		return Vector2(200, 200)

	return Vector2(projectile_size[0], projectile_size[1])
# 현재 플레이어 공격 투사체 속도 가져오기 함수
func get_current_attack_projectile_speed():
	return float(current_projectile_data.get("speed", 1200))
# 현재 플레이어 공격 투사체 지속 시간 가져오기 함수
func get_current_attack_projectile_life_time():
	return float(current_projectile_data.get("life_time", 0.9))
# 현재 플레이어 공격 투사체 프레임 시간 가져오기 함수
func get_current_attack_projectile_frame_time():
	return float(current_projectile_data.get("frame_time", 0.04))
# 투사체 프레임 경로 기본값 보정 함수
func get_safe_projectile_frames_path(frames_path):
	var safe_path = str(frames_path)

	if safe_path == "":
		return "res://imgs/effects/slash/slash_"

	return safe_path
# 투사체 프레임 개수 기본값 보정 함수
func get_safe_projectile_frame_count(frame_count):
	var safe_count = int(frame_count)

	if safe_count < 1:
		return 1

	return safe_count
# 현재 플레이어 공격 투사체 프레임 목록 가져오기 함수
func get_current_attack_projectile_frames():
	var frame_count = get_safe_projectile_frame_count(
		current_projectile_data.get("frame_count", 9)
	)

	var frames_path = get_safe_projectile_frames_path(
		current_projectile_data.get("frames_path", "res://imgs/effects/slash/slash_")
	)

	return make_effect_frames(frames_path, frame_count)
# 프레임 목록에서 안전하게 프레임 경로 가져오기 함수
func get_frame_path_by_index(frame_paths, frame_index):
	if typeof(frame_paths) != TYPE_ARRAY:
		return ""

	if frame_paths.size() == 0:
		return ""

	if frame_index < 0:
		frame_index = 0

	if frame_index >= frame_paths.size():
		frame_index = frame_index % frame_paths.size()

	return str(frame_paths[frame_index])
# 플레이어 공격 투사체 프레임 텍스처 가져오기 함수
func get_player_attack_projectile_frame_texture(
	frame_paths,
	frame_index
):
	var frame_path = get_frame_path_by_index(
		frame_paths,
		frame_index
	)

	if frame_path == "":
		return null

	return get_cached_battle_texture(
		frame_path,
		"player attack projectile frame / "
		+ str(get_current_attack_projectile_id())
	)
# 투사체 데이터에서 프레임 개수 가져오기 함수
func get_projectile_frame_count_from_data(projectile_data):
	if projectile_data == null:
		return 9

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return 9

	return get_safe_projectile_frame_count(
		projectile_data.get("frame_count", 9)
	)
# 투사체 데이터에서 프레임 경로 가져오기 함수
func get_projectile_frames_path_from_data(projectile_data):
	if projectile_data == null:
		return "res://imgs/effects/slash/slash_"

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return "res://imgs/effects/slash/slash_"

	return get_safe_projectile_frames_path(
		projectile_data.get("frames_path", "res://imgs/effects/slash/slash_")
	)
# 투사체 데이터에서 프레임 목록 가져오기 함수
func get_projectile_frames_from_data(projectile_data):
	var frame_count = get_projectile_frame_count_from_data(projectile_data)
	var frames_path = get_projectile_frames_path_from_data(projectile_data)

	return make_effect_frames(frames_path, frame_count)
# 적 탄막 프레임 텍스처 가져오기 함수
func get_enemy_projectile_frame_texture(
	frame_paths,
	frame_index,
	projectile_id = ""
):
	var frame_path = get_frame_path_by_index(
		frame_paths,
		frame_index
	)

	if frame_path == "":
		return null

	return get_cached_battle_texture(
		frame_path,
		"enemy projectile frame / "
		+ str(projectile_id)
	)
# 현재 플레이어 공격 투사체 사운드 재생 함수
func play_current_attack_projectile_sound():
	var sound_id = str(current_projectile_data.get("sound", ""))

	play_projectile_sound(sound_id)
# 플레이어 공격 투사체 비주얼 초기화 함수
func setup_player_attack_projectile_visual():
	var projectile_size = get_current_attack_projectile_size()

	slash_effect.size = projectile_size
	slash_effect.pivot_offset = slash_effect.size / 2

	# 무기의 중앙에서 투사체가 발사되도록 위치 계산
	var weapon_center = (
		weapon_sprite.position
		+ weapon_sprite.pivot_offset
	)

	slash_effect.position = (
		weapon_center
		- slash_effect.pivot_offset
	)

	slash_effect.rotation_degrees = weapon_angle_offset
	slash_effect.visible = true
# 플레이어 공격 투사체 종료 정리 함수
func clear_player_attack_projectile_visual():
	slash_effect.visible = false
	slash_effect.texture = null
	current_projectile_data = {}

	reset_player_attack_end_state()
# 플레이어 공격 투사체 데이터 유효성 확인 함수
func is_valid_player_attack_projectile_data(projectile_data):
	if projectile_data == null:
		return false

	if typeof(projectile_data) != TYPE_DICTIONARY:
		return false

	if projectile_data.is_empty():
		return false

	return true
# 현재 플레이어 공격 투사체 데이터 준비 함수
func prepare_current_attack_projectile_data():
	current_projectile_data = get_current_projectile_data()

	if not is_valid_player_attack_projectile_data(current_projectile_data):
		push_error("투사체 데이터가 없음: " + get_current_attack_projectile_id())
		current_projectile_data = {}
		return false

	return true
# 플레이어 공격 투사체 상태 준비 함수
func prepare_player_attack_projectile_state():
	active_attack_projectile = slash_effect
	active_attack_direction = Vector2.UP.rotated(deg_to_rad(weapon_angle_offset))
# 플레이어 공격 투사체 실행 데이터 생성 함수
func make_player_attack_projectile_runtime_data():
	return {
		"speed": get_current_attack_projectile_speed(),
		"life_time": get_current_attack_projectile_life_time(),
		"frame_time": get_current_attack_projectile_frame_time(),
		"frames": get_current_attack_projectile_frames()
	}
# 플레이어 공격 투사체 프레임 적용 함수
func apply_player_attack_projectile_frame(projectile_frames, frame_index):
	var frame_texture = get_player_attack_projectile_frame_texture(
		projectile_frames,
		frame_index
	)

	if frame_texture != null:
		slash_effect.texture = frame_texture
# 플레이어 공격 투사체 1프레임 이동 함수
func move_player_attack_projectile_one_frame(projectile_speed, projectile_frame_time):
	slash_effect.position += active_attack_direction * projectile_speed * projectile_frame_time
# 플레이어 공격 투사체 디버그 표시 함수
func update_player_attack_projectile_debug():
	if not debug_mode:
		player_attack_hitbox_debug.visible = false
		return

	var hitbox_offset = get_player_attack_hitbox_offset()
	var hitbox_size = get_player_attack_hitbox_size()

	var projectile_transform = slash_effect.get_global_transform()

	# 회전이 적용된 히트박스 왼쪽 위 전역 좌표
	var hitbox_global_position = projectile_transform * hitbox_offset

	var debug_parent = player_attack_hitbox_debug.get_parent()
	var debug_parent_inverse = debug_parent.get_global_transform().affine_inverse()

	# HitboxDebugContainer 로컬 좌표로 변환
	var debug_local_position = (
		debug_parent_inverse * hitbox_global_position
	)

	var projectile_global_rotation = (
		slash_effect.get_global_transform().get_rotation()
	)

	var debug_parent_global_rotation = (
		debug_parent.get_global_transform().get_rotation()
	)

	player_attack_hitbox_debug.visible = true
	player_attack_hitbox_debug.size = hitbox_size
	player_attack_hitbox_debug.pivot_offset = Vector2.ZERO
	player_attack_hitbox_debug.position = debug_local_position
	player_attack_hitbox_debug.rotation = (
		projectile_global_rotation
		- debug_parent_global_rotation
	)
# 플레이어 공격 투사체 충돌 처리 함수
func process_player_attack_projectile_collision():
	var weapon_data = get_current_weapon_data()
	var piercing = bool(weapon_data.get("piercing", false))

	var collided_hitboxes = get_attack_collided_hitboxes()

	return apply_player_attack_to_collided_hitboxes(
		collided_hitboxes,
		piercing
	)
# 플레이어 공격 투사체 프레임 인덱스 갱신 함수
func get_next_player_attack_projectile_frame_index(frame_index, projectile_frames):
	frame_index += 1

	if projectile_frames.size() > 0 and frame_index >= projectile_frames.size():
		frame_index = 0

	return frame_index
# 플레이어 공격 투사체 발사 함수
func fire_player_attack_projectile():
	if not prepare_current_attack_projectile_data():
		return

	prepare_player_attack_projectile_state()

	var runtime_data = make_player_attack_projectile_runtime_data()

	var projectile_speed = float(runtime_data.get("speed", 1200.0))
	var projectile_life_time = float(runtime_data.get("life_time", 0.9))
	var projectile_frame_time = float(runtime_data.get("frame_time", 0.04))
	var projectile_frames = runtime_data.get("frames", [])

	setup_player_attack_projectile_visual()
	play_current_attack_projectile_sound()

	var elapsed_time = 0.0
	var frame_index = 0

	while elapsed_time < projectile_life_time:
		apply_player_attack_projectile_frame(
			projectile_frames,
			frame_index
		)

		move_player_attack_projectile_one_frame(
			projectile_speed,
			projectile_frame_time
		)

		update_player_attack_projectile_debug()

		var should_stop_projectile = process_player_attack_projectile_collision()

		if should_stop_projectile:
			break

		await get_tree().create_timer(projectile_frame_time).timeout

		elapsed_time += projectile_frame_time
		frame_index = get_next_player_attack_projectile_frame_index(
			frame_index,
			projectile_frames
		)
			
	clear_player_attack_projectile_visual()
# 배열 데이터를 Vector2로 안전하게 변환하는 함수
func get_vector2_from_array_data(value, fallback_value):
	if typeof(value) != TYPE_ARRAY:
		return fallback_value

	if value.size() < 2:
		return fallback_value

	return Vector2(value[0], value[1])
# 플레이어 공격 히트박스 offset 가져오기 함수
func get_player_attack_hitbox_offset():
	var hitbox_data = current_projectile_data.get("hitbox", {})

	if typeof(hitbox_data) != TYPE_DICTIONARY:
		return Vector2(55, 20)

	return get_vector2_from_array_data(
		hitbox_data.get("offset", [55, 20]),
		Vector2(55, 20)
	)
# 플레이어 공격 히트박스 size 가져오기 함수
func get_player_attack_hitbox_size():
	var hitbox_data = current_projectile_data.get("hitbox", {})

	if typeof(hitbox_data) != TYPE_DICTIONARY:
		return Vector2(90, 90)

	return get_vector2_from_array_data(
		hitbox_data.get("size", [90, 90]),
		Vector2(90, 90)
	)
# 플레이어 공격 히트박스의 회전된 전역 좌표 4개 반환
func get_player_attack_hit_polygon():
	var hitbox_offset = get_player_attack_hitbox_offset()
	var hitbox_size = get_player_attack_hitbox_size()

	# slash_effect 내부 로컬 좌표 기준 히트박스 꼭짓점
	var local_points = PackedVector2Array([
		hitbox_offset,
		hitbox_offset + Vector2(hitbox_size.x, 0),
		hitbox_offset + hitbox_size,
		hitbox_offset + Vector2(0, hitbox_size.y)
	])

	var global_points = PackedVector2Array()
	var projectile_transform = slash_effect.get_global_transform()

	# 투사체의 위치, 회전, pivot_offset이 적용된 전역 좌표로 변환
	for point in local_points:
		global_points.append(projectile_transform * point)

	return global_points
# Rect2를 사각형 폴리곤으로 변환
func rect_to_polygon(rect):
	return PackedVector2Array([
		rect.position,
		rect.position + Vector2(rect.size.x, 0),
		rect.position + rect.size,
		rect.position + Vector2(0, rect.size.y)
	])
# 폴리곤의 충돌 검사 축 목록 생성
func get_polygon_collision_axes(polygon):
	var axes = []

	if polygon.size() < 2:
		return axes

	for i in range(polygon.size()):
		var current_point = polygon[i]
		var next_point = polygon[(i + 1) % polygon.size()]
		var edge = next_point - current_point

		if edge.length_squared() <= 0.0001:
			continue

		var axis = Vector2(-edge.y, edge.x).normalized()
		axes.append(axis)

	return axes
# 하나의 축에 폴리곤을 투영한 최소/최대값 반환
func project_polygon_to_axis(polygon, axis):
	if polygon.size() == 0:
		return Vector2.ZERO

	var min_projection = polygon[0].dot(axis)
	var max_projection = min_projection

	for i in range(1, polygon.size()):
		var projection = polygon[i].dot(axis)

		min_projection = min(min_projection, projection)
		max_projection = max(max_projection, projection)

	return Vector2(min_projection, max_projection)
# 두 볼록 폴리곤이 서로 겹치는지 SAT 방식으로 검사
func do_convex_polygons_intersect(polygon_a, polygon_b):
	if polygon_a.size() < 3:
		return false

	if polygon_b.size() < 3:
		return false

	var axes = get_polygon_collision_axes(polygon_a)
	axes.append_array(get_polygon_collision_axes(polygon_b))

	for axis in axes:
		var projection_a = project_polygon_to_axis(polygon_a, axis)
		var projection_b = project_polygon_to_axis(polygon_b, axis)

		# 분리되는 축이 하나라도 있으면 충돌하지 않음
		if (
			projection_a.y < projection_b.x
			or projection_b.y < projection_a.x
		):
			return false

	return true
# 회전된 플레이어 공격 히트박스와 적 Rect2 충돌 검사
func does_player_attack_polygon_intersect_rect(attack_polygon, target_rect):
	var target_polygon = rect_to_polygon(target_rect)

	return do_convex_polygons_intersect(
		attack_polygon,
		target_polygon
	)
# 회전된 공격 히트박스를 전부 포함하는 AABB 반환
# 실제 충돌 판정은 get_player_attack_hit_polygon()을 사용한다.
func get_player_attack_hit_rect():
	var polygon = get_player_attack_hit_polygon()

	if polygon.size() == 0:
		return Rect2()

	var min_x = polygon[0].x
	var max_x = polygon[0].x
	var min_y = polygon[0].y
	var max_y = polygon[0].y

	for point in polygon:
		min_x = min(min_x, point.x)
		max_x = max(max_x, point.x)
		min_y = min(min_y, point.y)
		max_y = max(max_y, point.y)

	return Rect2(
		Vector2(min_x, min_y),
		Vector2(max_x - min_x, max_y - min_y)
	)
# 플레이어 공격에 맞은 히트박스 고유 ID 생성 함수
func get_attack_hitbox_unique_id(hitbox):
	if hitbox == null:
		return ""

	if typeof(hitbox) != TYPE_DICTIONARY:
		return ""

	var target_type = str(hitbox.get("target_type", "body"))
	var hitbox_id = str(hitbox.get("id", ""))

	if target_type == "part":
		var part_id = str(hitbox.get("part_id", ""))

		if part_id != "":
			return "part:" + part_id + ":" + hitbox_id

	return "body:" + hitbox_id
# 관통 공격에서 이미 맞은 히트박스인지 확인하는 함수
func has_pierce_basicd_hitbox(hitbox):
	var unique_id = get_attack_hitbox_unique_id(hitbox)

	if unique_id == "":
		return false

	return pierce_basicd_hitbox_ids.has(unique_id)
# 관통 공격에서 맞은 히트박스 기록 함수
func mark_pierce_basicd_hitbox(hitbox):
	var unique_id = get_attack_hitbox_unique_id(hitbox)

	if unique_id == "":
		return

	pierce_basicd_hitbox_ids.append(unique_id)
# 공격 충돌 hitbox 유효성 확인 함수
func is_valid_attack_collided_hitbox(hitbox):
	if hitbox == null:
		return false

	if typeof(hitbox) != TYPE_DICTIONARY:
		return false

	if hitbox.is_empty():
		return false

	return true
# 공격 충돌 hitbox 1개 적용 함수
func apply_player_attack_to_single_hitbox(hitbox):
	if not is_valid_attack_collided_hitbox(hitbox):
		return false

	apply_player_attack_hit(hitbox)
	return true
# 일반 공격 충돌 처리 함수
func apply_normal_player_attack_to_hitboxes(collided_hitboxes):
	for hitbox in collided_hitboxes:
		if not apply_player_attack_to_single_hitbox(hitbox):
			continue

		return true

	return false
# 관통 공격 충돌 처리 함수
func apply_piercing_player_attack_to_hitboxes(collided_hitboxes):
	for hitbox in collided_hitboxes:
		if not is_valid_attack_collided_hitbox(hitbox):
			continue

		if has_pierce_basicd_hitbox(hitbox):
			continue

		mark_pierce_basicd_hitbox(hitbox)
		apply_player_attack_hit(hitbox)

	return false
# 플레이어 공격에 충돌한 히트박스 목록 처리 함수
func apply_player_attack_to_collided_hitboxes(collided_hitboxes, piercing):
	if typeof(collided_hitboxes) != TYPE_ARRAY:
		return false

	if collided_hitboxes.size() == 0:
		return false

	player_attack_hit = true
	player_attack_hitbox_debug.visible = false

	if piercing:
		return apply_piercing_player_attack_to_hitboxes(collided_hitboxes)

	return apply_normal_player_attack_to_hitboxes(collided_hitboxes)
# 공격 충돌 결과 목록 추가 함수
func append_attack_collided_hitboxes(results, hitboxes):
	if typeof(hitboxes) != TYPE_ARRAY:
		return

	for hitbox in hitboxes:
		if hitbox == null:
			continue

		if typeof(hitbox) != TYPE_DICTIONARY:
			continue

		if hitbox.is_empty():
			continue

		results.append(hitbox)
# 본체 공격 충돌 대상 수집 함수
func collect_body_attack_collisions(attack_polygon):
	return get_attack_collided_body_hitboxes(attack_polygon)
# 파츠 공격 충돌 대상 수집 함수
func collect_part_attack_collisions(attack_polygon):
	return get_attack_collided_part_hitboxes(attack_polygon)
# 플레이어 공격 충돌 대상 전체 수집 함수
func collect_attack_collisions(attack_polygon):
	var results = []

	append_attack_collided_hitboxes(
		results,
		collect_body_attack_collisions(attack_polygon)
	)

	append_attack_collided_hitboxes(
		results,
		collect_part_attack_collisions(attack_polygon)
	)

	return results# 플레이어 공격 투사체 히트 판정 체크 함수
func get_attack_collided_hitboxes():
	var attack_polygon = get_player_attack_hit_polygon()

	return collect_attack_collisions(attack_polygon)
# 적 파츠 공격 충돌 hitbox 데이터 생성 함수
func make_part_attack_hitbox_copy(part_id):
	var hitbox = get_enemy_part_hitbox_by_part_id(part_id)

	if hitbox.is_empty():
		return {}

	var copied_hitbox = hitbox.duplicate(true)
	copied_hitbox["target_type"] = "part"
	copied_hitbox["part_id"] = part_id

	return copied_hitbox
# 적 본체와 회전된 플레이어 공격 히트박스 충돌 검사
func get_attack_collided_body_hitboxes(attack_polygon):
	var results = []
	var body_hitboxes = get_current_enemy_body_hitboxes()
	var enemy_rect = enemy_sprite.get_global_rect()

	for hitbox in body_hitboxes:
		if not is_valid_body_hitbox_data(hitbox):
			continue

		var rect_data = get_hitbox_rect_data(hitbox)
		var hitbox_rect = make_scaled_hitbox_rect(
			enemy_rect,
			rect_data
		)

		if does_player_attack_polygon_intersect_rect(
			attack_polygon,
			hitbox_rect
		):
			var copied_hitbox = make_body_hitbox_copy(hitbox)
			results.append(copied_hitbox)

	return results
# 적 파츠 공격 판정 Rect 생성 함수
func make_part_attack_hitbox_rect(part_id, enemy_rect):
	var hitbox = get_enemy_part_hitbox_by_part_id(part_id)

	if hitbox.is_empty():
		return Rect2()

	var rect_data = get_hitbox_rect_data(hitbox)

	if rect_data.size() < 4:
		return Rect2()

	return make_scaled_hitbox_rect(enemy_rect, rect_data)
# 적 파츠와 회전된 플레이어 공격 히트박스 충돌 검사
func get_attack_collided_part_hitboxes(attack_polygon):
	var results = []
	var enemy_rect = enemy_sprite.get_global_rect()

	for part_id in get_active_enemy_part_ids():
		var hitbox_rect = make_part_attack_hitbox_rect(
			part_id,
			enemy_rect
		)

		if hitbox_rect.size == Vector2.ZERO:
			continue

		if not does_player_attack_polygon_intersect_rect(
			attack_polygon,
			hitbox_rect
		):
			continue

		var copied_hitbox = make_part_attack_hitbox_copy(part_id)

		if copied_hitbox.is_empty():
			continue

		results.append(copied_hitbox)

	return results
# 플레이어 전투 뉴뉴 조작 사운드 함수
func play_click_sound():
	if click_sound != null:
		click_sound.play()
# 행동 버튼 인덱스 보정 함수
func clamp_action_button_index():
	if action_buttons.size() == 0:
		action_button_index = 0
		return

	if action_button_index < 0:
		action_button_index = 0

	if action_button_index >= action_buttons.size():
		action_button_index = action_buttons.size() - 1
# 행동 버튼 포커스 표시 가능 여부 확인 함수
func can_show_action_button_focus():
	if battle_ended:
		return false

	if not is_player_alive():
		return false

	if not is_player_turn:
		return false

	if is_priority_battle_mode_active():
		return false

	return true
# 특정 행동 버튼이 현재 포커스 대상인지 확인하는 함수
func is_action_button_focus_target(index):
	if not can_show_action_button_focus():
		return false

	if index != action_button_index:
		return false

	if index < 0 or index >= action_buttons.size():
		return false

	var button = action_buttons[index]

	if button == null:
		return false

	if button.disabled:
		return false

	return true
# 행동 버튼 기본 텍스트 가져오기 함수
func get_action_button_base_text(index):
	if index >= 0 and index < action_button_base_texts.size():
		return action_button_base_texts[index]

	if index >= 0 and index < action_buttons.size():
		var button = action_buttons[index]

		if button != null:
			return button.text.replace("▶ ", "").strip_edges()

	return ""
# 플레이어 전투 메뉴 조작 포커스 함수
func update_action_button_focus():
	if action_buttons.size() == 0:
		return

	clamp_action_button_index()

	for i in range(action_buttons.size()):
		var button = action_buttons[i]

		if button == null:
			continue

		var base_text = get_action_button_base_text(i)

		if is_action_button_focus_target(i):
			button.text = "▶ " + base_text
		else:
			button.text = "  " + base_text
# 플레이어 전투 메뉴 조작 함수
func move_action_button_focus(direction):
	if action_buttons.size() == 0:
		return

	clamp_action_button_index()

	for i in range(action_buttons.size()):
		action_button_index += direction

		if action_button_index < 0:
			action_button_index = action_buttons.size() - 1

		if action_button_index >= action_buttons.size():
			action_button_index = 0

		if not action_buttons[action_button_index].disabled:
			break

	play_click_sound()
	update_action_button_focus()
# 전투 우선 처리 모드 활성 여부 확인 함수
func is_priority_battle_mode_active():
	if is_observing:
		return true

	if is_item_selecting:
		return true

	if waiting_enemy_attack:
		return true

	if is_defense_mode:
		return true

	if is_attack_mode:
		return true

	return false
# 플레이어가 전투에서 살아있는지 확인하는 함수
func is_player_alive():
	return player_hp > 0
# 플레이어 기본 행동 가능 여부 확인 함수
func can_player_choose_action():
	if battle_ended:
		return false

	if not is_player_alive():
		return false

	if not is_player_turn:
		return false

	if is_processing_battle_input:
		return false

	if is_priority_battle_mode_active():
		return false

	return true
# 플레이어 행동 버튼 입력 가능 여부 확인 함수
func can_update_action_button_input():
	if not can_player_choose_action():
		return false

	if action_buttons.size() == 0:
		return false

	return true
# 현재 선택된 행동 버튼 가져오기 함수
func get_selected_action_button():
	if action_buttons.size() == 0:
		return null

	if action_button_index < 0:
		action_button_index = 0

	if action_button_index >= action_buttons.size():
		action_button_index = action_buttons.size() - 1

	return action_buttons[action_button_index]
# 플레이어 행동 버튼 방향 입력 처리 함수
func update_action_button_direction_input():
	if Input.is_action_just_pressed("move_back"):
		move_action_button_focus(1)

	if Input.is_action_just_pressed("move_forward"):
		move_action_button_focus(-1)
# 플레이어 행동 버튼 확정 입력 처리 함수
func update_action_button_confirm_input():
	# 조우 문구나 직전 결과를 넘긴 Space가 그대로 공격 확정으로
	# 이어지지 않도록, 먼저 Space가 완전히 해제됐는지 확인한다.
	if not player_action_confirm_ready:
		if not Input.is_action_pressed("ui_accept"):
			player_action_confirm_ready = true

		return

	if not Input.is_action_just_pressed("ui_accept"):
		return

	var selected_button = get_selected_action_button()

	if selected_button == null:
		return

	if selected_button.disabled:
		return

	player_action_confirm_ready = false
	selected_button.emit_signal("pressed")
# 플레이어 전투 메뉴 키보드 입력 함수
func update_action_button_keyboard_input():
	if not can_update_action_button_input():
		return

	update_action_button_direction_input()
	update_action_button_confirm_input()
# 플레이어 상태이상 부여 함수
func apply_player_status_effects(effect_ids):
	var added_new_status = false
	var added_effects = []

	# 상태이상이 없는 일반 탄막 피격에서는 초상화/행동 UI를
	# 다시 계산하지 않는다. 다량 탄막 피격 시 불필요한 작업 방지.
	if typeof(effect_ids) != TYPE_ARRAY or effect_ids.size() == 0:
		return added_effects

	for effect_id in effect_ids:
		if effect_id == "":
			continue

		if not player_status_effects.has(effect_id):
			added_new_status = true
			added_effects.append(effect_id)

		player_status_effects[effect_id] = true

	# 이미 보유한 상태가 다시 들어온 경우에도 UI를 재구성하지 않는다.
	if not added_new_status:
		return added_effects

	play_status_effect_flash()
	update_player_portrait_by_status()
	update_player_action_text_by_status()

	return added_effects
# 탄막 상태이상 목록 가져오기 함수
func get_projectile_status_effects(projectile_info, projectile_data):
	if projectile_info.has("status_effects"):
		return projectile_info.get("status_effects", [])

	if projectile_info.has("status_effect"):
		return [projectile_info.get("status_effect", "")]

	if projectile_data.has("status_effects"):
		return projectile_data.get("status_effects", [])

	if projectile_data.has("status_effect"):
		return [projectile_data.get("status_effect", "")]

	return []
# 적 턴 상태이상 결과 누적 함수
func add_enemy_turn_status_effects(effect_ids):
	for effect_id in effect_ids:
		if effect_id == "":
			continue

		if enemy_turn_applied_status_effects.has(effect_id):
			continue

		enemy_turn_applied_status_effects.append(effect_id)
# 적 턴 플레이어 피해 텍스트 생성 함수
func make_enemy_turn_damage_text():
	if enemy_turn_total_damage <= 0:
		return ""

	return str(int(enemy_turn_total_damage)) + " 의 피해를 입었다."
# 적 턴 라이프 드레인 회복 텍스트 생성 함수
func make_enemy_turn_life_drain_text():
	if enemy_turn_total_heal <= 0:
		return ""

	return "적이 빼앗은 생명력으로 체력을 " + str(int(enemy_turn_total_heal)) + " 회복했다."
# 적 턴 상태이상 적용 텍스트 생성 함수
func make_enemy_turn_status_effect_text():
	if enemy_turn_applied_status_effects.size() == 0:
		return ""

	return get_status_applied_text(enemy_turn_applied_status_effects)
# 적 턴 플레이어 피해/상태이상 결과 텍스트 생성 함수
func make_enemy_turn_player_result_text():
	var lines = []

	var damage_text = make_enemy_turn_damage_text()

	if damage_text != "":
		lines.append(damage_text)

	var life_drain_text = make_enemy_turn_life_drain_text()

	if life_drain_text != "":
		lines.append(life_drain_text)

	var status_text = make_enemy_turn_status_effect_text()

	if status_text != "":
		lines.append(status_text)

	return "\n".join(lines)
# 탄막 도중에는 텍스트/입력 흐름을 건드리지 않고 방어 종료 후 표시한다.
func show_pending_consumable_revival_notice():
	if not revival_notice_pending or game_over_started:
		return
	revival_notice_pending = false
	await show_battle_text_for_seconds("축복받은 깃털의 힘으로 체력이 모두 회복되었다.", 1.0)
# 적 턴 플레이어 피해 결과 표시 함수
func show_enemy_turn_player_damage_result():
	if game_over_started:
		return

	var result_text = make_enemy_turn_player_result_text()

	if result_text != "":
		await show_battle_text_for_seconds(result_text, 1.0)
	await show_pending_consumable_revival_notice()
# 적 탄막 기본 피해량 가져오기 함수
func get_enemy_projectile_base_damage(projectile_info):
	if projectile_info != null and typeof(projectile_info) == TYPE_DICTIONARY:
		return int(projectile_info.get("damage", current_enemy_pattern.get("damage", 1)))

	return int(current_enemy_pattern.get("damage", 1))
# 적에 의한 HP 피해 공통 처리 (탄막과 직접 피해가 동일한 심장 모형 규칙 사용)
func apply_enemy_damage_to_player_hp(damage):
	var before_hp = player_hp

	player_hp -= damage

	# 주물 심장 모형 처리 로직
	if bool(player_effective_stats.get("cannot_die", false)) and before_hp >= 1 and player_hp < 1:
		player_hp = 1

	if player_hp < 0:
		player_hp = 0

	var actual_damage = max(0, before_hp - player_hp)
	try_consumable_revival()
	return actual_damage
# 플레이어 탄막 피해 적용 함수 (직접 피해는 이 누적값에 포함하지 않는다.)
func apply_enemy_projectile_damage_to_player(damage):
	var actual_damage = apply_enemy_damage_to_player_hp(damage)
	enemy_turn_total_damage += actual_damage

	return actual_damage
# 플레이어 탄막 피격 사운드 재생 함수
func play_player_projectile_hit_sound(danger_type):
	if danger_type == "parry_only":
		if hit_red_sound != null:
			hit_red_sound.play()
	else:
		if hit_normal_sound != null:
			hit_normal_sound.play()
# 플레이어 탄막 상태이상 적용 함수
func apply_enemy_projectile_status_effects_to_player(projectile_info, projectile_data):
	var status_effects = get_projectile_status_effects(
		projectile_info,
		projectile_data
	)

	if typeof(status_effects) != TYPE_ARRAY or status_effects.size() == 0:
		return

	var added_effects = apply_player_status_effects(status_effects)
	add_enemy_turn_status_effects(added_effects)
# 플레이어 탄막 피격 후 사망 처리 함수
func check_player_death_after_projectile_hit():
	if player_hp <= 0:
		start_game_over_flow()
# 플레이어 탄막 피격 처리 함수
func apply_projectile_hit_to_player(projectile_info, projectile_data, danger_type):
	var base_damage = get_enemy_projectile_base_damage(projectile_info)
	var damage = get_player_received_damage(base_damage)
	var actual_damage = apply_enemy_projectile_damage_to_player(damage)

	play_player_hit_flash()
	apply_enemy_projectile_status_effects_to_player(projectile_info, projectile_data)
	play_player_projectile_hit_sound(danger_type)
	apply_current_enemy_pattern_player_hit_effects(actual_damage)

	update_player_hp_ui()
	check_player_death_after_projectile_hit()

	return actual_damage
# 플레이어 받는 데미지 계산 함수
func get_player_received_damage(base_damage):
	var damage = float(base_damage)
	# 플레이어 받는 피해 증가 및 감소 옵션 적용을 위한 기반
	damage *= float(player_effective_stats.get("damage_taken_multiplier", 1.0))
	damage *= float(get_consumable_buff_value("damage_reduction", "damage_taken_multiplier", 1.0))

	if has_player_status_effect("despair"):
		damage *= 1.5

	return int(ceil(damage))
# 플레이어 상태이상 보유 확인 함수
func has_player_status_effect(effect_id):
	return player_status_effects.has(effect_id)
# 플레이어 상태이상 적용 방어 이동속도 함수
func get_defense_move_speed_with_status(weapon_data):
	var move_speed = float(weapon_data.get("defense_move_speed", 500))
	move_speed *= float(get_consumable_buff_value("defense_speed", "defense_speed_multiplier", 1.0))

	if has_player_status_effect("lethargy"):
		move_speed *= 0.7

	return move_speed
# 플레이어 상태이상 적용 공격 스윙 속도 함수
func get_attack_swing_speed_with_status(weapon_data):
	var swing_speed = float(weapon_data.get("attack_swing_speed", 3.0))

	if has_player_status_effect("fear"):
		swing_speed *= 1.5

	return swing_speed
# 플레이어 상태이상에 따른 초상화 갱신 함수
func update_player_portrait_by_status():
	var portrait_key = "normal"
 
	if has_player_status_effect("despair"):
		portrait_key = "despair"
	elif has_player_status_effect("fear"):
		portrait_key = "fear"
	elif has_player_status_effect("lethargy"):
		portrait_key = "lethargy"

	var resolved_key = portrait_key

	if not player_portrait_paths.has(resolved_key):
		resolved_key = "normal"

	if not player_portrait_paths.has(resolved_key):
		return

	# 이미 같은 초상화를 표시 중이면 다시 texture를 할당하지 않는다.
	if (
		current_player_portrait_key == resolved_key
		and player_portrait.texture != null
	):
		return

	var portrait_path = str(player_portrait_paths[resolved_key])
	var portrait_texture = get_cached_battle_texture(
		portrait_path,
		"player portrait / " + resolved_key
	)

	if portrait_texture == null:
		return

	player_portrait.texture = portrait_texture
	current_player_portrait_key = resolved_key
# 플레이어 상태이상 이름 가져오기 함수
func get_status_effect_name(effect_id):
	match effect_id:
		"fear":
			return "공포"
		"lethargy":
			return "무기력"
		"despair":
			return "절망"
		_:
			return effect_id
# 상태이상 적용 텍스트 생성 함수
func get_status_applied_text(effect_ids):
	var lines = []
	var checked_effects = []

	for effect_id in effect_ids:
		if effect_id == "":
			continue

		if checked_effects.has(effect_id):
			continue

		checked_effects.append(effect_id)

		match effect_id:
			"fear":
				lines.append("공포에 질렸다. \n공격 무기의 스윙 스피드가 50% 빨라진다.")
			"lethargy":
				lines.append("무기력에 빠졌다. \n방어 무기의 이동속도가 30% 느려진다.")
			"despair":
				lines.append("절망에 짓눌렸다. \n받는 데미지가 50% 증가한다.")
			_:
				lines.append(get_status_effect_name(effect_id) + " 상태가 되었다.")

	return "\n".join(lines)
# 플레이어 행동 선택 텍스트 상태이상 반영 함수
func update_player_action_text_by_status():
	if not is_player_turn:
		return

	if is_attack_mode:
		return

	if is_defense_mode:
		return

	if is_observing:
		return

	if is_item_selecting:
		return

	if waiting_enemy_attack:
		return

	show_player_turn_start_text()
# 플레이어 턴 시작 텍스트 함수
func get_player_turn_start_text():
	if has_player_status_effect("despair"):
		return "당신은 절망에 짓눌려 있다."
	if has_player_status_effect("fear"):
		return "당신은 공포에 질려있다."
	if has_player_status_effect("lethargy"):
		return "당신은 무기력에 빠져있다."

	return "행동을 선택하세요."
# 플레이어 상태이상 전체 해제 함수
func clear_player_status_effects():
	player_status_effects.clear()
	update_player_portrait_by_status()
	update_player_action_text_by_status()
	status_popup_panel.visible = false
# 플레이어 상태이상 해제 함수
func clear_selected_player_status_effects(effect_ids):
	# 전체 해제시 json에서 "clear_all_status_effects": true 처리하면됨
	for effect_id in effect_ids:
		if player_status_effects.has(effect_id):
			player_status_effects.erase(effect_id)

	update_player_portrait_by_status()
	update_player_action_text_by_status()

	if player_status_effects.size() == 0:
		status_popup_panel.visible = false
# 플레이어 초상화 입력 함수
func _on_player_portrait_gui_input(event):  
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			show_status_popup()
# 플레이어 상태이상 설명 팝업 표시 함수
func show_status_popup():
	status_popup_text.text = get_player_status_description_text()
	status_popup_panel.visible = true
# 상태 설명 텍스트 생성 함수
func make_normal_status_description_text():
	return "정상 상태 : \n차분한 상태이다."
# 플레이어가 보유한 상태이상 설명 목록 생성 함수
func make_player_status_description_lines():
	var lines = []

	if has_player_status_effect("fear"):
		lines.append(make_status_effect_description_text("fear"))

	if has_player_status_effect("lethargy"):
		lines.append(make_status_effect_description_text("lethargy"))

	if has_player_status_effect("despair"):
		lines.append(make_status_effect_description_text("despair"))

	# 초상화 우클릭으로 현재 소모품 버프도 확인할 수 있다.
	if active_consumable_buffs.has("attack"):
		lines.append("각성제 : 공격력 +" + str(get_consumable_buff_value("attack", "attack_bonus", 0)))
	if active_consumable_buffs.has("defense_speed"):
		var percent = int(round((float(get_consumable_buff_value("defense_speed", "defense_speed_multiplier", 1.0)) - 1.0) * 100.0))
		lines.append("주사기 : 방어 이동 속도 +" + str(percent) + "%")
	if active_consumable_buffs.has("damage_reduction"):
		var percent = int(round((1.0 - float(get_consumable_buff_value("damage_reduction", "damage_taken_multiplier", 1.0))) * 100.0))
		lines.append("검은 깃털 : 적 피해 -" + str(percent) + "%")
	if active_consumable_buffs.has("revival"):
		lines.append("축복받은 깃털 : 부활 대기")
	return lines
# 상태이상 설명 텍스트 생성 함수
func make_status_effect_description_text(effect_id):
	match effect_id:
		"fear":
			return "공포 상태 : \n공격 무기의\n스윙 스피드가 50% 빨라진다.\n"

		"lethargy":
			return "무기력 상태 : \n방어 무기의\n이동속도가 30% 느려진다.\n"

		"despair":
			return "절망 상태 : \n받는 데미지가\n50% 증가한다.\n"

		_:
			return get_status_effect_name(effect_id) + " 상태 : \n알 수 없는 상태이상이다.\n"
# 플레이어 상태이상 설명 텍스트 함수
func get_player_status_description_text():
	var lines = make_player_status_description_lines()

	if lines.size() == 0:
		return make_normal_status_description_text()

	return "\n".join(lines)
# 플레이어 피격시 왼쪽 패널 빨간 플래시 함수
func play_player_hit_flash():
	if player_hit_flash_tween != null and player_hit_flash_tween.is_valid():
		player_hit_flash_tween.kill()

	player_hit_flash.color = Color(1, 0, 0, 0.45)

	player_hit_flash_tween = create_tween()
	player_hit_flash_tween.tween_property(
		player_hit_flash,
		"color:a",
		0.0,
		0.45
	)
# 플레이어 상태이상 발생시 왼쪽 패널 검은 플래시 함수
func play_status_effect_flash():
	if status_effect_flash_tween != null and status_effect_flash_tween.is_valid():
		status_effect_flash_tween.kill()

	status_effect_flash.color = Color(0, 0, 0, 0.6)

	status_effect_flash_tween = create_tween()
	status_effect_flash_tween.tween_property(
		status_effect_flash,
		"color:a",
		0.0,
		0.65
	)

	if status_effect_sound != null:
		status_effect_sound.stop()
		status_effect_sound.play()
# 플레이어 방어 모드 좌우 워프 입력 확인 함수
func check_defense_side_warp_input():
	if not is_defense_mode:
		return

	if not side_warp_enabled:
		return

	if weapon_sprite == null or not weapon_sprite.visible:
		return

	var current_time = Time.get_ticks_msec() / 1000.0

	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left"):
		if current_time - last_left_press_time <= side_warp_double_tap_time:
			try_defense_side_warp("left")

		last_left_press_time = current_time

	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right"):
		if current_time - last_right_press_time <= side_warp_double_tap_time:
			try_defense_side_warp("right")

		last_right_press_time = current_time
# 플레이어 방어 무기 좌우 워프 함수
func try_defense_side_warp(direction):
	var area = get_defense_area_global_rect()
	var hit_rect = get_weapon_defense_hit_rect()

	var area_left = area.position.x
	var area_right = area.position.x + area.size.x

	var hit_left = hit_rect.position.x
	var hit_right = hit_rect.position.x + hit_rect.size.x

	if direction == "left":
		if hit_left > area_left + side_warp_margin:
			return

		warp_defense_weapon_to_side("right")

	elif direction == "right":
		if hit_right < area_right - side_warp_margin:
			return

		warp_defense_weapon_to_side("left")
# 플레이어 방어 무기를 특정 좌우 끝으로 이동시키는 함수
func warp_defense_weapon_to_side(target_side):
	var area = get_defense_area_global_rect()
	var hit_rect = get_weapon_defense_hit_rect()

	var area_left = area.position.x
	var area_right = area.position.x + area.size.x

	var hit_left = hit_rect.position.x
	var hit_right = hit_rect.position.x + hit_rect.size.x

	var correction = Vector2.ZERO

	if target_side == "right":
		correction.x = area_right - hit_right
	else:
		correction.x = area_left - hit_left

	weapon_sprite.global_position += correction
	clamp_defense_weapon_to_area()

	play_ui_warp_sound()
# 플레이어 UI 워프 효과음 재생 함수
func play_ui_warp_sound():
	if ui_warp_sound != null:
		ui_warp_sound.stop()
		ui_warp_sound.play()
# 플레이어 방어 가능 영역 전역 좌표 반환 함수
func get_defense_area_global_rect():
	var area = center_panel.get_global_rect()

	# 빨간 테두리와 너무 딱 붙는 게 싫으면 약간 안쪽으로 줄임
	var padding = 8.0
	area.position += Vector2(padding, padding)
	area.size -= Vector2(padding * 2.0, padding * 2.0)

	return area
# 플레이어 방어 무기 히트박스를 방어 영역 안에 고정하는 함수
func clamp_defense_weapon_to_area():
	if weapon_sprite == null:
		return

	var area = get_defense_area_global_rect()
	var hit_rect = get_weapon_defense_hit_rect()

	var correction = Vector2.ZERO

	var area_left = area.position.x
	var area_right = area.position.x + area.size.x
	var area_top = area.position.y
	var area_bottom = area.position.y + area.size.y

	var hit_left = hit_rect.position.x
	var hit_right = hit_rect.position.x + hit_rect.size.x
	var hit_top = hit_rect.position.y
	var hit_bottom = hit_rect.position.y + hit_rect.size.y

	if hit_left < area_left:
		correction.x = area_left - hit_left
	elif hit_right > area_right:
		correction.x = area_right - hit_right

	if hit_top < area_top:
		correction.y = area_top - hit_top
	elif hit_bottom > area_bottom:
		correction.y = area_bottom - hit_bottom

	if correction != Vector2.ZERO:
		weapon_sprite.global_position += correction
# 플레이어 현재 체력을 전투 최대 체력 안으로 보정하는 함수
func clamp_battle_player_hp():
	if player_hp > player_max_hp:
		player_hp = player_max_hp

	if player_hp < 0:
		player_hp = 0
# 턴 시작 플레이어 피해량 가져오기 함수
func get_turn_start_player_damage():
	return int(player_effective_stats.get("turn_start_player_damage", 0))
# 턴 시작 플레이어 회복량 가져오기 함수
func get_turn_start_player_heal():
	return int(player_effective_stats.get("turn_start_player_heal", 0))
# 턴 시작 적 피해량 가져오기 함수
func get_turn_start_enemy_damage():
	return int(player_effective_stats.get("turn_start_enemy_damage", 0))
# 플레이어 턴 시작 피해 적용 함수
func apply_turn_start_player_damage_effect(player_damage):
	if player_damage <= 0:
		return false

	var before_hp = player_hp

	player_hp -= player_damage

	if bool(player_effective_stats.get("cannot_die", false)) and before_hp >= 1 and player_hp < 1:
		play_player_hit_flash()
		play_overlap_sound_from_player(hit_normal_sound)
		player_hp = 1

	clamp_battle_player_hp()

	var player_was_damaged = before_hp > player_hp
	try_consumable_revival()

	if player_was_damaged:
		play_player_hit_flash()
		play_overlap_sound_from_player(hit_normal_sound)

	update_player_hp_ui()

	return player_was_damaged
# 턴 시작 플레이어 사망 처리 함수
func check_player_death_after_turn_start_effect():
	if player_hp > 0:
		return false

	prepare_game_over_state()
	await get_tree().create_timer(0.5).timeout
	await game_over()

	return true
# 턴 시작 적 본체 피해 적용 함수
func apply_turn_start_enemy_damage_to_body(enemy_damage):
	if enemy_damage <= 0:
		return false

	if enemy_hp <= 0:
		return false

	var before_hp = enemy_hp

	enemy_hp -= enemy_damage
	clamp_enemy_body_hp()

	# 체력이 10보다 적었을 때 10으로 표시되지 않도록
	# 실제로 감소한 체력만 계산한다.
	var actual_damage = max(
		int(before_hp - enemy_hp),
		0
	)

	if actual_damage <= 0:
		return false

	# 본체 위치에 데미지 팝업 표시
	var body_hitbox = get_body_hitbox_by_id("")

	if not body_hitbox.is_empty():
		show_enemy_value_popup(
			actual_damage,
			body_hitbox,
			"damage",
			false
		)

		# 본체 피격 위치에 개별 hit 이펙트 생성
		spawn_hit_effect_for_hitbox(
			body_hitbox
		)

	return true
# 턴 시작 적 파츠 피해 적용 함수
func apply_turn_start_enemy_damage_to_parts(enemy_damage):
	if enemy_damage <= 0:
		return false

	var damaged_enemy = false

	for part_id in enemy_part_hp.keys():
		if destroyed_parts.has(part_id):
			continue

		var before_hp = int(
			enemy_part_hp.get(
				part_id,
				0
			)
		)

		if before_hp <= 0:
			continue

		enemy_part_hp[part_id] -= enemy_damage
		clamp_enemy_part_hp(part_id)

		var after_hp = int(
			enemy_part_hp.get(
				part_id,
				0
			)
		)

		# 해당 파츠가 실제로 받은 피해량
		var actual_damage = max(
			before_hp - after_hp,
			0
		)

		if actual_damage <= 0:
			continue

		damaged_enemy = true

		# 각 파츠의 고유 히트박스 위치에 데미지 팝업 표시
		var part_hitbox = get_part_hitbox_by_id(
			part_id
		)

		if not part_hitbox.is_empty():
			show_enemy_value_popup(
				actual_damage,
				part_hitbox,
				"damage",
				false
			)

			# 파츠가 파괴 처리되기 전에 해당 위치에 이펙트를 생성한다.
			# 아직 destroyed_parts에 들어가기 전이므로
			# 이번 피해로 파괴되는 파츠에도 정상 표시된다.
			spawn_hit_effect_for_hitbox(
				part_hitbox
			)

		# 팝업 생성 요청 후 파츠 파괴 처리
		# 이펙트 생성 요청이 끝난 다음 파괴
		if is_enemy_part_defeated(part_id):
			destroy_enemy_part(part_id)

	return damaged_enemy
# 턴 시작 적 피해 공통 연출 함수
func play_turn_start_enemy_damage_feedback(_enemy_damage):
	# 효과음과 전체 적 흔들림은 한 번만 실행한다.
	play_overlap_sound_from_player(
		hit_normal_sound
	)

	# hit 이펙트는 본체와 각 살아 있는 파츠의
	# 피해 처리 함수에서 개별적으로 생성한다.
	play_enemy_hit_shake()
# 턴 시작 적 피해 전체 처리 함수
func apply_turn_start_enemy_damage_effect(enemy_damage):
	if enemy_damage <= 0:
		return false

	var damaged_body = apply_turn_start_enemy_damage_to_body(enemy_damage)
	var damaged_parts = apply_turn_start_enemy_damage_to_parts(enemy_damage)
	var damaged_enemy = damaged_body or damaged_parts

	if damaged_enemy:
		play_turn_start_enemy_damage_feedback(enemy_damage)

	update_enemy_hp_ui()
	update_debug_hp_labels()

	return damaged_enemy
# 턴 시작 적 처치 처리 함수
func check_enemy_defeated_after_turn_start_effect():
	if not is_enemy_body_defeated():
		return false

	await get_tree().create_timer(0.5).timeout
	await handle_enemy_defeated()

	return true
# 턴 시작 플레이어 회복 효과 적용 함수
func apply_turn_start_player_heal_effect(player_heal):
	if player_heal <= 0:
		return false

	var before_heal_hp = player_hp

	player_hp += player_heal

	if player_hp > player_max_hp:
		player_hp = player_max_hp

	var healed = player_hp > before_heal_hp

	if healed:
		if healing_sound != null:
			healing_sound.play()

	update_player_hp_ui()

	return healed
# 플레이어 턴 시작 성물/주물 효과 적용 함수
func apply_player_turn_start_relic_effects():
	var player_damage = get_turn_start_player_damage()
	var player_heal = get_turn_start_player_heal()
	var enemy_damage = get_turn_start_enemy_damage()

	var effect_happened = false
	var player_was_damaged = false

	# 1. 먼저 플레이어 피해 효과 적용
	if player_damage > 0:
		player_was_damaged = apply_turn_start_player_damage_effect(player_damage)
		await show_pending_consumable_revival_notice()

		if player_was_damaged:
			effect_happened = true

		if await check_player_death_after_turn_start_effect():
			return false

		if player_was_damaged and enemy_damage > 0:
			await get_tree().create_timer(0.10).timeout

	# 2. 적 본체/파츠 피해 효과 적용
	if enemy_damage > 0:
		var damaged_enemy = apply_turn_start_enemy_damage_effect(enemy_damage)

		if damaged_enemy:
			effect_happened = true

		if not await process_pending_enemy_part_destroy_events():
			return false

		if await check_enemy_defeated_after_turn_start_effect():
			return false

	# 3. 마지막에 플레이어 회복 효과 적용
	if player_heal > 0:
		var healed = apply_turn_start_player_heal_effect(player_heal)

		if healed:
			effect_happened = true

	if effect_happened:
		await get_tree().create_timer(0.45).timeout

	return true
# 현재 무기 데이터 캐시 초기화
func clear_current_weapon_data_cache():
	cached_current_weapon_data.clear()
	cached_current_weapon_id = ""

# ============================================================
# 전투 오디오 설정 관련 함수 모음
# ============================================================

# BGM 기본 볼륨에 유저 설정 볼륨을 더해서 실제 재생 볼륨을 반환하는 함수
func get_adjusted_bgm_volume_db(base_volume_db):
	return float(base_volume_db) + GameSession.get_bgm_volume_db()
# BattleBgm의 기본 볼륨 메타데이터를 갱신하는 함수
func set_battle_bgm_base_volume(base_volume_db):
	if battle_bgm == null:
		return

	battle_bgm.set_meta("base_volume_db", float(base_volume_db))
# 특정 노드 아래의 모든 AudioStreamPlayer를 재귀적으로 찾는 함수
func collect_audio_stream_players(node, result):
	if node == null:
		return

	if node is AudioStreamPlayer:
		result.append(node)

	for child in node.get_children():
		collect_audio_stream_players(child, result)
# 전투 씬 안의 모든 AudioStreamPlayer 목록 반환 함수
func get_all_battle_audio_players():
	var players = []
	collect_audio_stream_players(self, players)
	return players
# 이름 기준으로 BGM 플레이어인지 확인하는 함수
func is_battle_bgm_player(player):
	if player == null:
		return false

	var lower_name = str(player.name).to_lower()

	# 노드 이름에 bgm이 들어가 있으면 BGM으로 처리
	return lower_name.contains("bgm")
# 전투 BGM 플레이어 목록 반환 함수
func get_battle_bgm_players():
	var result = []

	for player in get_all_battle_audio_players():
		if is_battle_bgm_player(player):
			result.append(player)

	return result
# 전투 SFX 플레이어 목록 반환 함수
func get_battle_sfx_players():
	var result = []

	for player in get_all_battle_audio_players():
		if not is_battle_bgm_player(player):
			result.append(player)

	return result
# AudioStreamPlayer 기본 볼륨 저장
func register_audio_base_volume(player):
	if player == null:
		return

	if not player.has_meta("base_volume_db"):
		player.set_meta("base_volume_db", player.volume_db)
# BGM 볼륨 설정 적용
func apply_bgm_volume_to_player(player):
	if player == null:
		return

	register_audio_base_volume(player)

	var base_volume_db = float(player.get_meta("base_volume_db"))
	var setting_volume_db = GameSession.get_bgm_volume_db()

	player.volume_db = base_volume_db + setting_volume_db
# SFX 볼륨 설정 적용
func apply_sfx_volume_to_player(player):
	if player == null:
		return

	register_audio_base_volume(player)

	var base_volume_db = float(player.get_meta("base_volume_db"))
	var setting_volume_db = GameSession.get_sfx_volume_db()

	player.volume_db = base_volume_db + setting_volume_db
# 전투 씬의 모든 오디오에 현재 설정 적용
func apply_battle_audio_settings():
	for player in get_battle_bgm_players():
		apply_bgm_volume_to_player(player)

	for player in get_battle_sfx_players():
		apply_sfx_volume_to_player(player)
