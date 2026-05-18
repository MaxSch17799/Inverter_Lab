% Rebuild the critical Practical Lab report figures from the raw scope data.

clear;
clc;
close all;

thisFile = mfilename("fullpath");
matlabDir = fileparts(thisFile);
packageRoot = fileparts(matlabDir);
measurementRoot = fullfile(packageRoot, "measurements");
pngDir = fullfile(packageRoot, "generated_figures_png");
svgDir = fullfile(packageRoot, "generated_figures_svg");

if ~exist(pngDir, "dir")
    mkdir(pngDir);
end
if ~exist(svgDir, "dir")
    mkdir(svgDir);
end

figRows = {};
valueRows = {};

originalGateResistance = 220;
bootstrapCapacitance = 10e-9;

datasets = struct();
neededFolders = ["ALL0000","ALL0002","ALL0003","ALL0004","ALL0005", ...
    "ALL0008","ALL0009","ALL0011","ALL0012","ALL0013","ALL0014", ...
    "ALL0015","ALL0016","ALL0017","ALL0018","ALL0019","ALL0020", ...
    "ALL0021","ALL0022","ALL0023","ALL0024","ALL0029","ALL0030"];

for folderId = neededFolders
    datasets.(folderId) = pe2_load_dataset(measurementRoot, folderId);
end

set(groot, "DefaultAxesFontName", "Times New Roman");
set(groot, "DefaultTextFontName", "Times New Roman");
set(groot, "DefaultAxesFontSize", 11);
set(groot, "DefaultLineLineWidth", 1.5);

%% F01: circuit reference
fig = figure("Color", "w", "Position", [100 100 950 700]);
imshow(fullfile(packageRoot, "assets", "Circuit NEW.jpg"));
title("Circuit diagram used in the lab report base draft");
axis image off;
pe2_save_figure(fig, "f01_circuit_reference", pngDir, svgDir);
figRows(end+1, :) = {"F01","Chapter 2 - Circuit / Block diagram","Circuit NEW.jpg", ...
    "run_all_figures.m","f01_circuit_reference.svg; f01_circuit_reference.png","partial", ...
    "Rendered through MATLAB from the available JPG because no editable schematic source was found."};

%% F02: HO/LO two-period plot
A = datasets.ALL0000;
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e3, A.ch1, "b");
hold on;
plot(A.time * 1e3, A.ch2, "r");
grid on;
xlabel("Time [ms]");
ylabel("Voltage [V]");
title("LO and HO control outputs at 1 kHz");
legend("LO (CH1)", "HO (CH2)", "Location", "best");
pe2_save_figure(fig, "f02_ho_lo_two_period_1khz", pngDir, svgDir);
figRows(end+1, :) = {"F02","Chapter 7 / required waveform list","ALL0000", ...
    "run_all_figures.m","f02_ho_lo_two_period_1khz.svg; f02_ho_lo_two_period_1khz.png","ready", ...
    "Two-period LO/HO plot derived from the raw CSV files."};

%% F03 / F04: dead-time plots
A = datasets.ALL0002;
deadRise = pe2_find_deadtime_metrics(A.time, A.ch1, A.ch2, "lo_rise");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch1, "b");
hold on;
plot(A.time * 1e9, A.ch2, "r");
xline(deadRise.first_transition_time * 1e9, "--r", "HO leaves high");
xline(deadRise.second_transition_time * 1e9, "--b", "LO leaves low");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("Dead-time when LO rises: %.0f ns", deadRise.deadtime * 1e9));
legend("LO (CH1)", "HO (CH2)", "Location", "best");
pe2_save_figure(fig, "f03_deadtime_lo_rise", pngDir, svgDir);
figRows(end+1, :) = {"F03","Chapter 7.1","ALL0002", ...
    "run_all_figures.m","f03_deadtime_lo_rise.svg; f03_deadtime_lo_rise.png","ready", ...
    "Dead-time for the transition where LO goes from low to high."};
valueRows(end+1, :) = {"dead_time_lo_rise", deadRise.deadtime * 1e9, "ns", "ALL0002", ...
    "1% threshold crossing on raw LO/HO traces", "high", "Derived directly from the raw scope CSV files."};

A = datasets.ALL0003;
deadFall = pe2_find_deadtime_metrics(A.time, A.ch1, A.ch2, "lo_fall");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch1, "b");
hold on;
plot(A.time * 1e9, A.ch2, "r");
xline(deadFall.first_transition_time * 1e9, "--b", "LO reaches low");
xline(deadFall.second_transition_time * 1e9, "--r", "HO leaves low");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("Dead-time when LO falls: %.0f ns", deadFall.deadtime * 1e9));
legend("LO (CH1)", "HO (CH2)", "Location", "best");
pe2_save_figure(fig, "f04_deadtime_lo_fall", pngDir, svgDir);
figRows(end+1, :) = {"F04","Chapter 7.1","ALL0003", ...
    "run_all_figures.m","f04_deadtime_lo_fall.svg; f04_deadtime_lo_fall.png","ready", ...
    "Dead-time for the transition where LO goes from high to low."};
valueRows(end+1, :) = {"dead_time_lo_fall", deadFall.deadtime * 1e9, "ns", "ALL0003", ...
    "1% threshold crossing on raw LO/HO traces", "high", "Derived directly from the raw scope CSV files."};

%% F05: reconstructed bootstrap capacitor waveform
Adc = datasets.ALL0004;
Aac = datasets.ALL0005;
boot = pe2_reconstruct_bootstrap(Adc.time, Adc.ch1, Aac.ch1, bootstrapCapacitance);
fitLine = polyval(polyfit(Adc.time(boot.fit_start:boot.fit_stop), boot.reconstructed(boot.fit_start:boot.fit_stop), 1), ...
    Adc.time(boot.fit_start:boot.fit_stop));
fig = figure("Color", "w", "Position", [100 100 960 440]);
plot(Adc.time * 1e6, boot.reconstructed, "b");
hold on;
plot(Adc.time * 1e6, boot.reference_dc, "--k");
plot(Adc.time(boot.fit_start:boot.fit_stop) * 1e6, fitLine, ...
    "Color", [0.85 0.33 0.1], "LineWidth", 1.2);
plot(Adc.time(boot.idx_on) * 1e6, boot.v_before, "or", "MarkerFaceColor", "r");
plot(Adc.time(boot.idx_on) * 1e6, boot.v_after, "ob", "MarkerFaceColor", "b");
grid on;
xlabel("Time [\mus]");
ylabel("Bootstrap capacitor voltage [V]");
title("Reconstructed full bootstrap-capacitor waveform at 1 kHz");
legend("Reconstructed from AC-coupled trace", "Direct DC-coupled reference", "Leakage fit", ...
    "Pre turn-on level", "Post turn-on level", "Location", "best");
pe2_save_figure(fig, "f05_bootstrap_reconstructed_1khz", pngDir, svgDir);
figRows(end+1, :) = {"F05","Chapter 7.4","ALL0004 + ALL0005", ...
    "run_all_figures.m","f05_bootstrap_reconstructed_1khz.svg; f05_bootstrap_reconstructed_1khz.png","ready", ...
    "AC-coupled measurement shifted onto the DC-coupled reference to show the full waveform."};
valueRows(end+1, :) = {"bootstrap_v_max_1khz", boot.max_voltage, "V", "ALL0004 + ALL0005", ...
    "AC/DC waveform reconstruction", "medium", "Maximum of the reconstructed waveform."};
valueRows(end+1, :) = {"bootstrap_v_min_1khz", boot.min_voltage, "V", "ALL0004 + ALL0005", ...
    "AC/DC waveform reconstruction", "medium", "Minimum of the reconstructed waveform."};
valueRows(end+1, :) = {"bootstrap_delta_v_turn_on", boot.delta_v_turn_on, "V", "ALL0004 + ALL0005", ...
    "Mean before and after the negative step at high-side turn-on", "medium", "Use this instead of the rejected visual estimate."};
valueRows(end+1, :) = {"bootstrap_delta_q_turn_on", boot.delta_q_turn_on * 1e9, "nC", "ALL0004 + ALL0005", ...
    "C * DeltaV with C = 10 nF", "medium", "Charge drawn from the 10 nF bootstrap capacitor during the turn-on event."};
valueRows(end+1, :) = {"bootstrap_leak_current_1khz", boot.leak_current * 1e6, "\muA", "ALL0004 + ALL0005", ...
    "Linear fit of the on-time voltage decay, then I = C * dV/dt", "medium", "On-time leakage-current estimate from the reconstructed waveform."};

%% F06-F09: original-resistor gate-to-source waveforms
A = datasets.ALL0009;
lowOn = pe2_find_transition_metrics(A.time, A.ch2, "rise");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch2, "b");
hold on;
plot([lowOn.t10 lowOn.t90] * 1e9, [A.ch2(lowOn.idx10) A.ch2(lowOn.idx90)], "or", "MarkerFaceColor", "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("Low-side gate-to-source turn-on, original resistor: %.0f ns rise time", lowOn.duration * 1e9));
legend("V_{GS,LS}", "10/90% markers", "Location", "best");
pe2_save_figure(fig, "f06_low_side_vgs_turn_on_original", pngDir, svgDir);
figRows(end+1, :) = {"F06","Chapter 7 / required waveform list","ALL0009", ...
    "run_all_figures.m","f06_low_side_vgs_turn_on_original.svg; f06_low_side_vgs_turn_on_original.png","ready", ...
    "Low-side gate-source turn-on using the original resistor set."};
valueRows(end+1, :) = {"low_side_vgs_turn_on_rise_time", lowOn.duration * 1e9, "ns", "ALL0009", ...
    "10-90% threshold method", "medium", "Original gate resistor."};
valueRows(end+1, :) = {"low_side_vgs_original_min", lowOn.min_voltage, "V", "ALL0009", ...
    "Direct min of raw waveform", "medium", "Low-side turn-on capture."};
valueRows(end+1, :) = {"low_side_vgs_original_max", lowOn.max_voltage, "V", "ALL0009", ...
    "Direct max of raw waveform", "medium", "Low-side turn-on capture."};

A = datasets.ALL0008;
lowOff = pe2_find_transition_metrics(A.time, A.ch2, "fall");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch2, "b");
hold on;
plot([lowOff.t90 lowOff.t10] * 1e9, [A.ch2(lowOff.idx90) A.ch2(lowOff.idx10)], "or", "MarkerFaceColor", "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("Low-side gate-to-source turn-off, original resistor: %.0f ns fall time", lowOff.duration * 1e9));
legend("V_{GS,LS}", "10/90% markers", "Location", "best");
pe2_save_figure(fig, "f07_low_side_vgs_turn_off_original", pngDir, svgDir);
figRows(end+1, :) = {"F07","Chapter 7 / required waveform list","ALL0008", ...
    "run_all_figures.m","f07_low_side_vgs_turn_off_original.svg; f07_low_side_vgs_turn_off_original.png","ready", ...
    "Low-side gate-source turn-off using the original resistor set."};
valueRows(end+1, :) = {"low_side_vgs_turn_off_fall_time", lowOff.duration * 1e9, "ns", "ALL0008", ...
    "10-90% threshold method", "medium", "Original gate resistor."};

A = datasets.ALL0008;
highOn = pe2_find_transition_metrics(A.time, A.ch1, "rise");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch1, "b");
hold on;
plot([highOn.t10 highOn.t90] * 1e9, [A.ch1(highOn.idx10) A.ch1(highOn.idx90)], "or", "MarkerFaceColor", "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("High-side gate-to-source turn-on, original resistor: %.0f ns rise time", highOn.duration * 1e9));
legend("V_{GS,HS}", "10/90% markers", "Location", "best");
pe2_save_figure(fig, "f08_high_side_vgs_turn_on_original", pngDir, svgDir);
figRows(end+1, :) = {"F08","Chapter 7 / required waveform list","ALL0008", ...
    "run_all_figures.m","f08_high_side_vgs_turn_on_original.svg; f08_high_side_vgs_turn_on_original.png","ready", ...
    "High-side gate-source turn-on using the original resistor set."};
valueRows(end+1, :) = {"high_side_vgs_turn_on_rise_time", highOn.duration * 1e9, "ns", "ALL0008", ...
    "10-90% threshold method", "medium", "Original gate resistor."};
valueRows(end+1, :) = {"high_side_vgs_original_min", highOn.min_voltage, "V", "ALL0008", ...
    "Direct min of raw waveform", "medium", "High-side turn-on capture."};
valueRows(end+1, :) = {"high_side_vgs_original_max", highOn.max_voltage, "V", "ALL0008", ...
    "Direct max of raw waveform", "medium", "High-side turn-on capture."};

A = datasets.ALL0009;
highOff = pe2_find_transition_metrics(A.time, A.ch1, "fall");
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(A.time * 1e9, A.ch1, "b");
hold on;
plot([highOff.t90 highOff.t10] * 1e9, [A.ch1(highOff.idx90) A.ch1(highOff.idx10)], "or", "MarkerFaceColor", "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title(sprintf("High-side gate-to-source turn-off, original resistor: %.0f ns fall time", highOff.duration * 1e9));
legend("V_{GS,HS}", "10/90% markers", "Location", "best");
pe2_save_figure(fig, "f09_high_side_vgs_turn_off_original", pngDir, svgDir);
figRows(end+1, :) = {"F09","Chapter 7 / required waveform list","ALL0009", ...
    "run_all_figures.m","f09_high_side_vgs_turn_off_original.svg; f09_high_side_vgs_turn_off_original.png","ready", ...
    "High-side gate-source turn-off using the original resistor set."};
valueRows(end+1, :) = {"high_side_vgs_turn_off_fall_time", highOff.duration * 1e9, "ns", "ALL0009", ...
    "10-90% threshold method", "medium", "Original gate resistor."};

%% F10 / F11: original-resistor gate currents
A = datasets.ALL0011;
hsOn = pe2_extract_pulse_charge(A.time, A.ch1, originalGateResistance, "positive");
lsOff = pe2_extract_pulse_charge(A.time, A.ch2, originalGateResistance, "negative");
fig = figure("Color", "w", "Position", [100 100 960 430]);
plot(A.time * 1e9, hsOn.current * 1e3, "b");
hold on;
plot(A.time * 1e9, lsOff.current * 1e3, "r");
xline(A.time(hsOn.left_idx) * 1e9, "--b");
xline(A.time(hsOn.right_idx) * 1e9, "--b");
xline(A.time(lsOff.left_idx) * 1e9, "--r");
xline(A.time(lsOff.right_idx) * 1e9, "--r");
grid on;
xlabel("Time [ns]");
ylabel("Current [mA]");
title("Gate currents during the event labeled as high-side turn-on");
legend("High-side gate current", "Low-side gate current", "Location", "best");
pe2_save_figure(fig, "f10_gate_current_event_high_side_turn_on", pngDir, svgDir);
figRows(end+1, :) = {"F10","Chapter 7.2","ALL0011", ...
    "run_all_figures.m","f10_gate_current_event_high_side_turn_on.svg; f10_gate_current_event_high_side_turn_on.png","ready", ...
    "Both gate-current waveforms shown with the sign convention fixed by keeping current into the gate positive."};
valueRows(end+1, :) = {"gate_current_peak_high_side_turn_on", hsOn.peak_current * 1e3, "mA", "ALL0011", ...
    "Voltage across 220 ohm gate resistor divided by R", "medium", "Original gate resistor; high-side pulse."};
valueRows(end+1, :) = {"gate_charge_high_side_turn_on", hsOn.charge * 1e9, "nC", "ALL0011", ...
    "trapz over the detected positive current pulse", "medium", "Uses the raw time vector to avoid the rejected square-counting mistake."};
valueRows(end+1, :) = {"gate_current_peak_low_side_turn_off", abs(lsOff.peak_current) * 1e3, "mA", "ALL0011", ...
    "Voltage across 220 ohm gate resistor divided by R", "medium", "Original gate resistor; low-side discharge pulse."};
valueRows(end+1, :) = {"gate_charge_low_side_turn_off", lsOff.charge * 1e9, "nC", "ALL0011", ...
    "trapz over the detected negative current pulse", "medium", "Magnitude of the charge removed from the low-side gate."};

A = datasets.ALL0012;
lsOn = pe2_extract_pulse_charge(A.time, A.ch2, originalGateResistance, "positive");
hsOff = pe2_extract_pulse_charge(A.time, A.ch1, originalGateResistance, "negative");
fig = figure("Color", "w", "Position", [100 100 960 430]);
plot(A.time * 1e9, hsOff.current * 1e3, "b");
hold on;
plot(A.time * 1e9, lsOn.current * 1e3, "r");
xline(A.time(hsOff.left_idx) * 1e9, "--b");
xline(A.time(hsOff.right_idx) * 1e9, "--b");
xline(A.time(lsOn.left_idx) * 1e9, "--r");
xline(A.time(lsOn.right_idx) * 1e9, "--r");
grid on;
xlabel("Time [ns]");
ylabel("Current [mA]");
title("Gate currents during the event labeled as high-side turn-off");
legend("High-side gate current", "Low-side gate current", "Location", "best");
pe2_save_figure(fig, "f11_gate_current_event_high_side_turn_off", pngDir, svgDir);
figRows(end+1, :) = {"F11","Chapter 7.2","ALL0012", ...
    "run_all_figures.m","f11_gate_current_event_high_side_turn_off.svg; f11_gate_current_event_high_side_turn_off.png","ready", ...
    "Second complementary switching event with both gate-current pulses extracted separately."};
valueRows(end+1, :) = {"gate_current_peak_high_side_turn_off", abs(hsOff.peak_current) * 1e3, "mA", "ALL0012", ...
    "Voltage across 220 ohm gate resistor divided by R", "medium", "Original gate resistor; high-side discharge pulse."};
valueRows(end+1, :) = {"gate_charge_high_side_turn_off", hsOff.charge * 1e9, "nC", "ALL0012", ...
    "trapz over the detected negative current pulse", "medium", "Magnitude of the charge removed from the high-side gate."};
valueRows(end+1, :) = {"gate_current_peak_low_side_turn_on", lsOn.peak_current * 1e3, "mA", "ALL0012", ...
    "Voltage across 220 ohm gate resistor divided by R", "medium", "Original gate resistor; low-side charge pulse."};
valueRows(end+1, :) = {"gate_charge_low_side_turn_on", lsOn.charge * 1e9, "nC", "ALL0012", ...
    "trapz over the detected positive current pulse", "medium", "Magnitude of the charge delivered into the low-side gate."};

%% F12-F17: output voltage plots
outputSets = {
    "F12", "ALL0014", "f12_output_no_load_1khz", "Output voltage without load at 1 kHz", "no_load_1khz";
    "F13", "ALL0016", "f13_output_10hz", "Output voltage at 10 Hz", "10_hz";
    "F14", "ALL0017", "f14_output_100hz", "Output voltage at 100 Hz", "100_hz";
    "F15", "ALL0015", "f15_output_1khz", "Output voltage at 1 kHz", "1_khz";
    "F16", "ALL0018", "f16_output_10khz", "Output voltage at 10 kHz", "10_khz";
    "F17", "ALL0019", "f17_output_100khz", "Output voltage at 100 kHz", "100_khz";
    };

for r = 1:size(outputSets, 1)
    figId = outputSets{r, 1};
    folderId = outputSets{r, 2};
    baseName = outputSets{r, 3};
    figTitle = outputSets{r, 4};
    tag = outputSets{r, 5};
    A = datasets.(folderId);

    fig = figure("Color", "w", "Position", [100 100 920 420]);
    yyaxis left
    plot(A.time * 1e3, A.ch1, "b");
    ylabel("Output voltage [V]");
    yyaxis right
    plot(A.time * 1e3, A.ch2, "Color", [0.85 0.33 0.1]);
    ylabel("Control or auxiliary trace [V]");
    grid on;
    xlabel("Time [ms]");
    title(figTitle);
    legend("Output voltage (CH1)", "Reference trace (CH2)", "Location", "best");
    pe2_save_figure(fig, baseName, pngDir, svgDir);

    figRows(end+1, :) = {figId,"Chapter 6.2 / Chapter 7.3",folderId, ...
        "run_all_figures.m",baseName + ".svg; " + baseName + ".png","ready", ...
        "MATLAB plot replacing the oscilloscope screenshot for this frequency point."};
    valueRows(end+1, :) = {"output_voltage_min_" + tag, min(A.ch1), "V", folderId, ...
        "Direct min of CH1 raw waveform", "high", "Output-voltage minimum for this operating point."};
    valueRows(end+1, :) = {"output_voltage_max_" + tag, max(A.ch1), "V", folderId, ...
        "Direct max of CH1 raw waveform", "high", "Output-voltage maximum for this operating point."};
end

%% F18: bootstrap capacitor comparison / UVLO
fig = figure("Color", "w", "Position", [100 100 1200 420]);
tiledlayout(1, 3, "Padding", "compact", "TileSpacing", "compact");
uvloData = {
    "ALL0020", "10 nF case (appendix note: 350 Hz)";
    "ALL0021", "110 nF case (appendix note: 65 Hz)";
    "ALL0022", "200 nF case (appendix note: 37 Hz)";
    };
for r = 1:size(uvloData, 1)
    nexttile;
    A = datasets.(uvloData{r, 1});
    yyaxis left
    plot(A.time * 1e3, A.ch1, "b");
    ylabel("Load voltage [V]");
    yyaxis right
    plot(A.time * 1e3, A.ch2, "Color", [0.85 0.33 0.1]);
    ylabel("Bootstrap voltage [V]");
    xlabel("Time [ms]");
    grid on;
    title(uvloData{r, 2});
end
sgtitle("Bootstrap-capacitor comparison close to the UVLO limit");
pe2_save_figure(fig, "f18_bootstrap_uvlo_comparison", pngDir, svgDir);
figRows(end+1, :) = {"F18","Chapter 6.3.1 / Chapter 7.5","ALL0020 + ALL0021 + ALL0022", ...
    "run_all_figures.m","f18_bootstrap_uvlo_comparison.svg; f18_bootstrap_uvlo_comparison.png","ready", ...
    "Combined comparison of the three capacitor cases using the saved scope traces."};
valueRows(end+1, :) = {"minimum_frequency_10nf", 350, "Hz", "ALL0020 + appendix notes", ...
    "Saved appendix note cross-checked with UVLO capture", "medium", "The raw window does not show a full period clearly enough to re-measure the frequency directly."};
valueRows(end+1, :) = {"minimum_frequency_110nf", 65, "Hz", "ALL0021 + appendix notes", ...
    "Saved appendix note cross-checked with UVLO capture", "medium", "Frequency taken from the saved measurement note."};
valueRows(end+1, :) = {"minimum_frequency_200nf", 37, "Hz", "ALL0022 + appendix notes", ...
    "Saved appendix note cross-checked with UVLO capture", "medium", "Frequency taken from the saved measurement note."};

%% F19: low-side gate-resistor comparison
AorigOff = datasets.ALL0008;
AorigOn = datasets.ALL0009;
AnewOff = datasets.ALL0029;
AnewOn = datasets.ALL0030;

fig = figure("Color", "w", "Position", [100 100 1100 460]);
tiledlayout(1, 2, "Padding", "compact", "TileSpacing", "compact");

nexttile;
plot(AorigOff.time * 1e9, AorigOff.ch2, "b");
hold on;
plot(AnewOff.time * 1e9, AnewOff.ch2, "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title("Low-side gate turn-off: 220 \Omega vs 10 \Omega");
legend("Original resistor", "10 \Omega data", "Location", "best");

nexttile;
plot(AorigOn.time * 1e9, AorigOn.ch2, "b");
hold on;
plot(AnewOn.time * 1e9, AnewOn.ch2, "r");
grid on;
xlabel("Time [ns]");
ylabel("Voltage [V]");
title("Low-side gate turn-on: 220 \Omega vs 10 \Omega");
legend("Original resistor", "10 \Omega data", "Location", "best");

sgtitle("Low-side gate-waveform comparison for the gate-resistor change");
pe2_save_figure(fig, "f19_low_side_gate_resistor_comparison", pngDir, svgDir);
figRows(end+1, :) = {"F19","Chapter 6.3.2 / Chapter 7.1","ALL0008 + ALL0009 + ALL0029 + ALL0030", ...
    "run_all_figures.m","f19_low_side_gate_resistor_comparison.svg; f19_low_side_gate_resistor_comparison.png","ready_with_note", ...
    "Comparison focused on the low-side waveform because the saved 10 ohm high-side trace is ambiguous and should not be over-interpreted."};

%% F20: output-voltage comparison for the gate-resistor change
Aorig = datasets.ALL0015;
Anew = datasets.ALL0023;
fig = figure("Color", "w", "Position", [100 100 900 420]);
plot(Aorig.time * 1e6, Aorig.ch1, "b");
hold on;
plot(Anew.time * 1e6, Anew.ch1, "r");
grid on;
xlabel("Time [\mus]");
ylabel("Output voltage [V]");
title("1 kHz load-voltage comparison: original resistor vs 10 \Omega");
legend("Original resistor set", "10 \Omega gate resistor", "Location", "best");
pe2_save_figure(fig, "f20_output_comparison_gate_resistor", pngDir, svgDir);
figRows(end+1, :) = {"F20","Chapter 6.3.2","ALL0015 + ALL0023", ...
    "run_all_figures.m","f20_output_comparison_gate_resistor.svg; f20_output_comparison_gate_resistor.png","ready", ...
    "Direct output-voltage comparison for the gate-resistor optimization."};

%% write CSV outputs
figureManifest = cell2table(figRows, "VariableNames", ...
    {'figure_id','intended_report_location','raw_data_source','matlab_script_used','generated_file_names','status','notes'});
writetable(figureManifest, fullfile(packageRoot, "figure_manifest.csv"));

extractedValues = cell2table(valueRows, "VariableNames", ...
    {'quantity','value','unit','dataset_used','extraction_method','confidence','notes'});
writetable(extractedValues, fullfile(packageRoot, "extracted_values.csv"));

disp("Finished generating MATLAB figures and extracted-value table.");
