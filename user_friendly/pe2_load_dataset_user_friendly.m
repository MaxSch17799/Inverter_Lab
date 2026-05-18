function pe2_load_dataset_user_friendly()
%PE2_LOAD_DATASET_USER_FRIENDLY Load one ALLxxxx folder and inspect CH1/CH2.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

datasetId = pe2_pick_dataset([], "Pick one ALLxxxx dataset folder");
if strlength(datasetId) == 0
    return
end
datasetId = char(datasetId);

A = pe2_load_dataset(paths.measurementRoot, datasetId);

traces = struct('y', {}, 'name', {}, 'color', {}, 'style', {});
if isfield(A, 'ch1')
    traces(end+1) = struct('y', A.ch1, 'name', "CH1", 'color', 'b', 'style', '-');
end
if isfield(A, 'ch2')
    traces(end+1) = struct('y', A.ch2, 'name', "CH2", 'color', 'r', 'style', '-');
end

spec = struct();
spec.windowTitle = "pe2_load_dataset user friendly";
spec.figureTitle = ['Dataset browser: ' datasetId];
spec.description = sprintf(['This tool loads one whole ALLxxxx folder and overlays the saved channels.\n' ...
    'It is the easiest entry point when you do not yet know which channel belongs\n' ...
    'to which signal in the measurement.']);
spec.summaryLines = {
    ['Folder: ' datasetId]
    ['Available fields: ' strjoin(fieldnames(A), ', ')]
    ['Samples: ' num2str(numel(A.time))]
    ['Time span: ' num2str((max(A.time) - min(A.time)) * 1e6, '%.3f') ' us']
    };
spec.x = A.time * 1e6;
spec.traces = traces;
spec.xLabel = "Time [\mus]";
spec.yLabel = "Voltage [V]";
spec.exportBaseName = [datasetId '_dataset_browser'];

pe2_open_user_plot_window(spec);
end
