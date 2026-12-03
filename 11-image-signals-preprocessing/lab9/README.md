# Lab 9 — Tire Stud Detection without AI

Run [tire_stud_detector.m](tire_stud_detector.m) with MATLAB R2025b and Image Processing Toolbox. The two supplied inputs are [studded_tire.jpeg](studded_tire.jpeg) and [summer_tire.jpg](summer_tire.jpg).

Each image is resized with its aspect ratio preserved so its longer side is 800 pixels. A grayscale intensity threshold isolates the dark tire against the white background. Closing, largest-component selection, hole filling and erosion consolidate the tire mask and suppress bright background near its edge. A small Gaussian filter and white top-hat operation then isolate bright points that stand out locally. The script considers components inside the tire mask above grayscale 0.72 and top-hat contrast 0.17, and keeps components between 4 and 85 pixels with circularity at least 0.55 and eccentricity at most 0.85. Accepted blobs are outlined in green.

![Studded tire, tire mask, candidate mask and accepted stud detections](studded_tire_detections.png)

![Summer tire, tire mask, candidate mask and accepted stud detections](summer_tire_detections.png)

| Input | Accepted blobs | Classification |
| --- | ---: | --- |
| Studded example | 35 | Studded |
| Summer example | 12 | Non-studded |

The 20-blob threshold separates these two calibration images. The summer tire still produced 12 false stud candidates due to compact highlights on its tread and wheel. The blob count is therefore an image-level feature, not an exact count of metal studs. Performance on other viewpoints and lighting needs an independent test set. See [results.csv](results.csv).
