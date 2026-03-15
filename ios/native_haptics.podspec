#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint native_haptics.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'native_haptics'
  s.version          = '0.1.0'
  s.summary          = 'Unified, expressive haptic feedback for iOS and Android.'
  s.description      = <<-DESC
A Flutter plugin providing semantic haptic types, custom intensity/sharpness,
pattern sequencing, a preset library, and capability detection with graceful
degradation on older devices.
                       DESC
  s.homepage         = 'https://github.com/AniketSindworker/native_haptics'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Vishal' => 'vishal@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'native_haptics_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
