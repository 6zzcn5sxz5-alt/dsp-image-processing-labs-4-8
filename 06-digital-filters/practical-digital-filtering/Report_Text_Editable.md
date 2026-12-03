# Digital Filter Design and Evaluation


## 1. Aim and methods

Part A simulates 2 s of sensor measurements at 1000 Hz. The wanted signal contains 5 Hz and 12 Hz sinusoidal components; unwanted content consists of 50 Hz and 137 Hz sinusoids plus random noise. A 61-tap FIR low-pass designed with `fir1(60,20/(Fs/2),'low')` is compared against a fourth-order Butterworth IIR designed with `butter(4,20/(Fs/2),'low')`. Both use `filtfilt` to reduce phase differences in an offline setting.

Part B loads the built-in `handel` audio signal at its original sample rate, adds a known 50 Hz sinusoid with amplitude 0.15, then compares second-order Butterworth band-stop designs at 49-51 Hz and 45-55 Hz, both applied with `filtfilt`.

## 2. Sensor evidence and findings

Insert MATLAB figures `01_sensor_time.png`, `02_sensor_responses.png`, `03_sensor_spectra.png`, and `04_sensor_rmse.png`.

| Metric | Noisy input | FIR output | IIR output |
| --- | ---: | ---: | ---: |
| Approximate RMSE, independent cross-check | 0.3799 | 0.1015 | 0.0555 |
| Approximate amplitude at 5 Hz | 1.008 | 0.940 | 1.007 |
| Approximate amplitude at 12 Hz | 0.356 | 0.238 | 0.349 |
| Approximate amplitude at 50 Hz | 0.352 | 0.0025 | 0.0033 |
| Approximate amplitude at 137 Hz | 0.206 | 0.0009 | 0.0012 |

These values come from an independent SciPy check, not MATLAB. MATLAB uses its own random-number implementation and may produce slightly different numbers; the conclusions should be confirmed by running the script. The Butterworth IIR preserves the 12 Hz component more accurately and has lower error against the clean reference. Both designs suppress 50 and 137 Hz interference. The 61-tap FIR provides strong attenuation at 50 Hz but has a broad transition region that attenuates 12 Hz.

The FIR uses 61 numerator coefficients and no feedback. The 4th-order IIR uses five numerator and five denominator coefficients with feedback. The `freqz` plots show single-pass responses; `filtfilt` applies the filter in both time directions and approximately squares its magnitude response. Endpoint artifacts may remain because finite records require boundary handling. I would prefer the IIR for low-computation sensor monitoring and the FIR when predictable linear phase of a *causal, single-pass* FIR and guaranteed finite-impulse-response stability are more important.

RMSE measures overall sample-by-sample error to the known clean reference. It cannot distinguish whether the error is broadband noise, residual 50 Hz interference, or loss of wanted 12 Hz content. It also does not directly describe subjective quality or streaming latency. Frequency responses and spectra provide complementary evidence.

## 3. Audio evidence and findings

Insert MATLAB figures `05_audio_waveforms.png`, `06_audio_spectra.png`, `07_audio_notch_responses.png`.

Measurement method: subtract the output of the *clean reference passed through the same notch* from the output of the hum-added input. A sinusoidal least-squares fit at 50 Hz, with cosine and DC components, estimates the injected hum in a central section of the recording. Attenuation is `20*log10(A_after/A_before)` dB. This method separates artificial hum from original musical energy near 50 Hz. The audio spectral plot uses a Hann window to reduce leakage.

MATLAB narrow 49-51 Hz measured 50 Hz residual amplitude: [fill actual value].  
MATLAB narrow notch measured attenuation: [fill] dB.  
MATLAB wide 45-55 Hz measured attenuation: [fill] dB.

The narrow notch targets a steady 50 Hz tone while protecting adjacent audio frequencies. The wider band covers greater frequency drift but attenuates potentially useful low-frequency audio around 48 and 52 Hz more strongly. Even though both reject the exact center frequency in theory, finite recordings and transients affect a measured result.

Listening comparison at identical playback gain: [Write what you actually heard after running the code. Did the hum become less noticeable? Did bass or transient quality change? Do not fill this in without listening.]

## 4. Report questions

**1. Why is a 20 Hz low-pass reasonable?** The known desired components are at 5 and 12 Hz, while unwanted components are at 50 and 137 Hz. Choosing 20 Hz separates these nominal bands. It assumes there is no important sensor information above roughly 20 Hz and that any passband droop close to 20 Hz is acceptable.

**2. Which filter is better?** The fourth-order Butterworth IIR better meets the accuracy requirement in Part A. Independent approximate RMSE values are 0.056 for IIR versus 0.101 for FIR, and the 12 Hz amplitude is approximately 0.349 versus 0.238. Both suppress 50 and 137 Hz strongly. These are two kinds of evidence: a reference-based error metric and frequency-domain amplitude retention.

**3. What changes for live low-latency filtering?** `filtfilt` is noncausal because the backward pass uses future data. Live operation would use a stable causal filter and retain state from block to block. A single-pass IIR can give low computational cost and latency but introduces phase distortion and requires stability/numerical checks. A causal symmetric FIR of order 60 has an approximately constant group delay of 30 samples (30 ms at 1 kHz), before any buffering latency.

**4. Why use a narrow band-stop? What about drift?** A constant mains hum is concentrated near 50 Hz, so a narrow notch removes it while preserving nearby bass. If frequency drifts, I would first measure its variation and then either widen the notch slightly or implement an adaptive frequency tracker/notch. A wider fixed notch risks suppressing real audio content.

**5. Limitation and improvement?** Both tests deliberately add known stationary interference, and processing is offline. They do not establish performance for nonstationary noise or live sensor timing. A practical improvement would be evaluation across many noise realizations, recorded field data, and measured latency, with adaptive control if the interfering frequency varies.



References: MathWorks documentation for `fir1`, `butter`, `freqz`, `filtfilt`, and the built-in MATLAB Example Data Sets (`handel.mat`).
