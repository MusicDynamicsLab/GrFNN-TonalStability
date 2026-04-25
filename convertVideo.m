function convertVideo(filenameBase)
% writeVideoSmart
% onverts to MP4 using ffmpeg.
%
% INPUTS:
%   filenameBase  - string (no extension)
%
% OUTPUT:
%   Writes:
%       filenameBase.mp4  (if ffmpeg available)

    aviFile = [filenameBase '.avi'];
    mp4File = [filenameBase '.mp4'];

    %% --- Check for ffmpeg ---
    [status, ~] = system('which /opt/homebrew/bin/ffmpeg');

    if status == 0
        fprintf('ffmpeg detected. Converting to MP4...\n');

        cmd = sprintf([ ...
            '/opt/homebrew/bin/ffmpeg -y -i "%s" -vcodec libx264 -pix_fmt yuv420p "%s"'], ...
            aviFile, mp4File);

        [convStatus, msg] = system(cmd);

        if convStatus == 0
            fprintf('Saved MP4: %s\n', mp4File);

            % Optional: delete AVI after conversion
            % delete(aviFile);

        else
            warning('ffmpeg conversion failed:\n%s', msg);
            fprintf('Keeping AVI only.\n');
        end

    else
        fprintf('ffmpeg not found. AVI file retained (QuickTime may not play it).\n');
    end
end