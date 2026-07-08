require 'fastlane/action'
require 'open3'
require_relative '../helper/appstore_precheck_runner'

module Fastlane
  module Actions
    class AppstorePrecheckAction < Action
      def self.run(params)
        runner = Fastlane::AppstorePrecheck::Runner

        unless runner.valid_fail_on?(params[:fail_on])
          UI.user_error!("appstore_precheck: fail_on must be RED or YELLOW (got '#{params[:fail_on]}')")
        end

        command = runner.resolve_command(cli_path: params[:cli_path])
        if command.nil?
          UI.user_error!(
            'appstore_precheck: scanner not found. Install it with ' \
            '`brew install berkayturk/tap/appstore-precheck` or `npm i -g appstore-precheck`, ' \
            'or pass cli_path.'
          )
        end

        argv = command + ['--dir', params[:dir], '--fail-on', params[:fail_on].to_s.upcase]
        UI.message("appstore_precheck: running #{argv.join(' ')}")

        output, status = Open3.capture2e(*argv)
        output.each_line { |line| UI.message(line.chomp) }

        verdict = runner.parse_verdict(output)
        UI.user_error!('appstore_precheck: scanner produced no verdict (see output above)') if verdict.nil?

        # Exit codes: 0 ok, 1 gate hit, 64 bad usage, 70 environment error.
        if !status.exitstatus.nil? && status.exitstatus > 1
          UI.user_error!("appstore_precheck: scanner failed (exit #{status.exitstatus}, see output above)")
        end

        if runner.gate_hit?(verdict, params[:fail_on])
          message = "appstore_precheck: verdict is #{verdict} (gate: #{params[:fail_on]}) — submission blocked"
          if params[:fail_build]
            UI.user_error!(message)
          else
            UI.important("#{message} (fail_build: false, continuing)")
          end
        else
          UI.success("appstore_precheck: verdict is #{verdict} 🟢")
        end

        verdict
      end

      def self.description
        'Read-only iOS App Store pre-submission scan (42 rejection vectors) as a lane gate'
      end

      def self.details
        'Runs the appstore-precheck static scanner (https://github.com/berkayturk/appstore-precheck) ' \
        'over the project and fails the lane when the GREEN/YELLOW/RED verdict is at or past fail_on. ' \
        'The scan is read-only, needs no credentials, and never edits your files.'
      end

      def self.return_value
        "The verdict as a String: 'GREEN', 'YELLOW', or 'RED'."
      end

      def self.authors
        ['berkayturk']
      end

      def self.available_options
        [
          FastlaneCore::ConfigItem.new(
            key: :dir,
            env_name: 'APPSTORE_PRECHECK_DIR',
            description: 'Directory to scan',
            type: String,
            default_value: '.'
          ),
          FastlaneCore::ConfigItem.new(
            key: :fail_on,
            env_name: 'APPSTORE_PRECHECK_FAIL_ON',
            description: 'Fail the lane at RED (default) or YELLOW',
            type: String,
            default_value: 'RED'
          ),
          FastlaneCore::ConfigItem.new(
            key: :fail_build,
            env_name: 'APPSTORE_PRECHECK_FAIL_BUILD',
            description: 'Raise when the gate is hit; set false to only warn and return the verdict',
            type: Boolean,
            default_value: true
          ),
          FastlaneCore::ConfigItem.new(
            key: :cli_path,
            env_name: 'APPSTORE_PRECHECK_CLI_PATH',
            description: 'Explicit path to the appstore-precheck executable (default: PATH, then npx)',
            type: String,
            optional: true
          )
        ]
      end

      def self.example_code
        [
          'appstore_precheck',
          "appstore_precheck(fail_on: 'YELLOW')",
          "verdict = appstore_precheck(fail_build: false)\n    slack(message: \"Precheck verdict: \#{verdict}\") if verdict != 'GREEN'"
        ]
      end

      def self.category
        :testing
      end

      def self.is_supported?(platform)
        [:ios, :mac].include?(platform)
      end
    end
  end
end
