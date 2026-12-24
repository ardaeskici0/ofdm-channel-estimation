# OFDM Channel Estimation

MATLAB simulation of pilot-aided channel estimation for an OFDM link over a Rayleigh multipath channel with noise. It compares three ways of interpolating Least Squares (LS) pilot estimates (linear, cubic spline and DFT-based) at two pilot spacings.

Group project for EE 451 Communication Systems II, İzmir Institute of Technology. See the [full report](docs/report.md) for the method and analysis.

![BER against SNR](docs/figures/ber_vs_snr.png)

## Results

Averages over 500 random channels, at 30 dB SNR:

| Method | BER, L = 4 | BER, L = 8 | MSE, L = 4 | MSE, L = 8 |
|---|---|---|---|---|
| Linear | 2.9e-3 | 2.0e-2 | 1.5e-3 | 1.6e-2 |
| Spline | 2.5e-3 | 1.6e-2 | 1.5e-3 | 4.5e-2 |
| DFT | **1.4e-3** | **2.1e-3** | **5.0e-4** | **9.4e-4** |

- DFT-based interpolation is the best method from 15 dB up at both pilot spacings.
- With one pilot every 8 subcarriers, linear and spline interpolation reach an error floor. The DFT method does not, so it can halve the pilot overhead (25% to 12.5%) at a small cost in BER.

All values are in [`results/results.csv`](results/results.csv).

## Running it

Works in MATLAB (R2016b or later) or GNU Octave. No toolboxes are needed.

```matlab
main                      % full simulation, figures and CSV
run tests/run_tests.m     % checks of the building blocks
run analysis/noise_free_error.m   % interpolation error without noise
```

Change the settings in [`src/default_params.m`](src/default_params.m).

## Structure

```
main.m            runs everything
src/              transmitter, channel, receiver, estimators, metrics
plotting/         figures
analysis/         interpolation error without noise
tests/            tests of the building blocks
results/          simulation output (CSV)
docs/             report and figures
```

The three estimators are in [`src/estimate_channel.m`](src/estimate_channel.m).
