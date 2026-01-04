Pod::Spec.new do |s|
  s.name             = 'ElasticRefresh'
  s.version          = '1.0.0'
  s.summary          = 'A pure Swift pull-to-refresh and load-more component with elastic animations.'
  s.description      = <<-DESC
    ElasticRefresh is a modern, pure Swift pull-to-refresh and load-more library with
    elastic animations and comprehensive customization options.

    Features:
    - Pure Swift implementation (no Objective-C dependencies)
    - Pull-to-refresh and load-more support
    - 5 built-in loading view styles
    - 4 preset configurations (discoverTab, generalList, compact, spacious)
    - Custom loading view protocol for complete customization
    - Auto load-more coordinator for near-end triggers
    - Scroll position restore after refresh
    - Haptic feedback integration
    - DGElasticPullToRefresh API compatibility
    - Zero third-party dependencies
  DESC
  s.homepage         = 'https://github.com/tie-xue/ElasticRefresh'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'tie-xue' => 'hotbloodre@gmail.com' }
  s.source           = { :git => 'https://github.com/tie-xue/ElasticRefresh.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'
  s.swift_version    = '5.0'
  s.source_files     = 'Sources/ElasticRefresh/**/*'
  s.frameworks       = 'UIKit'
end
