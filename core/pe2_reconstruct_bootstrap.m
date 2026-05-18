function metrics = pe2_reconstruct_bootstrap(time, dcWave, acWave, capacitance)
%PE2_RECONSTRUCT_BOOTSTRAP Rebuild the full bootstrap waveform from DC and AC captures.

t = time(:);
vdc = dcWave(:);
vac = acWave(:);

offset = median(vdc - vac);
vrecon = vac + offset;
vsmooth = movmean(vrecon, 9);
dt = mean(diff(t));

dv = diff(vsmooth) ./ dt;
[~, idxOn] = min(dv);
[~, idxOff] = max(dv(max(idxOn + 100, 1):end));
idxOff = idxOff + max(idxOn + 100, 1) - 1;

preWindow = max(1, idxOn - 30):max(1, idxOn - 5);
postWindow = min(numel(vrecon), idxOn + 15):min(numel(vrecon), idxOn + 60);
vBefore = mean(vrecon(preWindow));
vAfter = mean(vrecon(postWindow));
deltaV = vBefore - vAfter;

fitStart = min(numel(vrecon), idxOn + 80);
fitStop = max(fitStart + 10, idxOff - 80);
p = polyfit(t(fitStart:fitStop), vrecon(fitStart:fitStop), 1);
leakSlope = p(1);
leakCurrent = abs(capacitance * leakSlope);

metrics = struct();
metrics.reconstructed = vrecon;
metrics.reference_dc = vdc;
metrics.offset = offset;
metrics.idx_on = idxOn;
metrics.idx_off = idxOff;
metrics.max_voltage = max(vrecon);
metrics.min_voltage = min(vrecon);
metrics.delta_v_turn_on = deltaV;
metrics.delta_q_turn_on = capacitance * deltaV;
metrics.leak_slope = leakSlope;
metrics.leak_current = leakCurrent;
metrics.v_before = vBefore;
metrics.v_after = vAfter;
metrics.fit_start = fitStart;
metrics.fit_stop = fitStop;
end
