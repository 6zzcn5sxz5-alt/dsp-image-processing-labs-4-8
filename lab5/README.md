# Lab 5 — Edge Detection and Segmentation

Run [lab5.m](lab5.m) in MATLAB with Image Processing Toolbox. Sobel and Prewitt estimate the horizontal and vertical intensity gradients. Canny smooths the image, thins gradient peaks, and uses hysteresis with thresholds of 0.05 and 0.20 to connect weak responses to strong ones. Laplacian of Gaussian detects zero crossings after smoothing.

![Sobel, Prewitt, Canny, and Laplacian of Gaussian edge maps](edges.png)

Canny produced thin, connected contours along several pepper boundaries. It also retained more edge pixels than Sobel or Prewitt at the chosen thresholds, so the number of edge pixels alone is an unreliable measure of contour thickness. LoG gave the densest map in this run, with 8,386 edge pixels. Abrupt intensity changes contribute high spatial frequencies, which is why smoothing affects how these detectors respond to noise and texture.

Otsu selects a global threshold by maximizing the separation between two histogram classes. The threshold was 0.3961 on the normalized intensity scale. About 27.45% of pixels were above it, forming 89 foreground regions under 8-connectivity. Each color in the label image identifies a component, and dark object parts can be split or missed by the global threshold.

![Original grayscale image, Otsu binary mask, and connected components](segmentation.png)

See the [measurements](metrics.csv).
