function h = rayleigh_channel(tap_delays, tap_powers_dB)
% RAYLEIGH_CHANNEL  Random impulse response of a multipath Rayleigh channel.
%
% Each tap is complex Gaussian. The power delay profile is normalized so that
% the average total power is 1.

power = 10.^(tap_powers_dB(:) / 10);
power = power / sum(power);

gains = (randn(size(power)) + 1j*randn(size(power))) / sqrt(2);

h = zeros(max(tap_delays) + 1, 1);
h(tap_delays + 1) = sqrt(power) .* gains;   % amplitude is the root of the power
end
