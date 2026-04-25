# Neurodynamic Model of Musical Tonality

This repository contains MATLAB code implementing neurodynamic models of musical tonality based on coupled nonlinear oscillators and the Gradient Frequency Neural Network (GrFNN) framework.

The model treats tonal stability as an emergent property of oscillatory neural dynamics. Musical input drives a bank of frequency-tuned oscillators; resonant two- and three-frequency interactions shape the network response; and learned coupling strengths produce stable activation patterns that can be interpreted as tonal stability profiles.

## Quick start

```matlab
% Train the network on a cadence stimulus
networkTrain

% Test the trained network on melodies and raga material
networkTest

% Create movies of the trained network response
networkAnimate
```

## Requirements

- MATLAB
- GrFNN Toolbox
- MIDI stimulus files in `./Stimulus/`
- Output directories `./Output/` and `./MovieOutput/` are created automatically by the scripts when needed

The GrFNN toolbox is available from the Music Dynamics Laboratory:
https://musicdynamicslab.uconn.edu/home/multimedia/grfnn-toolbox/

## Repository structure

```text
.
├── setParameters.m       # Model constants and parameter regimes
├── networkCreate.m     # Builds the GrFNN oscillator network
├── networkTrain.m        # Trains coupling matrices on a cadence
├── networkTest.m         # Tests learned couplings on new stimuli
├── networkAnimate.m      # Generates videos of simulations
├── arrangeFigure.m       # Creates animation layout
├── animateFigure.m       # Renders animation frames
├── threeFreqMatsAll.m    # Enumerates three-frequency resonances
├── stimulusMake.m        # GrFNN stimulus helper
├── Stimulus/             # MIDI files, not included here unless supplied
├── Output/               # Simulation outputs
└── MovieOutput/          # Rendered animations
```

## Conceptual model

```mermaid
flowchart LR
    A[Musical stimulus\nmelody or cadence] --> B[Frequency-tuned\noscillator bank]
    B --> C[Two-frequency\nmode locking]
    B --> D[Three-frequency\ncombination interactions]
    C --> E[Hebbian plasticity\nlearned C2 couplings]
    D --> F[Hebbian plasticity\nlearned C3 couplings]
    E --> G[Oscillator amplitude pattern]
    F --> G
    G --> H[Tonal stability profile]
```

## Simulation workflow

```mermaid
sequenceDiagram
    participant P as setParameters.m
    participant S as stimulusMake.m
    participant N as tonalityNetwork.m
    participant O as odeRK4fs
    participant A as networkAnimate.m

    P->>S: define model and stimulus parameters
    S->>N: create stimulus object s
    N->>O: build model M with C1, C2, C3
    O->>O: integrate oscillator and learning dynamics
    O->>N: return learned network state
    N->>A: save/load M, C2, C3
    A->>A: render response and connection movies
```

## Files

### `setParameters.m`
Defines the oscillator bank, display variables, and parameter regimes. The current implementation uses 25 equal-tempered oscillators spanning C3 to C5, matching the appendix simulations in Large et al. (2016).

### `networkCreate.m `
Builds the GrFNN model by creating the oscillator network, adding stimulus drive, and adding internal two-frequency and three-frequency connections.

### `networkTrain.m`
Trains the model on an IV–V7–I cadence. The script saves learned coupling matrices and the full model object after each pass.

### `networkTest.m`
Loads learned couplings from training, freezes learning, and tests the network on additional stimuli, including Twinkle Twinkle Little Star and the Bilaval theme.

### `networkAnimate.m`, `arrangeFigure.m`, `animateFigure.m`
Create video visualizations of the stimulus, oscillator amplitudes, learned connection matrices, and correlations with empirical tonal-stability profiles.

### `threeFreqMatsAll.m`
Constructs padded matrices of resonant three-frequency interactions used by the GrFNN connection code.

## Scientific background

The 2016 model simulates a network of oscillators and interprets the pattern of oscillator amplitudes as tonal stability. The appendix describes a two-octave, equal-tempered oscillator network trained with musical sequences, with two-frequency and three-frequency monomials implementing resonant interactions and Hebbian plasticity.

## Citing this code

If you use this code, please cite:

Large, E. W. (2010). Dynamics of musical tonality. In R. Huys & V. Jirsa (Eds.), *Nonlinear Dynamics in Human Behavior*. Springer.

Large, E. W., Kim, J. C., Flaig, N. K., Bharucha, J. J., & Krumhansl, C. L. (2016). A neurodynamic account of musical tonality. *Music Perception, 33*(3), 319–331.
