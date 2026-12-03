# Lab 2 — 2-D Convolution and FIR Filters

Run [lab2.m](lab2.m) in MATLAB R2025b with Image Processing Toolbox. Convolution with a centered unit impulse reproduces the 3 × 3 averaging kernel. Its nine nonzero coefficients each equal 1/9 and sum to one.

![Impulse response](impulse.png)

The 7 × 7 box suppresses more detail than the 3 × 3 box. The 7 × 7 Gaussian weights nearby samples more heavily and gives a smoother frequency response than a large rectangular box, whose abrupt edges create sidelobes. The Gaussian separates into horizontal and vertical 1-D passes, reducing the per-pixel work from roughly 49 to 14 coefficients. The measurements agreed within 4.44 × 10⁻¹⁶.

![Box and Gaussian low-pass filters](lowpass.png)

Subtracting the blurred image gives a signed detail layer, which is scaled for display. Adding it back with gain 1 increases local edge contrast. Sobel estimates first derivatives by direction, and the Laplacian highlights rapid curvature changes through a second derivative.

![Unsharp masking](sharpen.png)

![Sobel gradients and Laplacian response](derivatives.png)

With zero padding, conv2 and imfilter in convolution mode agreed within 3.33 × 10⁻¹⁶. A symmetric averaging kernel is unchanged by a flip. With the asymmetric kernel [1, 0, −1], the two modes reverse the sign and differed by 37.9 in Frobenius norm.

Replicate repeats boundary values, symmetric padding mirrors them, and circular padding draws from the far side. In the upper-left crop, circular padding introduces unrelated pixels into the average near the corner.

![Boundary handling comparison](boundaries.png)
