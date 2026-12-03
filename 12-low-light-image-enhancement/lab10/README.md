# Lab 10 — Low-Light Enhancement with a Pretrained SID Model

[Example_03.png](Example_03.png) is the dark image supplied in Moodle. [sid_demo.m](sid_demo.m) resizes it to 512 × 512, compares two input preparations, and runs both through the same unmodified MathWorks SID model.

The baseline multiplies intensity by 0.03 and adds Gaussian noise with variance 0.002 using seed 42. The change is to skip that synthetic degradation for the already-dark example. Both branches convert their RGB input to grayscale, repeat it into four channels, and call the pretrained model. The four repeated channels are a classroom approximation to packed Bayer RAW data. A true RAW capture would be closer to the model's training inputs.

![Supplied dark example, simulated low light, baseline enhancement and direct enhancement](comparison.png)

| Image | Mean grayscale intensity | Mean gradient magnitude |
| --- | ---: | ---: |
| Supplied example | 0.04593 | 0.11268 |
| Simulated low light | 0.01855 | 0.07621 |
| SID on simulated input | 0.08967 | 0.03313 |
| SID on supplied image | 0.20388 | 0.08166 |

Using the original dark example directly made the sign and vertical door boundaries visible in the [enhanced output](enhanced.png). The [baseline output](simulated_enhanced.png) was brighter than its input, but the added degradation overwhelmed fine detail. The direct output has a warm color cast and visible texture. The mean and gradient summarize brightness and edge contrast, and there is no matching long-exposure reference for judging fidelity. See [summary.csv](summary.csv).

## Run

Open MATLAB R2025b with Deep Learning Toolbox and Image Processing Toolbox. Set the current folder to this directory and run `sid_demo`. The first run downloads the [official MathWorks checkpoint archive](https://ssd.mathworks.com/supportfiles/vision/data/trainedLowLightCameraPipelineDlnetwork.zip) into the local `model/` folder. For an already extracted checkpoint, call `sid_demo(modelFile)` with its full path. Both branches were run on the local CPU.

Model background and its packed RAW convention are described in the [MathWorks SID example](https://www.mathworks.com/help/images/learning-to-see-in-the-dark.html).
