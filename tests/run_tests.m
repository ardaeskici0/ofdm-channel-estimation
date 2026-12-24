function run_tests()
% RUN_TESTS  Quick checks of the building blocks. Stops at the first failure.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'src'));

test_qam16();
test_ofdm();
test_channel();
test_interpolation();
fprintf('All tests passed.\n');
end

function test_qam16()
% All 16 symbols survive a round trip, have unit average power, and
% neighboring constellation points differ in exactly one bit.

bits = double(dec2bin(0:15, 4) - '0').';
symbols = qam16_modulate(bits(:));

assert(isequal(qam16_demodulate(symbols), bits(:)));
assert(abs(mean(abs(symbols).^2) - 1) < 1e-12);

min_distance = 2 / sqrt(10);
for i = 1:16
    for j = 1:16
        if abs(abs(symbols(i) - symbols(j)) - min_distance) < 1e-9
            assert(sum(bits(:, i) ~= bits(:, j)) == 1);
        end
    end
end
fprintf('test_qam16 passed\n');
end

function test_ofdm()
% Without noise, a multipath channel shorter than the cyclic prefix becomes
% one complex gain per subcarrier.

n_fft = 128;
n_cp = 32;
grid = randn(n_fft, 5) + 1j*randn(n_fft, 5);
h = [1; 0; 0.5j; 0; 0; -0.2];

signal = ofdm_modulate(grid, n_cp);
assert(max(max(abs(ofdm_demodulate(signal, n_fft, n_cp) - grid))) < 1e-12);

faded = conv(signal, h);
received = ofdm_demodulate(faded(1:numel(signal)), n_fft, n_cp);
expected = grid .* repmat(fft(h, n_fft), 1, 5);
assert(max(max(abs(received - expected))) < 1e-12);
fprintf('test_ofdm passed\n');
end

function test_channel()
% Average tap powers follow the power delay profile, and the added noise has
% the requested SNR.

delays = [0 2 5];
powers_dB = [0 -3 -10];
n = 20000;
total = zeros(6, 1);
for i = 1:n
    total = total + abs(rayleigh_channel(delays, powers_dB)).^2;
end
measured = total(delays + 1) / n;
expected = 10.^(powers_dB(:) / 10);
expected = expected / sum(expected);
assert(all(abs(measured - expected) < 0.05 * expected));

x = ones(1e5, 1);
noise = add_awgn(x, 10) - x;
assert(abs(mean(abs(noise).^2) - 0.1) < 0.005);
fprintf('test_channel passed\n');
end

function test_interpolation()
% Without noise, the DFT method recovers this channel exactly at both pilot
% spacings, so neither spacing causes aliasing. With 4 pilots for a 6-sample
% channel it must fail. All methods reproduce a flat channel.

params = default_params();
h = [1; 0; 0.5j; 0; 0; -0.2];
H_true = fft(h, params.n_fft);

for spacing = [4 8]
    idx = 1:spacing:params.n_fft;
    H = estimate_channel('DFT', H_true(idx), idx, params);
    assert(max(abs(H - H_true)) < 1e-12);

    flat = ones(numel(idx), 1);
    for m = 1:numel(params.methods)
        H = estimate_channel(params.methods{m}, flat, idx, params);
        assert(max(abs(H - 1)) < 1e-12);
    end
end

idx = 1:32:params.n_fft;
H = estimate_channel('DFT', H_true(idx), idx, params);
assert(max(abs(H - H_true)) > 0.1);
fprintf('test_interpolation passed\n');
end
