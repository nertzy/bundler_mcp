# frozen_string_literal: true

require "spec_helper"
require "bundler_mcp/gem_resource"
require "bundler_mcp/resource_collection"

RSpec.describe BundlerMCP::ResourceCollection do
  let(:gem) do
    Bundler.load.specs.find { |s| s.name == "bundler_mcp" }
  end

  describe "#initialize" do
    it "handles gems that cannot be loaded" do
      # Create a mock spec that will fail to load
      problematic_spec = instance_double(Gem::Specification, name: "problematic_gem")

      # Temporarily replace Gem.loaded_specs
      original_specs = Gem.loaded_specs
      allow(Gem).to receive(:loaded_specs).and_return(
        { "problematic_gem" => problematic_spec, "bundler_mcp" => original_specs["bundler_mcp"] }
      )

      # Make find_by_name raise an error for the problematic gem
      allow(Gem::Specification).to receive(:find_by_name).and_call_original
      allow(Gem::Specification).to receive(:find_by_name)
        .with("problematic_gem")
        .and_raise(Gem::LoadError, "Cannot load gem")

      # Should not raise an error and should still create the collection
      expect { described_class.send(:new) }.not_to raise_error

      # Clean up singleton for other tests
      Singleton.__init__(described_class)
    end

    it "logs a warning when a gem cannot be loaded" do
      # Create a mock spec that will fail to load
      problematic_spec = instance_double(Gem::Specification, name: "problematic_gem")

      # Temporarily replace Gem.loaded_specs
      original_specs = Gem.loaded_specs
      allow(Gem).to receive(:loaded_specs).and_return(
        { "problematic_gem" => problematic_spec, "bundler_mcp" => original_specs["bundler_mcp"] }
      )

      # Make find_by_name raise an error for the problematic gem
      allow(Gem::Specification).to receive(:find_by_name).and_call_original
      allow(Gem::Specification).to receive(:find_by_name)
        .with("problematic_gem")
        .and_raise(Gem::LoadError, "Cannot load gem")

      # Expect a warning to be printed to stderr
      expect { described_class.send(:new) }
        .to output(/Warning: Could not load gem 'problematic_gem': Cannot load gem/).to_stderr

      # Clean up singleton for other tests
      Singleton.__init__(described_class)
    end
  end

  describe "#each" do
    it "yields each gem" do
      expect do |b|
        described_class.instance.each(&b)
      end
        .to yield_control
        .exactly(55)
        .times
    end

    it "yields GemResource instances" do
      expect(described_class.instance).to all be_a(BundlerMCP::GemResource)
    end
  end
end
