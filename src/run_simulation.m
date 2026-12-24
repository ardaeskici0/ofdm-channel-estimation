function result = run_simulation(params, spacing)
% RUN_SIMULATION  Average BER and MSE over many channels for one pilot spacing.
%
% All methods see the same data, channel and noise. RESULT.ber and RESULT.mse
% have one row per SNR value and one column per method.

n_snr = numel(params.snr_dB);
n_methods = numel(params.methods);
ber = zeros(n_snr, n_methods);
mse = zeros(n_snr, n_methods);

for s = 1:n_snr
    fprintf('  SNR %2d dB\n', params.snr_dB(s));

    for c = 1:params.n_channels
        link = simulate_link(params, spacing, params.snr_dB(s));

        for m = 1:n_methods
            H = estimate_channel(params.methods{m}, link.H_ls, link.pilot_idx, params);
            eq_grid = link.rx_grid ./ H;             % zero-forcing equalizer
            rx_bits = qam16_demodulate(eq_grid(link.data_idx, :));

            ber(s, m) = ber(s, m) + mean(link.tx_bits(:) ~= rx_bits(:));
            sq_error = abs(H - repmat(link.H_true, 1, params.n_symbols)).^2;
            mse(s, m) = mse(s, m) + mean(sq_error(:));
        end
    end
end

result.spacing = spacing;
result.ber = ber / params.n_channels;
result.mse = mse / params.n_channels;
end
