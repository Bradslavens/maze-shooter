extends GutTest

# Overall round state: are we playing, did we win (reached the exit) or lose
# (died), and how many enemies are left. Pure logic, signal-driven.

var GameState = load("res://scripts/game_state.gd")

func test_starts_playing_with_enemy_count():
	var g = GameState.new(6)
	assert_eq(g.status, GameState.Status.PLAYING)
	assert_eq(g.enemies_remaining, 6)
	assert_false(g.is_over())

func test_enemy_killed_decrements_and_clamps():
	var g = GameState.new(2)
	g.enemy_killed()
	assert_eq(g.enemies_remaining, 1)
	g.enemy_killed()
	g.enemy_killed()
	assert_eq(g.enemies_remaining, 0, "never goes negative")

func test_reach_exit_wins_and_emits_once():
	var g = GameState.new(3)
	watch_signals(g)
	g.reach_exit()
	assert_eq(g.status, GameState.Status.WON)
	assert_true(g.is_over())
	assert_signal_emit_count(g, "won", 1)
	g.reach_exit()
	assert_signal_emit_count(g, "won", 1, "win is latched, no re-emit")

func test_player_died_loses_and_emits_once():
	var g = GameState.new(3)
	watch_signals(g)
	g.player_died()
	assert_eq(g.status, GameState.Status.LOST)
	assert_true(g.is_over())
	assert_signal_emit_count(g, "lost", 1)
	g.player_died()
	assert_signal_emit_count(g, "lost", 1)

func test_cannot_win_after_losing():
	var g = GameState.new(3)
	g.player_died()
	g.reach_exit()
	assert_eq(g.status, GameState.Status.LOST, "death is final for this round")

func test_cannot_lose_after_winning():
	var g = GameState.new(3)
	g.reach_exit()
	g.player_died()
	assert_eq(g.status, GameState.Status.WON, "win is final for this round")

func test_reset_restores_playing():
	var g = GameState.new(3)
	g.reach_exit()
	g.reset(5)
	assert_eq(g.status, GameState.Status.PLAYING)
	assert_eq(g.enemies_remaining, 5)
