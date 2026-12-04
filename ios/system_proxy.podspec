Pod::Spec.new do |s|
  s.name              = 'system_proxy'
  s.version           = '0.2.0'
  s.summary           = 'Read the system proxy settings from a Flutter app.'
  s.homepage          = 'https://github.com/kaivean/system_proxy'
  s.license           = { :file => '../LICENSE' }
  s.author            = 'kaivean'
  s.source            = { :path => '.' }
  s.source_files      = 'system_proxy/Sources/system_proxy/**/*.swift'
  s.dependency 'Flutter'
  s.ios.deployment_target = '13.0'
  s.swift_version     = '5.0'
end
