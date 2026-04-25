%% setParameters
% Configure constants and parameter regimes for the tonality-network model.
%
% This file is intentionally a SCRIPT rather than a function. The original
% model-building scripts expect these variables to be created in the caller
% workspace and then consumed by tonalityNetwork.m.
%
% Required variable in caller workspace:
%   MODEL    Learning/dynamics regime selector:
%              1 = linear learning regime
%              2 = critical Hopf-style regime used for the 2016 simulations
%              3 = double-limit-cycle learning regime
%
% Main variables created:
%   Fs, DISPLAY                  sample rate and display cadence
%   flow, fhigh, N, midiNotes     oscillator-bank frequency range
%   z0, C1, C2, C3                initial state and connection matrices
%   alpha, beta1, beta2           oscillator intrinsic parameters
%   lambda*, mu*, ceps*, kappa*   plasticity parameters
%   w2, w3                        connection-weight scaling
%
% References:
%   Large (2010), Dynamics of musical tonality.
%   Large et al. (2016), A neurodynamic account of musical tonality.

if ~exist('MODEL', 'var')
    error('setParameters:MissingModel', ...
        'Define MODEL before running setParameters. Use 1, 2, or 3.');
end

%% Simulation constants
Fs = 5000;                  % model sample rate / integration rate (Hz)
DISPLAY = Fs / 10;          % GrFNN display update interval: 0.1 s

% Diagnostic tick marks for the two-octave oscillator bank.
XTick = round(262 * 2.^([-12 -10 -8 -7 -5 -3 -1 0 2 4 5 7 9 11 12] / 12));
Tick = [-12 -10 -8 -7 -5 -3 -1 0 2 4 5 7 9 11 12] + 13;
XTickLabels = {'c','d','e','f','g','a','b','c','d','e','f','g','a','b','c'};

% 25 equal-tempered oscillators spanning C3 to C5.
flow = 131;
fhigh = 524;
N = 25;
midiNotes = 48:72;

% Initial oscillator state and connection matrices.
z0 = 0;
C1 = 1.05 * eye(N);         % stimulus-to-network drive
C2 = [];                    % learned two-frequency couplings
C3 = [];                    % learned three-frequency couplings

%% Parameter regimes
% Parameters are specified in an intuitive unscaled form here and normalized
% by the oscillator and learning timescales below.
switch MODEL
    case 1  % Linear learning regime: stable, simple public example
        C1 = 1.00 * eye(N);
        tau = 1;
        alpha = 0.00;
        beta1 = -2.0;
        beta2 = -4.0;

        tauL2 = 2000;
        lambda2 = -0.30;
        mu21 = 0;
        mu22 = -1;
        ceps2 = 1;
        kappa2 = 0.067 * (1.5^8);
        w2 = 1;

        tauL3 = 2000;
        lambda3 = -0.30;
        mu31 = 0;
        mu32 = -1;
        ceps3 = 1;
        kappa3 = 0.067 * (1.5^8);
        w3 = 1;

    case 2  % Critical Hopf-style regime described in Large et al. (2016)
        C1 = 1.05 * eye(N);
        tau = 1;
        alpha = 0.00;
        beta1 = -2.0;
        beta2 = -4.0;

        tauL2 = 100;
        lambda2 = 0.00;
        mu21 = 0;
        mu22 = -2;
        ceps2 = 1;
        kappa2 = 0.067 * (1.5^10);
        w2 = 1;

        tauL3 = 100;
        lambda3 = 0.00;
        mu31 = 0;
        mu32 = -2;
        ceps3 = 1;
        kappa3 = 0.067 * (1.5^4);
        w3 = 1;

    case 3  % Double-limit-cycle learning regime
        C1 = 1.00 * eye(N);
        tau = 1;
        alpha = 0.00;
        beta1 = -2.0;
        beta2 = -4.0;

        tauL2 = 20;
        lambda2 = -0.30;
        mu21 = 6;
        mu22 = -27;
        ceps2 = 1;
        kappa2 = 0.067 * (1.5^10);
        w2 = 1;

        tauL3 = 20;
        lambda3 = -0.30;
        mu31 = 6;
        mu32 = -27;
        ceps3 = 1;
        kappa3 = 0.067 * (1.5^5);
        w3 = 1;

    otherwise
        error('setParameters:BadModel', ...
            'MODEL must be 1, 2, or 3. Received: %s', mat2str(MODEL));
end

%% Timescale normalization
% The GrFNN equations are integrated in normalized form.
w = 1;
alpha = alpha / tau;
beta1 = beta1 / tau;
beta2 = beta2 / tau;
w = w / tau;

lambda2 = lambda2 / tauL2;
mu21 = mu21 / tauL2;
mu22 = mu22 / tauL2;
kappa2 = kappa2 / tauL2;

lambda3 = lambda3 / tauL3;
mu31 = mu31 / tauL3;
mu32 = mu32 / tauL3;
kappa3 = kappa3 / tauL3;

C1 = C1 * w;
