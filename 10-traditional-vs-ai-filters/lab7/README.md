# Lab 7 — Traditional vs. AI Gaussian Denoising

The grayscale cameraman image was corrupted with zero-mean Gaussian noise with σ = 0.04. Every filter received the same noisy input. The adaptive Wiener filter uses 5 × 5 local statistics and the known noise variance. The pretrained grayscale DnCNN estimates the noise residual, which is subtracted from the noisy image before clipping intensities to [0, 1].

![Clean input, noisy input, Wiener result, and DnCNN result](denoising.png)

![Detail comparison of the camera and tripod](detail.png)

The supplementary comparison applies 3 × 3 mean, median, and Gaussian filters to the same input. The Gaussian kernel uses σ = 0.7.

![Supplementary mean, median, and Gaussian filter results](spatial_filters.png)

| Method | MSE | PSNR (dB) | SSIM |
| --- | ---: | ---: | ---: |
| Noisy | 0.001552 | 28.09 | 0.6331 |
| Wiener | 0.000589 | 32.30 | 0.8947 |
| DnCNN | 0.000421 | 33.76 | 0.9241 |
| Mean | 0.002682 | 25.72 | 0.7882 |
| Median | 0.002163 | 26.65 | 0.7749 |
| Gaussian | 0.001443 | 28.41 | 0.8230 |

DnCNN achieved the highest PSNR and SSIM in this run. Compared with Wiener, it improved PSNR by 1.46 dB and SSIM by 0.0294. The local spatial filters increased SSIM, while the mean and median reduced PSNR because smoothing removed some of the clean image's detail. These measurements describe one input and one noise level.

The displayed outputs were generated with SciPy and the [KAIR blind-grayscale DnCNN checkpoint](https://github.com/cszn/KAIR/tree/master/model_zoo). See [metrics.csv](metrics.csv) and the [CPU reproduction instructions](../README.md#reproducing-the-results). [lab7.m](lab7.m) provides the MATLAB version using the MathWorks DnCNN model.
