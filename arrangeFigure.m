%% arrangeFigure
% Build the four-panel animation figure used by networkAnimate.m.
%
% Expected caller-workspace variables:
%   s, n, C2, C3, ratingsOrig, stimTitle, figpos, theend
%
% Handles created for animateFigure.m:
%   fig, timeline, br, bx, br2, ttim, tr2, C2fI, C3fI, trainingText

%% Axis ticks and labels
xl = [0.5 24.5];
yl = [0.0 0.9];

xt = [1 3 5 6 8 10 12 13 15 17 18 20 22 24 25];
yt = [1 5 8 13 17 20 25];
allNoteLabels = ['C '; 'C#'; 'D '; 'D#'; 'E '; 'F '; 'F#'; 'G '; 'G#'; 'A '; 'A#'; 'B '];
allNoteLabels = [allNoteLabels; allNoteLabels; 'C '];
ytl = allNoteLabels(yt, :);
xtl = allNoteLabels(xt, :);

%% Normalize empirical ratings for visual overlay
ratings = [ratingsOrig, ratingsOrig, ratingsOrig(1)];
ratings = ratings - min(ratings);
ratings = 0.2 * ratings / max(ratings);

%% Figure shell
fig = figure(101);
set(fig, 'Color', [0 0 0], 'Position', figpos);
colormap('parula');

%% Stimulus piano roll
stimAX = subplot(2, 2, 2);
imagesc(s.t, xt, abs(s.x(:, 1:theend)));
axis xy;
hold on;
timeline = plot([0 0], [0 26], 'w');
hold off;
set(stimAX, ...
    'YTick', yt, ...
    'YTickLabel', ytl, ...
    'CLim', [0 0.0125], ...
    'Box', 'on', ...
    'YGrid', 'on', ...
    'FontSize', 13);
text(0, 27.5, stimTitle, 'FontSize', 18, 'Color', [1 1 1]);
ylabel('Note frequency');
xlabel('Time (s)');

%% Network amplitudes with stimulus overlay
netAX = subplot(2, 3, 1);
stimulusMagnitude = 0.1 * abs(s.x(:, 1).');
responseMagnitude = abs(n.Z(:, 1));
br = bar(1:n.N, responseMagnitude, 0.9, 'b');

ratingsOverlay = ratings * 4;
ratingsOverlay([1:12, 25]) = -1;
hold on;
stairs((0.5:n.N), ratingsOverlay(1:n.N), 'y-', 'LineWidth', 1);
bx = bar(1:n.N, stimulusMagnitude, 0.45, 'y');
hold off;

set(netAX, ...
    'XLim', xl, ...
    'XTick', xt, ...
    'XTickLabel', xtl, ...
    'XTickLabelRotation', 0, ...
    'YLim', yl, ...
    'Box', 'on', ...
    'XGrid', 'on', ...
    'FontSize', 13);
ttim = text(0.25, 0.975, sprintf('Simulation time = %5.3f', 0), ...
    'FontSize', 18, 'Color', [1 1 1]);
xlabel('Oscillator frequency');
ylabel('Oscillator amplitude, |z|');

%% Two-frequency connection matrix
con2fAX = subplot(2, 3, 4);
C2fI = imagesc(abs(C2(1:end-1, 1:end-1)));
axis xy;
set(con2fAX, ...
    'XTick', yt, ...
    'XTickLabel', ytl, ...
    'YTick', yt, ...
    'YTickLabel', ytl, ...
    'CLim', [0 0.2], ...
    'XGrid', 'on', ...
    'YGrid', 'on', ...
    'FontSize', 13);
C2fCB = colorbar('Position', [0.36 0.1100 0.0187 0.3412]);
title('2-Frequency Connections', 'Color', [1 1 1]);
xlabel('From oscillator');
ylabel('To oscillator');

%% Three-frequency connection matrix
con3fAX = subplot('Position', [0.47 0.1100 0.46 0.3412]);
C3fI = imagesc(abs(C3(1:end-1, :)));
axis xy;
set(con3fAX, ...
    'YTick', yt, ...
    'YTickLabel', ytl, ...
    'CLim', [0 0.2], ...
    'XGrid', 'on', ...
    'YGrid', 'on', ...
    'FontSize', 13);
C3fCB = colorbar('Position', [0.94 0.1100 0.0187 0.3412]);
trainingText = text(-5, 27, 'Training Iterations = 0', ...
    'FontSize', 18, 'Color', [1 1 1]);
title('3-Frequency Connections', 'Color', [1 1 1]);
xlabel('From oscillator pair');
ylabel('To oscillator');

%% Correlation display
corrAX = subplot(2, 18, 8);
br2 = bar(1, 0, 0.75, 'y');
set(corrAX, 'YLim', [0 1], 'Box', 'on', 'Visible', 'off');
tr2 = text(-2, 1.1, sprintf('r^2 = %4.2f', 0), ...
    'FontSize', 18, 'Color', [1 1 1]);

%% Shared dark-theme axis styling
ax = [stimAX, netAX, con2fAX, C2fCB, corrAX, con3fAX, C3fCB];
set(ax, 'Color', 'none', 'XColor', [1 1 1], 'YColor', [1 1 1]);
