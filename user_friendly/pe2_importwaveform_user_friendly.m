function pe2_importwaveform_user_friendly()
%PE2_IMPORTWAVEFORM_USER_FRIENDLY Open one CSV waveform with live plot controls.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

[fileName, folderPath] = uigetfile(fullfile(paths.measurementRoot, "ALL*", "*.CSV"), ...
    "Pick one oscilloscope CSV file");
if isequal(fileName, 0)
    return
end

[time, waveform, meta] = pe2_importwaveform(fullfile(folderPath, fileName), 1);

spec = struct();
spec.windowTitle = "pe2_importwaveform user friendly";
spec.figureTitle = ['Raw waveform: ' fileName];
spec.description = sprintf(['This is the easiest way to inspect one raw CSV waveform.\n' ...
    'Use the X/Y boxes to zoom, the checkboxes to switch helpers on/off,\n' ...
    'and the export buttons to save a clean copy of the current plot.']);
spec.summaryLines = {
    ['Source: ' char(meta.source)]
    ['Samples: ' num2str(numel(waveform))]
    ['Sampling period: ' num2str(meta.dt, '%.3e') ' s']
    ['Vertical scale: ' num2str(meta.vertical_scale, '%.3f') ' V/div equivalent']
    ['Minimum voltage: ' num2str(min(waveform), '%.3f') ' V']
    ['Maximum voltage: ' num2str(max(waveform), '%.3f') ' V']
    };
spec.x = time * 1e6;
spec.traces = struct('y', waveform, 'name', "waveform", 'color', 'b', 'style', '-');
spec.xLabel = "Time [\mus]";
spec.yLabel = "Voltage [V]";
spec.exportBaseName = erase(fileName, ".CSV");

pe2_open_user_plot_window(spec);
end
