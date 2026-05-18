function metrics = pe2_find_deadtime_metrics(time, v_lo, v_ho, transition)
%PE2_FIND_DEADTIME_METRICS Measure dead-time from complementary LO/HO traces.

vlo = movmean(v_lo(:), 5);
vho = movmean(v_ho(:), 5);
t = time(:);
n = numel(t);
edgeWindow = max(25, round(0.06 * n));

loStart = mean(vlo(1:edgeWindow));
loEnd = mean(vlo(end-edgeWindow+1:end));
hoStart = mean(vho(1:edgeWindow));
hoEnd = mean(vho(end-edgeWindow+1:end));

loLow = min(loStart, loEnd);
loHigh = max(loStart, loEnd);
hoLow = min(hoStart, hoEnd);
hoHigh = max(hoStart, hoEnd);

lo01 = loLow + 0.01 * (loHigh - loLow);
ho01 = hoLow + 0.01 * (hoHigh - hoLow);
ho99 = hoLow + 0.99 * (hoHigh - hoLow);

metrics = struct();
metrics.transition = transition;

switch lower(transition)
    case "lo_rise"
        idx_ho_end = find(vho <= ho99, 1, "first");
        idx_lo_start = find(vlo >= lo01, 1, "first");
        metrics.first_transition_idx = idx_ho_end;
        metrics.second_transition_idx = idx_lo_start;
        metrics.first_transition_time = t(idx_ho_end);
        metrics.second_transition_time = t(idx_lo_start);
        metrics.deadtime = t(idx_lo_start) - t(idx_ho_end);
    case "lo_fall"
        idx_lo_end = find(vlo <= lo01, 1, "first");
        idx_ho_start = find(vho >= ho01, 1, "first");
        metrics.first_transition_idx = idx_lo_end;
        metrics.second_transition_idx = idx_ho_start;
        metrics.first_transition_time = t(idx_lo_end);
        metrics.second_transition_time = t(idx_ho_start);
        metrics.deadtime = t(idx_ho_start) - t(idx_lo_end);
    otherwise
        error("Unknown transition kind: %s", transition);
end
end
