extends Control

enum GameState {
	TITLE,
	BATTLE,
	CLEAR,
	GAMEOVER
}

var game_state = GameState.TITLE

var current_answer = ""
var num1 = 0
var num2 = 0
var correct_answer = 0
var enemy_hp = 100
var player_hp = 3
var enemy_index = 0
var defeat_count = 0
var correct_count = 0
var cleared_problems = []
var time_limit = 10.0
var time_left = 10.0
var timer_running = false


func _process(delta):
	
	if game_state != GameState.BATTLE:
		return

	if not timer_running:
		return

	time_left -= delta
	$TimeBar.value = time_left

	if time_left <= 0:
		timer_running = false
		time_up()
		
func start_timer():
	print("タイマー開始")
	time_left = time_limit
	$TimeBar.max_value = time_limit
	$TimeBar.value = time_left
	timer_running = true
	
func time_up():
	print("時間切れ！")
	player_damage_effect()
	flash_damage()

	show_miss()

	player_hp -= 1
	update_player_hp()

	current_answer = ""
	update_answer_display()

	if player_hp <= 0:
		show_game_over()
	else:
		generate_problem()

var enemies = [
	{
		"name": "スライム",
		"hp": 100,
		"time": 10.0,
		"boss": false,
		"final_boss": false,
		"image": "res://assets/enemies/slime.png"
	},
	{
		"name": "バット",
		"hp": 120,
		"time": 9.0,
		"boss": false,
		"final_boss": false,
		"image": "res://assets/enemies/bat.png"
	},
	{
		"name": "ゴブリン",
		"hp": 150,
		"time": 8.0,
		"boss": false,
		"final_boss": false,
		"image": "res://assets/enemies/goblin.png"
	},
	{
		"name": "ナイト",
		"hp": 180,
		"time": 7.0,
		"boss": false,
		"final_boss": false,
		"image": "res://assets/enemies/knight.png"
	},
	{
		"name": "まほうつかい",
		"hp": 220,
		"time": 6.0,
		"boss": false,
		"final_boss": false,
		"image": "res://assets/enemies/wizard.png"
	},
	{
		"name": "ドラゴン",
		"hp": 300,
		"time": 5.0,
		"boss": true,
		"final_boss": false,
		"image": "res://assets/enemies/dragon.png"
	},
	{
		"name": "大魔王",
		"hp": 500,
		"time": 4.0,
		"boss": true,
		"final_boss": false,
		"image": "res://assets/enemies/demon.png"
	},
	{
		"name": "九九キング",
		"hp": 1000,
		"time": 3.0,
		"boss": true,
		"final_boss": true,
		"image": "res://assets/enemies/kuku_king.png"
	}
]

func load_enemy():
	var enemy = enemies[enemy_index]

	enemy_hp = enemy["hp"]
	time_limit = enemy["time"]

	$EnemyHPBar.max_value = enemy_hp
	$EnemyHPBar.value = enemy_hp

	$EnemySprite.visible = true
	$EnemySprite.modulate.a = 1.0
	$EnemySprite.texture = load(enemy["image"])

	var target_position = Vector2(230, 130)
	var target_scale = Vector2(0.7, 0.7)

	if str(enemy["name"]) == "九九キング":
		target_position = Vector2(115, 80)
		target_scale = Vector2(0.5, 0.5)

	$EnemySprite.position = target_position
	$EnemySprite.scale = Vector2(0.1, 0.1)

	$EnemyNameLabel.text = enemy["name"] + " があらわれた！"

	var tween = create_tween()
	tween.tween_property($EnemySprite, "scale", target_scale, 0.3)

	if enemy["final_boss"]:
		show_king_warning()
	elif enemy["boss"]:
		show_boss_warning()

func _ready():
	randomize()

	update_player_hp()
	update_defeat_count()
	update_correct_count()
	update_progress()

	$TimeBar.max_value = time_limit
	$TimeBar.value = time_limit

	change_state(GameState.TITLE)

	$TitlePanel/AnimationPlayer.play("start_pulse")
	$AnimationPlayer.play("attack_pulse")



func show_king_warning():
	$KingWarningImage.visible = true
	$KingWarningImage.modulate.a = 1.0
	$KingWarningImage.scale = Vector2(0.3, 0.3)

	var king_tween = create_tween()
	king_tween.tween_property($KingWarningImage, "scale", Vector2(1.0, 1.0), 0.25)
	king_tween.tween_interval(1.0)
	king_tween.tween_property($KingWarningImage, "modulate:a", 0.0, 0.4)

	await king_tween.finished

	$KingWarningImage.visible = false


func generate_problem():
	var remaining = []

	for a in range(1, 10):
		for b in range(1, 10):
			var key = str(a) + "x" + str(b)
			if not cleared_problems.has(key):
				remaining.append([a, b])

	if remaining.size() == 0:
		show_clear()
		return

	var problem = remaining.pick_random()
	num1 = problem[0]
	num2 = problem[1]
	correct_answer = num1 * num2

	$QuestionLabel.text = str(num1) + " × " + str(num2) + " ="
	start_timer()

func add_number(num):
	if game_state != GameState.BATTLE:
		return
	if current_answer.length() >= 2:
		return

	current_answer += str(num)
	update_answer_display()

func update_player_hp():
	$PlayerHPLabel.text = ""

	for i in range(player_hp):
		$PlayerHPLabel.text += "♡"

func update_answer_display():
	for child in $AnswerDisplay.get_children():
		child.queue_free()

	for digit in current_answer:
		var path = "res://assets/numbers/" + digit + ".png"

		var img = TextureRect.new()
		img.texture = load(path)
		img.custom_minimum_size = Vector2(80, 80)
		img.expand_mode = TextureRect.EXPAND_FIT_WIDTH
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		$AnswerDisplay.add_child(img)
		
func update_defeat_count():
	$DefeatCountLabel.text = "たおした数：" + str(defeat_count)
	
func update_correct_count():
	$CorrectCountLabel.text = "せいかい：" + str(correct_count)
		
func update_progress():
	$ProgressLabel.text = "たっせい：" + str(cleared_problems.size()) + " / 81"
	
func player_damage_effect():
	var original_pos = $PlayerHPLabel.position

	$PlayerHPLabel.position.x += 10
	await get_tree().create_timer(0.05).timeout

	$PlayerHPLabel.position.x -= 20
	await get_tree().create_timer(0.05).timeout

	$PlayerHPLabel.position = original_pos
	
func flash_damage():
	$DamageFlash.visible = true
	$DamageFlash.color.a = 0.5

	var tween = create_tween()
	tween.tween_property($DamageFlash, "color:a", 0.0, 0.2)

	await tween.finished

	$DamageFlash.visible = false
		

func _on_attack_button_pressed() -> void:
	if game_state != GameState.BATTLE:
		return

	if current_answer == "":
		return

	print("入力:", current_answer)
	print("正解:", correct_answer)

	timer_running = false

	if int(current_answer) == correct_answer:
		print("正解！")

		var key = str(num1) + "x" + str(num2)
		if not cleared_problems.has(key):
			cleared_problems.append(key)

		update_progress()

		correct_count += 1
		update_correct_count()

		enemy_hp -= correct_answer
		$EnemyHPBar.value = enemy_hp

		enemy_hit()
		show_damage(correct_answer)

		current_answer = ""
		update_answer_display()

		if enemy_hp <= 0:
			var enemy = enemies[enemy_index]

			if enemy["boss"]:
				await boss_defeat()
			else:
				await enemy_defeat()

			defeat_count += 1
			update_defeat_count()

			var next_index = enemy_index + 1

			if next_index >= enemies.size():
				enemy_index = enemies.size() - 1
			else:
				enemy_index = next_index

			load_enemy()
			generate_problem()
		else:
			generate_problem()

		return

	print("不正解！")

	show_miss()
	player_damage_effect()
	flash_damage()

	player_hp -= 1
	update_player_hp()

	current_answer = ""
	update_answer_display()

	if player_hp <= 0:
		show_game_over()


func enemy_hit():
	var original_pos = $EnemySprite.position

	$EnemySprite.position.x += 10
	await get_tree().create_timer(0.05).timeout

	$EnemySprite.position.x -= 20
	await get_tree().create_timer(0.05).timeout

	$EnemySprite.position = original_pos

func enemy_defeat():
	var tween = create_tween()
	tween.tween_property($EnemySprite, "scale", Vector2(1.5, 1.5), 0.15)
	tween.parallel().tween_property($EnemySprite, "modulate:a", 0.0, 0.15)

	await tween.finished
	
func boss_defeat():
	var boss_tween = create_tween()

	boss_tween.tween_property($EnemySprite, "scale", Vector2(2.0, 2.0), 0.2)
	boss_tween.parallel().tween_property($EnemySprite, "modulate", Color(1, 0.3, 0.3, 1), 0.2)

	boss_tween.tween_property($EnemySprite, "scale", Vector2(0.1, 0.1), 0.3)
	boss_tween.parallel().tween_property($EnemySprite, "modulate:a", 0.0, 0.3)

	await boss_tween.finished

func show_damage(value):
	$DamageLabel.text = str(value) + "!"
	$DamageLabel.visible = true
	$DamageLabel.modulate.a = 1.0

	var start_pos = $DamageLabel.position
	$DamageLabel.position = $EnemySprite.position + Vector2(80, -80)

	var tween = create_tween()
	tween.tween_property($DamageLabel, "position", $DamageLabel.position + Vector2(0, -60), 0.4)
	tween.parallel().tween_property($DamageLabel, "modulate:a", 0.0, 0.4)

	await tween.finished

	$DamageLabel.visible = false
	$DamageLabel.position = start_pos
	
func show_miss():
	$MissLabel.visible = true
	$MissLabel.modulate.a = 1.0

	var miss_tween = create_tween()

	miss_tween.tween_property($MissLabel, "modulate:a", 0.0, 0.5)

	await miss_tween.finished

	$MissLabel.visible = false
	
func number_button_effect(button):
	button.scale = Vector2(1, 1)

	var tween = create_tween()

	tween.tween_property(button, "scale",
		Vector2(1.15, 1.15), 0.08)

	tween.tween_property(button, "scale",
		Vector2(1, 1), 0.08)

func _on_num_1_pressed() -> void:
	number_button_effect($NumberButtons/Num1)
	add_number(1)

func _on_num_2_pressed() -> void:
	number_button_effect($NumberButtons/Num2)
	add_number(2)

func _on_num_3_pressed() -> void:
	number_button_effect($NumberButtons/Num3)
	add_number(3)

func _on_num_4_pressed() -> void:
	number_button_effect($NumberButtons/Num4)
	add_number(4)

func _on_num_5_pressed() -> void:
	number_button_effect($NumberButtons/Num5)
	add_number(5)

func _on_num_6_pressed() -> void:
	number_button_effect($NumberButtons/Num6)
	add_number(6)

func _on_num_7_pressed() -> void:
	number_button_effect($NumberButtons/Num7)
	add_number(7)

func _on_num_8_pressed() -> void:
	number_button_effect($NumberButtons/Num8)
	add_number(8)

func _on_num_9_pressed() -> void:
	number_button_effect($NumberButtons/Num9)
	add_number(9)

func _on_num_0_pressed() -> void:
	number_button_effect($NumberButtons/Num0)
	add_number(0)

func _on_clear_button_pressed() -> void:
	if game_state != GameState.BATTLE:
		return

	current_answer = ""
	update_answer_display()
	
func change_state(new_state):
	game_state = new_state

	match game_state:

		GameState.TITLE:
			$TitlePanel.visible = true
			$ClearPanel.visible = false
			$GameOverPanel.visible = false
			set_battle_visible(false)

		GameState.BATTLE:
			$TitlePanel.visible = false
			$ClearPanel.visible = false
			$GameOverPanel.visible = false
			set_battle_visible(true)

		GameState.CLEAR:
			$TitlePanel.visible = false
			$ClearPanel.visible = true
			$GameOverPanel.visible = false
			set_battle_visible(false)

		GameState.GAMEOVER:
			$TitlePanel.visible = false
			$ClearPanel.visible = false
			$GameOverPanel.visible = true
			set_battle_visible(false)
	
	
func show_clear():
	change_state(GameState.CLEAR)
	set_battle_visible(false)
	$ClearPanel.visible = true
	$GameOverPanel.visible = false
	$TitlePanel.visible = false

	$ClearPanel/ClearCorrectNumber.text = str(correct_count)
	$ClearPanel/ClearDefeatNumber.text = str(defeat_count)

func set_battle_visible(flag):
	$EnemySprite.visible = flag
	$EnemyHPBar.visible = flag
	$QuestionLabel.visible = flag
	$CorrectCountLabel.visible = flag
	$DefeatCountLabel.visible = flag
	$ProgressLabel.visible = flag
	$AnswerDisplay.visible = flag
	$NumberButtons.visible = flag
	$AttackButton.visible = flag
	$ClearButton.visible = flag
	$PlayerHPLabel.visible = flag
	$EnemyNameLabel.visible = flag
	$DamageLabel.visible = false
	$MissLabel.visible = false
	$DefeatCountLabel.visible = flag
	$CorrectCountLabel.visible = flag
	$TimeBar.visible = flag
	$BossWarningImage.visible = false
	$KingWarningImage.visible = false


func _on_start_button_pressed() -> void:
	change_state(GameState.BATTLE)
	load_enemy()
	generate_problem()
	
func show_game_over():
	change_state(GameState.GAMEOVER)
	$GameOverPanel.visible = true

	$GameOverPanel/GameOverCorrectNumber.text = str(correct_count)
	$GameOverPanel/GameOverDefeatNumber.text = str(defeat_count)


func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()
	

func _on_back_title_button_pressed() -> void:
	get_tree().reload_current_scene()

func show_boss_warning():
	$BossWarningImage.visible = true
	$BossWarningImage.modulate.a = 1.0
	$BossWarningImage.scale = Vector2(0.5, 0.5)

	var boss_tween = create_tween()
	boss_tween.tween_property($BossWarningImage, "scale", Vector2(1.0, 1.0), 0.2)
	boss_tween.tween_interval(0.8)
	boss_tween.tween_property($BossWarningImage, "modulate:a", 0.0, 0.3)

	await boss_tween.finished

	$BossWarningImage.visible = false
