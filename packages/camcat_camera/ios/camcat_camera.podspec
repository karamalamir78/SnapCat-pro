Pod::Spec.new do |s|
  s.name = 'camcat_camera'
  s.version = '0.1.0'
  s.summary = 'Native camera + Metal beauty pipeline for CamCat Pro.'
  s.homepage = 'https://github.com/YOURNAME/CamCat-Pro'
  s.license = { :file => '../LICENSE' }
  s.author = { 'CamCat' => 'dev@camcat.app' }
  s.source = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.dependency 'MediaPipeTasksVision', '~> 0.10.14'
  s.platform = :ios, '15.0'
  s.swift_version = '5.9'
  s.resource_bundles = { 'camcat_camera_privacy' => ['Resources/PrivacyInfo.xcprivacy'] }
end
