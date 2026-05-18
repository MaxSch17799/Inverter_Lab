function pe2_find_transition_metrics_user_friendly()
%PE2_FIND_TRANSITION_METRICS_USER_FRIENDLY Inspect rise/fall metrics interactively.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

datasetId = pe2_pick_dataset(["ALL0008","ALL0009","ALL0010","ALL0029","ALL0030"], ...
    "Pick a dataset for transition metrics");
if strlength(datasetId) == 0
    return
end
datasetId = char(datasetId);

A = pe2_load_dataset(paths.measurementRoot, datasetId);

[channelIdx, ok] = listdlg( ...
    'PromptString', 'Pick the channel to analyse', ...
    'ListString', {'CH1', 'CH2'}, ...
    'SelectionMode', 'single', ...
    'ListSize', [200 120]);
if ~ok
    return
end

channelName = lower(sprintf('CH%d', channelIdx));
waveform = A.(channelName);

kindChoice = questdlg('Analyse a rise or a fall transition?', ...
    'Transition type', 'Rise', 'Fall', 'Rise');
if isempty(kindChoice)
    return
end

kind = lower(kindChoice);
metrics = pe2_find_transition_metrics(A.time, waveform, kind);

spec = struct();
spec.windowTitle = "pe2_find_transition_metrics user friendly";
spec.figureTitle = sprintf('%s %s %s', datasetId, upper(channelName), kindChoice);
spec.description = sprintf(['This tool highlights the 10%% and 90%% points used for the rise/fall-time calculation.\n' ...
    'The time values come from the raw CSV, not from counting oscilloscope squares.']);
spec.summaryLines = {
    ['Dataset: ' datasetId]
    ['Channel: ' upper(channelName)]
    ['Kind: ' kindChoice]
    ['Minimum voltage: ' num2str(metrics.min_voltage, '%.3f') ' V']
    ['Maximum voltage: ' num2str(metrics.max_voltage, '%.3f') ' V']
    ['10%% time: ' num2str(metrics.t10 * 1e9, '%.1f') ' ns']
    ['90%% time: ' num2str(metrics.t90 * 1e9, '%.1f') ' ns']
    ['Duration: ' num2str(metrics.duration * 1e9, '%.1f') ' ns']
    };
spec.x = A.time * 1e9;
spec.traces = struct('y', waveform, 'name', upper(channelName), 'color', 'b', 'style', '-');
spec.markers = [ ...
    struct('x', metrics.t10 * 1e9, 'y', waveform(metrics.idx10), 'name', "10% point", 'color', [0.85 0.33 0.10]) ...
    struct('x', metrics.t90 * 1e9, 'y', waveform(metrics.idx90), 'name', "90% point", 'color', [0.47 0.67 0.19])];
spec.extraLines = [ ...
    struct('x', metrics.t10 * 1e9, 'label', "10%", 'color', [0.85 0.33 0.10], 'style', '--') ...
    struct('x', metrics.t90 * 1e9, 'label', "90%", 'color', [0.47 0.67 0.19], 'style', '--')];
spec.xLabel = "Time [ns]";
spec.yLabel = "Voltage [V]";
spec.exportBaseName = [datasetId '_' channelName '_' kind '_transition'];

pe2_open_user_plot_window(spec);
end
