function bits = qam16_demodulate(symbols)
% QAM16_DEMODULATE  Hard-decision inverse of QAM16_MODULATE.

n_cols = size(symbols, 2);
s = symbols(:).' * sqrt(10);

b = [axis_bits(real(s)); axis_bits(imag(s))];
bits = reshape(b, [], n_cols);
end

function b = axis_bits(x)
% Gray code: -3 -> 00, -1 -> 01, 1 -> 11, 3 -> 10
b = [x > 0; abs(x) < 2];
end
