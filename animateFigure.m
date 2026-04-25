%% animateFigure
% Render the current model response to an MPEG-4 movie.
%
% This script is called by networkAnimate.m after arrangeFigure.m has built
% the figure and created the graphics handles. It expects the following
% variables in the caller workspace: movieFile, astep, theend, s, n,
% ratingsOrig, fig, anipos, timeline, br, bx, br2, ttim, tr2, C2fI, C3fI,
% C2, and C3.

writerObj = VideoWriter(movieFile, 'Motion JPEG AVI');
writerObj.FrameRate = 100;
open(writerObj);

for sampleIdx = 1:astep:theend
    % Move the piano-roll time cursor.
    set(timeline, 'XData', s.t(sampleIdx) * [1 1]);

    % Current input magnitude and oscillator response magnitude.
    stimulusMagnitude = 0.5 * abs(s.x(:, sampleIdx).');
    responseMagnitude = abs(n.Z(:, sampleIdx));

    % Regression of upper-octave oscillator amplitudes onto the empirical
    % rating profile. The displayed value is R^2.
    upperOctaveResponse = abs(n.Z(13:n.N-1, sampleIdx));
    [~, ~, ~, ~, stats] = regress(ratingsOrig', ...
        [upperOctaveResponse, ones(size(upperOctaveResponse))]);

    set(br, 'YData', responseMagnitude);
    set(bx, 'YData', stimulusMagnitude);
    set(br2, 'YData', stats(1));
    set(ttim, 'String', sprintf('Simulation time = %5.3f', s.t(sampleIdx)));
    set(tr2, 'String', sprintf('r^2 = %4.2f', stats(1)));

    frame = getframe(fig, anipos);
    writeVideo(writerObj, frame);
end

% End by showing the final learned/input connection magnitudes.
set(C2fI, 'CData', abs(C2));
set(C3fI, 'CData', abs(C3));
frame = getframe(fig, anipos);
writeVideo(writerObj, frame);

close(writerObj);
