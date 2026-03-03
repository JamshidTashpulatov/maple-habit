require 'xcodeproj'
project_path = 'Maple Habit.xcodeproj'
project = Xcodeproj::Project.open(project_path)

project.targets.each do |target|
  target.package_product_dependencies.delete_if { |dep| dep.product_name == 'ComposableArchitecture' }
end

project.root_object.package_references.delete_if { |ref| ref.name == 'swift-composable-architecture' || ref.repositoryURL.include?('swift-composable-architecture') }

project.save
puts "Successfully removed Swift Package dependency"
