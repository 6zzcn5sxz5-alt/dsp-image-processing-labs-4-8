# Lab 3 — Frequency-Domain Filtering with fft2

Run [lab3.m](lab3.m) in MATLAB R2025b with Image Processing Toolbox. The 2-D FFT expresses the peppers image as spatial frequencies. fftshift moves the zero-frequency coefficient to the center, and the log display makes smaller coefficients visible.

![Original image and centered log-magnitude spectrum](spectrum.png)

The ideal mask keeps frequencies up to a radius of 40 FFT bins. Its abrupt cutoff gives an oscillatory spatial response and ringing near edges. Here the un-clipped output reaches 1.0528. The Gaussian mask rolls off smoothly with σ = 20 bins and shows softer transitions.

![Ideal and Gaussian low-pass comparisons](lowpass.png)

Subtracting the Gaussian mask from one suppresses the DC component and retains finer changes. The resulting signed response is rescaled for display.

![Gaussian-complement high-pass filter](highpass.png)

A direct comparison uses the same 7 × 7 Gaussian spatial kernel for both implementations. With circular boundaries, direct convolution and FFT multiplication agreed within 5.55 × 10⁻¹⁶. The analytic Gaussian mask above uses its own cutoff parameters, so it need not match that spatial kernel. FFT filtering is useful for large kernels or when many filters share the same forward transform. Direct separable convolution is efficient for this small kernel.

![Matched spatial and frequency-domain results](convolution.png)
