function pe2_save_figure_user_friendly()
%PE2_SAVE_FIGURE_USER_FRIENDLY Export the current figure in a friendly way.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

fig = gcf;
if isempty(fig) || ~ishandle(fig)
    errordlg('No current figure was found. Open or create a plot first.', 'No active figure');
    return
end

answer = inputdlg( ...
    {'Base file name:', 'Output folder:'}, ...
    'Friendly export helper', ...
    [1 60; 1 60], ...
    {'user_exported_plot', paths.pngDir});
if isempty(answer)
    return
end

baseName = strtrim(answer{1});
outDir = strtrim(answer{2});
if strlength(baseName) == 0
    errordlg('Base file name cannot be empty.', 'Invalid name');
    return
end
if ~exist(outDir, "dir")
    mkdir(outDir);
end

pngPath = fullfile(outDir, [baseName '.png']);
svgPath = fullfile(outDir, [baseName '.svg']);
figPath = fullfile(outDir, [baseName '.fig']);

exportgraphics(gca, pngPath, Resolution=220);
savefig(fig, figPath);

tempFig = figure('Visible', 'off', 'Color', 'w');
tempAx = copyobj(gca, tempFig);
set(tempAx, 'Units', 'normalized', 'Position', [0.13 0.11 0.775 0.815]);
print(tempFig, svgPath, '-dsvg');
close(tempFig);

msgbox({ ...
    'Export complete.', ...
    ['PNG: ' pngPath], ...
    ['SVG: ' svgPath], ...
    ['FIG: ' figPath]}, ...
    'Friendly export helper');
end
