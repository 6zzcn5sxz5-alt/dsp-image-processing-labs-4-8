# Lab 6 — Integrated Image Processing

## Problem and input

The goal is to recover the outlines of pads, traces, and the central chip on a simulated circuit board under uneven illumination and impulse noise. [lab6.m](lab6.m) creates the [input image](input.png) from a horizontal brightness ramp and deliberately placed geometric features. The synthetic scene makes the location and shape of the intended features clear.

## Pipeline and results

1. Apply a 3 × 3 median filter to suppress isolated impulse noise before computing gradients.
2. Rescale intensities from [0.20, 0.72] to [0, 1] to make the pads and traces easier to distinguish.
3. Run Canny on the noisy input and on the preprocessed image with the same thresholds [0.10, 0.25]. The preprocessing reduced the detected edge pixels from 11,556 to 3,317. The resulting map makes the main features easier to see.
4. Transform the enhanced image with the 2-D FFT. Multiply by a centered circular low-pass mask with a cutoff of 0.14 cycles/pixel, then apply the inverse FFT to reconstruct the low-frequency image.

![Input, denoised image, enhanced image, before and after edge maps, and low-pass output](pipeline.png)

![Centered log-magnitude spectrum and the low-pass mask](spectrum.png)

The median step is a nonlinear spatial filter. Contrast stretching remaps intensity point by point, and Canny uses spatial derivatives to locate boundaries. The FFT branch filters by spatial frequency. The hard cutoff smooths small features and can introduce ringing at strong edges. A smoother frequency mask or illumination correction before thresholding would be useful extensions. The input is synthetic and the edge-pixel count measures how active the detector is, so a labeled inspection dataset would be needed to measure detection accuracy.

Run [lab6.m](lab6.m) in MATLAB with Image Processing Toolbox. The counts are in [metrics.csv](metrics.csv).
