platform :ios, '9.3'

target 'PhotoFrame' do
  use_frameworks!

  # Google Sign-In (last version supporting iOS 9)
  pod 'GoogleSignIn', '~> 4.4.0'
  
  # Image loading and caching
  pod 'SDWebImage', '~> 4.4.0'
  
  # Networking (optional but helpful)
  pod 'AFNetworking', '~> 3.2.0'

end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '9.3'
    end
  end
end
