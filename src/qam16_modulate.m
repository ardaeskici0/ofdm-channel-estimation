function symbols = qam16_modulate(bits)
% QAM16_MODULATE  Map bits to Gray-coded 16-QAM symbols with unit average power.
%
% The number of rows of BITS must be a multiple of 4. Each column is mapped
% separately, 4 bits per symbol: the first two set the real part and the last
% two set the imaginary part.

levels = [-3 -1 3 1];                    % Gray order: 00, 01, 10, 11
n_cols = size(bits, 2);
b = reshape(bits, 4, []);

re = levels(2*b(1, :) + b(2, :) + 1);
im = levels(2*b(3, :) + b(4, :) + 1);
symbols = reshape((re + 1j*im) / sqrt(10), [], n_cols);
end
