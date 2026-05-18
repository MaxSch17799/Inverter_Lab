function start_here_user_friendly()
%START_HERE_USER_FRIENDLY Simple launcher for the colleague-friendly tools.

packageRoot = fileparts(mfilename("fullpath"));
addpath(fullfile(packageRoot, "lib"));
pe2_package_setup();

while true
    choice = menu('Inverter Lab MATLAB Package - start here', ...
        'Run all report figures', ...
        'Open one raw CSV waveform', ...
        'Open one ALLxxxx dataset folder', ...
        'Analyse rise/fall time', ...
        'Analyse dead time', ...
        'Analyse current / charge pulse', ...
        'Reconstruct bootstrap waveform', ...
        'Export the current figure', ...
        'Open README in editor', ...
        'Quit');

    switch choice
        case 1
            run_all_figures_user_friendly();
        case 2
            pe2_importwaveform_user_friendly();
        case 3
            pe2_load_dataset_user_friendly();
        case 4
            pe2_find_transition_metrics_user_friendly();
        case 5
            pe2_find_deadtime_metrics_user_friendly();
        case 6
            pe2_extract_pulse_charge_user_friendly();
        case 7
            pe2_reconstruct_bootstrap_user_friendly();
        case 8
            pe2_save_figure_user_friendly();
        case 9
            edit(fullfile(packageRoot, "README.md"));
        otherwise
            break
    end
end
end
