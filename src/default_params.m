function params = default_params()
% DEFAULT_PARAMS  All settings of the simulation in one place.

% OFDM
params.n_fft = 128;                      % subcarriers
params.n_cp = 32;                        % cyclic prefix length (samples)
params.n_symbols = 20;                   % OFDM symbols per channel realization

% Pilots
params.pilot_spacings = [4 8];           % L: one pilot every L subcarriers
params.pilot_value = (1 + 1j) / sqrt(2); % unit-energy pilot symbol

% Channel
params.tap_delays = [0 2 5];             % samples
params.tap_powers_dB = [0 -3 -10];       % average tap powers

% Estimation
params.methods = {'Linear', 'Spline', 'DFT'};
params.n_taps_kept = 16;                 % taps kept by the DFT method

% Monte Carlo
params.snr_dB = 0:5:30;
params.n_channels = 500;                 % channel realizations per SNR point
params.seed = 1;
end
