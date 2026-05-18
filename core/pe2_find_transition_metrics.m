function metrics = pe2_find_transition_metrics(time, waveform, kind)
%PE2_FIND_TRANSITION_METRICS Extract 10-90% rise/fall metrics from one trace.

y = movmean(waveform(:), 5);
t = time(:);
n = numel(y);
edgeWindow = max(25, round(0.06 * n));

startLevel = mean(y(1:edgeWindow));
endLevel = mean(y(end-edgeWindow+1:end));
lowLevel = min(startLevel, endLevel);
highLevel = max(startLevel, endLevel);

v10 = lowLevel + 0.10 * (highLevel - lowLevel);
v50 = lowLevel + 0.50 * (highLevel - lowLevel);
v90 = lowLevel + 0.90 * (highLevel - lowLevel);

if strcmpi(kind, "rise")
    idx10 = find(y >= v10, 1, "first");
    idx50 = find(y >= v50, 1, "first");
    idx90 = find(y >= v90, 1, "first");
else
    idx90 = find(y <= v90, 1, "first");
    idx50 = find(y <= v50, 1, "first");
    idx10 = find(y <= v10, 1, "first");
end

metrics = struct();
metrics.kind = kind;
metrics.low_level = lowLevel;
metrics.high_level = highLevel;
metrics.min_voltage = min(waveform);
metrics.max_voltage = max(waveform);
metrics.idx10 = idx10;
metrics.idx50 = idx50;
metrics.idx90 = idx90;
metrics.t10 = t(idx10);
metrics.t50 = t(idx50);
metrics.t90 = t(idx90);
metrics.duration = abs(metrics.t90 - metrics.t10);
end
