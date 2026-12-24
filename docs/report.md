# Channel Estimation of OFDM Systems in Band-limited AWGN Channels

*Revised version of the EE 451 course report, with a corrected simulation and updated results.*

## Abstract

Reliable detection in Orthogonal Frequency Division Multiplexing (OFDM) needs Channel State Information (CSI), but the pilots used to acquire it reduce spectral efficiency. This project implements comb-type pilot-aided channel estimation with Least Squares (LS) estimates and compares three interpolation methods: linear, cubic spline and DFT-based with time-domain truncation. The system uses 16-QAM over a Rayleigh multipath channel with noise, with pilot spacings of L = 4 and L = 8. Averaged over 500 channels, the DFT method gives the lowest bit error rate (BER) and mean squared error (MSE) from 15 dB up at both spacings. At L = 8, linear and spline interpolation reach an error floor, while the DFT method does not.

## 1. Introduction

OFDM is used in LTE, 5G NR and Wi-Fi because it is robust against multipath fading. Coherent detection still requires the channel's frequency response, so that the receiver can undo its phase shifts and attenuation.

Known reference symbols, called pilots, are inserted into the transmission for this purpose. More pilots give a better estimate but leave fewer subcarriers for data. This project studies that trade-off by comparing interpolation methods at two pilot densities.

## 2. System model

<img src="figures/system_model.png" alt="Block diagram of the simulation chain" width="280">

| Parameter | Value |
|---|---|
| Modulation | 16-QAM, Gray-coded, unit average power |
| FFT size | 128 subcarriers |
| Cyclic prefix | 32 samples |
| Pilot spacing L | 4 (25% overhead) and 8 (12.5% overhead) |
| Channel taps | delays of 0, 2 and 5 samples |
| Average tap powers | 0, -3 and -10 dB, normalized to a total of 1 |
| Taps kept by the DFT method | 16 |
| SNR | 0 to 30 dB in 5 dB steps |
| Averaging | 500 channels per SNR point, 20 OFDM symbols each |

Each channel tap is an independent complex Gaussian gain, constant over one block of 20 symbols. The SNR is defined relative to the received signal power of each block. All methods see the same data, channel and noise.

### 2.1 LS estimation at the pilots

Pilots sit on subcarriers 1, 1 + L, 1 + 2L and so on, and all have the value $X_p = (1 + j)/\sqrt{2}$. The LS estimate at each pilot is

$$H_{LS} = \frac{Y_p}{X_p}$$

### 2.2 Interpolation

**Linear** interpolation joins neighboring pilots with straight lines. It is simple, but it misses the curvature of the channel between pilots.

**Cubic spline** interpolation follows the curvature better. It is sensitive to noise and can overshoot, especially beyond the last pilot.

**DFT-based** interpolation takes the IFFT of the pilot estimates to get the impulse response, and then an FFT of length 128 to get all subcarriers. Because the channel is short, only the first 16 taps are kept. The rest contain only noise and are set to zero.

### 2.3 When is the pilot spacing too large?

Sampling the frequency response every L subcarriers makes the impulse response repeat every $N/L$ samples. There is no aliasing as long as the channel is no longer than that:

| L | Pilots | Longest channel without aliasing |
|---|---|---|
| 4 | 32 | 32 samples |
| 8 | 16 | 16 samples |

The channel here is 6 samples long, so neither spacing causes aliasing.

### 2.4 Equalization and metrics

The received symbols are divided by the channel estimate (zero forcing) and demodulated. BER is measured on the data subcarriers, and MSE on all subcarriers against the true channel.

## 3. Results

![BER against SNR](figures/ber_vs_snr.png)

![MSE against SNR](figures/mse_vs_snr.png)

BER at high SNR:

| Method | L = 4, 20 dB | L = 4, 30 dB | L = 8, 20 dB | L = 8, 30 dB |
|---|---|---|---|---|
| Linear | 1.6e-2 | 2.9e-3 | 3.3e-2 | 2.0e-2 |
| Spline | 2.0e-2 | 2.5e-3 | 3.2e-2 | 1.6e-2 |
| DFT | 1.4e-2 | 1.4e-3 | 1.9e-2 | 2.1e-3 |

The next two figures show one example channel at 20 dB. At L = 8 the spline estimate diverges after the last pilot.

![Channel estimates at L = 4](figures/channel_response_L4.png)

![Channel estimates at L = 8](figures/channel_response_L8.png)

## 4. Discussion

**The error floor comes from interpolation, not aliasing.** Running the estimators without noise leaves only the interpolation error (`analysis/noise_free_error.m`):

| L | Method | MSE up to the last pilot | MSE after the last pilot | MSE overall |
|---|---|---|---|---|
| 4 | Linear | 5.2e-4 | 1.2e-2 | 7.9e-4 |
| 4 | Spline | 1.7e-6 | 3.8e-3 | 9.1e-5 |
| 4 | DFT | 0 | 0 | 0 |
| 8 | Linear | 7.5e-3 | 1.5e-1 | 1.6e-2 |
| 8 | Spline | 9.5e-4 | 7.8e-1 | 4.4e-2 |
| 8 | DFT | 0 | 0 | 0 |

(DFT errors are at the level of numerical rounding.)

The overall values at L = 8 match the MSE floors of linear and spline interpolation in the simulation. A higher SNR cannot remove this error.

**The band edge matters.** At L = 8 the last pilot is on subcarrier 121, so the last seven subcarriers are extrapolated. They cause about 98% of the spline's noise-free error and about half of the linear method's. The DFT method avoids the problem because it treats the frequency response as periodic, which it is.

**Truncation helps only at L = 4.** With 32 pilots, keeping 16 of the 32 taps removes half of the noise. With 16 pilots there are only 16 taps, so nothing is cut. This is why the DFT method's MSE is about twice as high at L = 8. Keeping fewer taps would reduce the noise further, as long as the whole channel still fits.

**At low SNR, noise dominates.** At L = 8, linear interpolation has a slightly lower MSE than the DFT method up to 10 dB, because averaging neighboring pilots also smooths noise.

## 5. Conclusion

DFT-based interpolation with truncation is the best of the three methods from 15 dB up. At L = 8 it has no error floor, so the pilot overhead can be halved at a small cost in BER. Linear and spline interpolation need the denser spacing, mainly because of errors at the band edge and, for linear interpolation, between pilots.

Possible extensions are MMSE estimation, adaptive pilot spacing, and an extra pilot on the last subcarrier to avoid extrapolation.

## References

1. S. Coleri, M. Ergen, A. Puri, and A. Bahai, "Channel estimation techniques based on pilot arrangement in OFDM systems," *IEEE Transactions on Broadcasting*, vol. 48, no. 3, pp. 223-229, 2002.
2. M. K. Ozdemir and H. Arslan, "Channel estimation for wireless OFDM systems," *IEEE Communications Surveys & Tutorials*, vol. 9, no. 2, pp. 18-48, 2007.
3. J. G. Proakis, *Digital Communications*, 4th ed., McGraw-Hill, 2001.
4. M. H. Hsieh and C. H. Wei, "Channel estimation for OFDM systems based on comb-type pilot arrangement in frequency selective fading channels," *IEEE Transactions on Consumer Electronics*, vol. 44, no. 1, pp. 217-225, 1998.
5. O. Edfors, M. Sandell, J. J. van de Beek, S. K. Wilson, and P. O. Borjesson, "OFDM channel estimation by singular value decomposition," *IEEE Transactions on Communications*, vol. 46, no. 7, pp. 931-939, 1998.
