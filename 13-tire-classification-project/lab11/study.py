"""Studded-tire robustness experiment. All tuning uses the validation split."""

from collections import Counter
from hashlib import sha256
from pathlib import Path
import csv
import time

import cv2
import matplotlib.pyplot as plt
import numpy as np
from sklearn.metrics import (accuracy_score, confusion_matrix,
                             precision_recall_curve, precision_recall_fscore_support)
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

SEED = 42
SIDES = ("nst", "st")
CONDITIONS = {
    "original": (0, 1, 0),
    "blur_5": (5, 1, 0),
    "blur_15": (15, 1, 0),
    "blur_25": (25, 1, 0),
    "blur_35": (35, 1, 0),
    "low_1.5_5": (0, 1.5, 5),
    "low_2.5_15": (0, 2.5, 15),
    "combined": (15, 2.0, 10),
}
HOG = cv2.HOGDescriptor((128, 128), (32, 32), (16, 16), (16, 16), 9)


def read_data(path):
    data = {}
    for split in ("train", "val", "test"):
        paths = sorted(p for c in SIDES for p in (path / split / c).iterdir()
                       if p.suffix.lower() in {".png", ".jpg", ".jpeg", ".bmp", ".webp"})
        images = []
        for p in paths:
            frame = cv2.imdecode(np.fromfile(p, np.uint8), cv2.IMREAD_COLOR)
            if frame is None:
                raise ValueError(f"Unreadable image: {p}")
            images.append(cv2.resize(frame, (256, 256), interpolation=cv2.INTER_AREA))
        labels = np.array([SIDES.index(p.parent.name) for p in paths])
        if len(set(labels)) != 2:
            raise ValueError(f"Both classes required in {split}")
        data[split] = (paths, images, labels)
        print(split, Counter(p.parent.name for p in paths))
    return data


def write_rows(out, name, rows, fields=None):
    with (out / name).open("w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields or list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)


def grid(out, name, tiles, cols):
    if not tiles:
        tiles = [("No qualifying examples", np.full((120, 120), 245, np.uint8))]
    nrows = (len(tiles) + cols - 1) // cols
    fig, axes = plt.subplots(nrows, cols, figsize=(2.6*cols, 2.55*nrows),
                             squeeze=False, layout="constrained")
    for ax in axes.flat:
        ax.axis("off")
    for ax, (label, frame) in zip(axes.flat, tiles):
        if frame.ndim == 2:
            ax.imshow(frame, cmap="gray", vmin=0, vmax=255)
        else:
            ax.imshow(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
        ax.set_title(label, fontsize=9)
    fig.savefig(out / name, dpi=110)
    plt.close(fig)


def audit(data, out, artifact_data):
    for kind in ("original", "blur", "lowlight", "restored"):
        (artifact_data / kind).mkdir(parents=True, exist_ok=True)
    paths, images, labels = data["train"]
    choice = np.random.default_rng(SEED)
    picked = [i for cls in (0, 1) for i in choice.choice(np.flatnonzero(labels == cls), 8, replace=False)]
    grid(out, "audit_grid.png", [(SIDES[labels[i]], images[i]) for i in picked], 8)
    rows = []
    for split, (paths, frames, _) in data.items():
        for p, frame in zip(paths, frames):
            small = cv2.resize(cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY), (17, 16),
                               interpolation=cv2.INTER_AREA)
            bits = np.packbits((small[:, 1:] > small[:, :-1]).ravel())
            rows.append((split, p, sha256(p.read_bytes()).hexdigest(),
                         int.from_bytes(bits.tobytes(), "big")))
    pairs = []
    for i, (s1, p1, a1, h1) in enumerate(rows):
        for s2, p2, a2, h2 in rows[i+1:]:
            if s1 == s2:
                continue
            distance = (h1 ^ h2).bit_count()
            if distance <= 6 or a1 == a2:
                pairs.append(dict(split_a=s1, image_a=p1.name, split_b=s2, image_b=p2.name,
                                  hamming=distance, exact=a1 == a2))
    write_rows(out, "duplicates.csv", pairs,
               ["split_a", "image_a", "split_b", "image_b", "hamming", "exact"])
    write_rows(artifact_data / "original", "manifest.csv",
               [dict(split=s, label=p.parent.name, file=p.name, sha256=digest)
                for s,p,digest,_ in rows])
    print("Cross-split pairs at dHash distance <= 6:", len(pairs),
          "byte-identical:", sum(row["exact"] for row in pairs))


def clahe(gray):
    return cv2.createCLAHE(2.0, (8, 8)).apply(gray)


def enhance(frame):
    lab = cv2.cvtColor(frame, cv2.COLOR_BGR2LAB)
    lab[:, :, 0] = clahe(lab[:, :, 0])
    return cv2.cvtColor(lab, cv2.COLOR_LAB2BGR)


def candidate(frame, size, floor, draw=False):
    gray = clahe(cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY))
    top = cv2.morphologyEx(gray, cv2.MORPH_TOPHAT,
                           cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (size, size)))
    value, _ = cv2.threshold(top, 0, 255, cv2.THRESH_BINARY | cv2.THRESH_OTSU)
    mask = np.uint8(top > max(value, floor)) * 255
    _, _, stats, centers = cv2.connectedComponentsWithStats(mask, 8)
    good = ((stats[:, cv2.CC_STAT_AREA] >= 5) & (stats[:, cv2.CC_STAT_AREA] <= 100)
            & (stats[:, cv2.CC_STAT_WIDTH] <= 2.5*stats[:, cv2.CC_STAT_HEIGHT])
            & (stats[:, cv2.CC_STAT_HEIGHT] <= 2.5*stats[:, cv2.CC_STAT_WIDTH]))
    good[0] = False
    areas = stats[good, cv2.CC_STAT_AREA]
    feats = [len(areas), areas.mean() if len(areas) else 0,
             areas.std() if len(areas) else 0, areas.sum()/gray.size]
    if not draw:
        return feats
    overlay = frame.copy()
    for x, y in centers[good]:
        cv2.circle(overlay, (int(x), int(y)), 4, (30, 245, 30), 1)
    return feats, overlay


def classical(data, out):
    val_paths, val_images, y_val = data["val"]
    train_paths, train_images, y_train = data["train"]
    trials = []
    for k in (9, 15, 21):
        for threshold in (30, 45, 60, 75):
            counts = np.array([candidate(im, k, threshold)[0] for im in val_images])
            for cutoff in np.unique(np.r_[0, counts, counts.max()+1]):
                score = accuracy_score(y_val, counts >= cutoff)
                trials.append((score, k, threshold, cutoff))
    accuracy, k, floor, cutoff = max(trials, key=lambda item: item[0])
    print(f"Validation blob rule: k={k}, floor={floor}, cutoff={cutoff}, accuracy={accuracy:.3f}")
    tiles, count_rows = [], []
    for i in (np.flatnonzero(y_train == 0)[0], np.flatnonzero(y_train == 1)[0]):
        raw = cv2.cvtColor(train_images[i], cv2.COLOR_BGR2GRAY)
        high = clahe(raw)
        smooth = cv2.GaussianBlur(high, (5, 5), 1.0)
        _, mask = cv2.threshold(smooth, 0, 255, cv2.THRESH_BINARY | cv2.THRESH_OTSU)
        edges = cv2.Canny(smooth, 50, 130)
        closed = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
        tiles.extend([(f"{SIDES[y_train[i]]} | {s}", im) for s, im in zip(
            ("grayscale", "CLAHE", "Gaussian", "Otsu", "Canny", "closing"),
            (raw, high, smooth, mask, edges, closed))])
    grid(out, "toolbox.png", tiles, 6)
    val_counts = []
    for split, (paths, images, labels) in data.items():
        if split == "test":
            continue
        for p, im, target in zip(paths, images, labels):
            count = candidate(im, k, floor)[0]
            count_rows.append(dict(split=split, image=p.name, label=SIDES[target], candidates=count))
            if split == "val":
                val_counts.append(count)
    write_rows(out, "blob_counts.csv", count_rows)
    val_counts = np.array(val_counts)
    fig, ax = plt.subplots(figsize=(6, 4), layout="constrained")
    ax.boxplot([val_counts[y_val == c] for c in (0, 1)])
    ax.set_xticks([1, 2], ["Non-studded", "Studded"])
    ax.axhline(cutoff, color="tab:orange", linestyle="--", label="Validation threshold")
    ax.set_ylabel("Candidate blobs"); ax.legend()
    fig.savefig(out / "blob_boxplot.png", dpi=130); plt.close(fig)

    success = (val_counts >= cutoff) == y_val
    ix = [np.flatnonzero(selection & (y_val == cls))[0]
          for selection in (success, ~success) for cls in (0, 1)
          if np.any(selection & (y_val == cls))]
    examples = []
    for i in ix:
        slots, overlay = candidate(val_images[i], k, floor, draw=True)
        result = "Correct" if success[i] else "Error"
        examples.append(dict(case=result, true=SIDES[y_val[i]], file=val_paths[i].name,
                             count=int(slots[0])))
        tiles_label = f"{result} | true {SIDES[y_val[i]]} | {slots[0]} blobs"
        examples[-1]["tile"] = (tiles_label, overlay)
    grid(out, "detector_examples.png", [x.pop("tile") for x in examples], 4)
    write_rows(out, "detector_examples.csv", examples)
    print("Detector examples:", examples)

    def feature(im):
        gray = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY)
        resized = clahe(cv2.resize(gray, (128, 128), interpolation=cv2.INTER_AREA))
        return np.r_[candidate(im, k, floor), HOG.compute(resized).ravel()]

    train = np.stack([feature(im) for im in train_images])
    val = np.stack([feature(im) for im in val_images])
    models = []
    for c in (0.01, 0.1, 1, 10):
        svm = make_pipeline(StandardScaler(), SVC(C=c, kernel="linear", random_state=SEED))
        svm.fit(train, y_train)
        models.append((accuracy_score(y_val, svm.predict(val)), c, svm))
    val_acc, best_c, svm = max(models, key=lambda item: item[0])
    print(f"Linear SVM: C={best_c}, validation accuracy={val_acc:.3f}")
    return lambda frames: svm.predict(np.stack([feature(im) for im in frames]))


def describe(y, pred):
    prec, rec, f1, _ = precision_recall_fscore_support(y, pred, average="binary", zero_division=0)
    tn, fp, fn, tp = confusion_matrix(y, pred, labels=[0, 1]).ravel()
    correct = pred == y
    samples = np.random.default_rng(SEED).integers(0, len(y), size=(1000, len(y)))
    lo, hi = np.quantile(correct[samples].mean(axis=1), [0.025, 0.975])
    return dict(accuracy=float(correct.mean()), precision=float(prec), recall=float(rec),
                f1=float(f1), ci95_low=float(lo), ci95_high=float(hi),
                tn=int(tn), fp=int(fp), fn=int(fn), tp=int(tp))


def yolo_setup(weights, data, out):
    import torch
    torch.set_num_threads(min(4, torch.get_num_threads()))
    from ultralytics import YOLO
    model = YOLO(str(weights))
    named = {str(name).lower(): idx for idx, name in model.names.items()}
    positive = next((named[k] for k in ("st", "studded", "studded tire") if k in named), None)
    if positive is None:
        raise ValueError(f"Unknown model class mapping: {model.names}")
    print("YOLO class mapping:", model.names)

    def score(frames):
        probabilities = []
        for start in range(0, len(frames), 24):
            batch = frames[start:start+24]
            pred = model.predict(batch, device="cpu", verbose=False)
            probabilities.extend(float(r.probs.data[positive]) for r in pred)
        return np.array(probabilities)

    _, val_images, y_val = data["val"]
    val_scores = score(val_images)
    prec, rec, thresholds = precision_recall_curve(y_val, val_scores)
    # Maximize recall on validation under a 95% precision target, among thresholds
    # that actually select a positive. If infeasible, use the most precise threshold.
    viable = np.flatnonzero((prec[:-1] >= 0.95) & (rec[:-1] > 0))
    if viable.size:
        best = max(viable, key=lambda i: (rec[i], prec[i], thresholds[i]))
    else:
        best = max(range(len(thresholds)), key=lambda i: (prec[i], rec[i]))
    threshold = float(thresholds[best])
    fig, ax = plt.subplots(figsize=(6, 4), layout="constrained")
    ax.step(rec, prec, where="post"); ax.scatter(rec[best], prec[best], color="tab:red")
    ax.set(xlabel="Recall", ylabel="Precision", title="YOLO precision-recall on validation")
    fig.savefig(out / "validation_pr.png", dpi=130); plt.close(fig)
    write_rows(out, "validation_threshold.csv",
               [dict(threshold=threshold, precision=float(prec[best]), recall=float(rec[best]))])
    print(f"Validation threshold {threshold:.5f}, precision {prec[best]:.3f}, recall {rec[best]:.3f}")
    return score, threshold


def blur(frame, length):
    return cv2.filter2D(frame, -1, np.ones((1, length), np.float32) / length,
                        borderType=cv2.BORDER_REFLECT)


def degrade(frame, settings, index):
    length, gamma, noise = settings
    frame = blur(frame, length) if length else frame
    if noise:
        rng = np.random.default_rng(SEED + index)
        frame = 255*(frame.astype(np.float32)/255)**gamma + rng.normal(0, noise, frame.shape)
        frame = np.rint(np.clip(frame, 0, 255)).astype(np.uint8)
    return frame


def restore_blur(frame, length, k):
    half = length//2
    padded = np.pad(frame, ((0, 0), (half, half), (0, 0)), mode="reflect")
    impulse = np.zeros(padded.shape[1])
    impulse[:length] = 1/length
    f = np.fft.rfft(np.roll(impulse, -half))[None,:,None]
    inverse = np.conj(f) / (np.abs(f)**2 + k)
    estimate = np.fft.irfft(np.fft.rfft(padded, axis=1)*inverse, n=padded.shape[1], axis=1)
    return np.rint(np.clip(estimate[:, half:-half], 0, 255)).astype(np.uint8)


def restore(frame, condition, k):
    length, gamma, noise = condition
    if noise:
        denoised = cv2.GaussianBlur(frame, (3, 3), 0.65)
        frame = np.uint8(np.clip(np.rint(255*(denoised/255.)**(1/gamma)),0,255))
    if length:
        frame = restore_blur(frame, length, k)
    return enhance(frame) if noise else frame


def quality(ref, image):
    psnr = cv2.PSNR(ref, image)
    x, y = ref.astype(np.float32), image.astype(np.float32)
    def smooth(z):
        return cv2.GaussianBlur(z, (11, 11), 1.5)
    mx, my = smooth(x), smooth(y)
    vx, vy = smooth(x*x)-mx*mx, smooth(y*y)-my*my
    cov = smooth(x*y)-mx*my
    c1, c2 = (0.01*255)**2, (0.03*255)**2
    ssim = (2*mx*my+c1)*(2*cov+c2) / ((mx*mx+my*my+c1)*(vx+vy+c2))
    return psnr, float(np.mean(ssim[5:-5,5:-5]))


def write_images(artifact_dir, split, name, images):
    path = artifact_dir / split / name
    path.mkdir(parents=True, exist_ok=True)
    for i, im in enumerate(images):
        ok = cv2.imwrite(str(path / f"{i:03d}.png"), im)
        if not ok:
            raise OSError(f"Cannot write image {i} in {path}")


def evaluate(data, classical_predict, score, threshold, out, artifact_data):
    _, val, _ = data["val"]
    paths, test, y = data["test"]
    blurred_val = [blur(im, 15) for im in val]
    trials = []
    for k in (0.0005, 0.001, 0.003, 0.01, 0.03, 0.10):
        avg = np.mean([cv2.PSNR(ref, restore_blur(im, 15, k))
                       for ref, im in zip(val, blurred_val)])
        trials.append(dict(k=k, validation_psnr=float(avg)))
    write_rows(out, "wiener_tuning.csv", trials)
    k = max(trials, key=lambda row: row["validation_psnr"])["k"]
    print(f"Wiener K selected on validation: {k}")
    acc, qual, errors, paired = [], [], [], []
    sample_indices = np.random.default_rng(SEED).integers(0, len(y), size=(1000, len(y)))

    def compare(condition, pair, after, before):
        difference = (after == y).astype(float) - (before == y)
        low, high = np.quantile(difference[sample_indices].mean(axis=1), [0.025, 0.975])
        paired.append(dict(condition=condition, comparison=pair, delta=float(difference.mean()),
                           ci95_low=float(low), ci95_high=float(high)))
    for name, cond in CONDITIONS.items():
        if name == "original":
            versions = {"raw": test, "clahe": [enhance(im) for im in test]}
        else:
            category = "blur" if name.startswith("blur") else "lowlight"
            val_deg = [degrade(im, cond, i) for i, im in enumerate(val)]
            deg = [degrade(im, cond, i+1000) for i, im in enumerate(test)]
            restored_val = [restore(im, cond, k) for im in val_deg]
            restored = [restore(im, cond, k) for im in deg]
            for split, dset, rset in (("val", val_deg, restored_val), ("test", deg, restored)):
                write_images(artifact_data/category, split, name, dset)
                write_images(artifact_data/"restored", split, name, rset)
            versions = {"raw":deg, "clahe":[enhance(im) for im in deg], "restored":restored}
            for prep, frames in versions.items():
                means = np.mean([quality(a,b) for a,b in zip(test,frames)], axis=0)
                qual.append(dict(condition=name, preprocessing=prep,
                                 psnr=float(means[0]), ssim=float(means[1])))
            grid(out, name+".png", [(f"{title} | {SIDES[y[i]]}", frame)
                                    for i in (0, len(y)//2)
                                    for title, frame in (("Original", test[i]), ("Degraded", deg[i]),
                                                         ("Restored", restored[i]))], 3)
            if name == "blur_15":
                demos, wrong = [], []
                for assumed in (9,15,21):
                    values = [restore_blur(im, assumed, k) for im in deg]
                    scores = np.mean([quality(a,b) for a,b in zip(test,values)], axis=0)
                    wrong.append(dict(actual=15, assumed=assumed, psnr=float(scores[0]), ssim=float(scores[1])))
                    demos.append((f"Assume L={assumed}", values[len(y)//2]))
                grid(out, "wrong_kernel.png", [("True L=15 input",deg[len(y)//2]), *demos], 4)
                write_rows(out, "wrong_kernel.csv", wrong)
        raw_yolo = None
        for prep, frames in versions.items():
            classical = classical_predict(frames)
            probs = score(frames)
            model_pred = (probs >= 0.5).astype(int)
            if prep == 'raw':
                raw_yolo = model_pred
                compare(name, 'raw YOLO minus raw SVM', model_pred, classical)
            else:
                compare(name, f'{prep} YOLO minus raw YOLO', model_pred, raw_yolo)
            for model, prediction in (("SVM",classical),("YOLO",model_pred),
                                      ("YOLO validation threshold",(probs >= threshold).astype(int))):
                acc.append(dict(condition=name, preprocessing=prep, classifier=model,
                                **describe(y,prediction)))
            if name == "original" and prep == "raw":
                mis = np.flatnonzero(model_pred != y)
                confidence = np.where(model_pred, probs, 1-probs)
                best = sorted(mis, key=lambda i: -confidence[i])[:6]
                errors = [dict(image=paths[i].name, true=SIDES[y[i]],
                               predicted=SIDES[model_pred[i]], confidence=float(confidence[i])) for i in best]
                grid(out, "yolo_errors.png", [
                    (f"True {SIDES[y[i]]} to {SIDES[model_pred[i]]}\n{confidence[i]:.1%}", test[i])
                    for i in best], 3)
                # Time warmed, single-image end-to-end prediction on the active CPU.
                score(test[:2])
                start = time.perf_counter()
                for im in test[:30]:
                    score([im])
                ms = 1000*(time.perf_counter()-start)/min(30,len(test))
                write_rows(out,"timing.csv",[dict(environment="current CPU",images=min(30,len(test)),
                                                  yolo_ms_per_image=ms)])
                print(f"YOLO wrong cases shown: {len(best)}; CPU time {ms:.1f} ms/image")
        print(f"Finished {name}", flush=True)
    write_rows(out,"classification.csv",acc)
    write_rows(out,"image_quality.csv",qual)
    write_rows(out,"paired_accuracy.csv",paired)
    write_rows(out,"yolo_errors.csv",errors,["image","true","predicted","confidence"])
    fig, ax = plt.subplots(figsize=(7.5, 4.5), layout="constrained")
    for model in ("SVM","YOLO"):
        baseline = next(x["accuracy"] for x in acc if x["condition"]=="original"
                        and x["preprocessing"]=="raw" and x["classifier"]==model)
        for prep in ("raw","restored"):
            chosen = [x for x in acc if x["classifier"]==model and x["preprocessing"]==prep
                      and x["condition"].startswith("blur")]
            ax.plot([0,5,15,25,35],[baseline,*[r["accuracy"] for r in chosen]],
                    marker="o", label=f"{model}, {prep}")
    ax.set(xlabel="Horizontal motion blur length (pixels at 256 x 256)", ylabel="Test accuracy",
           ylim=(0,1.02), title="Classifier robustness versus motion blur")
    ax.legend()
    fig.savefig(out/"blur_accuracy.png",dpi=140); plt.close(fig)
    return acc, qual
