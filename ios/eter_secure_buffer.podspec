Pod::Spec.new do |s|
  s.name             = 'eter_secure_buffer'
  s.version          = '1.0.0'
  s.summary          = 'Secure off-heap memory buffer for Flutter via FFI'
  s.homepage         = 'https://github.com/eter-app/eter-secure-buffer'
  s.license          = { :type => 'Apache-2.0', :file => '../LICENSE' }
  s.author           = { 'Eter' => 'security@eter.app' }
  s.source           = { :path => '.' }
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
