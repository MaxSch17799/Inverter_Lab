function pe2_reconstruct_bootstrap_user_friendly()
%PE2_RECONSTRUCT_BOOTSTRAP_USER_FRIENDLY Inspect the bootstrap reconstruction.

thisFile = mfilename("fullpath");
packageRoot = fileparts(fileparts(thisFile));
addpath(fullfile(packageRoot, "lib"));
paths = pe2_package_setup();

answer = inputdlg( ...
    {'DC-coupled dataset:', 'AC-coupled dataset:', 'Bootstrap capacitance [F]:'}, ...
    'Bootstrap reconstruction settings', ...
    [1 40; 1 40; 1 40], ...
    {'ALL0004', 'ALL0005', '10e-9'});
if isempty(answer)
    return
end

dcId = string(strtrim(answer{1}));
acId = string(strtrim(answer{2}));
capacitance = str2double(answer{3});
if isnan(capacitance) || capacitance <= 0
    errordlg('Capacitance must be a positive number in Farads.', 'Invalid capacitance');
    return
end

Adc = pe2_load_dataset(paths.measurementRoot, char(dcId));
Aac = pe2_load_dataset(paths.measurementRoot, char(acId));
metrics = pe2_reconstruct_bootstrap(Adc.time, Adc.ch1, Aac.ch1, capacitance);

spec = struct();
spec.windowTitle = "pe2_reconstruct_bootstrap user friendly";
spec.figureTitle = sprintf('Bootstrap reconstruction: %s + %s', char(dcId), char(acId));
spec.description = sprintf(['This tool combines a DC-coupled capture with an AC-coupled capture to reconstruct the full\n' ...
    'bootstrap-capacitor waveform. It is the easiest way to verify the voltage drop, Delta Q, and the on-time slope.']);
spec.summaryLines = {
    ['DC dataset: ' char(dcId)]
    ['AC dataset: ' char(acId)]
    ['Capacitance: ' num2str(capacitance, '%.3e') ' F']
    ['Maximum voltage: ' num2str(metrics.max_voltage, '%.3f') ' V']
    ['Minimum voltage: ' num2str(metrics.min_voltage, '%.3f') ' V']
    ['Turn-on Delta V: ' num2str(metrics.delta_v_turn_on, '%.3f') ' V']
    ['Turn-on Delta Q: ' num2str(metrics.delta_q_turn_on * 1e9, '%.3f') ' nC']
    ['Leakage current estimate: ' num2str(metrics.leak_current * 1e6, '%.3f') ' uA']
    };
spec.x = Adc.time * 1e6;
spec.traces = [ ...
    struct('y', metrics.reconstructed, 'name', "Reconstructed waveform", 'color', 'b', 'style', '-') ...
    struct('y', metrics.reference_dc, 'name', "DC-coupled reference", 'color', 'k', 'style', '--') ...
    struct('y', Aac.ch1 + metrics.offset, 'name', "Shifted AC-coupled trace", 'color', [0.85 0.33 0.10], 'style', ':')];
spec.extraLines = [ ...
    struct('x', Adc.time(metrics.idx_on) * 1e6, 'label', "turn-on drop", 'color', [0.85 0.33 0.10], 'style', '--') ...
    struct('x', Adc.time(metrics.idx_off) * 1e6, 'label', "recharge", 'color', [0.47 0.67 0.19], 'style', '--')];
spec.markers = [ ...
    struct('x', Adc.time(metrics.idx_on) * 1e6, 'y', metrics.v_before, 'name', "before turn-on", 'color', [0.85 0.33 0.10]) ...
    struct('x', Adc.time(metrics.idx_on) * 1e6, 'y', metrics.v_after, 'name', "after turn-on", 'color', [0.47 0.67 0.19])];
spec.xLabel = "Time [\mus]";
spec.yLabel = "Bootstrap voltage [V]";
spec.exportBaseName = [char(dcId) '_' char(acId) '_bootstrap_reconstruction'];

pe2_open_user_plot_window(spec);
end
