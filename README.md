# Digital Signal Processing | Image Processing Labs

| Lab | Report | Environment used for the results |
| --- | --- | --- |
| 1 | [Image as a 2D Signal](lab1/) | MATLAB R2025b |
| 2 | [2-D Convolution and FIR Filters](lab2/) | MATLAB R2025b |
| 3 | [Frequency-Domain Filtering](lab3/) | MATLAB R2025b |
| 4 | [Noise and Filtering](lab4/) | MATLAB R2025b |
| 5 | [Edge Detection and Segmentation](lab5/) | MATLAB R2025b |
| 6 | [Integrated Image Processing](lab6/) | MATLAB R2025b |
| 7 | [Traditional vs. AI Gaussian Denoising](lab7/) | Python and PyTorch |
| 8 | [Hybrid Traditional + AI Pipeline](lab8/) | Python and PyTorch |
| 9 | [Tire Stud Detection without AI](lab9/) | MATLAB R2025b |
| 10 | [Low-Light Enhancement with SID](lab10/) | MATLAB R2025b |
| 11 | [Studded Tire Checkpoint](lab11/) | Python and PyTorch |

The reports include the processing steps, exported figures, measured results, and reproduction instructions. Lab 11 includes an executed Python notebook.

## Reproducing the results

For Labs 4–6, open MATLAB with Image Processing Toolbox, set the repository as the current folder, and run the following commands. The scripts write their outputs alongside the corresponding source files.

```matlab
addpath('lab4','lab5','lab6');
lab4;
lab5;
lab6;
```

The MATLAB versions of Labs 7–8 additionally require Deep Learning Toolbox. Lab 8 also requires the MATLAB SqueezeNet model support package. The committed figures and measurements for these two labs come from the CPU implementation in [reproduce.py](reproduce.py).

Install the Python dependencies with `python -m pip install -r requirements.txt`. Get [DnCNN's blind grayscale checkpoint](https://github.com/cszn/KAIR/releases/download/v1.0/dncnn_gray_blind.pth) and [Torchvision's pretrained SqueezeNet 1.1 weights](https://download.pytorch.org/models/squeezenet1_1-b8a52dc0.pth), keeping the original filenames in a local model directory. Supply the paths to MATLAB's bundled `peppers.png` and `cameraman.tif` samples.

```sh
python reproduce.py --peppers /path/to/peppers.png --cameraman /path/to/cameraman.tif --model-dir /path/to/models
```
