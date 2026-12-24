function link = simulate_link(params, spacing, snr_dB)
% SIMULATE_LINK  Send one block of OFDM symbols through one random channel.
%
% Returns the transmitted data bits, the received grid, the true channel
% frequency response, the LS estimates at the pilots, and the pilot and data
% indices.

link.pilot_idx = 1:spacing:params.n_fft;   % comb-type pilots
link.data_idx = setdiff(1:params.n_fft, link.pilot_idx);

% Transmitter
link.tx_bits = randi([0 1], 4 * numel(link.data_idx), params.n_symbols);
tx_grid = zeros(params.n_fft, params.n_symbols);
tx_grid(link.data_idx, :) = qam16_modulate(link.tx_bits);
tx_grid(link.pilot_idx, :) = params.pilot_value;
tx_signal = ofdm_modulate(tx_grid, params.n_cp);

% Channel
h = rayleigh_channel(params.tap_delays, params.tap_powers_dB);
link.H_true = fft(h, params.n_fft);
faded = conv(tx_signal, h);
rx_signal = add_awgn(faded(1:numel(tx_signal)), snr_dB);

% Receiver front end and LS estimate at the pilots
link.rx_grid = ofdm_demodulate(rx_signal, params.n_fft, params.n_cp);
link.H_ls = link.rx_grid(link.pilot_idx, :) / params.pilot_value;
end
