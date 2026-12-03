# 10 · Traditional and AI Filters

- [Lab 7 · Gaussian denoising with Wiener and DnCNN](lab7/)
- [Lab 8 · Hybrid segmentation and classification](lab8/)

## Reproducing the results

The MATLAB scripts require Image Processing Toolbox and Deep Learning Toolbox. Lab 8 also requires the MATLAB SqueezeNet model support package.

The committed results were generated with Python and PyTorch. From this folder, install the packages with `python -m pip install -r requirements.txt`. Download the [DnCNN blind grayscale checkpoint](https://github.com/cszn/KAIR/releases/download/v1.0/dncnn_gray_blind.pth) and [SqueezeNet 1.1 weights](https://download.pytorch.org/models/squeezenet1_1-b8a52dc0.pth) into one local directory. Keep their original filenames.

```sh
python reproduce.py --peppers /path/to/peppers.png --cameraman /path/to/cameraman.tif --model-dir /path/to/models
```

[Back to DSP-2026](../)
