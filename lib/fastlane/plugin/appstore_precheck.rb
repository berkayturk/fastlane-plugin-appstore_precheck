require 'fastlane/plugin/appstore_precheck/version'

module Fastlane
  module AppstorePrecheck
    # Return all .rb files inside the "actions" and "helper" directories
    def self.all_classes
      Dir[File.expand_path('**/{actions,helper}/*.rb', File.dirname(__FILE__))]
    end
  end
end

# By default we want to import all available actions and helpers
# A plugin can contain any number of actions and plugins
Fastlane::AppstorePrecheck.all_classes.each do |current|
  require current
end
