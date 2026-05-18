function paths = pe2_package_setup()
%PE2_PACKAGE_SETUP Add the package folders to the MATLAB path.

paths = pe2_package_paths();

addpath(paths.coreDir);
addpath(paths.libDir);
addpath(paths.userFriendlyDir);

if ~exist(paths.pngDir, "dir")
    mkdir(paths.pngDir);
end
if ~exist(paths.svgDir, "dir")
    mkdir(paths.svgDir);
end
end
