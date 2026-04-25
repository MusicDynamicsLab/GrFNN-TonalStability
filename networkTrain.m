%% networkTrain
% Train the tonality network on a repeated IV-V7-I cadence.
%
% The training simulation follows the appendix-level model described in
% Large et al. (2016): a two-octave equal-tempered oscillator bank is driven
% by a musical cadence while two- and three-frequency couplings adapt via
% the GrFNN plasticity rules.
%
% Outputs:
%   Output/cadenceTrain##Model#.mat, containing M, C2, and C3.

%% User options
MODEL = 1;                  % 1 = linear; 2 = critical Hopf; 3 = DLC
SAVE = true;                % save each training pass
LEARN = true;               % enable coupling plasticity
N_PASSES = 25;              % original script used 25; 2016 appendix used 35
STIM_FILE = './Stimulus/cadence.mid';
STIM_WINDOW = [0 8];
OUTPUT_DIR = './Output';

if ~exist(OUTPUT_DIR, 'dir')
    mkdir(OUTPUT_DIR);
end

%% Initialize model parameters
setParameters;

%% Build training stimulus
s = stimulusMake( ...
    1, 'mid', STIM_FILE, STIM_WINDOW, Fs, ...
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
title('Training stimulus');

plotCouplingMatrices(C2, C3, w2, w3, Tick, XTickLabels);

%% Repeated training passes
for passIdx = 1:N_PASSES
    matFile = fullfile(OUTPUT_DIR, ...
        sprintf('cadenceTrain%02dModel%1d.mat', passIdx, MODEL));
    fprintf('Training pass %02d/%02d -> %s\n', passIdx, N_PASSES, matFile);

    networkCreate;
    M = odeRK4fs(M);

    % Carry final state and learned couplings forward to the next pass.
    z0 = M.n{1}.z;
    C2 = M.n{1}.con{2}.C;
    C3 = M.n{1}.con{3}.C;

    plotCouplingMatrices(C2, C3, w2, w3, Tick, XTickLabels);
    drawnow;

    if SAVE
        save(matFile, 'M', 'C2', 'C3');
    end
end

%% Local helper
function plotCouplingMatrices(C2, C3, w2, w3, tickVals, tickLabels)
    if isempty(C2) && isempty(C3)
        return;
    end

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
    title('Two-frequency coupling magnitudes');

    figure(1002);
    imagesc(abs(C3));
    colorbar;
    set(gca, ...
        'CLim', [0 1.1 * max(w3, 1)], ...
        'YTick', tickVals, ...
        'YTickLabel', tickLabels);
    colormap('parula');
    grid on;
    title('Three-frequency coupling magnitudes');
end
