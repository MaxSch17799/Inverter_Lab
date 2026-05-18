# Inverter Lab MATLAB Package

This folder is a colleague-friendly MATLAB package for the Uppsala University Power Electronics II inverter lab data.

It contains:
- the core analysis scripts
- the raw measurement folders needed by the scripts
- user-friendly wrappers with live plot controls
- local output folders for regenerated figures

The package is designed so that someone can open this folder, run one launcher script, and start exploring the data without needing to understand the original report-recovery workflow first.

## Start Here

Open and run:
- `start_here_user_friendly.m`

This opens a simple menu with the main actions:
- rebuild all report figures
- open one raw CSV waveform
- open one full `ALLxxxx` dataset folder
- analyse rise/fall time
- analyse dead time
- analyse current / charge pulses
- reconstruct the bootstrap waveform
- export the current figure

## Folder Layout

- `assets/`
  - package-local assets used by the plots
- `core/`
  - the main analysis functions and the batch figure-generation script
- `lib/`
  - shared helper functions used by the user-friendly tools
- `measurements/`
  - the copied oscilloscope measurement folders `ALL0000` to `ALL0033`
- `user_friendly/`
  - interactive wrappers that open editable plot windows
- `generated_figures_png/`
  - PNG output from `run_all_figures.m`
- `generated_figures_svg/`
  - SVG output from `run_all_figures.m`

## What the User-Friendly Windows Can Do

Most of the `*_user_friendly.m` tools open the same live editing window. In that window you can:
- change the figure title
- change the X-axis limits
- change the Y-axis limits
- switch Auto X and Auto Y on or off
- change line width
- turn the grid on or off
- turn the legend on or off
- turn annotation lines on or off
- turn markers on or off
- turn each trace on or off separately
- reset the view to the default settings
- export the current plot as `PNG`, `SVG`, or `FIG`

This is intended to make it easy to refine a chart visually before using it elsewhere.

## Quick Usage Examples

### Rebuild all report graphs

Run:
- `start_here_user_friendly.m`
- choose `Run all report figures`

or run directly:
- `user_friendly/run_all_figures_user_friendly.m`

Outputs go to:
- `generated_figures_png/`
- `generated_figures_svg/`

It also writes:
- `figure_manifest.csv`
- `extracted_values.csv`

### Inspect a single CSV quickly

Run:
- `user_friendly/pe2_importwaveform_user_friendly.m`

Then pick one `*.CSV` file. This is the easiest way to just see one waveform and zoom around manually.

### Explore one full `ALLxxxx` folder

Run:
- `user_friendly/pe2_load_dataset_user_friendly.m`

Then pick one dataset such as `ALL0008` or `ALL0015`. The tool overlays the available channels and gives a quick summary of the folder.

### Re-check the dead time

Run:
- `user_friendly/pe2_find_deadtime_metrics_user_friendly.m`

Then choose:
- `ALL0002` for the transition where LO rises
- `ALL0003` for the transition where LO falls

The tool marks the two timing points used in the dead-time calculation.

### Re-check the bootstrap waveform

Run:
- `user_friendly/pe2_reconstruct_bootstrap_user_friendly.m`

Defaults:
- DC dataset: `ALL0004`
- AC dataset: `ALL0005`
- capacitance: `10e-9`

This shows the reconstructed full waveform and reports:
- maximum voltage
- minimum voltage
- turn-on `Delta V`
- turn-on `Delta Q`
- leakage-current estimate

## Script Guide

### Root launcher

`start_here_user_friendly.m`
- What it does:
  - opens a simple menu for the main package actions
- How it works:
  - adds the package paths and forwards to the selected user-friendly script
- When to use it:
  - use this if you are new to the package

### Core scripts

`core/run_all_figures.m`
- What it does:
  - rebuilds the main report figures from the raw oscilloscope data
- How it works:
  - loads the required `ALLxxxx` folders, extracts metrics, creates figures, and writes summary CSV files
- Main outputs:
  - `generated_figures_png/`
  - `generated_figures_svg/`
  - `figure_manifest.csv`
  - `extracted_values.csv`

`core/pe2_importwaveform.m`
- What it does:
  - imports one GWINSTEK oscilloscope CSV waveform
- How it works:
  - reads the metadata header, rescales the stored sample values, and reconstructs the time vector

`core/pe2_load_dataset.m`
- What it does:
  - loads all channel CSV files from one `ALLxxxx` folder
- How it works:
  - calls `pe2_importwaveform.m` for each `CH*.CSV` file and stores the result in a struct

`core/pe2_find_transition_metrics.m`
- What it does:
  - extracts 10% / 50% / 90% timing information for a rise or fall transition
- How it works:
  - smooths the waveform lightly, estimates high and low levels, then finds the crossing points

`core/pe2_find_deadtime_metrics.m`
- What it does:
  - extracts dead time between complementary LO and HO waveforms
- How it works:
  - finds the end of the first transition and the start of the second transition using threshold crossings

`core/pe2_extract_pulse_charge.m`
- What it does:
  - converts resistor voltage to current and integrates one pulse to get charge
- How it works:
  - subtracts a baseline, divides by a resistance value, finds the pulse window, and integrates it

`core/pe2_reconstruct_bootstrap.m`
- What it does:
  - reconstructs the full bootstrap-capacitor waveform from DC-coupled and AC-coupled captures
- How it works:
  - shifts the AC trace onto the DC reference, detects the turn-on event, and estimates the linear on-time slope

`core/pe2_save_figure.m`
- What it does:
  - exports one figure to PNG and SVG
- How it works:
  - writes a PNG copy and a vector SVG copy to the chosen output folders

### Shared helper scripts

`lib/pe2_package_paths.m`
- Returns the main package paths.

`lib/pe2_package_setup.m`
- Adds the package folders to the MATLAB path and creates the output folders if needed.

`lib/pe2_dataset_catalog.m`
- Provides readable labels for the `ALLxxxx` folders.

`lib/pe2_pick_dataset.m`
- Opens a simple list dialog to choose a dataset.

`lib/pe2_open_user_plot_window.m`
- Builds the live-editing plot window used by most of the friendly wrappers.

### User-friendly versions

`user_friendly/run_all_figures_user_friendly.m`
- Friendly version of:
  - `core/run_all_figures.m`
- What it does:
  - asks for confirmation, rebuilds the figure set, and shows where the outputs landed

`user_friendly/pe2_importwaveform_user_friendly.m`
- Friendly version of:
  - `core/pe2_importwaveform.m`
- What it does:
  - lets you choose one CSV file and then inspect it in the live editor

`user_friendly/pe2_load_dataset_user_friendly.m`
- Friendly version of:
  - `core/pe2_load_dataset.m`
- What it does:
  - lets you choose one `ALLxxxx` folder and inspect its channels together

`user_friendly/pe2_find_transition_metrics_user_friendly.m`
- Friendly version of:
  - `core/pe2_find_transition_metrics.m`
- What it does:
  - lets you choose a dataset, a channel, and rise/fall mode, then shows the 10% and 90% points

`user_friendly/pe2_find_deadtime_metrics_user_friendly.m`
- Friendly version of:
  - `core/pe2_find_deadtime_metrics.m`
- What it does:
  - shows the LO/HO dead-time measurement with editable limits and visibility controls

`user_friendly/pe2_extract_pulse_charge_user_friendly.m`
- Friendly version of:
  - `core/pe2_extract_pulse_charge.m`
- What it does:
  - lets you enter the resistance, choose pulse polarity, and inspect the integrated current pulse

`user_friendly/pe2_reconstruct_bootstrap_user_friendly.m`
- Friendly version of:
  - `core/pe2_reconstruct_bootstrap.m`
- What it does:
  - opens the reconstructed bootstrap plot with live controls and reported values

`user_friendly/pe2_save_figure_user_friendly.m`
- Friendly version of:
  - `core/pe2_save_figure.m`
- What it does:
  - exports the current active figure to `PNG`, `SVG`, and `FIG`

## Best Datasets to Start With

If someone wants to explore the important measurements first, use these:

- `ALL0000`
  - LO/HO overview
- `ALL0002`
  - dead time where LO rises
- `ALL0003`
  - dead time where LO falls
- `ALL0004` and `ALL0005`
  - bootstrap reconstruction pair
- `ALL0008` and `ALL0009`
  - original gate-source zooms
- `ALL0011` and `ALL0012`
  - gate-current and gate-charge analysis
- `ALL0015` to `ALL0019`
  - output-voltage sweep
- `ALL0020` to `ALL0022`
  - bootstrap / UVLO comparison

## Important Notes

- The package is self-contained for the figure workflow because the measurement folders and circuit image were copied into this folder.
- The 10 ohm high-side gate-voltage comparison is still ambiguous in the original saved data, so those plots should be treated conservatively.
- The shunt-amplifier data in `ALL0031` to `ALL0033` are useful qualitatively, but absolute current values should not be trusted unless the amplifier gain is known.
- The package is for exploration and figure generation. It does not automatically edit the Word report.

## Recommended Colleague Workflow

1. Run `start_here_user_friendly.m`.
2. Use `Open one ALLxxxx dataset folder` to get familiar with the measurements.
3. Use the dedicated friendly tools for dead time, transition time, bootstrap, and charge.
4. Use `Run all report figures` when you want the full cleaned figure set.
5. Use `Export the current figure` after fine-tuning a plot in one of the live editor windows.
