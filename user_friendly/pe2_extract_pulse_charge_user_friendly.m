function pe2_extract_pulse_charge_user_friendly()
%PE2_EXTRACT_PULSE_CHARGE_USER_FRIENDLY Inspect one gate-current pulse interactively.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

datasetId = pe2_pick_dataset(["ALL0011","ALL0012","ALL0031","ALL0032","ALL0033"], ...
    "Pick a dataset for current / charge extraction");
if strlength(datasetId) == 0
    return
end
datasetId = char(datasetId);

A = pe2_load_dataset(paths.measurementRoot, datasetId);

[channelIdx, ok] = listdlg( ...
    'PromptString', 'Pick the channel to convert from voltage to current', ...
    'ListString', {'CH1', 'CH2'}, ...
    'SelectionMode', 'single', ...
    'ListSize', [200 120]);
if ~ok
    return
end
channelName = lower(sprintf('CH%d', channelIdx));

answer = inputdlg( ...
    {'Gate resistance or conversion resistance [ohm]:', 'Pulse polarity (positive or negative):'}, ...
    'Current / charge settings', ...
    [1 50; 1 50], ...
    {'220', 'positive'});
if isempty(answer)
    return
end

resistance = str2double(answer{1});
polarity = lower(strtrim(answer{2}));
if isnan(resistance) || resistance <= 0
    errordlg('Resistance must be a positive number.', 'Invalid resistance');
    return
end

metrics = pe2_extract_pulse_charge(A.time, A.(channelName), resistance, polarity);

currentmA = metrics.current * 1e3;
window = metrics.left_idx:metrics.right_idx;

spec = struct();
spec.windowTitle = "pe2_extract_pulse_charge user friendly";
spec.figureTitle = sprintf('%s %s %s pulse', datasetId, upper(channelName), polarity);
spec.description = sprintf(['This tool converts the measured resistor voltage into current and highlights the pulse\n' ...
    'that is integrated to get the charge. Use it for the original 220 ohm case or to explore\n' ...
    'other current-like captures if you know the correct conversion factor.']);
spec.summaryLines = {
    ['Dataset: ' datasetId]
    ['Channel: ' upper(channelName)]
    ['Resistance / conversion factor: ' num2str(resistance, '%.3f') ' ohm']
    ['Pulse polarity: ' polarity]
    ['Peak current magnitude: ' num2str(abs(metrics.peak_current) * 1e3, '%.3f') ' mA']
    ['Integrated charge magnitude: ' num2str(metrics.charge * 1e9, '%.3f') ' nC']
    ['Integration start: ' num2str(A.time(metrics.left_idx) * 1e9, '%.1f') ' ns']
    ['Integration stop: ' num2str(A.time(metrics.right_idx) * 1e9, '%.1f') ' ns']
    };
spec.x = A.time * 1e9;
spec.traces = [ ...
    struct('y', currentmA, 'name', "Current [mA]", 'color', 'b', 'style', '-') ...
    struct('y', currentmA(window), 'name', "Integrated segment", 'color', [0.85 0.33 0.10], 'style', '-')];
spec.traces(1).y = currentmA;
spec.traces(2).y = nan(size(currentmA));
spec.traces(2).y(window) = currentmA(window);
spec.extraLines = [ ...
    struct('x', A.time(metrics.left_idx) * 1e9, 'label', "start", 'color', [0.85 0.33 0.10], 'style', '--') ...
    struct('x', A.time(metrics.right_idx) * 1e9, 'label', "stop", 'color', [0.47 0.67 0.19], 'style', '--')];
spec.markers = struct('x', A.time(metrics.peak_idx) * 1e9, 'y', currentmA(metrics.peak_idx), ...
    'name', "peak current", 'color', [0.49 0.18 0.56]);
spec.xLabel = "Time [ns]";
spec.yLabel = "Current [mA]";
spec.exportBaseName = [datasetId '_' channelName '_charge'];

pe2_open_user_plot_window(spec);
end
