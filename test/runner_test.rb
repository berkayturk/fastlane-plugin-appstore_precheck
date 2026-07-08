# Dependency-free unit tests for the pure Runner module (no fastlane needed).
# Run with: ruby test/runner_test.rb
require 'minitest/autorun'
require_relative '../lib/fastlane/plugin/appstore_precheck/helper/appstore_precheck_runner'

class RunnerTest < Minitest::Test
  RUNNER = Fastlane::AppstorePrecheck::Runner

  def test_resolve_command_prefers_explicit_cli_path
    cmd = RUNNER.resolve_command(cli_path: '/opt/bin/appstore-precheck', which: ->(_) { true })
    assert_equal ['/opt/bin/appstore-precheck'], cmd
  end

  def test_resolve_command_uses_path_binary_when_present
    cmd = RUNNER.resolve_command(which: ->(bin) { bin == 'appstore-precheck' })
    assert_equal ['appstore-precheck'], cmd
  end

  def test_resolve_command_falls_back_to_npx
    cmd = RUNNER.resolve_command(which: ->(bin) { bin == 'npx' })
    assert_equal ['npx', '--yes', 'appstore-precheck'], cmd
  end

  def test_resolve_command_returns_nil_when_nothing_available
    assert_nil RUNNER.resolve_command(which: ->(_) { false })
  end

  def test_parse_verdict_extracts_verdict_line
    out = "FAIL: 3.1.2 Restore Purchases\n----\nVERDICT: RED\nCOUNTS: fail=1 warn=0 pass=8\n"
    assert_equal 'RED', RUNNER.parse_verdict(out)
  end

  def test_parse_verdict_handles_green_and_missing
    assert_equal 'GREEN', RUNNER.parse_verdict("VERDICT: GREEN\n")
    assert_nil RUNNER.parse_verdict('no verdict here')
    assert_nil RUNNER.parse_verdict(nil)
  end

  def test_gate_hit_red_level
    assert RUNNER.gate_hit?('RED', 'RED')
    refute RUNNER.gate_hit?('YELLOW', 'RED')
    refute RUNNER.gate_hit?('GREEN', 'RED')
  end

  def test_gate_hit_yellow_level
    assert RUNNER.gate_hit?('RED', 'YELLOW')
    assert RUNNER.gate_hit?('YELLOW', 'YELLOW')
    refute RUNNER.gate_hit?('GREEN', 'YELLOW')
  end

  def test_gate_hit_is_case_insensitive_on_level_and_safe_on_junk
    assert RUNNER.gate_hit?('YELLOW', 'yellow')
    refute RUNNER.gate_hit?('UNKNOWN', 'RED')
    refute RUNNER.gate_hit?(nil, 'RED')
  end

  def test_valid_fail_on
    assert RUNNER.valid_fail_on?('RED')
    assert RUNNER.valid_fail_on?('yellow')
    refute RUNNER.valid_fail_on?('ORANGE')
    refute RUNNER.valid_fail_on?(nil)
  end
end
