import os

def inject():
    path = 'GymTracking.xcodeproj/project.pbxproj'
    if not os.path.exists(path):
        print("Error: project.pbxproj not found")
        return
        
    with open(path, 'r') as f:
        lines = f.readlines()

    # Step 1: Add FileReference and BuildFile
    new_lines = []
    for line in lines:
        new_lines.append(line)
        if '/* Begin PBXBuildFile section */' in line:
            new_lines.append('\t\tB00001010000000000000002 /* exercise_media in Resources */ = {isa = PBXBuildFile; fileRef = B00001010000000000000001 /* exercise_media */; };\n')
            print("Added BuildFile")
        elif '/* Begin PBXFileReference section */' in line:
            new_lines.append('\t\tB00001010000000000000001 /* exercise_media */ = {isa = PBXFileReference; lastKnownFileType = folder; path = exercise_media; sourceTree = "<group>"; };\n')
            print("Added FileRef")

    # Step 2: Add into Groups and BuildPhases
    final_lines = []
    in_models = False
    in_resources = False
    
    for line in new_lines:
        final_lines.append(line)
        
        # Check for Models group
        if 'A40001010000000000000004 /* Models */' in line and '=' in line and '{' in line:
            in_models = True
        if in_models and 'children = (' in line:
            final_lines.append('\t\t\t\tB00001010000000000000001 /* exercise_media */,\n')
            in_models = False
            print("Added to Models group")
            
        # Check for Resources phase
        if 'A60001010000000000000002 /* Resources */' in line and '=' in line and '{' in line:
            in_resources = True
        if in_resources and 'files = (' in line:
            final_lines.append('\t\t\t\tB00001010000000000000002 /* exercise_media in Resources */,\n')
            in_resources = False
            print("Added to Resources build phase")

    with open(path, 'w') as f:
        f.writelines(final_lines)
    print("Done.")

if __name__ == "__main__":
    inject()
