Pod::Spec.new do |s|
  s.name             = 'storj_uplink'
  s.version          = '0.1.0'
  s.summary          = 'Storj uplink-c bindings for Flutter (iOS)'
  s.description      = <<-DESC
  Flutter FFI plugin that provides Dart bindings for the Storj uplink-c library.
  DESC
  s.homepage         = 'https://github.com/storj/uplink-flutter'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'Storj' => 'support@storj.io' }
  s.source           = { :http => 'https://github.com/storj/uplink-flutter' }
  s.platform         = :ios, '13.0'
  s.swift_version    = '5.0'

  # Flutter.framework does not contain an i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }

  s.source_files = 'Classes/**/*'

  s.dependency 'Flutter'

  # The uplink.xcframework should be placed in this directory.
  # Users must build it from https://github.com/storj/uplink-c
  s.vendored_frameworks = 'Frameworks/uplink.xcframework'
  s.preserve_paths = 'Frameworks/**'
end
