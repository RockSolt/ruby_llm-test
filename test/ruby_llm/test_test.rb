# frozen_string_literal: true

require "test_helper"
require "minitest/mock"

module RubyLLM
  class TestTest < Minitest::Test
    def setup
      @original_llm_calls_enabled = RubyLLM::Test.instance_variable_get(:@llm_calls_enabled)
      if RubyLLM::Test.instance_variable_defined?(:@llm_calls_enabled)
        RubyLLM::Test.remove_instance_variable(:@llm_calls_enabled)
      end

      @original_harness = RubyLLM::Test.instance_variable_get(:@harness)
      @mock_harness = Minitest::Mock.new
      RubyLLM::Test.instance_variable_set(:@harness, @mock_harness)
    end

    def teardown
      RubyLLM::Test.instance_variable_set(:@llm_calls_enabled, @original_llm_calls_enabled)

      RubyLLM::Test.instance_variable_set(:@harness, @original_harness)
    end

    def test_llm_calls_are_disabled_by_default
      refute_predicate RubyLLM::Test, :llm_calls_enabled?
    end

    def test_enable_llm_calls
      RubyLLM::Test.enable_llm_calls

      assert_predicate RubyLLM::Test, :llm_calls_enabled?
    end

    def test_disable_llm_calls
      RubyLLM::Test.enable_llm_calls
      RubyLLM::Test.disable_llm_calls

      refute_predicate RubyLLM::Test, :llm_calls_enabled?
    end

    def test_with_llm_calls_enabled_enables_calls_only_during_the_block
      RubyLLM::Test.with_llm_calls_enabled do
        assert_predicate RubyLLM::Test, :llm_calls_enabled?
      end

      refute_predicate RubyLLM::Test, :llm_calls_enabled?
    end

    def test_with_llm_calls_enabled_returns_the_block_result
      result = RubyLLM::Test.with_llm_calls_enabled { :block_result }

      assert_equal :block_result, result
    end

    def test_with_llm_calls_enabled_disables_calls_when_the_block_raises
      error = RuntimeError.new("LLM call failed")

      raised = assert_raises(RuntimeError) do
        RubyLLM::Test.with_llm_calls_enabled { raise error }
      end

      assert_same error, raised
      refute_predicate RubyLLM::Test, :llm_calls_enabled?
    end

    def test_reset_forwards_to_harness
      @mock_harness.expect(:reset, nil)

      RubyLLM::Test.reset

      @mock_harness.verify
    end

    def test_stub_response_forwards_to_harness
      @mock_harness.expect(:stub_response, nil, [ "test response" ])

      RubyLLM::Test.stub_response("test response")

      @mock_harness.verify
    end

    def test_stub_responses_forwards_to_harness
      @mock_harness.expect(:stub_responses, nil, [ "response 1", "response 2" ])

      RubyLLM::Test.stub_responses("response 1", "response 2")

      @mock_harness.verify
    end

    def test_with_responses_forwards_arguments_and_block_to_harness
      block_called = false

      @mock_harness.expect(:with_responses, nil) do |*bodies, &block|
        assert_equal [ "temp response 1", "temp response 2" ], bodies
        refute_nil block

        block.call
      end

      RubyLLM::Test.with_responses("temp response 1", "temp response 2") do
        block_called = true
      end

      assert block_called
      @mock_harness.verify
    end

    def test_requests_returns_value_from_harness
      requests = [ Object.new ]
      @mock_harness.expect(:requests, requests)

      assert_equal requests, RubyLLM::Test.requests

      @mock_harness.verify
    end

    def test_last_request_returns_value_from_harness
      request = Object.new
      @mock_harness.expect(:last_request, request)

      assert_equal request, RubyLLM::Test.last_request

      @mock_harness.verify
    end

    def test_clear_requests_forwards_to_harness
      @mock_harness.expect(:clear_requests, nil)

      RubyLLM::Test.clear_requests

      @mock_harness.verify
    end
  end

  class TestResetTest < Minitest::Test
    def test_reset_disables_llm_calls
      RubyLLM::Test.enable_llm_calls
      RubyLLM::Test.reset

      refute_predicate RubyLLM::Test, :llm_calls_enabled?
    end
  end
end
