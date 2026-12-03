# Z-Transform and One-Sample Delay — MATLAB Exercise

This exercise connects discrete-time samples, a one-sample delay, and the Z-transform. It also shows how the coefficients in a simple FIR filter control the output.

## How to run

1. Open `ZTransform_Delay_Exercise.m` in MATLAB.
2. Click **Run** to execute the whole script.
3. Check the three figures and the output samples in the Command Window.
4. The script saves PNG plots automatically into the `images` folder. No Symbolic Math Toolbox is needed.

## Part 1 — Original signal and one-sample delay

The input is `x = [1 2 1]`, so its nonzero values start at `n = 0`. Adding a zero at the beginning moves the signal one sample to the right: `xDelayed = [0 1 2 1]`.

![Original signal and one-sample delayed signal](Part%201%20-%20Original%20and%20Delayed%20Signals.png)

**1. Identify the sample represented by each term in X(z).**

For `X(z) = 1 + 2z⁻¹ + z⁻²`:

- `1` represents `x[0] = 1`.
- `2z⁻¹` represents `x[1] = 2`.
- `z⁻²` represents `x[2] = 1`.

The power of `z⁻¹` tells us which sample index the value belongs to.

**2. Write the Z-transform of the delayed signal.**

The delayed sequence is `[0 1 2 1]`, starting at `n = 0`. Its Z-transform is:

`X_delayed(z) = z⁻¹ + 2z⁻² + z⁻³ = z⁻¹X(z)`.

**3. Explain why delaying the signal by one sample multiplies X(z) by z⁻¹.**

A one-sample delay moves every value from index `n` to index `n + 1`. In a Z-transform, moving to the next index adds one more factor of `z⁻¹` to that sample's term. Therefore the whole transform is multiplied by `z⁻¹`.

## Part 2 — A system with one-sample delay

The first system uses:

`y[n] = 0.5x[n] + 0.5x[n−1]`

`H(z) = 0.5 + 0.5z⁻¹`

![Input and output for equal weights](Part%202%20-%20Equal-Weight%20System.png)

**4. Calculate y[0], y[1], y[2], and y[3] by hand. Compare them with MATLAB.**

The input is zero before `n = 0` and after `n = 2`, so `x[−1] = 0` and `x[3] = 0`.

- `y[0] = 0.5(1) + 0.5(0) = 0.5`
- `y[1] = 0.5(2) + 0.5(1) = 1.5`
- `y[2] = 0.5(1) + 0.5(2) = 1.5`
- `y[3] = 0.5(0) + 0.5(1) = 0.5`

Thus `y = [0.5 1.5 1.5 0.5]`. These values agree with the output computed by `filter`.

**5. Explain how b = [0.5 0.5] represents the two terms in H(z).**

In MATLAB, `b(1) = 0.5` multiplies the current input `x[n]`. The second coefficient, `b(2) = 0.5`, multiplies the previous input `x[n−1]`. This is exactly the same as the two terms `0.5 + 0.5z⁻¹` in `H(z)`.

**6. Change the system to H(z) = 0.8 + 0.2z⁻¹. Update b, run the code again, and explain which input sample has more influence.**

I changed the coefficient line to `b = [0.8 0.2]`. The system now uses:

`y[n] = 0.8x[n] + 0.2x[n−1]`

The **current sample `x[n]` has more influence** because it has a larger weight (`0.8`) than the previous sample (`0.2`).

![Input and output for modified weights](Part%202%20-%20Modified%20System.png)

For the modified system, the output is `[0.8 1.8 1.2 0.2]`.

## Comparison of results

| n | x[n] | x[n−1] | y[n], 0.5 / 0.5 | y[n], 0.8 / 0.2 |
|---|---:|---:|---:|---:|
| 0 | 1 | 0 | 0.5 | 0.8 |
| 1 | 2 | 1 | 1.5 | 1.8 |
| 2 | 1 | 2 | 1.5 | 1.2 |
| 3 | 0 | 1 | 0.5 | 0.2 |

## Files

- `ZTransform_Delay_Exercise.m`: complete MATLAB script for both parts and the coefficient change.
- `Part%201%20-%20Original%20and%20Delayed%20Signals.png`: original and delayed signal plots.
- `Part%202%20-%20Equal-Weight%20System.png`: input and output with equal weights.
- `Part%202%20-%20Modified%20System.png`: input and output with modified weights.

The provided figures visualize the expected output samples. Run the MATLAB script to regenerate the plots from MATLAB before final submission.
