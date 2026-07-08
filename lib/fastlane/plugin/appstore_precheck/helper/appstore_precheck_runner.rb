# Pure logic for the appstore_precheck action, kept free of fastlane
# dependencies so it can be unit-tested with plain Ruby.
module Fastlane
  module AppstorePrecheck
    module Runner
      VERDICTS = %w[GREEN YELLOW RED].freeze
      FAIL_ON_LEVELS = %w[RED YELLOW].freeze

      module_function

      # Resolve the scanner command as an argv array, or nil if none is available.
      # Preference order: explicit cli_path, `appstore-precheck` on PATH
      # (brew / npm -g), then `npx --yes appstore-precheck`.
      def resolve_command(cli_path: nil, which: ->(bin) { system_which(bin) })
        return [cli_path] if cli_path && !cli_path.to_s.empty?
        return ['appstore-precheck'] if which.call('appstore-precheck')
        return ['npx', '--yes', 'appstore-precheck'] if which.call('npx')

        nil
      end

      def system_which(bin)
        ENV.fetch('PATH', '').split(File::PATH_SEPARATOR).any? do |dir|
          candidate = File.join(dir, bin)
          File.executable?(candidate) && !File.directory?(candidate)
        end
      end

      # Extract the verdict from scanner output; nil if absent.
      def parse_verdict(output)
        match = output.to_s.match(/^VERDICT:\s*(GREEN|YELLOW|RED)/)
        match && match[1]
      end

      # True when the verdict is at or past the gate level.
      def gate_hit?(verdict, fail_on)
        return false unless VERDICTS.include?(verdict.to_s)

        if fail_on.to_s.upcase == 'YELLOW'
          verdict != 'GREEN'
        else
          verdict == 'RED'
        end
      end

      def valid_fail_on?(level)
        FAIL_ON_LEVELS.include?(level.to_s.upcase)
      end
    end
  end
end
