import re
import sys

def remove_ca(proj_path):
    with open(proj_path, 'r') as f:
        content = f.read()
    
    # 1. Remove from PBXFrameworksBuildPhase
    content = re.sub(r'[A-F0-9]+\s+/\*\s+ComposableArchitecture\s+in\s+Frameworks\s+\*/,\n', '', content)
    # 2. Remove PBXBuildFile section references
    content = re.sub(r'[A-F0-9]+\s+/\*\s+ComposableArchitecture\s+in\s+Frameworks\s+\*/\s+=\s+\{isa\s+=\s+PBXBuildFile;\s+productRef\s+=\s+[A-F0-9]+\s+/\*\s+ComposableArchitecture\s+\*/;\s+\};\n', '', content)
    # 3. Remove dependencies from project
    content = re.sub(r'[A-F0-9]+\s+/\*\s+ComposableArchitecture\s+\*/,\n', '', content)
    # 4. Remove XCRemoteSwiftPackageReference
    content = re.sub(r'[A-F0-9]+\s+/\*\s+XCRemoteSwiftPackageReference\s+"swift-composable-architecture"\s+\*/\s+=\s+\{[\s\S]*?isa\s+=\s+XCRemoteSwiftPackageReference;[\s\S]*?repositoryURL\s+=\s+"https://github.com/pointfreeco/swift-composable-architecture.git";[\s\S]*?\};\n', '', content)
    content = re.sub(r'[A-F0-9]+\s+/\*\s+XCSwiftPackageProductDependency\s+ComposableArchitecture\s+\*/\s+=\s+\{[\s\S]*?isa\s+=\s+XCSwiftPackageProductDependency;[\s\S]*?productName\s+=\s+ComposableArchitecture;[\s\S]*?\};\n', '', content)
    
    with open(proj_path, 'w') as f:
        f.write(content)

if __name__ == '__main__':
    remove_ca('Maple Habit.xcodeproj/project.pbxproj')
