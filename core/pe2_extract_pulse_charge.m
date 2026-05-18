function metrics = pe2_extract_pulse_charge(time, voltage, resistance, polarity)
%PE2_EXTRACT_PULSE_CHARGE Convert resistor voltage to current and integrate one pulse.

t = time(:);
v = voltage(:);
n = numel(v);
edgeWindow = max(20, round(0.05 * n));
baseline = mean([v(1:edgeWindow); v(end-edgeWindow+1:end)]);
i = (v - baseline) ./ resistance;

if strcmpi(polarity, "positive")
    [peakCurrent, peakIdx] = max(i);
    threshold = max(0.05 * peakCurrent, 1e-4);
    leftIdx = peakIdx;
    while leftIdx > 1 && i(leftIdx) > threshold
        leftIdx = leftIdx - 1;
    end
    rightIdx = peakIdx;
    while rightIdx < n && i(rightIdx) > threshold
        rightIdx = rightIdx + 1;
    end
else
    [peakCurrent, peakIdx] = min(i);
    threshold = max(0.05 * abs(peakCurrent), 1e-4);
    leftIdx = peakIdx;
    while leftIdx > 1 && i(leftIdx) < -threshold
        leftIdx = leftIdx - 1;
    end
    rightIdx = peakIdx;
    while rightIdx < n && i(rightIdx) < -threshold
        rightIdx = rightIdx + 1;
    end
end

window = leftIdx:rightIdx;

metrics = struct();
metrics.current = i;
metrics.baseline = baseline;
metrics.peak_current = peakCurrent;
metrics.peak_idx = peakIdx;
metrics.left_idx = leftIdx;
metrics.right_idx = rightIdx;
metrics.charge = abs(trapz(t(window), i(window)));
end
