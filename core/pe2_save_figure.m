function pe2_save_figure(figHandle, baseName, pngDir, svgDir)
%PE2_SAVE_FIGURE Export a figure to PNG and SVG.

drawnow;
pngPath = fullfile(pngDir, [char(baseName) '.png']);
svgPath = fullfile(svgDir, [char(baseName) '.svg']);
exportgraphics(figHandle, pngPath, Resolution=220);
print(figHandle, svgPath, "-dsvg");
end
