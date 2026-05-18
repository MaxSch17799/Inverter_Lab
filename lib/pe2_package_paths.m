function paths = pe2_package_paths()
%PE2_PACKAGE_PATHS Return the package and workspace paths.

libDir = fileparts(mfilename("fullpath"));
packageRoot = fileparts(libDir);
workspaceRoot = fileparts(packageRoot);

paths = struct();
paths.packageRoot = packageRoot;
paths.workspaceRoot = workspaceRoot;
paths.coreDir = fullfile(packageRoot, "core");
paths.libDir = libDir;
paths.userFriendlyDir = fullfile(packageRoot, "user_friendly");
paths.measurementRoot = fullfile(packageRoot, "measurements");
paths.assetsDir = fullfile(packageRoot, "assets");
paths.pngDir = fullfile(packageRoot, "generated_figures_png");
paths.svgDir = fullfile(packageRoot, "generated_figures_svg");
end
