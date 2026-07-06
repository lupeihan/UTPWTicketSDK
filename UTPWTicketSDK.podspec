#
# Be sure to run `pod lib lint UTPWTicketSDK.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'UTPWTicketSDK'
  s.version          = '0.1.0'
  s.summary          = '配网蓝牙SDK'

# This description is used to generate tags and improve search results.
#   * Think: What does it do? Why did you write it? What is the focus?
#   * Try to keep it short, snappy and to the point.
#   * Write the description between the DESC delimiters below.
#   * Finally, don't worry about the indent, CocoaPods strips it!

  s.description      = <<-DESC
TODO: Add long description of the pod here.
                       DESC

  s.homepage         = 'https://github.com/lupeihan/UTPWTicketSDK'
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'lupeihan' => 'lupeihan@ut.cn' }
  # 注释本地path
  # s.source           = { :path => './UTPWTicketSDK' }
  s.source           = { :git => 'https://github.com/lupeihan/UTPWTicketSDK.git', :tag => s.version.to_s }
  
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'

  s.ios.deployment_target = '15.6'

#  s.source_files = 'UTPWTicketSDK/Classes/**/*'
  s.source_files = 'UTPWTicketSDK/Classes/**/*', 'UTPWTicketSDK/BLESDK/**/*.{h,m}', 'UTPWTicketSDK/Picture/**/*.{png}'
  s.public_header_files = "UTPWTicketSDK/**/*.{h}"
  # s.public_header_files = 'Pod/Classes/**/*.h'
  s.frameworks = 'UIKit', 'Foundation', 'CoreBluetooth'

  s.dependency 'JSONModel', '~> 1.0.2'
  s.dependency 'Masonry'
  s.dependency 'FMDB', '~> 2.5'
  s.dependency 'AFNetworking'
  
  s.requires_arc = true
#   s.resource_bundles = {
#     'UTPWTicketSDK' => ['UTPWTicketSDK/Resource/*.png']
#     
#   }
   s.resource_bundles = {
     'UTPWTicketSDK' => [
       'UTPWTicketSDK/Picture/*',
       'UTPWTicketSDK/BLESDK/**/*.xib'
     ]
   }



end
