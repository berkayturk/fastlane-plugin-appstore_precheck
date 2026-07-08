lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'fastlane/plugin/appstore_precheck/version'

Gem::Specification.new do |spec|
  spec.name          = 'fastlane-plugin-appstore_precheck'
  spec.version       = Fastlane::AppstorePrecheck::VERSION
  spec.author        = 'Berkay Turk'
  spec.email         = 'berkaytrk6@gmail.com'

  spec.summary       = 'Read-only iOS App Store pre-submission scan (42 rejection vectors) as a fastlane lane gate'
  spec.homepage      = 'https://github.com/berkayturk/fastlane-plugin-appstore_precheck'
  spec.license       = 'MIT'

  spec.files         = Dir['lib/**/*'] + %w[README.md LICENSE]
  spec.require_paths = ['lib']
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.required_ruby_version = '>= 2.6'

  spec.add_development_dependency('bundler', '~> 2.0')
  spec.add_development_dependency('fastlane', '~> 2.220', '>= 2.220.0')
  spec.add_development_dependency('rake', '~> 13.0')
  spec.add_development_dependency('rspec', '~> 3.12')
end
