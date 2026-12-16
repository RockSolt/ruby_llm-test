# frozen_string_literal: true

require "test_helper"

module RubyLLM
  module Test
    class ResolveWithTestProviderTest < Minitest::Test
      class MockBaseProvider
        def self.resolve(model)
          [ model, 42 ]
        end
      end

      MockBaseProvider.singleton_class.prepend(RubyLLM::Test::ResolveWithTestProvider)

      def setup
        RubyLLM::Test.reset
      end

      def teardown
        RubyLLM::Test.reset
      end

      def test_resolve_wraps_the_provider_when_llm_calls_are_disabled
        model, provider = MockBaseProvider.resolve("gpt-4")

        assert_equal "gpt-4", model
        assert_instance_of TestProvider, provider
      end

      def test_resolve_returns_the_original_provider_when_llm_calls_are_enabled
        RubyLLM::Test.with_llm_calls_enabled do
          model, provider = MockBaseProvider.resolve("gpt-4")

          assert_equal "gpt-4", model
          assert_equal 42, provider
        end
      end

      def test_resolve_wraps_the_provider_again_after_llm_calls_are_disabled
        RubyLLM::Test.with_llm_calls_enabled { MockBaseProvider.resolve("gpt-4") }

        _model, provider = MockBaseProvider.resolve("gpt-4")

        assert_instance_of TestProvider, provider
      end
    end
  end
end
