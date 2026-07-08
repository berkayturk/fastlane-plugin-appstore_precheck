$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))

require 'simplecov' if ENV['COVERAGE']

require 'fastlane'
require 'fastlane/plugin/appstore_precheck'

UI = FastlaneCore::UI unless defined?(UI)
