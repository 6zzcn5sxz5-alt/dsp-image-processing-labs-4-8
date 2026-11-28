# Lab 1 — Image as a 2D Signal

Run [lab1.m](lab1.m) in MATLAB R2025b with Image Processing Toolbox. MATLAB's bundled peppers image is converted from RGB to a grayscale uint8 array of 384 × 512 pixels, with values from 8 to 255.

![Original RGB image and grayscale conversion](input.png)

Quantizing with steps of 4 and 16 reduces the occupied levels from 248 to 62 and 16. The 4-bit result shows visible steps across smooth gradients, especially in the wide foreground highlight. The shapes remain recognizable.

![8-, 6-, and 4-bit quantization](quantization.png)

Min-max normalization uses the actual range. Stretching the normalized interval [0.2, 0.8] maps it to [0, 1] and clips outlying intensities. The histogram spreads through the interior and accumulates pixels at both endpoints. Boundaries between midtone regions become easier to see, while shadow and highlight differences can disappear.

![Normalized and contrast-stretched images](stretch.png)

![Gray-level histograms before and after contrast stretching](histograms.png)

Gamma 0.6 brightens midtones and gamma 1.6 darkens them because the intensity map is a power law.

![Gamma correction](gamma.png)

Reducing the image to 39 × 52 changes the spatial sampling rate. Nearest-neighbor reduction does little to eliminate energy above the new Nyquist limit, so fine structures can fold into coarse patterns. Enlarging the image cannot recover these frequencies. The antialiased branch smooths finer details before decimation and reduces the false patterns.

![Downsampling and anti-aliasing comparison](sampling.png)
