function fig = plot_channel_response(params, spacing, snr_dB)
% PLOT_CHANNEL_RESPONSE  True and estimated channel for one random example.

rng(params.seed);                        % same channel for every spacing plotted
params.n_symbols = 1;
link = simulate_link(params, spacing, snr_dB);
colors = [0.00 0.45 0.70; 0.84 0.37 0.00; 0.00 0.62 0.45];   % one per method

fig = figure('Color', 'w');
plot(1:params.n_fft, abs(link.H_true), 'k', 'LineWidth', 4, ...
    'DisplayName', 'True channel');
hold on;
for m = 1:numel(params.methods)
    H = estimate_channel(params.methods{m}, link.H_ls, link.pilot_idx, params);
    plot(1:params.n_fft, abs(H), 'Color', colors(m, :), ...
        'LineWidth', 2, 'DisplayName', params.methods{m});
end
plot(link.pilot_idx, abs(link.H_ls), 'ko', 'MarkerFaceColor', [1 0.85 0.2], ...
    'MarkerSize', 5, 'DisplayName', 'LS at pilots');
grid on;
set(gca, 'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1);
xlim([1 params.n_fft]);
xlabel('Subcarrier index');
ylabel('|H(f)|');
title(sprintf('Channel estimates, L = %d, SNR = %d dB', spacing, snr_dB));
legend('Location', 'eastoutside');
end
