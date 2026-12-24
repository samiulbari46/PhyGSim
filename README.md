# PhyGSim

Blood glucose simulation for type 1 diabetes that combines a mechanistic model (ReplayBG) with a Temporal Fusion Transformer (TFT).

ReplayBG simulates glucose from meals and insulin. The TFT uses the past 24 hours of sleep, activity, heart rate and stress data to predict a correction factor:

```
G_hat(t) = G_ReplayBG(t) + CF_hat(t)
```

## Installation

```bash
pip install py-replay-bg torch optuna hmmlearn pandas matplotlib jupyter
```

A CUDA GPU is recommended.

## Data

The notebook uses the [T1D-UoM dataset](https://doi.org/10.1038/s41597-025-05695-1), which is not included here. Data and outputs live on a network share:

```
<NAS_ROOT>/
├── T1D-UoM/    # input data
└── PhyGSim/    # models, predictions, metrics, figures
```

## Usage

1. Connect to the share, then set `NAS_UNC` (Windows) or `NAS_MOUNT` (Linux).
2. Match the `FILES` dictionary to your file and column names.
3. Run `PhyGSim.ipynb` from top to bottom.

For a quick trial, keep only patient 2301 and lower `MCMC_STEPS`, `N_TRIALS` and `EPOCHS`.

## Pipeline

1. Fit ReplayBG on the first 24 hours and simulate the baseline
2. Impute missing data (Kalman filter, HMM) and normalize within each fold
3. Tune with Optuna and train the TFT
4. Validate over nine rolling-origin folds per patient
5. Evaluate with RMSE, MAE, MAPE, Clarke Error Grid and ISO 15197:2013 limits

## Authors

Samiul Bari and Md Maruf Hossain Shuvo, The University of Texas at El Paso

## Disclaimer

For research use only. Not for clinical decisions.
