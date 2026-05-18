function pe2_find_deadtime_metrics_user_friendly()
%PE2_FIND_DEADTIME_METRICS_USER_FRIENDLY Inspect dead-time measurements interactively.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

datasetId = pe2_pick_dataset(["ALL0002","ALL0003"], "Pick the dead-time dataset");
if strlength(datasetId) == 0
    return
end
datasetId = char(datasetId);

A = pe2_load_dataset(paths.measurementRoot, datasetId);

if strcmp(datasetId, 'ALL0002')
    transition = "lo_rise";
    titleText = "Dead time where LO rises";
else
    transition = "lo_fall";
    titleText = "Dead time where LO falls";
end

metrics = pe2_find_deadtime_metrics(A.time, A.ch1, A.ch2, transition);

spec = struct();
spec.windowTitle = "pe2_find_deadtime_metrics user friendly";
spec.figureTitle = [datasetId ' - ' titleText];
spec.description = sprintf(['This tool shows the two complementary driver outputs and marks the two time instants\n' ...
    'used for the dead-time extraction. Change the axis limits live until the transition is framed the way you want.']);
spec.summaryLines = {
    ['Dataset: ' datasetId]
    ['Transition: ' char(transition)]
    ['First timing point: ' num2str(metrics.first_transition_time * 1e9, '%.1f') ' ns']
    ['Second timing point: ' num2str(metrics.second_transition_time * 1e9, '%.1f') ' ns']
    ['Dead time: ' num2str(metrics.deadtime * 1e9, '%.1f') ' ns']
    };
spec.x = A.time * 1e9;
spec.traces = [ ...
    struct('y', A.ch1, 'name', "LO / CH1", 'color', 'b', 'style', '-') ...
    struct('y', A.ch2, 'name', "HO / CH2", 'color', 'r', 'style', '-')];
spec.extraLines = [ ...
    struct('x', metrics.first_transition_time * 1e9, 'label', "point 1", 'color', [0.85 0.33 0.10], 'style', '--') ...
    struct('x', metrics.second_transition_time * 1e9, 'label', "point 2", 'color', [0.47 0.67 0.19], 'style', '--')];
spec.xLabel = "Time [ns]";
spec.yLabel = "Voltage [V]";
spec.exportBaseName = [datasetId '_deadtime'];

pe2_open_user_plot_window(spec);
end
