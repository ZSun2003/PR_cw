# CVPR MATLAB Analysis

This repository contains MATLAB scripts for analysing tactile sensor data across three object shapes and three materials. The code loads `.mat` recordings, extracts contact peaks, visualises force/displacement features, and runs dimensionality reduction, clustering, and classification experiments.

## Requirements

- MATLAB R2025b
- Statistics and Machine Learning Toolbox

The scripts use MATLAB functions including `pca`, `tsne`, `fitcdiscr`, `kmeans`, `pdist`, `linkage`, `fitgmdist`, `cvpartition`, `TreeBagger`, and `confusionchart`.

## Files

- `cw.m` - shared helper class for loading data, extracting peak samples, and plotting by material.
- `TaskA.m` - trajectory visualisation, contact peak detection, and P4 force scatter plots.
- `TaskB.m` - PCA analysis for P4 force and all-papilla force features.
- `TaskC.m` - t-SNE visualisation with different perplexity values.
- `TaskD.m` - LDA analysis for oblong TPU vs rubber displacement data.
- `TaskE.m` - clustering comparison using k-means or hierarchical clustering.
- `TaskF.m` - Gaussian mixture model fitting and visualisation.
- `TaskG.m` - 9-class bagging classifier using displacement features and PCA.

## Data

The scripts expect the following raw data files to be in the same folder as the `.m` files:

- `cylinder_papillarray_single.mat`
- `cylinder_TPU_papillarray_single.mat`
- `cylinder_rubber_papillarray_single.mat`
- `oblong_papillarray_single.mat`
- `oblong_TPU_papillarray_single.mat`
- `oblong_rubber_papillarray_single.mat`
- `hexagon_papillarray_single.mat`
- `hexagon_TPU_papillarray_single.mat`
- `hexagon_rubber_papillarray_single.mat`

`extracted_dataset.mat` and `A2_peaks_indices.mat` are generated cache/output files. They are not required to run the project if the raw data files are present.

## How To Run

1. Open MATLAB R2025b.
2. Set the current folder to this repository.
3. Run the task scripts from the MATLAB command window or editor, for example:

```matlab
TaskA
TaskB
TaskC
TaskD
TaskE
TaskF
TaskG
```

`TaskA.m` can generate `extracted_dataset.mat` and `A2_peaks_indices.mat`. The other task scripts will load `extracted_dataset.mat` if it exists, otherwise they build the extracted dataset in memory from the raw `.mat` files.

## Notes

- `TaskE.m` has configuration variables near the top of the file for shape, feature type, clustering method, distance metric, and number of clusters.
- `TaskF.m` has configuration variables near the top of the file for the selected shape, displacement dimensions, number of GMM components, and grid resolution.
- The scripts create MATLAB figures but do not save them automatically.
