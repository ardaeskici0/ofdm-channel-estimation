function y = add_awgn(x, snr_dB)
% ADD_AWGN  Add complex white Gaussian noise at a given SNR.
%
% The SNR is relative to the measured power of X.

noise_power = mean(abs(x).^2) / 10^(snr_dB / 10);
noise = sqrt(noise_power / 2) * (randn(size(x)) + 1j*randn(size(x)));
y = x + noise;
end
