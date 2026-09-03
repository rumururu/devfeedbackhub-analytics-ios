Pod::Spec.new do |s|
  s.name             = 'DFHAnalytics'
  s.version          = '1.1.0'
  s.summary          = 'Lightweight analytics SDK for DevFeedbackHub'
  s.description      = <<-DESC
    Track tester behavior in your iOS app. Note: DevFeedbackHub grants credits
    only for Android testers, so iOS events are recorded but not rewarded.
    Supports one-time and recurring daily goal tracking with credit rewards.
  DESC
  s.homepage         = 'https://github.com/rumururu/devfeedbackhub-analytics-ios'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'mkideabox' => 'mkideabox@gmail.com' }
  s.source           = { :git => 'https://github.com/rumururu/devfeedbackhub-analytics-ios.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'
  s.swift_versions   = ['5.9']
  s.source_files     = 'Sources/DFHAnalytics/**/*.swift'
end
