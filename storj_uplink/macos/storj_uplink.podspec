Pod::Spec.new do |s|
  s.name             = 'storj_uplink'
  s.version          = '0.1.0'
  s.summary          = 'Storj uplink-c bindings for Flutter (macOS)'
  s.description      = <<-DESC
  Flutter FFI plugin that provides Dart bindings for the Storj uplink-c library.
  DESC
  s.homepage         = 'https://github.com/storj/uplink-flutter'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'Storj' => 'support@storj.io' }
  s.source           = { :http => 'https://github.com/storj/uplink-flutter' }
  s.platform         = :osx, '10.15'
  s.swift_version    = '5.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }

  s.source_files = 'Classes/**/*'

  s.dependency 'FlutterMacOS'

  # The uplink.xcframework should be placed in this directory.
  s.vendored_frameworks = 'Frameworks/uplink.xcframework'
  s.preserve_paths = 'Frameworks/**'
end
