%% networkAnimate
% Create videos showing stimulus input, oscillator amplitudes, learned
% connections, and correlation with empirical tonal-stability profiles.
%
% Requirements:
%   1. Run networkTrain.m to create Output/cadenceTrain##Model1.mat files.
%   2. Run networkTest.m to create Output/cadenceIncomp.mat,
%      Output/twinkle.mat, and Output/bilaval theme 12s.mat.
%   3. Ensure MovieOutput/ exists or let this script create it.

%% Display and movie settings
FIG_POS = [0 635 1280 720]; %#ok<NASGU>
ANI_POS = [0 0 1280 720];
ANIMATION_STEP = 80;        % frame step in model samples
MOVIE_DIR = './MovieOutput';
OUTPUT_DIR = './Output';

if ~exist(MOVIE_DIR, 'dir')
    mkdir(MOVIE_DIR);
end

%% Empirical rating profiles used for display/regression
% C major profile from Krumhansl & Kessler-style probe-tone data.
Cmajor = [6.35 2.23 3.48 2.33 4.38 4.09 2.52 5.19 2.39 3.66 2.29 2.88];

% Bilaval profile from the Hindustani probe-tone study used in Large et al.
Bilaval = [6.1 1.7 4.0 2.0 5.5 3.8 2.0 5.7 2.1 3.0 2.8 3.3];

%% 1. First training episode
load(fullfile(OUTPUT_DIR, 'cadenceTrain01Model1.mat'), 'M', 'C2', 'C3');
s = M.s{1};
n = M.n{1};
ratingsOrig = Cmajor;
stimTitle = 'Stimulus: IV-V7-I-IV-V7-I';
movieFile = fullfile(MOVIE_DIR, 'cadenceTrain_initial.avi');
theend = size(M.s{1}.t, 2);
figpos = FIG_POS; %#ok<NASGU>
anipos = ANI_POS; %#ok<NASGU>
astep = ANIMATION_STEP; %#ok<NASGU>

% Display pre-training matrices, if saved by the toolbox.
C2 = M.n{1}.con{2}.C0;
C3 = M.n{1}.con{3}.C0;
arrangeFigure;
set(trainingText, 'String', 'Training Iterations = 1');
animateFigure;

%% 2. Animate learned matrices across training passes
movieFile = fullfile(MOVIE_DIR, 'cadenceTrain_progress.avi');
writerObj = VideoWriter(movieFile, 'Motion JPEG AVI');
writerObj.FrameRate = 1;
open(writerObj);

for trainIdx = 2:25
    matFile = fullfile(OUTPUT_DIR, sprintf('cadenceTrain%02dModel1.mat', trainIdx));
    if ~isfile(matFile)
        warning('networkAnimate:MissingTrainingPass', 'Skipping missing file: %s', matFile);
        continue;
    end

    load(matFile, 'M', 'C2', 'C3');
    set(C2fI, 'CData', abs(C2(1:end-1, 1:end-1)));
    set(C3fI, 'CData', abs(C3(1:end-1, :)));
    set(br, 'YData', abs(M.n{1}.z));

    r = abs(M.n{1}.Z(13:n.N-1, end));
    [~, ~, ~, ~, stats] = regress(ratingsOrig', [r, ones(size(r))]);
    set(br2, 'YData', stats(1));
    set(tr2, 'String', sprintf('%4.2f', stats(1)));
    set(trainingText, 'String', sprintf('Training Iterations = %d', trainIdx));
    drawnow;

    frame = getframe(fig, ANI_POS);
    writeVideo(writerObj, frame);
end
close(writerObj);

%% 3. Animate test stimuli
animateSavedResponse( ...
    fullfile(OUTPUT_DIR, 'cadenceIncomp.mat'), ...
    fullfile(MOVIE_DIR, 'cadenceIncomp.avi'), ...
    'Stimulus: IV-V7-I-IV-V7-', Cmajor, FIG_POS, ANI_POS, ANIMATION_STEP);

animateSavedResponse( ...
    fullfile(OUTPUT_DIR, 'twinkle.mat'), ...
    fullfile(MOVIE_DIR, 'twinkle.avi'), ...
    'Stimulus: Twinkle Twinkle Little Star', Cmajor, FIG_POS, ANI_POS, ANIMATION_STEP);

animateSavedResponse( ...
    fullfile(OUTPUT_DIR, 'bilaval theme 12s.mat'), ...
    fullfile(MOVIE_DIR, 'bilaval_theme_12s.avi'), ...
    'Stimulus: Rag Bilaval', Bilaval, FIG_POS, ANI_POS, ANIMATION_STEP);

%% Local helper
function animateSavedResponse(matFile, movieFile, titleText, ratingProfile, figpos, anipos, astep)
    if ~isfile(matFile)
        warning('networkAnimate:MissingResponse', 'Skipping missing file: %s', matFile);
        return;
    end

    load(matFile, 'M');
    s = M.s{1}; %#ok<NASGU>
    n = M.n{1}; %#ok<NASGU>
    theend = size(n.t, 2); %#ok<NASGU>
    C2 = M.n{1}.con{2}.C0; %#ok<NASGU>
    C3 = M.n{1}.con{3}.C0; %#ok<NASGU>
    ratingsOrig = ratingProfile; %#ok<NASGU>
    stimTitle = titleText; %#ok<NASGU>

    arrangeFigure;
    set(trainingText, 'String', 'Testing trained network');
    animateFigure;
end
