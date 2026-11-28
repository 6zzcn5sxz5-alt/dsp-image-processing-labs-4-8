"""Reproduce the two pretrained-model experiments on CPU."""

import argparse
import csv
from pathlib import Path

import cv2
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from scipy.signal import wiener
import torch
from torch import nn
from torchvision.models import SqueezeNet1_1_Weights, squeezenet1_1
from torchvision.transforms import functional as vision

ROOT = Path(__file__).resolve().parent


def save_panels(path, panels, columns):
    rows = (len(panels) + columns - 1) // columns
    figure, axes = plt.subplots(rows, columns, figsize=(3.4 * columns, 2.85 * rows),
                               squeeze=False, layout="constrained")
    for axis, (label, frame) in zip(axes.ravel(), panels):
        axis.imshow(frame, cmap="gray", vmin=0, vmax=1)
        axis.set_title(label)
        axis.axis("off")
    figure.savefig(path, dpi=115)
    plt.close(figure)


def save_table(path, header, rows):
    with path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(header)
        writer.writerows(rows)
    for row in rows:
        print(*row)


def gaussian_noise(image, sigma, rng):
    return np.clip(image + rng.normal(0, sigma, image.shape), 0, 1)


def dncnn(noisy, model_file):
    # The pretrained KAIR blind-grayscale checkpoint predicts the noise residual.
    layers = [nn.Conv2d(1, 64, 3, padding=1), nn.ReLU()]
    for _ in range(18):
        layers.extend((nn.Conv2d(64, 64, 3, padding=1), nn.ReLU()))
    layers.append(nn.Conv2d(64, 1, 3, padding=1))
    network = nn.Sequential(*layers)
    weights = torch.load(model_file, map_location="cpu", weights_only=True)
    network.load_state_dict({name.removeprefix("model."): weight for name, weight in weights.items()})
    network.eval()
    tensor = torch.from_numpy(noisy.astype(np.float32))[None, None]
    with torch.inference_mode():
        return (tensor - network(tensor)).clamp(0, 1)[0, 0].numpy()


def quality(frame, clean):
    mse = np.mean((clean - frame) ** 2)
    psnr = 10 * np.log10(1 / mse)
    mean_clean = ndi.gaussian_filter(clean, 1.5, radius=5)
    mean_frame = ndi.gaussian_filter(frame, 1.5, radius=5)
    var_clean = ndi.gaussian_filter(clean ** 2, 1.5, radius=5) - mean_clean ** 2
    var_frame = ndi.gaussian_filter(frame ** 2, 1.5, radius=5) - mean_frame ** 2
    covariance = ndi.gaussian_filter(clean * frame, 1.5, radius=5) - mean_clean * mean_frame
    c1, c2 = 0.01 ** 2, 0.03 ** 2
    ssim_map = ((2 * mean_clean * mean_frame + c1) * (2 * covariance + c2)
                / ((mean_clean ** 2 + mean_frame ** 2 + c1) * (var_clean + var_frame + c2)))
    return f"{mse:.6f}", f"{psnr:.2f}", f"{np.mean(ssim_map[5:-5, 5:-5]):.4f}"


def lab7(clean, model):
    out = ROOT / "lab7"
    sigma = 0.04
    noisy = gaussian_noise(clean, sigma, np.random.default_rng(42))
    # Pad explicitly to keep Wiener border handling consistent across the image.
    traditional = wiener(np.pad(noisy, 2, mode="reflect"), (5, 5), noise=sigma ** 2)[2:-2, 2:-2]
    learned = dncnn(noisy, model)
    methods = [("Noisy", noisy), ("Wiener", traditional), ("DnCNN", learned)]
    save_panels(out / "denoising.png", [("Original", clean), *methods], 4)
    save_panels(out / "detail.png", [
        (name, frame[125:215, 34:124]) for name, frame in [("Original", clean), *methods]
    ], 4)
    supplementary = [
        ("Mean", ndi.uniform_filter(noisy, size=3)),
        ("Median", ndi.median_filter(noisy, size=3)),
        ("Gaussian", ndi.gaussian_filter(noisy, sigma=0.7, radius=1)),
    ]
    save_panels(out / "spatial_filters.png", supplementary, 3)
    save_table(out / "metrics.csv", ("Method", "MSE", "PSNR_dB", "SSIM"),
               [(name, *quality(frame, clean)) for name, frame in methods + supplementary])


def lab8(rgb, model_file):
    out = ROOT / "lab8"
    lab = cv2.cvtColor(rgb.astype(np.float32) / 255, cv2.COLOR_RGB2Lab)
    samples = lab[:, :, 1:].reshape(-1, 2).copy()
    cv2.setRNGSeed(42)
    criteria = (cv2.TERM_CRITERIA_EPS | cv2.TERM_CRITERIA_MAX_ITER, 50, 0.05)
    _, labels, centers = cv2.kmeans(samples, 2, None, criteria, 3, cv2.KMEANS_PP_CENTERS)
    mask = labels.reshape(rgb.shape[:2]) == np.argmax(centers[:, 0])
    isolated = np.where(mask[:, :, None], rgb, 0)
    weights = SqueezeNet1_1_Weights.DEFAULT
    network = squeezenet1_1(weights=None)
    network.load_state_dict(torch.load(model_file, map_location="cpu", weights_only=True))
    network.eval()
    resized_images = [Image.fromarray(frame).resize((227, 227), Image.Resampling.BILINEAR)
                      for frame in (rgb, isolated)]
    mean = (0.485, 0.456, 0.406)
    sd = (0.229, 0.224, 0.225)
    batch = torch.stack([vision.normalize(vision.to_tensor(frame), mean, sd)
                         for frame in resized_images])
    with torch.inference_mode():
        probabilities = network(batch).softmax(dim=1)
    classes = weights.meta["categories"]
    rows = []
    results = []
    for name, scores in zip(("Original", "Color masked"), probabilities):
        top = scores.topk(3)
        for rank, (value, index) in enumerate(zip(top.values, top.indices), start=1):
            rows.append((name, rank, classes[index], f"{100 * value:.2f}"))
        results.append(f"{classes[top.indices[0]]} ({100 * top.values[0]:.1f}%)")
    save_table(out / "predictions.csv", ("Input", "Rank", "Class", "Confidence_percent"), rows)
    save_panels(out / "hybrid.png", [
        ("Original: " + results[0], rgb), ("K-means mask", mask),
        ("Pixels kept by mask", isolated),
        ("227 x 227: " + results[1], np.asarray(resized_images[1])),
    ], 2)
    print(f"Foreground retained: {100 * np.mean(mask):.2f}%")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--peppers", required=True, type=Path)
    parser.add_argument("--cameraman", required=True, type=Path)
    parser.add_argument("--model-dir", required=True, type=Path)
    args = parser.parse_args()
    torch.set_num_threads(4)
    rgb = np.asarray(Image.open(args.peppers).convert("RGB"))
    camera = np.asarray(Image.open(args.cameraman).convert("L"), dtype=np.float64) / 255
    lab7(camera, args.model_dir / "dncnn_gray_blind.pth")
    lab8(rgb, args.model_dir / "squeezenet1_1-b8a52dc0.pth")


if __name__ == "__main__":
    main()
