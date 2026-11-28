# Lab 4 — Noise and Filtering

Run [lab4.m](lab4.m) in MATLAB with Image Processing Toolbox. The script starts from a grayscale version of the MATLAB peppers image. It adds zero-mean Gaussian noise with variance 0.01 and salt-and-pepper noise with density 0.05 in separate trials. A fixed seed makes each trial repeatable.

![Original, Gaussian noise and salt-and-pepper noise](noise.png)

Each noisy input is filtered with a 3 × 3 mean, a 3 × 3 Gaussian kernel with σ = 0.7, and a 3 × 3 median. MSE averages the squared pixel differences from the clean input. SNR is 10 log₁₀ of the clean image's mean-square intensity divided by MSE.

![The same two inputs after mean, Gaussian and median filtering](filters.png)

| Noise | Method | MSE | SNR (dB) |
| --- | --- | ---: | ---: |
| Gaussian | Noisy | 0.009589 | 11.51 |
| Gaussian | Mean | 0.001271 | 20.29 |
| Gaussian | Gaussian | 0.001840 | 18.68 |
| Gaussian | Median | 0.001836 | 18.69 |
| Salt and pepper | Noisy | 0.015765 | 9.36 |
| Salt and pepper | Mean | 0.002111 | 18.09 |
| Salt and pepper | Gaussian | 0.003109 | 16.41 |
| Salt and pepper | Median | 0.000119 | 30.59 |

The mean filter achieved the lowest MSE for Gaussian noise in this test. The median was much more effective on salt-and-pepper noise because isolated black and white pixels rarely determine a neighborhood's middle value. Linear filters average across object boundaries, softening edges. An adaptive filter can smooth flat areas more strongly and reduce smoothing where local variance or gradients indicate detail. See the full-precision [metrics](metrics.csv).
