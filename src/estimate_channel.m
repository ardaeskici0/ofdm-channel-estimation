function H = estimate_channel(method, H_ls, pilot_idx, params)
% ESTIMATE_CHANNEL  Interpolate LS pilot estimates to all subcarriers.
%
% H_LS has one row per pilot and one column per OFDM symbol. METHOD is
% 'Linear', 'Spline' or 'DFT'.

all_idx = (1:params.n_fft).';

switch method
    case 'Linear'
        H = interp1(pilot_idx(:), H_ls, all_idx, 'linear', 'extrap');
    case 'Spline'
        H = interp1(pilot_idx(:), H_ls, all_idx, 'spline', 'extrap');
    case 'DFT'
        H = interpolate_dft(H_ls, params.n_fft, params.n_taps_kept);
    otherwise
        error('Unknown interpolation method: %s', method);
end
end

function H = interpolate_dft(H_ls, n_fft, n_taps_kept)
% The IFFT of the pilot estimates gives the channel impulse response. Only the
% first taps are kept, since the rest contain noise only, and the FFT back to
% N_FFT points gives the response on every subcarrier.
%
% Exact without noise if the channel is no longer than the number of taps kept
% and the number of pilots. Pilots must start at subcarrier 1.

h = ifft(H_ls);
n_keep = min(n_taps_kept, size(h, 1));
H = fft(h(1:n_keep, :), n_fft);          % fft pads the rest with zeros
end
