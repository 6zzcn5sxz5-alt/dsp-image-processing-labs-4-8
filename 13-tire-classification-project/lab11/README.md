# Lab 11 — Studded Tire Checkpoint

This study compares a classical HOG + blob-feature SVM and the supplied, unmodified YOLO11n-cls classifier on the course's tire images. It tests whether restoration improves prediction after simulated motion blur, low light or noise.

## Reproduce the notebook

The [executed notebook](analysis.ipynb) contains the code outputs and figures. Open it in Jupyter or [Google Colab](https://colab.research.google.com/github/6zzcn5sxz5-alt/dsp-image-processing-labs-4-8/blob/main/lab11/analysis.ipynb). Run from this directory so it can import [study.py](study.py). In Colab, clone the repository or upload this directory to your runtime and set its working directory to `lab11`. Install the packages from [requirements.txt](requirements.txt).

Place the Moodle `dataset_v2_split` folder and `best.pt` in [data/original](data/original/), or point `DSP11_DATASET` and `DSP11_WEIGHTS` at their paths. `DSP11_GENERATED` optionally selects another output directory for derived copies. The original images and checkpoint remain in their course-provided locations. The code uses seed 42 and preserves all given split memberships.

## Data audit and classical detector

| Split | Non-studded | Studded |
| --- | ---: | ---: |
| Train | 175 | 175 |
| Validation | 38 | 38 |
| Test | 37 | 37 |

Images vary in tread scale and camera angle. Studs can occupy few pixels, and reflections or wheel details can resemble them. A 256-bit difference-hash comparison flagged 11 cross-split pairs at Hamming distance six or below, including six byte-identical pairs. Repeated views can inflate apparent independence, and the checkpoint's training provenance is unavailable. A deployment study should group all photos of the same tire before splitting. See the [duplicate audit](results/duplicates.csv).

![Eight training images per class](results/audit_grid.png)

The classical toolbox shows grayscale, CLAHE, Gaussian smoothing, Otsu thresholding, Canny edges and closing. The detector counts compact connected components in a white top-hat response. Validation selected a 9-pixel elliptical element, minimum response 60 and a 110-blob image-level decision threshold, producing 59.2% validation accuracy. The demonstration includes correct examples from both classes. In the false-positive case, lettering and fine tread texture produce numerous responses. The false-negative case has too few clear, compact highlights. The detector is a feature generator, rather than a precise stud counter.

![Classical operations on two tires](results/toolbox.png)

![Validation candidate counts](results/blob_boxplot.png)

![Two correct and two mistaken classical detections](results/detector_examples.png)

## Baselines and degradation tests

The linear SVM combines four blob measurements with a HOG descriptor and selects C = 0.01 on validation. Positive precision, recall and F1 refer to the studded class. The confusion counts below are ordered as true negative, false positive, false negative and true positive. YOLO uses its existing two-class model without retraining. In the six clean-test errors, bright specks and tread texture recur among false positives. The false negative is a distant product shot with little visible tread detail.

| Clean test | Accuracy | Precision | Recall | F1 | 95% accuracy interval | TN / FP / FN / TP |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| SVM | 67.6% | 65.1% | 75.7% | 70.0% | 56.8–78.4% | 22 / 15 / 9 / 28 |
| YOLO | 91.9% | 87.8% | 97.3% | 92.3% | 85.1–97.3% | 32 / 5 / 1 / 36 |

![YOLO's six clean-test errors](results/yolo_errors.png)

Images are standardized to 256 × 256 before simulated degradation. Horizontal blur lengths are 5, 15, 25 and 35 pixels. The low-light settings are gamma 1.5 with noise σ = 5 and gamma 2.5 with σ = 15, in 8-bit levels. The combined case uses blur length 15, gamma 2.0 and σ = 10. The same images are evaluated in every branch. Dark-image restoration uses mild denoising, inverse gamma and CLAHE. Wiener deconvolution applies conjugate H divided by (|H|² + K) in the frequency domain, with validation PSNR selecting K = 0.01.

| Test condition | SVM raw | SVM restored | YOLO raw | YOLO restored |
| --- | ---: | ---: | ---: | ---: |
| Original | 67.6% | — | 91.9% | — |
| Blur 5 | 63.5% | 63.5% | 89.2% | 89.2% |
| Blur 15 | 56.8% | 60.8% | 63.5% | 85.1% |
| Blur 25 | 45.9% | 56.8% | 56.8% | 77.0% |
| Blur 35 | 45.9% | 54.1% | 51.4% | 70.3% |
| Low light 1.5 / 5 | 66.2% | 66.2% | 87.8% | 85.1% |
| Low light 2.5 / 15 | 60.8% | 62.2% | 75.7% | 86.5% |
| Combined | 59.5% | 55.4% | 62.2% | 63.5% |

See [all classification metrics and confusion counts](results/classification.csv), [paired bootstrap intervals](results/paired_accuracy.csv), [PSNR and SSIM](results/image_quality.csv) and the [validation Wiener tuning](results/wiener_tuning.csv). The [executed notebook](analysis.ipynb) shows before/after grids for all seven degradation conditions.

![Accuracy by motion blur length](results/blur_accuracy.png)

On true length-15 blur, the correct kernel gave 23.31 dB PSNR and 0.776 SSIM. Assumed lengths 9 and 21 gave 18.67/0.318 and 17.19/0.315, with visible repeated edges or ringing. Higher image similarity can coexist with lower classification accuracy. In the mild low-light condition, restoration raised PSNR from 18.49 to 19.37 dB, while YOLO accuracy fell from 87.8% to 85.1%. On clean images, CLAHE alone lowered YOLO accuracy from 91.9% to 85.1%. The paired interval included zero, so the sample is compatible with no effect.

![Correct and incorrect Wiener kernels](results/wrong_kernel.png)

## Engineering memo to the city council

I recommend a trial that uses the pretrained YOLO classifier to prioritize cases for manual inspection. Use raw images as the default. Test Wiener restoration as an optional branch for moderate horizontal blur when camera diagnostics can estimate the blur length. The clean test set contains 74 images. YOLO reached 91.9% accuracy and 92.3% F1, while the classical SVM reached 67.6% accuracy and 70.0% F1. The paired bootstrap estimated a 24.3 percentage point clean-image advantage for YOLO, with a 95% interval of 12.2 to 36.5 points. Those figures characterize this course dataset, which includes repeated or nearly identical photos across splits.

A false positive is the more serious enforcement error because it can penalize an innocent driver. The validation precision–recall curve selected a studded probability threshold of 0.5294, giving 100% precision and 94.7% recall in validation. On the clean test set, it still produced five false positives and one false negative, with 87.8% precision. A high-confidence false positive reached 93.9%. I recommend human review of flagged images and of frames with uncertain image quality. Use a site-specific validation set to select an operating threshold before relying on these scores in a live pilot. Keep the scores, images and reviewer decisions available for auditing and appeals.

The blur results are most promising when the true kernel is known. At length 15, restoration improved YOLO accuracy from 63.5% to 85.1%, a paired gain of 21.6 points with a 95% interval of 10.8 to 32.4 points. That oracle result uses the same length to restore and generate the motion blur. With a wrong kernel, false contours become visible. For an illustrative screening target of 85% accuracy, raw YOLO fell below the target at length 15 and restored YOLO fell below it at length 25. The combined night-and-motion case reached only 63.5% after restoration. The stronger low-light-only condition rose from 75.7% raw to 86.5% restored. These point estimates and their uncertainty support rejecting or manually reviewing degraded frames.

On a local Intel Core i5-11400H CPU, warm single-image YOLO prediction took about 8.0 ms per image over 30 images, including the model's own preprocessing. That timing suggests the model is feasible to benchmark on an edge device. Measure the actual device's sustained latency under realistic frame load, including capture, image cropping, restoration and the review interface. The reported time was measured on the local CPU and will vary on Colab and on the roadside device.

Before a field pilot, collect images from independent vehicles on dry and wet roads, in glare and at night, across different speeds, wheel sizes, tread patterns and camera angles. Include worn and partially missing studs and challenging non-studded tires. Split by vehicle, day and location. Record ground-truth inspections and retain examples where visibility is too low for a reliable decision. Use that set to check false-positive rates across conditions and to test an automatic image-quality rejection rule.

![Validation precision–recall curve](results/validation_pr.png)
