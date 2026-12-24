function signal = ofdm_modulate(grid, n_cp)
% OFDM_MODULATE  IFFT, cyclic prefix insertion and serialization.
%
% GRID has one OFDM symbol per column.

x = ifft(grid);
x = [x(end-n_cp+1:end, :); x];
signal = x(:);
end
