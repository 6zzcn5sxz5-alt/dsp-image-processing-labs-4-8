# Lab 8 — Hybrid Traditional + AI Pipeline

The experiment tests whether simple color segmentation helps a pretrained classifier recognize the peppers in MATLAB's `peppers.png` example. The original image is the baseline. The hybrid branch converts RGB to CIELAB, clusters the a* and b* channels with k-means (k = 2), keeps the cluster with the larger average a* value, and replaces the remaining pixels with black. The mask kept 44.44% of the image. Both branches resize their input to 227 × 227 and use the same ImageNet channel normalization and SqueezeNet 1.1 model.

![Original classification, k-means mask, isolated colors, and resized hybrid classification](hybrid.png)

| Input | Rank 1 | Rank 2 | Rank 3 |
| --- | --- | --- | --- |
| Original | bell pepper (48.55%) | cucumber (21.12%) | maraca (8.78%) |
| Color-masked | hip (23.53%) | ladybug (18.92%) | bell pepper (18.04%) |

The original image ranked bell pepper first. After segmentation it fell to third, with its score decreasing by 30.51 percentage points. Color clustering also removed green peppers and some useful contours. The black background changed the appearance of the scene. This test shows that a mask can harm classification when color alone does not capture the object's shape. A crop around a connected foreground component could reduce background while retaining more shape and context. Accuracy would require testing on a larger labeled set.

The results use [Torchvision's pretrained SqueezeNet 1.1](https://docs.pytorch.org/vision/main/models/generated/torchvision.models.squeezenet1_1.html). See the [predictions](predictions.csv) and [CPU reproduction instructions](../README.md#reproducing-the-results). [lab8.m](lab8.m) provides the equivalent MATLAB pipeline with the MATLAB SqueezeNet package.
