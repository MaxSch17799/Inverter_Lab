function pe2_open_user_plot_window(spec)
%PE2_OPEN_USER_PLOT_WINDOW Open a generic interactive plot editor.

if ~isfield(spec, "windowTitle")
    spec.windowTitle = "PE2 user friendly plot";
end
if ~isfield(spec, "figureTitle")
    spec.figureTitle = spec.windowTitle;
end
if ~isfield(spec, "description")
    spec.description = "";
end
if ~isfield(spec, "summaryLines")
    spec.summaryLines = {};
end
if ~isfield(spec, "xLabel")
    spec.xLabel = "X";
end
if ~isfield(spec, "yLabel")
    spec.yLabel = "Y";
end
if ~isfield(spec, "extraLines")
    spec.extraLines = struct('x', {}, 'label', {}, 'color', {}, 'style', {});
end
if ~isfield(spec, "markers")
    spec.markers = struct('x', {}, 'y', {}, 'name', {}, 'color', {});
end
if ~isfield(spec, "exportBaseName")
    spec.exportBaseName = "pe2_user_plot";
end
if ~isfield(spec, "defaultLineWidth")
    spec.defaultLineWidth = 1.5;
end

xData = spec.x(:);
allY = [];
for k = 1:numel(spec.traces)
    allY = [allY; spec.traces(k).y(:)]; %#ok<AGROW>
end

defaultXLim = [min(xData) max(xData)];
defaultYLim = [min(allY) max(allY)];
if ~isfield(spec, "defaultXLim")
    spec.defaultXLim = defaultXLim;
end
if ~isfield(spec, "defaultYLim")
    spec.defaultYLim = defaultYLim;
end

fig = figure( ...
    'Name', char(spec.windowTitle), ...
    'NumberTitle', 'off', ...
    'Color', 'w', ...
    'Position', [60 60 1420 820]);

ax = axes('Parent', fig, 'Units', 'normalized', 'Position', [0.06 0.10 0.60 0.84]);
controlPanel = uipanel( ...
    'Parent', fig, ...
    'Title', 'Live Controls', ...
    'FontWeight', 'bold', ...
    'Units', 'normalized', ...
    'Position', [0.70 0.05 0.28 0.90]);

yPos = 0.93;
step = 0.055;

uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.04], ...
    'String', 'Figure title', 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
yPos = yPos - step;
titleBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.05], ...
    'String', char(spec.figureTitle), 'BackgroundColor', 'w', 'Callback', @redrawPlot);

yPos = yPos - step * 1.1;
autoXBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.35 0.04], 'String', 'Auto X', 'Value', 0, 'Callback', @redrawPlot);
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.42 yPos 0.10 0.04], 'String', 'Min', 'HorizontalAlignment', 'left');
xMinBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.51 yPos 0.18 0.05], 'String', num2str(spec.defaultXLim(1)), ...
    'BackgroundColor', 'w', 'Callback', @redrawPlot);
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.70 yPos 0.10 0.04], 'String', 'Max', 'HorizontalAlignment', 'left');
xMaxBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.79 yPos 0.16 0.05], 'String', num2str(spec.defaultXLim(2)), ...
    'BackgroundColor', 'w', 'Callback', @redrawPlot);

yPos = yPos - step;
autoYBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.35 0.04], 'String', 'Auto Y', 'Value', 0, 'Callback', @redrawPlot);
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.42 yPos 0.10 0.04], 'String', 'Min', 'HorizontalAlignment', 'left');
yMinBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.51 yPos 0.18 0.05], 'String', num2str(spec.defaultYLim(1)), ...
    'BackgroundColor', 'w', 'Callback', @redrawPlot);
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.70 yPos 0.10 0.04], 'String', 'Max', 'HorizontalAlignment', 'left');
yMaxBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.79 yPos 0.16 0.05], 'String', num2str(spec.defaultYLim(2)), ...
    'BackgroundColor', 'w', 'Callback', @redrawPlot);

yPos = yPos - step;
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.34 0.04], ...
    'String', 'Line width', 'HorizontalAlignment', 'left');
lineWidthBox = uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.38 yPos 0.15 0.05], 'String', num2str(spec.defaultLineWidth), ...
    'BackgroundColor', 'w', 'Callback', @redrawPlot);
gridBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.57 yPos 0.18 0.04], 'String', 'Grid', 'Value', 1, 'Callback', @redrawPlot);
legendBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.77 yPos 0.18 0.04], 'String', 'Legend', 'Value', 1, 'Callback', @redrawPlot);

yPos = yPos - step;
extraBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.42 0.04], 'String', 'Show extra lines', 'Value', 1, 'Callback', @redrawPlot);
markerBox = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
    'Position', [0.50 yPos 0.42 0.04], 'String', 'Show markers', 'Value', 1, 'Callback', @redrawPlot);

yPos = yPos - step * 1.05;
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.04], ...
    'String', 'Turn traces on/off', 'HorizontalAlignment', 'left', 'FontWeight', 'bold');

traceBoxes = gobjects(numel(spec.traces), 1);
for k = 1:numel(spec.traces)
    yPos = yPos - step * 0.90;
    traceBoxes(k) = uicontrol(controlPanel, 'Style', 'checkbox', 'Units', 'normalized', ...
        'Position', [0.07 yPos 0.86 0.04], ...
        'String', char(spec.traces(k).name), ...
        'Value', 1, ...
        'Callback', @redrawPlot);
end

yPos = yPos - step * 1.10;
uicontrol(controlPanel, 'Style', 'pushbutton', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.27 0.06], 'String', 'Reset view', 'Callback', @resetView);
uicontrol(controlPanel, 'Style', 'pushbutton', 'Units', 'normalized', ...
    'Position', [0.36 yPos 0.27 0.06], 'String', 'Export PNG', 'Callback', @(~,~)exportPlot('png'));
uicontrol(controlPanel, 'Style', 'pushbutton', 'Units', 'normalized', ...
    'Position', [0.67 yPos 0.27 0.06], 'String', 'Export SVG', 'Callback', @(~,~)exportPlot('svg'));

yPos = yPos - step * 1.15;
uicontrol(controlPanel, 'Style', 'pushbutton', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.27 0.06], 'String', 'Export FIG', 'Callback', @(~,~)exportPlot('fig'));
uicontrol(controlPanel, 'Style', 'pushbutton', 'Units', 'normalized', ...
    'Position', [0.36 yPos 0.58 0.06], 'String', 'Copy default export name', 'Callback', @copyDefaultName);

yPos = yPos - step * 1.30;
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.04], ...
    'String', 'What this window does', 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
yPos = yPos - 0.16;
uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.16], ...
    'Min', 0, 'Max', 2, 'Enable', 'inactive', ...
    'HorizontalAlignment', 'left', 'BackgroundColor', [0.97 0.97 0.97], ...
    'String', char(spec.description));

yPos = yPos - 0.20;
uicontrol(controlPanel, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.04], ...
    'String', 'Summary / extracted values', 'HorizontalAlignment', 'left', 'FontWeight', 'bold');
yPos = yPos - 0.18;
uicontrol(controlPanel, 'Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.05 yPos 0.90 0.18], ...
    'Min', 0, 'Max', 2, 'Enable', 'inactive', ...
    'HorizontalAlignment', 'left', 'BackgroundColor', [0.97 0.97 0.97], ...
    'String', strjoin(cellstr(string(spec.summaryLines)), newline));

redrawPlot();

    function redrawPlot(~, ~)
        cla(ax);
        hold(ax, 'on');

        lw = str2double(get(lineWidthBox, 'String'));
        if isnan(lw) || lw <= 0
            lw = spec.defaultLineWidth;
        end

        for i = 1:numel(spec.traces)
            if get(traceBoxes(i), 'Value') ~= 1
                continue
            end

            style = '-';
            if isfield(spec.traces(i), 'style') && strlength(spec.traces(i).style) > 0
                style = char(spec.traces(i).style);
            end

            color = spec.traces(i).color;
            if isempty(color)
                color = 'b';
            end

            plot(ax, xData, spec.traces(i).y, style, ...
                'Color', color, ...
                'LineWidth', lw, ...
                'DisplayName', char(spec.traces(i).name));
        end

        if get(markerBox, 'Value') == 1
            for i = 1:numel(spec.markers)
                plot(ax, spec.markers(i).x, spec.markers(i).y, 'o', ...
                    'Color', spec.markers(i).color, ...
                    'MarkerFaceColor', spec.markers(i).color, ...
                    'DisplayName', char(spec.markers(i).name));
            end
        end

        if get(extraBox, 'Value') == 1
            for i = 1:numel(spec.extraLines)
                style = '--';
                if isfield(spec.extraLines(i), 'style') && strlength(spec.extraLines(i).style) > 0
                    style = char(spec.extraLines(i).style);
                end
                xline(ax, spec.extraLines(i).x, style, char(spec.extraLines(i).label), ...
                    'Color', spec.extraLines(i).color, ...
                    'LabelVerticalAlignment', 'middle', ...
                    'LabelHorizontalAlignment', 'center');
            end
        end

        xlabel(ax, char(spec.xLabel));
        ylabel(ax, char(spec.yLabel));
        title(ax, get(titleBox, 'String'));

        if get(gridBox, 'Value') == 1
            grid(ax, 'on');
        else
            grid(ax, 'off');
        end

        if get(autoXBox, 'Value') == 1
            xlim(ax, 'auto');
        else
            xmin = str2double(get(xMinBox, 'String'));
            xmax = str2double(get(xMaxBox, 'String'));
            if ~isnan(xmin) && ~isnan(xmax) && xmin < xmax
                xlim(ax, [xmin xmax]);
            end
        end

        if get(autoYBox, 'Value') == 1
            ylim(ax, 'auto');
        else
            ymin = str2double(get(yMinBox, 'String'));
            ymax = str2double(get(yMaxBox, 'String'));
            if ~isnan(ymin) && ~isnan(ymax) && ymin < ymax
                ylim(ax, [ymin ymax]);
            end
        end

        if get(legendBox, 'Value') == 1
            legend(ax, 'show', 'Location', 'best');
        else
            legend(ax, 'off');
        end

        hold(ax, 'off');
    end

    function resetView(~, ~)
        set(titleBox, 'String', char(spec.figureTitle));
        set(autoXBox, 'Value', 0);
        set(autoYBox, 'Value', 0);
        set(xMinBox, 'String', num2str(spec.defaultXLim(1)));
        set(xMaxBox, 'String', num2str(spec.defaultXLim(2)));
        set(yMinBox, 'String', num2str(spec.defaultYLim(1)));
        set(yMaxBox, 'String', num2str(spec.defaultYLim(2)));
        set(lineWidthBox, 'String', num2str(spec.defaultLineWidth));
        set(gridBox, 'Value', 1);
        set(legendBox, 'Value', 1);
        set(extraBox, 'Value', 1);
        set(markerBox, 'Value', 1);
        for i = 1:numel(traceBoxes)
            set(traceBoxes(i), 'Value', 1);
        end
        redrawPlot();
    end

    function copyDefaultName(~, ~)
        clipboard('copy', char(spec.exportBaseName));
        msgbox({'Copied to clipboard:', char(spec.exportBaseName)}, 'Default export name');
    end

    function exportPlot(fmt)
        [file, pathName] = uiputfile(['*.' fmt], ['Export current plot as ' upper(fmt)], [char(spec.exportBaseName) '.' fmt]);
        if isequal(file, 0)
            return
        end

        outPath = fullfile(pathName, file);
        tempFig = figure('Visible', 'off', 'Color', 'w');
        tempAx = copyobj(ax, tempFig);
        set(tempAx, 'Units', 'normalized', 'Position', [0.13 0.11 0.775 0.815]);

        switch lower(fmt)
            case 'png'
                print(tempFig, outPath, '-dpng', '-r220');
            case 'svg'
                print(tempFig, outPath, '-dsvg');
            case 'fig'
                savefig(tempFig, outPath);
        end

        close(tempFig);
    end
end
