extends GutTest

# Phase 0 smoke test: confirms the GUT harness runs headless.
func test_harness_runs():
	assert_eq(2 + 2, 4, "GUT is wired up and running")
