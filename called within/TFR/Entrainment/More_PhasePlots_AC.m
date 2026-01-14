
function More_PhasePlots_AC(loadName, subj)

load(loadName) 
% load(saveName3)
PlotBins = 10;

if ~strcmp(getenv('COMPUTERNAME'), 'ACRISCUOLO')
    outdir = fullfile('C:\Users\p70068941\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Monkeys\Figures\Phase-synch', sprintf('M%d', subj));
else
    outdir = fullfile('C:\Users\anton\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Monkeys\Figures\Phase-synch', sprintf('M%d', subj));
end

%% Single-subj, single trial phase plots

for ss = 1:size(ANGLES1)

    SessN = sprintf('Sess%d', ss);

    n = 1;
    for tr = 1:size(ANGLES1,2)

%         if ismember(tr, 1:24:size(ANGLES1,2))
%             figure; fullScreenFig
%         end

        angles1 = squeeze(ANGLES1(ss,tr,:));
        
%         subplot(4,6,n);
%         polarhistogram(angles1(abs(angles1) > 0),PlotBins, 'facecolor', 'b');
%         a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
%         title(sprintf('S %d', tr), 'fontsize', 12); %
% 
%         if n >= 24, n = 1; else, n = n+1; end

    end

    outdir2 = fullfile(outdir, SessN);
    saveFigures_AC(outdir2); 
    close all

    %% Scale to the most represented angle

    n = 1;
    for tr = 1:size(ANGLES1,2)

%         if ismember(tr, 1:24:size(ANGLES1,2))
%             figure; fullScreenFig
%         end
        
        angles1 = squeeze(ANGLES1(ss,tr,:));
        
%         subplot(4,6,n);

        figure; prob = histogram(round(angles1,1), length(angles1), 'normalization', 'probability'); 
        [val,pos] = max(prob.Values); close

        angles1_tmp = sort(angles1);
        angles1_tmp = abs(angles1_tmp - angles1_tmp(pos));

        ALLangles(ss,tr,:) = angles1_tmp; % store for GAs, and GGAs

%         polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
%         a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
%         title(sprintf('S %d', tr), 'fontsize', 12);

        if n >= 24, n = 1; else, n = n+1; end

    end

    outdir2 = fullfile(outdir2,'Diff');
    saveFigures_AC(outdir2); 
    close all

    %% and the GA

    figure; set(gcf, 'name', sprintf('GA %s',SessN), 'color', 'white');

    angles1_tmp = squeeze(ALLangles(ss,:,:));

    polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
    a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
    title(sprintf('GA %s', SessN), 'fontsize', 12);

    saveFigures_AC(outdir2); close all
    
end

%% Last thing, GGAs across subjects

figure; set(gcf, 'name', 'Relative phase Diff, GGA across subj', 'color', 'white');

angles1_tmp = reshape(ALLangles, [numel(ALLangles), 1]);

polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
title('Relative phase Diff, GGA across subj', 'fontsize', 12);

saveFigures_AC(outdir);


