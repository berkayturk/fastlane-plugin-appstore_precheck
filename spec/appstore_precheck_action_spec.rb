require 'spec_helper'
require 'open3'

describe Fastlane::Actions::AppstorePrecheckAction do
  def run_action(output:, exitstatus:, **params)
    status = instance_double(Process::Status, exitstatus: exitstatus)
    allow(Open3).to receive(:capture2e).and_return([output, status])
    Fastlane::FastFile.new.parse(
      "lane :test do appstore_precheck(#{params.map { |k, v| "#{k}: #{v.inspect}" }.join(', ')}) end"
    ).runner.execute(:test)
  end

  before do
    allow(Fastlane::AppstorePrecheck::Runner)
      .to receive(:resolve_command).and_return(['appstore-precheck'])
  end

  it 'returns GREEN and does not raise on a clean scan' do
    verdict = run_action(output: "PASS: ok\nVERDICT: GREEN\n", exitstatus: 0)
    expect(verdict).to eq('GREEN')
  end

  it 'raises when the verdict is RED with the default gate' do
    expect do
      run_action(output: "FAIL: 3.1.2 Restore Purchases\nVERDICT: RED\n", exitstatus: 1)
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /verdict is RED/)
  end

  it 'raises on YELLOW when fail_on is YELLOW' do
    expect do
      run_action(output: "WARN: something\nVERDICT: YELLOW\n", exitstatus: 1, fail_on: 'YELLOW')
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /verdict is YELLOW/)
  end

  it 'does not raise on YELLOW with the default RED gate' do
    verdict = run_action(output: "WARN: something\nVERDICT: YELLOW\n", exitstatus: 0)
    expect(verdict).to eq('YELLOW')
  end

  it 'only warns when fail_build is false' do
    verdict = run_action(output: "FAIL: x\nVERDICT: RED\n", exitstatus: 1, fail_build: false)
    expect(verdict).to eq('RED')
  end

  it 'raises on an invalid fail_on level' do
    expect do
      run_action(output: "VERDICT: GREEN\n", exitstatus: 0, fail_on: 'ORANGE')
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /fail_on must be RED or YELLOW/)
  end

  it 'raises when the scanner emits no verdict' do
    expect do
      run_action(output: "garbled output\n", exitstatus: 0)
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /no verdict/)
  end

  it 'raises on scanner environment errors (exit 70)' do
    expect do
      run_action(output: "appstore-precheck: bash is required\nVERDICT: RED\n", exitstatus: 70)
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /exit 70/)
  end

  it 'raises a helpful install hint when no scanner is available' do
    allow(Fastlane::AppstorePrecheck::Runner).to receive(:resolve_command).and_return(nil)
    expect do
      run_action(output: '', exitstatus: 0)
    end.to raise_error(FastlaneCore::Interface::FastlaneError, /scanner not found/)
  end
end
