% NOISE_FREE_ERROR  Interpolation error alone, without any noise.
%
% Splits the MSE into subcarriers up to the last pilot (interpolation) and the
% ones after it (extrapolation). Any error left here causes an error floor,
% because raising the SNR cannot remove it.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'));

params = default_params();
rng(params.seed);
n_channels = 3000;

fprintf('%-3s %-8s %14s %14s %14s\n', 'L', 'Method', 'Up to last', 'After last', 'All');
for spacing = params.pilot_spacings
    pilot_idx = 1:spacing:params.n_fft;
    inside = 1:pilot_idx(end);
    after = pilot_idx(end)+1:params.n_fft;
    mse = zeros(numel(params.methods), 3);

    for c = 1:n_channels
        h = rayleigh_channel(params.tap_delays, params.tap_powers_dB);
        H_true = fft(h, params.n_fft);
        for m = 1:numel(params.methods)
            H = estimate_channel(params.methods{m}, H_true(pilot_idx), pilot_idx, params);
            sq_error = abs(H - H_true).^2;
            mse(m, :) = mse(m, :) + [mean(sq_error(inside)), ...
                mean(sq_error(after)), mean(sq_error)];
        end
    end

    for m = 1:numel(params.methods)
        fprintf('%-3d %-8s %14.1e %14.1e %14.1e\n', spacing, params.methods{m}, ...
            mse(m, :) / n_channels);
    end
end
