#!/usr/bin/env python3
from pathlib import Path
import os
import uuid

ROOT = Path(__file__).resolve().parent
APP = ROOT / "FeltThat"


def uid() -> str:
    return uuid.uuid4().hex[:24].upper()


swift_files = sorted(p.relative_to(ROOT).as_posix() for p in APP.rglob("*.swift"))

project_id = uid()
target_id = uid()
product_id = uid()
main_group = uid()
felt_group = uid()
products_group = uid()
sources_phase = uid()
resources_phase = uid()
frameworks_phase = uid()
package_ref = uid()
package_product = uid()
pkg_build = uid()
project_config_list = uid()
target_config_list = uid()
debug_proj = uid()
release_proj = uid()
debug_targ = uid()
release_targ = uid()

file_refs = {s: uid() for s in swift_files}
assets_ref = uid()
storekit_ref = uid()
plist_ref = uid()
ent_ref = uid()
build_swift = {s: uid() for s in swift_files}
build_assets = uid()
build_storekit = uid()

lines = [
    "// !$*UTF8*$!",
    "{",
    "\tarchiveVersion = 1;",
    "\tclasses = {};",
    "\tobjectVersion = 60;",
    "\tobjects = {",
]

for s in swift_files:
    base = os.path.basename(s)
    lines.append(
        f'\t\t{build_swift[s]} /* {base} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_refs[s]} /* {base} */; }};'
    )
lines.append(
    f"\t\t{build_assets} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {assets_ref} /* Assets.xcassets */; }};"
)
lines.append(
    f"\t\t{build_storekit} /* FeltThat.storekit in Resources */ = {{isa = PBXBuildFile; fileRef = {storekit_ref} /* FeltThat.storekit */; }};"
)
lines.append(
    f"\t\t{pkg_build} /* FeltThatCore in Frameworks */ = {{isa = PBXBuildFile; productRef = {package_product} /* FeltThatCore */; }};"
)

for s, fr in file_refs.items():
    base = os.path.basename(s)
    lines.append(
        f'\t\t{fr} /* {base} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; name = {base}; path = {s}; sourceTree = SOURCE_ROOT; }};'
    )

lines.extend(
    [
        f'\t\t{product_id} /* FeltThat.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = FeltThat.app; sourceTree = BUILT_PRODUCTS_DIR; }};',
        f'\t\t{plist_ref} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; name = Info.plist; path = FeltThat/Info.plist; sourceTree = SOURCE_ROOT; }};',
        f'\t\t{ent_ref} /* FeltThat.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; name = FeltThat.entitlements; path = FeltThat/FeltThat.entitlements; sourceTree = SOURCE_ROOT; }};',
        f'\t\t{assets_ref} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; name = Assets.xcassets; path = FeltThat/Resources/Assets.xcassets; sourceTree = SOURCE_ROOT; }};',
        f'\t\t{storekit_ref} /* FeltThat.storekit */ = {{isa = PBXFileReference; lastKnownFileType = text; name = FeltThat.storekit; path = FeltThat/FeltThat.storekit; sourceTree = SOURCE_ROOT; }};',
        f"\t\t{products_group} /* Products */ = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
        f"\t\t\t\t{product_id} /* FeltThat.app */,",
        "\t\t\t);",
        "\t\t\tname = Products;",
        '\t\t\tsourceTree = "<group>";',
        "\t\t};",
        f"\t\t{felt_group} /* FeltThat */ = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
    ]
)

for s in swift_files:
    lines.append(f"\t\t\t\t{file_refs[s]} /* {os.path.basename(s)} */,")
for ref in (assets_ref, storekit_ref, plist_ref, ent_ref):
    lines.append(f"\t\t\t\t{ref} /* file */,")

lines.extend(
    [
        "\t\t\t);",
        '\t\t\tname = FeltThat;',
        '\t\t\tsourceTree = "<group>";',
        "\t\t};",
        f"\t\t{main_group} = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
        f"\t\t\t\t{felt_group} /* FeltThat */,",
        f"\t\t\t\t{products_group} /* Products */,",
        "\t\t\t);",
        '\t\t\tsourceTree = "<group>";',
        "\t\t};",
        f"\t\t{frameworks_phase} /* Frameworks */ = {{",
        "\t\t\tisa = PBXFrameworksBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
        f"\t\t\t\t{pkg_build} /* FeltThatCore in Frameworks */,",
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{sources_phase} /* Sources */ = {{",
        "\t\t\tisa = PBXSourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
    ]
)

for s in swift_files:
    lines.append(f"\t\t\t\t{build_swift[s]} /* {os.path.basename(s)} in Sources */,")

lines.extend(
    [
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{resources_phase} /* Resources */ = {{",
        "\t\t\tisa = PBXResourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
        f"\t\t\t\t{build_assets} /* Assets.xcassets in Resources */,",
        f"\t\t\t\t{build_storekit} /* FeltThat.storekit in Resources */,",
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{target_id} /* FeltThat */ = {{",
        "\t\t\tisa = PBXNativeTarget;",
        f"\t\t\tbuildConfigurationList = {target_config_list} /* Build configuration list for PBXNativeTarget \"FeltThat\" */;",
        "\t\t\tbuildPhases = (",
        f"\t\t\t\t{sources_phase} /* Sources */,",
        f"\t\t\t\t{frameworks_phase} /* Frameworks */,",
        f"\t\t\t\t{resources_phase} /* Resources */,",
        "\t\t\t);",
        "\t\t\tbuildRules = ();",
        "\t\t\tdependencies = ();",
        "\t\t\tname = FeltThat;",
        "\t\t\tpackageProductDependencies = (",
        f"\t\t\t\t{package_product} /* FeltThatCore */,",
        "\t\t\t);",
        "\t\t\tproductName = FeltThat;",
        f"\t\t\tproductReference = {product_id} /* FeltThat.app */;",
        '\t\t\tproductType = "com.apple.product-type.application";',
        "\t\t};",
        f"\t\t{project_id} /* Project object */ = {{",
        "\t\t\tisa = PBXProject;",
        "\t\t\tattributes = {",
        "\t\t\t\tBuildIndependentTargetsInParallel = 0;",
        "\t\t\t\tLastSwiftUpdateCheck = 1500;",
        "\t\t\t\tLastUpgradeCheck = 1500;",
        "\t\t\t};",
        f"\t\t\tbuildConfigurationList = {project_config_list} /* Build configuration list for PBXProject \"FeltThat\" */;",
        '\t\t\tcompatibilityVersion = "Xcode 14.0";',
        "\t\t\tdevelopmentRegion = en;",
        "\t\t\thasScannedForEncodings = 0;",
        "\t\t\tknownRegions = (",
        "\t\t\t\ten,",
        "\t\t\t\tBase,",
        "\t\t\t);",
        f"\t\t\tmainGroup = {main_group};",
        "\t\t\tpackageReferences = (",
        f'\t\t\t\t{package_ref} /* XCLocalSwiftPackageReference "../FeltThatCore" */,',
        "\t\t\t);",
        f"\t\t\tproductRefGroup = {products_group} /* Products */;",
        '\t\t\tprojectDirPath = "";',
        '\t\t\tprojectRoot = "";',
        "\t\t\ttargets = (",
        f"\t\t\t\t{target_id} /* FeltThat */,",
        "\t\t\t);",
        "\t\t};",
        f'\t\t{package_ref} /* XCLocalSwiftPackageReference "../FeltThatCore" */ = {{',
        "\t\t\tisa = XCLocalSwiftPackageReference;",
        "\t\t\trelativePath = ../FeltThatCore;",
        "\t\t};",
        f"\t\t{package_product} /* FeltThatCore */ = {{",
        "\t\t\tisa = XCSwiftPackageProductDependency;",
        f'\t\t\tpackage = {package_ref} /* XCLocalSwiftPackageReference "../FeltThatCore" */;',
        "\t\t\tproductName = FeltThatCore;",
        "\t\t};",
    ]
)

for cid, name, target in [
    (debug_proj, "Debug", False),
    (release_proj, "Release", False),
    (debug_targ, "Debug", True),
    (release_targ, "Release", True),
]:
    lines.append(f"\t\t{cid} /* {name} */ = {{")
    lines.append("\t\t\tisa = XCBuildConfiguration;")
    lines.append("\t\t\tbuildSettings = {")
    if target:
        lines.append('\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;')
        lines.append('\t\t\t\tCODE_SIGN_ENTITLEMENTS = FeltThat/FeltThat.entitlements;')
        lines.append('\t\t\t\tCODE_SIGN_STYLE = Automatic;')
        lines.append('\t\t\t\tCURRENT_PROJECT_VERSION = 1;')
        lines.append('\t\t\t\tDEVELOPMENT_TEAM = "";')
        lines.append('\t\t\t\tENABLE_PREVIEWS = YES;')
        lines.append('\t\t\t\tGENERATE_INFOPLIST_FILE = NO;')
        lines.append('\t\t\t\tINFOPLIST_FILE = FeltThat/Info.plist;')
        lines.append('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;')
        lines.append('\t\t\t\tLD_RUNPATH_SEARCH_PATHS = ( "$(inherited)", "@executable_path/Frameworks", );')
        lines.append('\t\t\t\tMARKETING_VERSION = 1.0;')
        lines.append('\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.feltthat.app;')
        lines.append('\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";')
        lines.append('\t\t\t\tSWIFT_VERSION = 5.9;')
        lines.append('\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";')
        if name == "Debug":
            lines.append('\t\t\t\tONLY_ACTIVE_ARCH = YES;')
            lines.append('\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;')
    else:
        lines.append('\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;')
        lines.append('\t\t\t\tCLANG_ENABLE_MODULES = YES;')
        lines.append('\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;')
        lines.append('\t\t\t\tSDKROOT = iphoneos;')
        if name == "Debug":
            lines.append('\t\t\t\tONLY_ACTIVE_ARCH = YES;')
            lines.append('\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";')
        else:
            lines.append("\t\t\t\tVALIDATE_PRODUCT = YES;")
    lines.append("\t\t\t};")
    lines.append(f"\t\t\tname = {name};")
    lines.append("\t\t};")

lines.extend(
    [
        f"\t\t{project_config_list} /* Build configuration list for PBXProject \"FeltThat\" */ = {{",
        "\t\t\tisa = XCConfigurationList;",
        "\t\t\tbuildConfigurations = (",
        f"\t\t\t\t{debug_proj} /* Debug */,",
        f"\t\t\t\t{release_proj} /* Release */,",
        "\t\t\t);",
        "\t\t\tdefaultConfigurationIsVisible = 0;",
        "\t\t\tdefaultConfigurationName = Release;",
        "\t\t};",
        f"\t\t{target_config_list} /* Build configuration list for PBXNativeTarget \"FeltThat\" */ = {{",
        "\t\t\tisa = XCConfigurationList;",
        "\t\t\tbuildConfigurations = (",
        f"\t\t\t\t{debug_targ} /* Debug */,",
        f"\t\t\t\t{release_targ} /* Release */,",
        "\t\t\t);",
        "\t\t\tdefaultConfigurationIsVisible = 0;",
        "\t\t\tdefaultConfigurationName = Release;",
        "\t\t};",
        "\t};",
        f"\trootObject = {project_id} /* Project object */;",
        "}",
    ]
)

xcode_dir = ROOT / "FeltThat.xcodeproj"
xcode_dir.mkdir(exist_ok=True)
(xcode_dir / "project.pbxproj").write_text("\n".join(lines) + "\n")

workspace = xcode_dir / "project.xcworkspace"
workspace.mkdir(exist_ok=True)
(workspace / "contents.xcworkspacedata").write_text(
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<Workspace version="1.0">\n'
    '   <FileRef location="self:"/>\n'
    "</Workspace>\n"
)

scheme_dir = xcode_dir / "xcshareddata" / "xcschemes"
scheme_dir.mkdir(parents=True, exist_ok=True)
(scheme_dir / "FeltThat.xcscheme").write_text(
    f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1500" version="1.7">
   <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target_id}" BuildableName="FeltThat.app" BlueprintName="FeltThat" ReferencedContainer="container:FeltThat.xcodeproj"/>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <LaunchAction buildConfiguration="Debug" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB">
      <BuildableProductRunnable runnableDebuggingMode="0">
         <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target_id}" BuildableName="FeltThat.app" BlueprintName="FeltThat" ReferencedContainer="container:FeltThat.xcodeproj"/>
      </BuildableProductRunnable>
      <StoreKitConfigurationFileReference identifier="FeltThat.storekit" path="FeltThat/FeltThat.storekit"/>
   </LaunchAction>
</Scheme>
"""
)
print("Generated FeltThat.xcodeproj")