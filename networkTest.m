%% networkTest
% Test a trained tonality network on several musical stimuli.
%
% This script loads learned C2 and C3 couplings from networkTrain.m, enables 
% or freezes learning, and simulates network responses to test stimuli. The 
% resulting oscillator amplitudes can be interpreted as time-varying tonal
% stability profiles.

%% User options
MODEL = 1;
SAVE = true;
LEARN = true;              % whether to enable learning during testing
TRAINING_PASS = 25;        % use final saved pass from networkTrain.m
OUTPUT_DIR = './Output';

% Stimulus definitions: {file stem, [start end] in seconds}
testStimuli = { ...
    'cadenceIncomp',       [0  8]; ...
    'twinkle',             [0  8]; ...
    'bilaval theme 12s',   [0 15]  ...
};

%% Initialize model parameters and load learned connectivity
setParameters;

matFileIn = fullfile(OUTPUT_DIR, ...
    sprintf('cadenceTrain%02dModel%1d.mat', TRAINING_PASS, MODEL));
if ~isfile(matFileIn)
    error('networkTest:MissingTrainingFile', ...
        'Training file not found: %s. Run networkTrain first.', matFileIn);
end
load(matFileIn, 'C2', 'C3');

plotCouplingMatrices(C2, C3, w2, w3, Tick, XTickLabels);

%% Run test simulations
for stimIdx = 1:size(testStimuli, 1)
    stimName = testStimuli{stimIdx, 1};
    stimWindow = testStimuli{stimIdx, 2};
    stimPath = fullfile('./Stimulus', [stimName '.mid']);
    matFileOut = fullfile(OUTPUT_DIR, [stimName '.mat']);

    fprintf('Testing stimulus: %s\n', stimPath);

    s = stimulusMake( ...
        1, 'mid', stimPath, stimWindow, Fs, ...
        'melody', 'exp', ...
        'chan_per_note', [min(midiNotes) max(midiNotes)], ...
        'save', 1, ...
        'display', DISPLAY);

    figure(1);
    imagesc(s.t, midiNotes, abs(s.x));
    axis xy;
    colorbar;
    xlabel('Time (s)');
    ylabel('MIDI note');
    title(sprintf('Test stimulus: %s', stimName), 'Interpreter', 'none');

    networkCreate;
    M = odeRK4fs(M);

    if SAVE
        save(matFileOut, 'M', 'C2', 'C3');
    end
end

%% Local helper
function plotCouplingMatrices(C2, C3, w2, w3, tickVals, tickLabels)
    figure(1001);
    imagesc(abs(C2));
    colorbar;
    set(gca, ...
        'CLim', [0 1.1 * max(w2, 1)], ...
        'XTick', tickVals, ...
        'XTickLabel', tickLabels, ...
        'YTick', tickVals, ...
        'YTickLabel', tickLabels);
    colormap('parula');
    grid on;
    title('Loaded two-frequency coupling magnitudes');

    figure(1002);
    imagesc(abs(C3));
    colorbar;
    set(gca, ...
        'CLim', [0 1.1 * max(w3, 1)], ...
        'YTick', tickVals, ...
        'YTickLabel', tickLabels);
    colormap('parula');
    grid on;
    title('Loaded three-frequency coupling magnitudes');
end
