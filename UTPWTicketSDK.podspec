Pod::Spec.new do |s|
  s.name             = 'UTPWTicketSDK'
  s.version          = '0.1.0'
  s.summary          = '配网蓝牙SDK'

  s.description      = <<-DESC
配网蓝牙SDK，包含BLE蓝牙连接、票据相关业务能力
                       DESC

  s.homepage         = 'https://github.com/lupeihan/UTPWTicketSDK'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'lupeihan' => 'lupeihan@ut.cn' }
  s.source           = { :git => 'https://github.com/lupeihan/UTPWTicketSDK.git', :tag => s.version.to_s }
#  s.source = { :git => 'shturl.cc/uQlKzCrxIf54hPd3Rlb8FszIlgBu2jtkZy', :tag => s.version.to_s }
#  s.source           = { :path => '.' }
  s.ios.deployment_target = '15.6'

  s.source_files = 'UTPWTicketSDK/Classes/**/*', 'UTPWTicketSDK/BLESDK/**/*.{h,m}'
  s.public_header_files = "UTPWTicketSDK/**/*.{h}"
  s.frameworks = 'UIKit', 'Foundation', 'CoreBluetooth'

  s.dependency 'JSONModel', '~> 1.0.2'
  s.dependency 'Masonry'
  s.dependency 'FMDB', '~> 2.5'
  s.dependency 'AFNetworking'
  
  s.requires_arc = true

  s.resource_bundles = {
    'UTPWTicketSDK' => [
      'UTPWTicketSDK/Picture/*',
      'UTPWTicketSDK/BLESDK/**/*.xib'
    ]
  }
end
