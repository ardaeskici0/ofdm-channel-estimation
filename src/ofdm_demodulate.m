function grid = ofdm_demodulate(signal, n_fft, n_cp)
% OFDM_DEMODULATE  Cyclic prefix removal and FFT. Inverse of OFDM_MODULATE.

x = reshape(signal, n_fft + n_cp, []);
grid = fft(x(n_cp+1:end, :));
end
