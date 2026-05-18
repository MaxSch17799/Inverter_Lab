function [time, waveform, meta] = pe2_importwaveform(fullFileName, preserve_horiz_pos)
%PE2_IMPORTWAVEFORM Import a CSV waveform from the GWINSTEK GDS-1022 scope.
% Adapted from the course helper importwaveform.m so the deliverables stay
% self-contained.

if ~exist(fullFileName, "file")
    error("File not found: %s", fullFileName);
end

A = importdata(fullFileName, ",", 16);
if isempty(strfind(A.textdata{8}, "s")) %#ok<STREMP>
    error("Unexpected waveform format in %s", fullFileName);
end

waveform = A.data;

colpos = strfind(A.textdata{12}, ",");
dt = str2double(A.textdata{12}((colpos(1) + 1):(colpos(2) - 1)));

colpos = strfind(A.textdata{10}, ",");
hor_pos = str2double(A.textdata{10}((colpos(1) + 1):(colpos(2) - 1)));

colpos = strfind(A.textdata{6}, ",");
y_scale = str2double(A.textdata{6}((colpos(1) + 1):(colpos(2) - 1)));

waveform = (waveform ./ 25) .* y_scale;
time = (0:length(waveform)-1)' .* dt;

if nargin > 1 && preserve_horiz_pos
    time = time - time(length(time) / 2) + hor_pos;
end

meta = struct();
meta.dt = dt;
meta.horizontal_position = hor_pos;
meta.vertical_scale = y_scale;
meta.source = strtrim(extractAfter(string(A.textdata{3}), ","));
end
